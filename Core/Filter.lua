--[[----------------------------------------------------------------------------
    SlowBoot - Filter
    Which addons of a summary are seen, and what they add up to. The filter is
    not saved: each time that the window opens, every addon is there.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, History = ns.Database, ns.History

local QUIET_TIME = 5 -- milliseconds: less than this reads "0.00 s" in the list

local Filter = {
    NO_CREATOR = "", -- the creator of an addon that does not say it
    -- What can be hidden.
    QUIET = "QUIET", -- the addons that did not freeze the game
    SKIPPED = "SKIPPED",
}
ns.Filter = Filter

local text -- what is searched, in lower case
local chosen -- { grades, creators, hidden }: in each one, what the player chose. Empty is all of them

function Filter:Clear()
    text = ""
    chosen = { grades = {}, creators = {}, hidden = {} }
end
Filter:Clear()

--- @param newText string looked for in the name, the creator and the family of an addon
function Filter:SetText(newText)
    text = newText:match("^%s*(.-)%s*$"):lower()
end

--- Chooses something, or stops choosing it.
--- @param kind string "grades", "creators" or "hidden"
--- @param value string a grade of History, a creator, or Filter.QUIET and Filter.SKIPPED
function Filter:Toggle(kind, value)
    chosen[kind][value] = not chosen[kind][value] or nil
end

--- @return boolean
function Filter:IsChosen(kind, value)
    return chosen[kind][value] == true
end

--- How many things are chosen, without what is searched.
function Filter:Count()
    local count = 0
    for _, values in pairs(chosen) do
        for _ in pairs(values) do
            count = count + 1
        end
    end
    return count
end

--- Whether some addon can be out of sight.
function Filter:IsOn()
    return text ~= "" or self:Count() > 0
end

local function HasText(addon)
    for _, field in ipairs({ "name", "creator", "family" }) do
        if addon[field]:lower():find(text, 1, true) then
            return true
        end
    end
    return false
end

local function IsSeen(addon)
    local grades, creators, hidden = chosen.grades, chosen.creators, chosen.hidden
    return HasText(addon)
        and (not next(grades) or grades[History:GetGrade(addon.score)] == true)
        and (not next(creators) or creators[addon.creator] == true)
        and not (hidden.QUIET and addon.freeze < QUIET_TIME)
        and not (hidden.SKIPPED and Database:GetAnswer(addon.name) == Database.SKIP)
end

--- @param addons table[] of a summary that has its scores and is described: see Report:Describe
--- @return table[] addons the ones that are seen, in the same order
function Filter:Apply(addons)
    local seen = {}
    for _, addon in ipairs(addons) do
        if IsSeen(addon) then
            seen[#seen + 1] = addon
        end
    end
    return seen
end

--- What some addons add up to.
--- @return table sum with freeze and load in milliseconds, and memory in kilobytes
function Filter:Sum(addons)
    local sum = { freeze = 0, load = 0, memory = 0 }
    for _, addon in ipairs(addons) do
        for field in pairs(sum) do
            sum[field] = sum[field] + addon[field]
        end
    end
    return sum
end

--- The creators of some addons, the one that froze the game the most first, and at the end the ones without it.
--- @return table[] creators of each one: name, count of its addons and freeze
function Filter:GetCreators(addons)
    local creators, byName = {}, {}
    for _, addon in ipairs(addons) do
        local creator = byName[addon.creator]
        if not creator then
            creator = { name = addon.creator, count = 0, freeze = 0 }
            byName[addon.creator] = creator
            creators[#creators + 1] = creator
        end
        creator.count = creator.count + 1
        creator.freeze = creator.freeze + addon.freeze
    end
    table.sort(creators, function(one, other)
        local isOneKnown, isOtherKnown = one.name ~= self.NO_CREATOR, other.name ~= self.NO_CREATOR
        if isOneKnown ~= isOtherKnown then
            return isOneKnown
        elseif one.freeze ~= other.freeze then
            return one.freeze > other.freeze
        end
        return one.name < other.name
    end)
    return creators
end
