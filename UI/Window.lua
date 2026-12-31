--[[----------------------------------------------------------------------------
    AddonCheckup - Window
    Two pages, each with its tab. The one of the login tells how long the game was
    frozen, whose fault it was, and the list of the addons. The other one is
    Places. It is created the first time that it is shown.
------------------------------------------------------------------------------]]

local _, ns = ...
local Copy, Database, Filter, Format, L = ns.Copy, ns.Database, ns.Filter, ns.Format, ns.L
local History, List, Pieces, Places = ns.History, ns.List, ns.Pieces, ns.Places
local Theme, Tools = ns.Theme, ns.Tools

local FRAME_NAME = "AddonCheckupWindow" -- the game needs one to close it with Escape
local WIDTH, HEIGHT = 600, 470
local MARGIN = 14
local TITLE_TOP, BAR_TOP, KEY_TOP, TOOLS_TOP, LIST_TOP = 34, 60, 80, 100, 130 -- from the top of the window
local BAR_HEIGHT = 14
local TOOLS_HEIGHT = 24
local SUM_HEIGHT, FOOT_HEIGHT = 26, 34
local KEY_SIZE, KEY_GAP, KEY_TEXT_GAP = 8, 14, 4
local CHECK_SIZE = 24
local BUTTON_GAP = 6
local TABS = { "TAB_LOGIN", "TAB_PLAY" }
local LOGIN_TAB, PLAY_TAB = 1, 2 -- their positions
local TAB_LEFT, TAB_TOP = 11, 2 -- a little into the border of the window, to look like part of it
local SMALLEST_PART = 50 -- milliseconds: less than this would read "0.0 s"

local Window = {}
ns.Window = Window

local window, loginPage, summary
local seen = {} -- the addons of the list, in its order
local parts = {} -- of the bar: the worst addon, the others and the game

