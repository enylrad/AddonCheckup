--[[----------------------------------------------------------------------------
    SlowBoot - Window
    How long the game was frozen, whose fault it was, and the list of the addons.
    It is created the first time that it is shown.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, Format, L, List, Theme = ns.Database, ns.Format, ns.L, ns.List, ns.Theme

local FRAME_NAME = "SlowBootWindow" -- the game needs one to close it with Escape
local WIDTH, HEIGHT = 600, 420
local MARGIN = 14
local TITLE_TOP, BAR_TOP, KEY_TOP, LIST_TOP = 34, 60, 80, 98 -- from the top of the window
local BAR_HEIGHT = 14
local FOOT_HEIGHT = 34
local KEY_SIZE, KEY_GAP, KEY_TEXT_GAP = 8, 14, 4
local CHECK_SIZE = 24
local SMALLEST_PART = 50 -- milliseconds: less than this would read "0.0 s"
local COLOR_CODE = "|cff%02x%02x%02x%s|r"
local MAX_BYTE = 255

local Window = {}
ns.Window = Window

local window
local parts = {} -- of the bar: the worst addon, the others and the game

local function Paint(text, color)
    local red, green, blue = unpack(color)
    return COLOR_CODE:format(red * MAX_BYTE, green * MAX_BYTE, blue * MAX_BYTE, text)
end

local function AddText(font)
    local text = window:CreateFontString(nil, "ARTWORK", font)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    return text
end

--- A part of the bar, with its square and its text below.
local function AddPart(color)
    local previous = parts[#parts]
    local part = { bar = window:CreateTexture(nil, "ARTWORK"), square = window:CreateTexture(nil, "ARTWORK") }
    part.bar:SetColorTexture(unpack(color))
    part.bar:SetHeight(BAR_HEIGHT)
    part.square:SetColorTexture(unpack(color))
    part.square:SetSize(KEY_SIZE, KEY_SIZE)
    if previous then
        part.bar:SetPoint("LEFT", previous.bar, "RIGHT")
        part.square:SetPoint("LEFT", previous.text, "RIGHT", KEY_GAP, 0)
    else
        part.bar:SetPoint("TOPLEFT", MARGIN, -BAR_TOP)
        part.square:SetPoint("TOPLEFT", MARGIN, -KEY_TOP)
    end
    part.text = AddText(Theme.TEXT_FONT)
    part.text:SetPoint("LEFT", part.square, "RIGHT", KEY_TEXT_GAP, 0)
    parts[#parts + 1] = part
end

local function AddFoot()
    local check = CreateFrame("CheckButton", nil, window, Theme.CHECK_BOX)
    check:SetSize(CHECK_SIZE, CHECK_SIZE)
    check:SetPoint("BOTTOMLEFT", MARGIN - KEY_TEXT_GAP, (FOOT_HEIGHT - CHECK_SIZE) / 2)
    check.Text:SetText(L.OPTION_WARN)
    check:SetHitRectInsets(0, -check.Text:GetStringWidth(), 0, 0) -- its text can be clicked too
    check:SetScript("OnClick", function()
        Database:SetWarningOn(check:GetChecked())
    end)
    window.check = check

    window.own = AddText(Theme.TEXT_FONT)
    window.own:SetPoint("RIGHT", window, "BOTTOMRIGHT", -MARGIN, FOOT_HEIGHT / 2)
    window.own:SetTextColor(unpack(Theme.FAINT_TEXT))
end

local function Create()
    window = CreateFrame("Frame", FRAME_NAME, UIParent, Theme.WINDOW)
    window:Hide()
    window:SetSize(WIDTH, HEIGHT)
    window:SetPoint("CENTER")
    window:SetFrameStrata("HIGH")
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window.TitleContainer.TitleText:SetText("SlowBoot")
    tinsert(UISpecialFrames, FRAME_NAME)

    local close = CreateFrame("Button", nil, window, Theme.CLOSE_BUTTON)
    close:SetPoint("TOPRIGHT")
    close:SetScript("OnClick", function()
        window:Hide()
    end)

    window.title = AddText(Theme.TITLE_FONT)
    window.title:SetPoint("TOPLEFT", MARGIN, -TITLE_TOP)
    AddPart(Theme.WORST_ADDON)
    AddPart(Theme.OTHER_ADDONS)
    AddPart(Theme.THE_GAME)
    AddFoot()

    local inset = CreateFrame("Frame", nil, window, Theme.INSET)
    inset:SetPoint("TOPLEFT", MARGIN, -LIST_TOP)
    inset:SetPoint("BOTTOMRIGHT", -MARGIN, FOOT_HEIGHT)
    List:Create(inset)
end

--- Shows a part as long as its milliseconds, with its text, or nothing if it is too small.
local function FillPart(part, milliseconds, total, text)
    local isThere = milliseconds >= SMALLEST_PART
    part.bar:SetWidth(isThere and (WIDTH - 2 * MARGIN) * milliseconds / total or 1)
    part.bar:SetShown(isThere)
    part.square:SetShown(isThere)
    part.text:SetText(isThere and text:format(Format:Seconds(milliseconds)) or "")
end

local function GetWorst(summary)
    local worst
    for _, addon in ipairs(summary.addons) do
        if not worst or addon.freeze > worst.freeze then
            worst = addon
        end
    end
    return worst
end

--- @param summary table of Report:Build, with its memory and its scores
function Window:Show(summary)
    if not window then
        Create()
    end
    if summary.total > 0 then
        local color = Theme.GRADES[ns.History:GetGrade(ns.History:Rate(summary.total))]
        window.title:SetText(L.WINDOW_FROZEN:format(Paint(Format:Seconds(summary.total), color)))
    else
        window.title:SetText(L.WINDOW_SMOOTH)
    end
    local worst = GetWorst(summary)
    local others = summary.total - summary.game - worst.freeze
    FillPart(parts[1], worst.freeze, summary.total, worst.name .. " %s")
    FillPart(parts[2], others, summary.total, L.PART_OTHERS)
    FillPart(parts[3], summary.game, summary.total, L.PART_GAME)
    window.check:SetChecked(Database:IsWarningOn())
    window.own:SetText(L.WINDOW_OWN:format(Format:Milliseconds(summary.own)))
    window:Show()
    List:Show(summary)
end

--- @return boolean isHidden whether there was a window to hide
function Window:Hide()
    if not window or not window:IsShown() then
        return false
    end
    window:Hide()
    return true
end
