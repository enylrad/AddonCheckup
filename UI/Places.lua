--[[----------------------------------------------------------------------------
    AddonCheckup - Places
    The page of the window with the last places where the player played, how much
    they take and the way to delete them, which asks before it does. A click on a
    place opens its Result.
------------------------------------------------------------------------------]]

local _, ns = ...
local Format, L, Log, Pieces = ns.Format, ns.L, ns.Log, ns.Pieces
local PlaceReport, Play, Result, Theme = ns.PlaceReport, ns.Play, ns.Result, ns.Theme

local MARGIN = 14
local TITLE_TOP, HELP_TOP, LIST_TOP = 34, 62, 88 -- from the top of the window
local SUM_HEIGHT, FOOT_HEIGHT = 26, 34
local LINK_GAP = 4
local ALL = "all" -- what is asked about, when it is not the position of a place
local NOBODY = "·" -- in the place of an addon

-- From left to right. The one without a width takes what the others leave.
local COLUMNS = {
    { field = "when", title = "COLUMN_WHEN", width = 104, align = "LEFT" },
    { field = "where", title = "COLUMN_WHERE", align = "LEFT" },
    { field = "length", title = "COLUMN_LENGTH", width = 58, align = "RIGHT" },
    { field = "rate", title = "COLUMN_RATE", help = { "HELP_RATE" }, width = 44, align = "RIGHT" },
    { field = "freezes", title = "COLUMN_FREEZES", help = { "HELP_FREEZES" }, width = 60, align = "RIGHT" },
    { field = "addon", title = "COLUMN_MOST", help = { "HELP_MOST" }, width = 120, align = "RIGHT" },
    { width = 74 }, -- the way to delete it
}

local Places = {}
ns.Places = Places

local page, inset
local rows = {}
local asked -- what the player wants to delete and has not confirmed yet: a position, ALL or nil

--- Deletes when it is clicked for the second time. The first one asks.
--- @param what number|string a position or ALL
local function OnDelete(what)
    if asked ~= what then
        asked = what
    else
        asked = nil
        if what == ALL then
            Log:Clear()
        else
            Log:Delete(what)
        end
    end
    Places:Refresh()
end

local function OnRowClick(row)
    page:Hide()
    Result:Show(row.place)
end

local function OnRowEnter(row)
    row.light:Show()
end

local function OnRowLeave(row)
    row.light:Hide()
end

local function CreateRow(position)
    local row = CreateFrame("Button", nil, inset)
    row:SetHeight(Pieces.ROW_HEIGHT)
    local top = Pieces.HEADER_HEIGHT + (position - 1) * Pieces.ROW_HEIGHT
    row:SetPoint("TOPLEFT", 0, -top)
    row:SetPoint("TOPRIGHT", 0, -top)
    if position % 2 == 0 then
        Pieces:AddColor(row, "BACKGROUND", Theme.STRIPE):SetAllPoints()
    end
    row.light = Pieces:AddColor(row, "BACKGROUND", Theme.LIGHT)
    row.light:SetAllPoints()
    row.light:Hide()
    row:SetScript("OnClick", OnRowClick)
    row:SetScript("OnEnter", OnRowEnter)
    row:SetScript("OnLeave", OnRowLeave)
    row.texts = {}
    Pieces:ForEachColumn(COLUMNS, Pieces.LIST_MARGIN, function(column, left, right)
        if column.field then
            local text = Pieces:AddText(row, Theme.TEXT_FONT, column.align)
            Pieces:PlaceInColumn(text, column, left, right)
            row.texts[column.field] = text
        end
    end)
    row.delete = Pieces:AddLink(row, Theme.FAINT_FONT, function()
        OnDelete(position)
    end)
    row.delete:SetPoint("RIGHT", -Pieces.LIST_MARGIN, 0)
    rows[position] = row
    return row
end

local function FillRow(row, place, isAsked)
    local texts = row.texts
    row.place = place
    texts.when:SetText(Format:Moment(place.startedAt))
    texts.where:SetText(place.name)
    texts.length:SetText(SecondsToClock(place.seconds))
    texts.rate:SetText(Format:Whole(PlaceReport:GetRate(place)))
    texts.freezes:SetText(place.freezeCount)
    texts.addon:SetText(PlaceReport:GetMostFrequent(place) or NOBODY)
    Pieces:SetLinkText(row.delete, isAsked and L.PLACES_SURE or L.PLACES_DELETE)
end

function Places:Refresh()
    local places = Log:GetPlaces()
    for i, place in ipairs(places) do
        local row = rows[i] or CreateRow(i)
        FillRow(row, place, asked == i)
        row:Show()
    end
    for i = #places + 1, #rows do
        rows[i]:Hide()
    end
    page.empty:SetShown(#places == 0)
    page.size:SetText(L.PLACES_SIZE:format(Format:Kilobytes(Log:GetSize()), Format:Kilobytes(Log.MAX_SIZE)))
    page.clear:SetShown(#places > 0)
    Pieces:SetLinkText(page.clear, asked == ALL and L.PLACES_CLEAR_SURE or L.PLACES_CLEAR)
end

--- Shows the list, or hides it and the place that was open. What was asked and not confirmed is forgotten.
function Places:SetShown(isShown)
    Result:Hide()
    page:SetShown(isShown)
    if isShown then
        asked = nil
        self:Refresh()
    end
end

--- Creates the page over `window`, hidden.
function Places:Create(window)
    page = CreateFrame("Frame", nil, window)
    page:SetAllPoints()
    page:Hide()

    local title = Pieces:AddText(page, Theme.TITLE_FONT, "LEFT")
    title:SetPoint("TOPLEFT", MARGIN, -TITLE_TOP)
    title:SetText(L.PLACES_TITLE)
    local help = Pieces:AddText(page, Theme.TEXT_FONT, "LEFT")
    help:SetPoint("TOPLEFT", MARGIN, -HELP_TOP)
    help:SetText(L.PLACES_HELP)

    inset = CreateFrame("Frame", nil, page, Theme.INSET)
    inset:SetPoint("TOPLEFT", MARGIN, -LIST_TOP)
    inset:SetPoint("BOTTOMRIGHT", -MARGIN, FOOT_HEIGHT + SUM_HEIGHT)
    local top = CreateFrame("Frame", nil, inset)
    top:SetPoint("TOPLEFT")
    top:SetPoint("TOPRIGHT")
    top:SetHeight(Pieces.HEADER_HEIGHT)
    Pieces:ForEachColumn(COLUMNS, Pieces.LIST_MARGIN, function(column, left, right)
        if column.field then
            Pieces:AddHeader(top, column, left, right)
        end
    end)
    page.empty = Pieces:AddText(inset, Theme.TEXT_FONT, "CENTER")
    page.empty:SetPoint("CENTER")
    page.empty:SetText(L.PLACES_EMPTY)

    page.size = Pieces:AddText(page, Theme.TEXT_FONT, "LEFT")
    page.size:SetPoint("LEFT", page, "BOTTOMLEFT", MARGIN, FOOT_HEIGHT + SUM_HEIGHT / 2)
    page.clear = Pieces:AddLink(page, Theme.HEADER_FONT, function()
        OnDelete(ALL)
    end)
    page.clear:SetPoint("LEFT", page.size, "RIGHT", LINK_GAP, 0)

    Result:Create(window, function()
        Places:SetShown(true)
    end)

    -- A place that is saved moves the others, so what was asked would be about another one.
    Play:OnPlaceFinished(function()
        if page:IsVisible() then
            Places:SetShown(true)
        end
    end)
end
