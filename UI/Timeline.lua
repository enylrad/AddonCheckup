--[[----------------------------------------------------------------------------
    AddonCheckup - Timeline
    The frame rate of a place as a line, with its freezes as marks and its bosses
    behind. A click on a mark or on a boss tells more of it.
------------------------------------------------------------------------------]]

local _, ns = ...
local Format, Pieces, PlaceReport, Theme = ns.Format, ns.Pieces, ns.PlaceReport, ns.Theme

local HEIGHT = 62
local LINE_BOTTOM, LINE_HEIGHT = 4, 52
local LINE_THICKNESS = 1.3
local MARK_WIDTH, MARK_BAR_WIDTH = 9, 3 -- the bar alone would be hard to click
local MARK_SHORTEST, MARK_LONGEST = 8, 44
local MILLISECONDS_PER_POINT = 15
local NAME_LEFT, NAME_TOP = 4, 3

local Timeline = {
    HEIGHT = HEIGHT,
}
ns.Timeline = Timeline

local frame, width
local onFreeze, onFight
local lines, marks, fights = {}, {}, {}

--- The one of a pool in a position, which is created if there was none, and shown.
local function Take(pool, position, create)
    pool[position] = pool[position] or create()
    pool[position]:Show()
    return pool[position]
end

local function HideFrom(pool, position)
    for i = position, #pool do
        pool[i]:Hide()
    end
end

local function CreateLine()
    local line = frame:CreateLine(nil, "ARTWORK")
    line:SetColorTexture(unpack(Theme.RATE_LINE))
    line:SetThickness(LINE_THICKNESS)
    return line
end

local function ShowRates(place)
    local best = 1
    for _, rate in ipairs(place.rates) do
        best = math.max(best, rate)
    end
    local function GetPoint(position)
        local left = math.min(position * place.secondsPerRate / place.seconds, 1) * width
        return left, LINE_BOTTOM + place.rates[position] / best * LINE_HEIGHT
    end
    for i = 1, #place.rates - 1 do
        local line = Take(lines, i, CreateLine)
        line:SetStartPoint("BOTTOMLEFT", frame, GetPoint(i))
        line:SetEndPoint("BOTTOMLEFT", frame, GetPoint(i + 1))
    end
    HideFrom(lines, math.max(#place.rates, 1))
end

local function OnMarkEnter(mark)
    GameTooltip:SetOwner(mark, "ANCHOR_TOP")
    GameTooltip:SetText(SecondsToClock(mark.freeze.at))
    GameTooltip:AddLine(Format:Seconds(mark.freeze.milliseconds, 2), unpack(Theme.TEXT))
    GameTooltip:Show()
end

local function CreateMark()
    local mark = CreateFrame("Button", nil, frame)
    mark:SetFrameLevel(frame:GetFrameLevel() + 2) -- over the bosses
    mark.light = Pieces:AddColor(mark, "BACKGROUND", Theme.CHOSEN_MARK)
    mark.light:SetAllPoints()
    mark.bar = mark:CreateTexture(nil, "ARTWORK")
    mark.bar:SetWidth(MARK_BAR_WIDTH)
    mark.bar:SetPoint("TOP")
    mark.bar:SetPoint("BOTTOM")
    mark:SetScript("OnClick", function()
        onFreeze(mark.freeze)
    end)
    mark:SetScript("OnEnter", OnMarkEnter)
    mark:SetScript("OnLeave", Pieces.HideHelp)
    return mark
end

local function ShowFreezes(place, chosen)
    for i, freeze in ipairs(place.freezes) do
        local mark = Take(marks, i, CreateMark)
        local height = math.min(MARK_SHORTEST + freeze.milliseconds / MILLISECONDS_PER_POINT, MARK_LONGEST)
        mark.freeze = freeze
        mark:SetSize(MARK_WIDTH, height)
        local center = freeze.at / place.seconds * width
        center = math.min(math.max(center, MARK_WIDTH / 2), width - MARK_WIDTH / 2) -- the ones of the ends, inside
        mark:SetPoint("BOTTOM", frame, "BOTTOMLEFT", center, 0)
        mark.bar:SetColorTexture(unpack(PlaceReport:IsOfGame(freeze) and Theme.GRADES.FAIR or Theme.GRADES.POOR))
        mark.light:SetShown(freeze == chosen)
    end
    HideFrom(marks, #place.freezes + 1)
end

local function CreateFight()
    local fight = CreateFrame("Button", nil, frame)
    fight:SetHeight(HEIGHT)
    fight.back = Pieces:AddColor(fight, "BACKGROUND", Theme.FIGHT)
    fight.back:SetAllPoints()
    fight.name = Pieces:AddText(fight, Theme.FAINT_FONT, "LEFT")
    fight.name:SetPoint("TOPLEFT", NAME_LEFT, -NAME_TOP)
    fight.name:SetPoint("RIGHT")
    fight:SetScript("OnClick", function()
        onFight(fight.position)
    end)
    return fight
end

local function ShowFights(place, moment)
    for i, played in ipairs(place.fights) do
        local fight = Take(fights, i, CreateFight)
        local left, right = math.min(played.from / place.seconds, 1), math.min(played.to / place.seconds, 1)
        fight.position = i
        fight:SetPoint("BOTTOMLEFT", left * width, 0)
        fight:SetWidth(math.max((right - left) * width, 1))
        fight.name:SetText(played.name)
        fight.back:SetColorTexture(unpack(moment == i and Theme.CHOSEN_FIGHT or Theme.FIGHT))
    end
    HideFrom(fights, #place.fights + 1)
end

--- @param moment string|number the one that is seen, of PlaceReport:GetMoments
--- @param freeze table|nil the one that is seen apart
function Timeline:Show(place, moment, freeze)
    frame:SetShown(place.seconds > 0)
    if place.seconds > 0 then
        ShowRates(place)
        ShowFreezes(place, freeze)
        ShowFights(place, moment)
    end
end

--- Creates it inside `parent`, which it fills.
--- @param newWidth number of the parent
--- @param onFreezeClick function called with a freeze
--- @param onFightClick function called with the position of a boss
function Timeline:Create(parent, newWidth, onFreezeClick, onFightClick)
    width, onFreeze, onFight = newWidth, onFreezeClick, onFightClick
    frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
end
