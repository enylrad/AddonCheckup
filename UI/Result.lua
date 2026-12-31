--[[----------------------------------------------------------------------------
    AddonCheckup - Result
    The page of one place: its numbers, its line of time, and what happened in the
    whole of it, in its combats, out of them or against a boss.
------------------------------------------------------------------------------]]

local _, ns = ...
local Findings, Format, FreezeParts, L = ns.Findings, ns.Format, ns.FreezeParts, ns.L
local Pieces, PlaceReport, Theme, Timeline = ns.Pieces, ns.PlaceReport, ns.Theme, ns.Timeline

local MARGIN = 14
local TITLE_GAP = 10
local BACK_TOP, CARDS_TOP, LINE_TOP, TOOLS_TOP, BODY_TOP = 32, 58, 106, 174, 202 -- from the top of the window
local LINE_WIDTH = 572
local SUM_HEIGHT, FOOT_HEIGHT = 26, 34
local CARD_WIDTH, CARD_HEIGHT, CARD_GAP = 110, 42, 5.5 -- five, from side to side
local VALUE_TOP, LABEL_TOP, CARD_MARGIN = 7, 25, 9
local UNKNOWN = "·"
local AT_LEAST = "%s+"
local TITLE = "%s, %s" -- the place, and how long
local FIGHT = "%s (%s)" -- the boss, and when: there can be several tries

local CARDS = { "CARD_RATE", "CARD_LOW", "CARD_FREEZES", "CARD_SHARE", "CARD_LATENCY" }

local Result = {}
ns.Result = Result

local page, moments
local place, view -- the one that is seen, and the moment of it
local freeze -- the one that is seen apart, or nil

local function DescribeMoment(moment)
    if moment == PlaceReport.WHOLE then
        return L.MOMENT_WHOLE
    elseif moment == PlaceReport.COMBAT then
        return L.MOMENT_COMBAT
    elseif moment == PlaceReport.QUIET then
        return L.MOMENT_QUIET
    end
    local fight = place.fights[moment]
    return FIGHT:format(fight.name, SecondsToClock(fight.from))
end

--- What the cards say, in their order.
local function GetValues()
    local freezes = Format:Whole(view.freezeCount)
    local latency = view.moment == PlaceReport.WHOLE and place.latency
    return {
        Format:Whole(view.rate),
        view.lowRate and Format:Whole(view.lowRate) or UNKNOWN,
        view.isLeast and AT_LEAST:format(freezes) or freezes,
        Format:Percent(view.share),
        latency and Format:Milliseconds(latency.average, 0) or UNKNOWN,
    }
end

local function ShowBody()
    if freeze then
        Findings:Hide()
        FreezeParts:Show(freeze)
    else
        FreezeParts:Hide()
        Findings:Show(PlaceReport:GetFindings(place, view), view, function(finding)
            return finding.freeze ~= nil
        end)
    end
    Timeline:Show(place, view.moment, freeze)
end

local function SetFreeze(newFreeze)
    freeze = newFreeze
    ShowBody()
end

local function SetMoment(moment)
    view = PlaceReport:GetView(place, moment)
    moments:SetText(DescribeMoment(moment))
    for i, value in ipairs(GetValues()) do
        page.values[i]:SetText(value)
    end
    SetFreeze(nil)
end

local function FillMoments(_, menu)
    for _, moment in ipairs(PlaceReport:GetMoments(place)) do
        menu:CreateRadio(DescribeMoment(moment), function()
            return view.moment == moment
        end, function()
            SetMoment(moment)
        end)
    end
end

--- Shows what happened in a place, the whole of it first.
function Result:Show(newPlace)
    place = newPlace
    page.title:SetText(TITLE:format(place.name, SecondsToClock(place.seconds)))
    page.when:SetText(Format:Moment(place.startedAt))
    SetMoment(PlaceReport.WHOLE)
    moments:SetupMenu(FillMoments) -- the game fills it at once, so there has to be a place
    page:Show()
end

function Result:Hide()
    page:Hide()
end

local function AddCard(position, label)
    local card = CreateFrame("Frame", nil, page, Theme.INSET)
    card:SetSize(CARD_WIDTH, CARD_HEIGHT)
    card:SetPoint("TOPLEFT", MARGIN + (position - 1) * (CARD_WIDTH + CARD_GAP), -CARDS_TOP)
    local value = Pieces:AddText(card, Theme.TITLE_FONT, "LEFT")
    value:SetPoint("TOPLEFT", CARD_MARGIN, -VALUE_TOP)
    local text = Pieces:AddText(card, Theme.FAINT_FONT, "LEFT")
    text:SetPoint("TOPLEFT", CARD_MARGIN, -LABEL_TOP)
    text:SetPoint("RIGHT", -CARD_MARGIN / 2, 0)
    text:SetText(L[label])
    page.values[position] = value
end

--- Creates the page over `window`, hidden.
--- @param onBack function called when the player wants the list of the places again
function Result:Create(window, onBack)
    page = CreateFrame("Frame", nil, window)
    page:SetAllPoints()
    page:Hide()
    local back = Pieces:AddButton(page, L.RESULT_BACK, function()
        if freeze then
            SetFreeze(nil)
        else
            onBack()
        end
    end)
    back:SetPoint("TOPLEFT", MARGIN, -BACK_TOP)
    page.title = Pieces:AddText(page, Theme.TITLE_FONT, "LEFT")
    page.title:SetPoint("LEFT", back, "RIGHT", TITLE_GAP, 0)
    page.values = {}
    for i, label in ipairs(CARDS) do
        AddCard(i, label)
    end

    local line = CreateFrame("Frame", nil, page, Theme.INSET)
    line:SetPoint("TOPLEFT", MARGIN, -LINE_TOP)
    line:SetSize(LINE_WIDTH, Timeline.HEIGHT)
    Timeline:Create(line, LINE_WIDTH, function(clicked)
        SetFreeze(clicked ~= freeze and clicked or nil)
    end, function(fight)
        SetMoment(view.moment ~= fight and fight or PlaceReport.WHOLE)
    end)

    moments = CreateFrame("DropdownButton", nil, page, Theme.FILTER_BUTTON)
    moments:SetPoint("TOPRIGHT", -MARGIN, -TOOLS_TOP)

    local body = CreateFrame("Frame", nil, page, Theme.INSET)
    body:SetPoint("TOPLEFT", MARGIN, -BODY_TOP)
    body:SetPoint("BOTTOMRIGHT", -MARGIN, FOOT_HEIGHT + SUM_HEIGHT)
    Findings:Create(body, function(finding)
        SetFreeze(finding.freeze)
    end)
    FreezeParts:Create(body)

    page.when = Pieces:AddText(page, Theme.TEXT_FONT, "LEFT")
    page.when:SetPoint("LEFT", page, "BOTTOMLEFT", MARGIN, FOOT_HEIGHT + SUM_HEIGHT / 2)
end
