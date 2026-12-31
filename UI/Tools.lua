--[[----------------------------------------------------------------------------
    AddonCheckup - Tools
    What is above the list: the box to search, the button to filter and the one
    to join the addons in groups. The menus are the ones of the game.
------------------------------------------------------------------------------]]

local _, ns = ...
local Filter, Format, Groups = ns.Filter, ns.Format, ns.Groups
local L, Theme = ns.L, ns.Theme

local GAP = 10
local SEARCH_HEIGHT = 20
local SEARCH_BORDER = 6 -- how far the border of the box of the game goes out of it, on the left
local MENU_HEIGHT = 325 -- from which it scrolls: there can be more than fifty creators
local MENU_NAME_LENGTH = 30 -- in letters: some addons name everybody who ever helped
local CREATOR_LINE = "%s  %s" -- the name, and then its numbers
local CREATOR_NUMBERS = "%d · %s" -- how many addons, and how long they froze the game
local GRADES = { "POOR", "FAIR", "GOOD" }
local GROUPS = {
    { kind = Groups.NONE, title = "GROUP_BUTTON", choice = "GROUP_NONE" },
    { kind = Groups.FAMILY, title = "GROUP_FAMILY", choice = "GROUP_FAMILY" },
    { kind = Groups.CREATOR, title = "GROUP_CREATOR", choice = "GROUP_CREATOR" },
}

local Tools = {
    groupKind = Groups.NONE, -- how the addons are joined
}
ns.Tools = Tools

local search, filter, group
local addons -- the ones that can be filtered
local onChange

local function RefreshButton()
    local count = Filter:Count()
    filter:SetText(count > 0 and L.FILTER_BUTTON_COUNT:format(count) or L.FILTER_BUTTON)
end

--- Adds something that can be chosen to the menu.
local function AddChoice(menu, kind, value, text)
    menu:CreateCheckbox(text, function()
        return Filter:IsChosen(kind, value)
    end, function()
        Filter:Toggle(kind, value)
        RefreshButton()
        onChange()
    end)
end

local function DescribeCreator(creator)
    local name = creator.name == Filter.NO_CREATOR and L.FILTER_NO_CREATOR or creator.name
    local numbers = CREATOR_NUMBERS:format(creator.count, Format:Seconds(creator.freeze))
    return CREATOR_LINE:format(Format:Shorten(name, MENU_NAME_LENGTH), Format:Paint(numbers, Theme.FAINT_TEXT))
end

local function FillMenu(_, menu)
    menu:SetScrollMode(MENU_HEIGHT)
    menu:CreateTitle(L.COLUMN_SCORE)
    for _, grade in ipairs(GRADES) do
        AddChoice(menu, "grades", grade, Format:Paint(L["GRADE_" .. grade], Theme.GRADES[grade]))
    end
    menu:CreateTitle(L.FILTER_CREATOR)
    for _, creator in ipairs(Filter:GetCreators(addons)) do
        AddChoice(menu, "creators", creator.name, DescribeCreator(creator))
    end
    menu:CreateTitle(L.FILTER_HIDE)
    AddChoice(menu, "hidden", Filter.QUIET, L.FILTER_QUIET)
    AddChoice(menu, "hidden", Filter.SKIPPED, L.FILTER_SKIPPED)
end

local function FillGroupMenu(_, menu)
    for _, option in ipairs(GROUPS) do
        menu:CreateRadio(L[option.choice], function()
            return Tools.groupKind == option.kind
        end, function()
            Tools.groupKind = option.kind
            group:SetText(L[option.title])
            onChange()
        end)
    end
end

--- Every addon is seen again. Who calls it refreshes the list.
function Tools:Clear()
    Filter:Clear()
    search:SetText("")
    search:ClearFocus()
    filter:ValidateResetState()
    RefreshButton()
end

--- Starts again with the addons of a summary.
function Tools:Show(newAddons)
    addons = newAddons
    self:Clear()
end

--- Creates the tools in `parent`, which they fill from side to side.
--- @param onChanged function called when other addons have to be seen
function Tools:Create(parent, onChanged)
    addons, onChange = {}, onChanged

    group = CreateFrame("DropdownButton", nil, parent, Theme.FILTER_BUTTON)
    group:SetPoint("RIGHT")
    group:SetText(L.GROUP_BUTTON)
    group:SetupMenu(FillGroupMenu)

    filter = CreateFrame("DropdownButton", nil, parent, Theme.FILTER_BUTTON)
    filter:SetPoint("RIGHT", group, "LEFT", -GAP, 0)
    -- The game shows a cross on the button while there is something to clear.
    filter:SetIsDefaultCallback(function()
        return Filter:Count() == 0
    end)
    filter:SetDefaultCallback(function()
        Tools:Clear()
        onChange()
    end)
    filter:SetupMenu(FillMenu)

    search = CreateFrame("EditBox", nil, parent, Theme.SEARCH_BOX)
    search:SetHeight(SEARCH_HEIGHT)
    search:SetPoint("LEFT", SEARCH_BORDER, 0)
    search:SetPoint("RIGHT", filter, "LEFT", -GAP, 0)
    search.Instructions:SetText(L.FILTER_SEARCH)
    -- The box of the game has its own script, which hides the instructions.
    search:HookScript("OnTextChanged", function()
        Filter:SetText(search:GetText())
        onChange()
    end)
end
