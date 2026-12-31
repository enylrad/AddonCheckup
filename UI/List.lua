--[[----------------------------------------------------------------------------
    SlowBoot - List
    The addons, one in each line, with their numbers. Under the one that is asked
    about there is a second line with the question, and under a skipped one the
    way to undo it. A group is a line that opens to show its addons.

    The game only makes the lines that are seen, and uses them again while the
    list scrolls: each time that one is filled, everything of it is written.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, Filter, Format, Groups, History = ns.Database, ns.Filter, ns.Format, ns.Groups, ns.History
local L, Report, Theme, Tools = ns.L, ns.Report, ns.Theme, ns.Tools

local ROW_HEIGHT, ANSWER_HEIGHT, HEADER_HEIGHT = 20, 26, 22
local BUTTON_HEIGHT = 20
local BUTTON_PADDING = 24 -- of a button, for its text
local MARGIN = 6
local SCROLL_BAR_ROOM = 20
local GROUP_NAME = "%s %s (%d)" -- the sign, the name and how many addons
local OPEN_SIGN, CLOSED_SIGN = "-", "+"
local INDENT = "      " -- of an addon in its group
local EMPTY_GAP = 10 -- between the text of an empty list and its button
local SHOWN_LOGINS = 5
local LOGIN_WIDTH, LOGIN_HEIGHT, LOGIN_GAP = 8, 10, 3

-- From left to right. The one without a width takes what the others leave.
local COLUMNS = {
    { field = "score", title = "COLUMN_SCORE", help = { "HELP_SCORE", "HELP_GRADES" }, width = 42, align = "LEFT" },
    { field = "name", title = "COLUMN_NAME", align = "LEFT" },
    { field = "freeze", title = "COLUMN_FREEZE", help = { "HELP_FREEZE" }, width = 72, align = "RIGHT" },
    { field = "load", title = "COLUMN_LOAD", help = { "HELP_LOAD" }, width = 64, align = "RIGHT" },
    { field = "memory", title = "COLUMN_MEMORY", help = { "HELP_MEMORY" }, width = 78, align = "RIGHT" },
    { title = "COLUMN_HISTORY", help = { "HELP_HISTORY", "HELP_PATTERN" }, width = 74, align = "RIGHT" },
}

local List = {}
ns.List = List

local summary, box, empty
local onSeen
local headers = {}
local sortedBy = "freeze"
local biggest -- the longest freeze of a line, which fills it
local opened = {} -- { [name of a group] = true }

local function AddText(parent, font, align)
    local text = parent:CreateFontString(nil, "ARTWORK", font)
    text:SetJustifyH(align)
    text:SetWordWrap(false)
    return text
end

local function AddColor(parent, layer, color)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetColorTexture(unpack(color))
    return texture
end

--- Calls `place` with each column, and how far its sides are from the ones of a line.
local function ForEachColumn(place)
    local right = MARGIN
    for i = #COLUMNS, 1, -1 do
        local column = COLUMNS[i]
        if not column.width then
            break
        end
        place(column, nil, right)
        right = right + column.width
    end
    local left = MARGIN
    for _, column in ipairs(COLUMNS) do
        if not column.width then
            place(column, left, right)
            break
        end
        place(column, left, nil)
        left = left + column.width
    end
end

--- Puts something in its column, across the whole height of the line.
local function PlaceInColumn(region, column, left, right)
    if left then
        region:SetPoint("LEFT", left, 0)
    end
    if right then
        region:SetPoint("RIGHT", -right, 0)
    end
    if column.width then
        region:SetWidth(column.width)
    end
end

--------------------------------------------------------------------------------
-- The line of an addon
--------------------------------------------------------------------------------

--- The name of an addon, or of a group: the one of the addons without a creator has none of its own.
local function GetName(addon)
    return addon.name == Filter.NO_CREATOR and L.FILTER_NO_CREATOR or addon.name
end

--- What its line says, with the sign of a group, or what an addon is there.
local function DescribeName(line, isSkipped)
    local addon = line.addon
    if addon.addons then
        return GROUP_NAME:format(opened[addon.name] and OPEN_SIGN or CLOSED_SIGN, GetName(addon), #addon.addons)
    end
    local name = isSkipped and L.SKIP_NAME:format(addon.name) or addon.name
    return line.isInGroup and INDENT .. name or name
end

local function ShowHelp(row)
    local addon = row.addon
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(GetName(addon))
    if not addon.addons then
        if addon.creator ~= Filter.NO_CREATOR then
            GameTooltip:AddLine(L.ROW_CREATOR:format(addon.creator), unpack(Theme.TEXT))
        end
        GameTooltip:AddLine(L.ROW_WORST:format(Format:Seconds(addon.worst, 2)), unpack(Theme.TEXT))
    end
    GameTooltip:AddLine(L.ROW_USUAL:format(Format:Seconds(History:GetUsual(addon), 2)), unpack(Theme.TEXT))
    if not addon.addons then
        GameTooltip:AddLine(L.ROW_SHARED, nil, nil, nil, true)
    end
    GameTooltip:Show()
end

local function HideHelp()
    GameTooltip:Hide()
end

--- Opens or closes a group.
local function OnRowClick(row)
    local name = row.addon.name
    if row.addon.addons then
        opened[name] = not opened[name] or nil
        List:Refresh()
    end
end

local function CreateRow(row)
    row.stripe = AddColor(row, "BACKGROUND", Theme.STRIPE)
    row.stripe:SetAllPoints()
    row.fill = AddColor(row, "BORDER", Theme.ROW_FILL)
    row.fill:SetPoint("TOPLEFT")
    row.fill:SetPoint("BOTTOMLEFT")
    row.texts = {}
    ForEachColumn(function(column, left, right)
        if column.field then
            local text = AddText(row, Theme.TEXT_FONT, column.align)
            PlaceInColumn(text, column, left, right)
            row.texts[column.field] = text
        end
    end)
    row.logins = {}
    for i = 1, SHOWN_LOGINS do
        local login = row:CreateTexture(nil, "ARTWORK")
        login:SetSize(LOGIN_WIDTH, LOGIN_HEIGHT)
        login:SetPoint("RIGHT", -MARGIN - (SHOWN_LOGINS - i) * (LOGIN_WIDTH + LOGIN_GAP), 0)
        row.logins[i] = login
    end
    row:SetScript("OnClick", OnRowClick)
    row:SetScript("OnEnter", ShowHelp)
    row:SetScript("OnLeave", HideHelp)
end

local function FillRow(row, line)
    if not row.texts then
        CreateRow(row)
    end
    local addon, texts = line.addon, row.texts
    local isSkipped = Report:IsSkipped(addon)
    row.addon = addon
    row.stripe:SetShown(line.isStriped)
    row.fill:SetShown(addon.freeze > 0 and not isSkipped)
    row.fill:SetWidth(math.max(1, row:GetWidth() * addon.freeze / biggest))

    texts.score:SetText(addon.score)
    texts.name:SetText(DescribeName(line, isSkipped))
    texts.freeze:SetText(Format:Seconds(addon.freeze, 2))
    texts.load:SetText(Format:Seconds(addon.load, 2))
    texts.memory:SetText(Format:Megabytes(addon.memory))
    for _, text in pairs(texts) do
        text:SetTextColor(unpack(isSkipped and Theme.FAINT_TEXT or Theme.TEXT))
    end
    if not isSkipped then
        texts.score:SetTextColor(unpack(Theme.GRADES[History:GetGrade(addon.score)]))
    end
    if addon.addons then
        texts.name:SetTextColor(unpack(Theme.GROUP_TEXT))
    end

    local logins = History:GetLogins(addon)
    for i, texture in ipairs(row.logins) do
        local milliseconds = logins[#logins - SHOWN_LOGINS + i]
        local color = milliseconds and Theme.GRADES[History:GetGrade(History:Rate(milliseconds))] or Theme.NO_DATA
        texture:SetColorTexture(unpack(color))
    end
end

--------------------------------------------------------------------------------
-- The line of the question, or of the way back
--------------------------------------------------------------------------------

local function AddButton(parent, onClick)
    local button = CreateFrame("Button", nil, parent, Theme.BUTTON)
    button:SetScript("OnClick", onClick)
    return button
end

local function SetButtonText(button, text)
    button:SetText(text)
    button:SetSize(button:GetTextWidth() + BUTTON_PADDING, BUTTON_HEIGHT)
end

local function Answer(line, answer)
    Database:SetAnswer(line.addon.name, answer)
    List:Refresh()
end

local function CreateAnswerRow(row)
    row.back = AddColor(row, "BACKGROUND", Theme.QUESTION)
    row.back:SetAllPoints()
    row.warn = AddButton(row, function()
        Answer(row.line, Database.WARN)
    end)
    row.warn:SetPoint("RIGHT", -MARGIN, 0)
    row.skip = AddButton(row, function()
        Answer(row.line, Database.SKIP)
    end)
    row.skip:SetPoint("RIGHT", row.warn, "LEFT", -MARGIN, 0)
    SetButtonText(row.skip, L.SKIP_YES)
    row.text = AddText(row, Theme.HEADER_FONT, "LEFT")
    row.text:SetPoint("LEFT", MARGIN, 0)
    row.text:SetPoint("RIGHT", row.skip, "LEFT", -MARGIN, 0)
end

local function FillAnswerRow(row, line)
    if not row.text then
        CreateAnswerRow(row)
    end
    row.line = line
    row.back:SetShown(line.isQuestion)
    row.skip:SetShown(line.isQuestion)
    row.text:SetText(line.isQuestion and L.SKIP_QUESTION or L.SKIP_NOTE)
    SetButtonText(row.warn, line.isQuestion and L.SKIP_NO or L.SKIP_UNDO)
end

--------------------------------------------------------------------------------
-- The whole list
--------------------------------------------------------------------------------

--- The lines in their order: the ones of the addons and the groups, and the ones that go under them.
--- @param entries table[] see Groups:Build
local function BuildLines(entries)
    local lines = {}
    local question = Report:GetQuestion(summary)
    local count = 0
    local function Add(addon, isInGroup)
        count = count + 1
        lines[#lines + 1] = { addon = addon, isInGroup = isInGroup, isStriped = count % 2 == 0 }
        if addon.addons then
            if opened[addon.name] then
                for _, member in ipairs(addon.addons) do
                    Add(member, true)
                end
            end
            return
        end
        local isQuestion = addon.name == question
        if isQuestion or Report:IsSkipped(addon) then
            lines[#lines + 1] = { addon = addon, isAnswer = true, isQuestion = isQuestion }
        end
    end
    for _, entry in ipairs(entries) do
        Add(entry, false)
    end
    return lines
end

function List:Refresh()
    Report:Sort(summary, sortedBy)
    for _, header in ipairs(headers) do
        header.arrow:SetShown(header.field == sortedBy)
    end
    local seen = Filter:Apply(summary.addons)
    local entries = Groups:Build(seen, Tools.groupKind)
    Report:Sort({ addons = entries }, sortedBy)
    -- Without groups a line is as full with a filter as without it.
    biggest = 1
    for _, entry in ipairs(Tools.groupKind == Groups.NONE and summary.addons or entries) do
        biggest = math.max(biggest, entry.freeze)
    end
    empty:SetShown(#seen == 0)
    box:SetDataProvider(CreateDataProvider(BuildLines(entries)), ScrollBoxConstants.RetainScrollPosition)
    onSeen(seen)
end

--- Shows the addons of a summary that is described, and has its memory and its scores.
function List:Show(newSummary)
    summary, opened = newSummary, {}
    Tools:Show(summary.addons) -- it clears the search, and that refreshes the list too
    self:Refresh()
end

local function ShowColumnHelp(header)
    GameTooltip:SetOwner(header, "ANCHOR_TOP")
    GameTooltip:SetText(L[header.title])
    local red, green, blue = unpack(Theme.TEXT)
    for _, key in ipairs(header.help) do
        GameTooltip:AddLine(L[key], red, green, blue, true)
    end
    GameTooltip:Show()
end

local function AddHeader(parent, column, left, right)
    local header = CreateFrame("Button", nil, parent)
    header:SetHeight(HEADER_HEIGHT)
    PlaceInColumn(header, column, left, right)
    header.field, header.title, header.help = column.field, column.title, column.help
    header.label = AddText(header, Theme.HEADER_FONT, column.align)
    header.label:SetPoint(column.align)
    header.label:SetText(L[column.title])
    header.arrow = header:CreateTexture(nil, "ARTWORK")
    header.arrow:SetAtlas(Theme.SORT_ARROW, true)
    local side = column.align == "LEFT" and "RIGHT" or "LEFT"
    header.arrow:SetPoint(column.align, header.label, side, column.align == "LEFT" and MARGIN / 2 or -MARGIN / 2, 0)
    header.arrow:Hide()
    if column.field then
        header:SetScript("OnClick", function()
            sortedBy = column.field
            List:Refresh()
        end)
    end
    if column.help then
        header:SetScript("OnEnter", ShowColumnHelp)
        header:SetScript("OnLeave", HideHelp)
    end
    headers[#headers + 1] = header
end

--- What is in the list when no addon is seen.
local function CreateEmpty(parent)
    empty = CreateFrame("Frame", nil, parent)
    empty:SetAllPoints()
    local text = AddText(empty, Theme.TEXT_FONT, "CENTER")
    text:SetPoint("CENTER", 0, BUTTON_HEIGHT)
    text:SetText(L.FILTER_EMPTY)
    local button = AddButton(empty, function()
        Tools:Clear()
        List:Refresh()
    end)
    button:SetPoint("TOP", text, "BOTTOM", 0, -EMPTY_GAP)
    SetButtonText(button, L.FILTER_CLEAR)
end

--- Creates the list inside `parent`, which it fills.
--- @param onAddonsSeen function called with the addons that are seen, each time that they can be others
function List:Create(parent, onAddonsSeen)
    onSeen = onAddonsSeen
    local top = CreateFrame("Frame", nil, parent)
    top:SetPoint("TOPLEFT", MARGIN, 0)
    top:SetPoint("TOPRIGHT", -SCROLL_BAR_ROOM, 0)
    top:SetHeight(HEADER_HEIGHT)
    ForEachColumn(function(column, left, right)
        AddHeader(top, column, left, right)
    end)

    box = CreateFrame("Frame", nil, parent, Theme.LIST)
    box:SetPoint("TOPLEFT", top, "BOTTOMLEFT")
    box:SetPoint("BOTTOMRIGHT", -SCROLL_BAR_ROOM, MARGIN)
    local bar = CreateFrame("EventFrame", nil, parent, Theme.SCROLL_BAR)
    bar:SetPoint("TOPLEFT", box, "TOPRIGHT", MARGIN, 0)
    bar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", MARGIN, 0)

    local view = CreateScrollBoxListLinearView()
    view:SetElementExtentCalculator(function(_, line)
        return line.isAnswer and ANSWER_HEIGHT or ROW_HEIGHT
    end)
    view:SetElementFactory(function(factory, line)
        if line.isAnswer then
            factory("Frame", FillAnswerRow)
        else
            factory("Button", FillRow)
        end
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(box, bar, view)
    CreateEmpty(parent)
end
