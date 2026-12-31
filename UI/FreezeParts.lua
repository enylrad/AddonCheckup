--[[----------------------------------------------------------------------------
    AddonCheckup - FreezeParts
    One freeze of a place: when it was, how long, and who took each part of it.
------------------------------------------------------------------------------]]

local _, ns = ...
local Format, L, Pieces, Report, Theme = ns.Format, ns.L, ns.Pieces, ns.Report, ns.Theme

local MARGIN = 10
local TITLE_TOP, HELP_TOP, PARTS_TOP = 6, 20, 40
local ROW_HEIGHT = 20
local NAME_WIDTH, TIME_WIDTH, BAR_WIDTH, BAR_HEIGHT = 190, 70, 270, 10
local SMALLEST_PART = 1 -- milliseconds: what nobody would see is not told

local FreezeParts = {}
ns.FreezeParts = FreezeParts

local frame
local rows = {}

--- Who took it, the longest part first. An addon that took little is with the others.
local function GetParts(freeze)
    local parts, named = {}, 0
    for name, taken in pairs(freeze.addons) do
        parts[#parts + 1] = { name = Report:GetTitle(name), milliseconds = taken, color = Theme.WORST_ADDON }
        named = named + taken
    end
    local others, game = freeze.overall - named, freeze.milliseconds - freeze.overall
    if others >= SMALLEST_PART then
        parts[#parts + 1] = { name = L.FREEZE_OTHERS, milliseconds = others, color = Theme.OTHER_ADDONS }
    end
    if game >= SMALLEST_PART then
        parts[#parts + 1] = { name = L.FREEZE_GAME, milliseconds = game, color = Theme.THE_GAME }
    end
    table.sort(parts, function(one, other)
        if one.milliseconds ~= other.milliseconds then
            return one.milliseconds > other.milliseconds
        end
        return one.name < other.name
    end)
    return parts
end

local function CreateRow(position)
    local row = CreateFrame("Frame", nil, frame)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", MARGIN, -PARTS_TOP - (position - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", -MARGIN, -PARTS_TOP - (position - 1) * ROW_HEIGHT)
    row.name = Pieces:AddText(row, Theme.TEXT_FONT, "LEFT")
    row.name:SetPoint("LEFT")
    row.name:SetWidth(NAME_WIDTH)
    row.bar = row:CreateTexture(nil, "ARTWORK")
    row.bar:SetHeight(BAR_HEIGHT)
    row.bar:SetPoint("LEFT", NAME_WIDTH, 0)
    row.time = Pieces:AddText(row, Theme.TEXT_FONT, "RIGHT")
    row.time:SetPoint("RIGHT")
    row.time:SetWidth(TIME_WIDTH)
    rows[position] = row
    return row
end

--- @param freeze table one of the freezes of a place
function FreezeParts:Show(freeze)
    local parts = GetParts(freeze)
    local longest = math.max(freeze.milliseconds, freeze.overall)
    frame.title:SetText(L.FREEZE_TITLE:format(SecondsToClock(freeze.at), Format:Seconds(freeze.milliseconds, 2)))
    frame.help:SetText(freeze.isInCombat and L.MOMENT_COMBAT or L.MOMENT_QUIET)
    for i, part in ipairs(parts) do
        local row = rows[i] or CreateRow(i)
        row.name:SetText(part.name)
        row.bar:SetColorTexture(unpack(part.color))
        row.bar:SetWidth(math.max(BAR_WIDTH * math.min(part.milliseconds / longest, 1), 1))
        row.time:SetText(Format:Milliseconds(part.milliseconds, 0))
        row:Show()
    end
    for i = #parts + 1, #rows do
        rows[i]:Hide()
    end
    frame:Show()
end

function FreezeParts:Hide()
    frame:Hide()
end

--- Creates it inside `parent`, which it fills.
function FreezeParts:Create(parent)
    frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    frame.title = Pieces:AddText(frame, Theme.TEXT_FONT, "LEFT")
    frame.title:SetPoint("TOPLEFT", MARGIN, -TITLE_TOP)
    frame.help = Pieces:AddText(frame, Theme.FAINT_FONT, "LEFT")
    frame.help:SetPoint("TOPLEFT", MARGIN, -HELP_TOP)
end
