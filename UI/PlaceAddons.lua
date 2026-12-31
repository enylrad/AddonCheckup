--[[----------------------------------------------------------------------------
    AddonCheckup - PlaceAddons
    What each addon did in a place, or in a moment of it: a line for each one.
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...
local Format, L, Pieces, Report, Theme = ns.Format, ns.L, ns.Pieces, ns.Report, ns.Theme

local MARGIN = Pieces.LIST_MARGIN
local LEAST_GROWTH = 512 -- kilobytes: less than this is not told
local HIGH_GROWTH = ns.PlaceReport.HIGH_GROWTH
local NOTHING = "·"
local WITH_NOTE = "%s %s" -- the memory and what it grew, or the name and what is particular of it

-- From left to right. The one without a width takes what the others leave.
local COLUMNS = {
    { field = "name", title = "COLUMN_NAME", align = "LEFT" },
    { field = "cost", title = "COLUMN_COST", help = { "HELP_COST" }, width = 82, align = "RIGHT" },
    { field = "share", title = "COLUMN_SHARE", help = { "HELP_SHARE" }, width = 56, align = "RIGHT" },
    { field = "count", title = "COLUMN_FREEZES", help = { "HELP_COUNT" }, width = 70, align = "RIGHT" },
    { field = "worst", title = "COLUMN_WORST", help = { "HELP_WORST" }, width = 66, align = "RIGHT" },
    { field = "growth", title = "COLUMN_MEMORY", help = { "HELP_GROWTH" }, width = 96, align = "RIGHT" },
}

local PlaceAddons = {}
ns.PlaceAddons = PlaceAddons

local frame, box, empty
local addons = {}
local search = "" -- in lower case
local headers = {}
local order = { field = "cost", isReversed = false }
local biggest -- the highest cost, which fills a line

--- The one with the most first, or by the name, unless the order is turned around.
local function IsBefore(one, other)
    if order.isReversed then
        one, other = other, one
    end
    if order.field ~= "name" then
        for _, field in ipairs({ order.field, "cost" }) do
            local value, otherValue = one[field] or 0, other[field] or 0
            if value ~= otherValue then
                return value > otherValue
            end
        end
    end
    return Report:GetTitle(one.name) < Report:GetTitle(other.name)
end

local function DescribeMemory(addon)
    if not addon.memory then
        return NOTHING
    end
    local memory = Format:Megabytes(addon.memory)
    if addon.growth <= LEAST_GROWTH then
        return memory
    end
    local color = addon.growth > HIGH_GROWTH and Theme.GRADES.FAIR or Theme.FAINT_TEXT
    return WITH_NOTE:format(memory, Format:Paint(Format:Growth(addon.growth), color))
end

local function DescribeName(addon)
    local title = Report:GetTitle(addon.name)
    if addon.name ~= ADDON_NAME then
        return title
    end
    return WITH_NOTE:format(title, Format:Paint(L.ROW_OWN, Theme.FAINT_TEXT))
end

local function CreateRow(row)
    row.stripe = Pieces:AddColor(row, "BACKGROUND", Theme.STRIPE)
    row.stripe:SetAllPoints()
    row.fill = Pieces:AddColor(row, "BORDER", Theme.ROW_FILL)
    row.fill:SetPoint("TOPLEFT")
    row.fill:SetPoint("BOTTOMLEFT")
    row.texts = {}
    Pieces:ForEachColumn(COLUMNS, MARGIN, function(column, left, right)
        local text = Pieces:AddText(row, Theme.TEXT_FONT, column.align)
        Pieces:PlaceInColumn(text, column, left, right)
        row.texts[column.field] = text
    end)
end

local function FillRow(row, line)
    if not row.texts then
        CreateRow(row)
    end
    local addon, texts = line.addon, row.texts
    row.stripe:SetShown(line.isStriped)
    row.fill:SetShown(addon.cost > 0)
    row.fill:SetWidth(math.max(1, row:GetWidth() * addon.cost / biggest))
    texts.name:SetText(DescribeName(addon))
    texts.cost:SetText(Format:Milliseconds(addon.cost, 2))
    texts.share:SetText(Format:Percent(addon.share))
    texts.count:SetText(addon.count > 0 and addon.count or NOTHING)
    texts.worst:SetText(addon.count > 0 and Format:Seconds(addon.worst, 2) or NOTHING)
    texts.growth:SetText(DescribeMemory(addon))
end

--- @param all table[] the addons of a view of PlaceReport
--- @return table[] addons the ones with what is searched in their name, in the order of the list
local function GetSeen(all)
    local seen = {}
    for _, addon in ipairs(all) do
        if Report:GetTitle(addon.name):lower():find(search, 1, true) then
            seen[#seen + 1] = addon
        end
    end
    table.sort(seen, IsBefore)
    return seen
end

local function Refresh()
    local lines = {}
    for i, addon in ipairs(GetSeen(addons)) do
        lines[i] = { addon = addon, isStriped = i % 2 == 0 }
    end
    Pieces:ShowOrder(headers, order)
    empty:SetShown(#lines == 0)
    box:SetDataProvider(CreateDataProvider(lines), ScrollBoxConstants.RetainScrollPosition)
end

--- @param newAddons table[] the ones of a view of PlaceReport
--- @param field string|nil what to order them by, the most first, or as they were
function PlaceAddons:Show(newAddons, field)
    addons, biggest = newAddons, 0
    if field then
        order.field, order.isReversed = field, false
    end
    for _, addon in ipairs(addons) do
        biggest = math.max(biggest, addon.cost)
    end
    frame:Show()
    Refresh()
end

function PlaceAddons:Hide()
    frame:Hide()
end

--- Leaves only the addons with a text in their name.
function PlaceAddons:SetSearch(text)
    search = text:lower()
    if frame:IsShown() then
        Refresh()
    end
end

--- @param described table[] the ones of a view of PlaceReport
--- @return string[] lines the list as a text, in the order that it has, with the titles first
function PlaceAddons:Describe(described, separator)
    local titles = { L.COLUMN_COST, L.COLUMN_SHARE, L.COLUMN_FREEZES, L.COLUMN_WORST, L.COLUMN_NAME }
    local lines = { table.concat(titles, separator) }
    for i, addon in ipairs(GetSeen(described)) do
        lines[i + 1] = table.concat({
            Format:Milliseconds(addon.cost, 2),
            Format:Percent(addon.share),
            addon.count,
            Format:Seconds(addon.worst, 2),
            Report:GetTitle(addon.name),
        }, separator)
    end
    return lines
end

--- Creates the list inside `parent`, which it fills.
function PlaceAddons:Create(parent)
    frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    local view = CreateScrollBoxListLinearView()
    view:SetElementExtent(Pieces.ROW_HEIGHT)
    view:SetElementFactory(function(factory)
        factory("Frame", FillRow)
    end)
    empty = Pieces:AddText(frame, Theme.TEXT_FONT, "CENTER")
    empty:SetPoint("CENTER")
    empty:SetText(L.FILTER_EMPTY)
    local top
    top, box = Pieces:AddScrollList(frame, view)
    Pieces:ForEachColumn(COLUMNS, MARGIN, function(column, left, right)
        headers[#headers + 1] = Pieces:AddSortHeader(top, column, left, right, order, Refresh)
    end)
end