--- A part of the bar, with its square and its text below.
local function AddPart(color)
    local previous = parts[#parts]
    local part = { bar = loginPage:CreateTexture(nil, "ARTWORK"), square = loginPage:CreateTexture(nil, "ARTWORK") }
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
    part.text = Pieces:AddText(loginPage, Theme.TEXT_FONT, "LEFT")
    part.text:SetPoint("LEFT", part.square, "RIGHT", KEY_TEXT_GAP, 0)
    parts[#parts + 1] = part
end

--- How long the game was frozen.
--- @param color number[]|nil of Theme, to paint the time
local function DescribeFreeze(color)
    if summary.total <= 0 then
        return L.WINDOW_SMOOTH
    end
    local time = Format:Seconds(summary.total)
    return L.WINDOW_FROZEN:format(color and Format:Paint(time, color) or time)
end

--- What the addons of the list add up to. Both times are a wait of the player: one behind the loading screen, and the
--- other one with the game frozen.
local function DescribeSum()
    local sum = Filter:Sum(seen)
    local memory, delay = Format:Megabytes(sum.memory), Format:Seconds(sum.load + sum.freeze)
    if not Filter:IsOn() then
        return L.SUM_ALL:format(#seen, memory, delay, Format:Milliseconds(summary.own))
    end
    return L.SUM_SEEN:format(#seen, #summary.addons, memory, delay)
end

local function AddFoot()
    local check = CreateFrame("CheckButton", nil, loginPage, Theme.CHECK_BOX)
    check:SetSize(CHECK_SIZE, CHECK_SIZE)
    check:SetPoint("BOTTOMLEFT", MARGIN - KEY_TEXT_GAP, (FOOT_HEIGHT - CHECK_SIZE) / 2)
    check.Text:SetText(L.OPTION_WARN)
    check:SetHitRectInsets(0, -check.Text:GetStringWidth(), 0, 0) -- its text can be clicked too
    check:SetScript("OnClick", function()
        Database:SetWarningOn(check:GetChecked())
    end)
    window.check = check

    window.sum = Pieces:AddText(loginPage, Theme.TEXT_FONT, "LEFT")
    window.sum:SetPoint("LEFT", loginPage, "BOTTOMLEFT", MARGIN, FOOT_HEIGHT + SUM_HEIGHT / 2)
end

--- Says what the addons of the list add up to. The title and the bar always tell the whole login.
local function ShowSum(newSeen)
    seen = newSeen
    Copy:Hide() -- its text is the one of the list before
    window.sum:SetText(DescribeSum())
end

local function ShowTab(tab)
    PanelTemplates_SetTab(window, tab)
    loginPage:SetShown(tab == LOGIN_TAB)
    Places:SetShown(tab == PLAY_TAB)
end

--- The template puts each tab in window.Tabs, and the game places all of them after the first one.
local function AddTabs()
    for i, title in ipairs(TABS) do
        local tab = CreateFrame("Button", nil, window, Theme.TAB)
        tab:SetText(L[title])
        tab:SetScript("OnClick", function()
            ShowTab(i)
        end)
    end
    window.Tabs[1]:SetPoint("TOPLEFT", window, "BOTTOMLEFT", TAB_LEFT, TAB_TOP)
    PanelTemplates_SetNumTabs(window, #TABS)
end

--- Opens the one of the game, where an addon is turned off. The game does not let it be opened in combat.
local function OpenAddonList()
    if InCombatLockdown() then
        print(L.ADDON_LIST_COMBAT)
        return
    end
    window:Hide()
    ShowUIPanel(AddonList)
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
    window.TitleContainer.TitleText:SetText("AddonCheckup")
    tinsert(UISpecialFrames, FRAME_NAME)

    local close = CreateFrame("Button", nil, window, Theme.CLOSE_BUTTON)
    close:SetPoint("TOPRIGHT")
    close:SetScript("OnClick", function()
        window:Hide()
    end)

    window.addonList = Pieces:AddButton(window, L.ADDON_LIST, OpenAddonList)
    window.addonList:SetPoint("BOTTOMRIGHT", -MARGIN, (FOOT_HEIGHT - Pieces.BUTTON_HEIGHT) / 2)

    loginPage = CreateFrame("Frame", nil, window)
    loginPage:SetAllPoints()
    window.title = Pieces:AddText(loginPage, Theme.TITLE_FONT, "LEFT")
    window.title:SetPoint("TOPLEFT", MARGIN, -TITLE_TOP)
    AddPart(Theme.WORST_ADDON)
    AddPart(Theme.OTHER_ADDONS)
    AddPart(Theme.THE_GAME)
    AddFoot()

    local tools = CreateFrame("Frame", nil, loginPage)
    tools:SetPoint("TOPLEFT", MARGIN, -TOOLS_TOP)
    tools:SetPoint("TOPRIGHT", -MARGIN, -TOOLS_TOP)
    tools:SetHeight(TOOLS_HEIGHT)
    Tools:Create(tools, function()
        List:Refresh()
    end)

    local inset = CreateFrame("Frame", nil, loginPage, Theme.INSET)
    inset:SetPoint("TOPLEFT", MARGIN, -LIST_TOP)
    inset:SetPoint("BOTTOMRIGHT", -MARGIN, FOOT_HEIGHT + SUM_HEIGHT)
    List:Create(inset, ShowSum)

    local copy = Pieces:AddButton(loginPage, L.COPY_BUTTON, function()
        Copy:Show(inset, Copy:DescribeLogin(DescribeFreeze(), seen, DescribeSum()))
    end)
    copy:SetPoint("RIGHT", window.addonList, "LEFT", -BUTTON_GAP, 0)

    Places:Create(window)
    AddTabs()
end

--- Shows a part as long as its milliseconds, with its text, or nothing if it is too small.
local function FillPart(part, milliseconds, total, text)
    local isThere = milliseconds >= SMALLEST_PART
    part.bar:SetWidth(isThere and (WIDTH - 2 * MARGIN) * milliseconds / total or 1)
    part.bar:SetShown(isThere)
    part.square:SetShown(isThere)
    part.text:SetText(isThere and text:format(Format:Seconds(milliseconds)) or "")
end

local function GetWorst(addons)
    local worst
    for _, addon in ipairs(addons) do
        if not worst or addon.freeze > worst.freeze then
            worst = addon
        end
    end
    return worst
end

--- @param newSummary table of Report:Build, described and with its memory and its scores
function Window:Show(newSummary)
    summary = newSummary
    if not window then
        Create()
    end
    window.title:SetText(DescribeFreeze(Theme.GRADES[History:GetGrade(History:Rate(summary.total))]))
    local worst = GetWorst(summary.addons)
    local others = summary.total - summary.game - worst.freeze
    FillPart(parts[1], worst.freeze, summary.total, worst.name .. " %s")
    FillPart(parts[2], others, summary.total, L.PART_OTHERS)
    FillPart(parts[3], summary.game, summary.total, L.PART_GAME)
    window.check:SetChecked(Database:IsWarningOn())
    ShowTab(LOGIN_TAB)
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
