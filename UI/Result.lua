--[[----------------------------------------------------------------------------
    AddonCheckup - Result
    The page of one place: its numbers, its line of time, and what happened in
    words or addon by addon. It can be of the whole place, of its combats, of what
    was out of them or of a boss.
------------------------------------------------------------------------------]]

local _, ns = ...
local Copy, Findings, Format, FreezeParts, L = ns.Copy, ns.Findings, ns.Format, ns.FreezeParts, ns.L
local Pieces, PlaceAddons, PlaceReport = ns.Pieces, ns.PlaceAddons, ns.PlaceReport
local Theme, Timeline = ns.Theme, ns.Timeline

local MARGIN = 14
local BACK_TOP, CARDS_TOP, LINE_TOP, TOOLS_TOP, BODY_TOP = 32, 58, 106, 174, 202 -- from the top of the window
local LINE_WIDTH = 572
local SUM_HEIGHT, FOOT_HEIGHT = 26, 34
local CARD_WIDTH, CARD_HEIGHT, CARD_GAP = 110, 42, 5.5 -- five, from side to side
local VALUE_TOP, LABEL_TOP, CARD_MARGIN = 7, 25, 9
local BUTTON_GAP, TITLE_GAP = 6, 10
local UNKNOWN = "·"
local AT_LEAST = "%s+"
local TITLE = "%s, %s" -- the place, and how long
local FIGHT = "%s (%s)" -- the boss, and when: there can be several tries

local SORT_BY = { BLAMED = "count", SHARE = "cost", GROWTH = "growth" } -- to see more of a finding, by its kind

local CARDS = { "CARD_RATE", "CARD_LOW", "CARD_FREEZES", "CARD_SHARE", "CARD_LATENCY" }

local Result = {}
ns.Result = Result

local page, moments
local place, view -- the one that is seen, and the moment of it
local freeze -- the one that is seen apart, or nil
local isByAddon = false -- whether the addons are seen, and not what happened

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

local function CanSeeMore(finding)
    return finding.freeze ~= nil or SORT_BY[finding.kind] ~= nil
end

--- @param sortBy string|nil a field of the addons, to order them by
local function ShowBody(sortBy)
    Copy:Hide()
    Findings:Hide()
    FreezeParts:Hide()
    PlaceAddons:Hide()
    if freeze then
        FreezeParts:Show(freeze)
    elseif isByAddon then
        PlaceAddons:Show(view.addons, sortBy)
    else
        Findings:Show(PlaceReport:GetFindings(place, view), view, CanSeeMore)
    end
    Timeline:Show(place, view.moment, freeze)
    page.search:SetShown(isByAddon and not freeze)
    Pieces:SetChosen(page.words, not isByAddon)
    Pieces:SetChosen(page.addons, isByAddon)
end

local function SetFreeze(newFreeze)
    freeze = newFreeze
    ShowBody()
end

local function SetByAddon(isSet, sortBy)
    freeze, isByAddon = nil, isSet
    ShowBody(sortBy)
end

local function SeeMore(finding)
    if finding.freeze then
        SetFreeze(finding.freeze)
    else
        SetByAddon(true, SORT_BY[finding.kind])
    end
end

local function SetMoment(moment)
    view = PlaceReport:GetView(place, moment)
    moments:SetText(DescribeMoment(moment))
    for i, value in ipairs(GetValues()) do
        page.values[i]:SetText(value)
    end
    SetFreeze(nil)
end

--- What the page tells of this moment, as a text.
local function Describe()
    local title = page.title:GetText()
    local lines = { table.concat({ "AddonCheckup", title, DescribeMoment(view.moment) }, Copy.SEPARATOR) }
    for _, finding in ipairs(PlaceReport:GetFindings(place, view)) do
        local text, help = Findings:Describe(finding, view)
        lines[#lines + 1] = text .. ". " .. help
    end
    lines[#lines + 1] = ""
    for _, line in ipairs(PlaceAddons:Describe(view.addons, Copy.SEPARATOR)) do
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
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
    place, isByAddon = newPlace, false
    page.title:SetText(TITLE:format(place.name, SecondsToClock(place.seconds)))
    page.when:SetText(Format:Moment(place.startedAt))
    page.search:SetText("")
    page.search:ClearFocus()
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

    page.words = Pieces:AddButton(page, L.RESULT_WORDS, function()
        SetByAddon(false)
    end)
    page.words:SetPoint("TOPLEFT", MARGIN, -TOOLS_TOP)
    page.addons = Pieces:AddButton(page, L.RESULT_ADDONS, function()
        SetByAddon(true)
    end)
    page.addons:SetPoint("LEFT", page.words, "RIGHT", BUTTON_GAP, 0)
    moments = CreateFrame("DropdownButton", nil, page, Theme.FILTER_BUTTON)
    moments:SetPoint("TOPRIGHT", -MARGIN, -TOOLS_TOP)
    page.search = Pieces:AddSearch(page, L.RESULT_SEARCH, function(text)
        PlaceAddons:SetSearch(text)
        Copy:Hide() -- its text is the one of the list before
    end)
    page.search:SetPoint("LEFT", page.addons, "RIGHT", BUTTON_GAP + Pieces.SEARCH_BORDER, 0)
    page.search:SetPoint("RIGHT", moments, "LEFT", -BUTTON_GAP, 0)

    local body = CreateFrame("Frame", nil, page, Theme.INSET)
    body:SetPoint("TOPLEFT", MARGIN, -BODY_TOP)
    body:SetPoint("BOTTOMRIGHT", -MARGIN, FOOT_HEIGHT + SUM_HEIGHT)
    Findings:Create(body, SeeMore)
    PlaceAddons:Create(body)
    FreezeParts:Create(body)

    page.when = Pieces:AddText(page, Theme.TEXT_FONT, "LEFT")
    page.when:SetPoint("LEFT", page, "BOTTOMLEFT", MARGIN, FOOT_HEIGHT + SUM_HEIGHT / 2)
    local copy = Pieces:AddButton(page, L.COPY_BUTTON, function()
        Copy:Show(body, Describe())
    end)
    copy:SetPoint("BOTTOMRIGHT", -MARGIN, (FOOT_HEIGHT - Pieces.BUTTON_HEIGHT) / 2)
end
