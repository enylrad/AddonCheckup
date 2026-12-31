--[[----------------------------------------------------------------------------
    AddonCheckup - Report
    What the measures mean: how long the game was frozen, which part was of each
    addon, and whether it is worth a warning.

    Only what comes after the loading screen counts as a freeze: before that,
    nobody was waiting to play.
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...
local TITLE = "AddonCheckup"
local Clock, Database, Freeze, Profiler = ns.Clock, ns.Database, ns.Freeze, ns.Profiler

-- In milliseconds.
local WARNING_TIME = 1000 -- frozen from which the player is warned
local HEAVY_ADDON = 100 -- frozen by an addon alone, from which it is asked whether to skip it

-- What the text of an addon can have to be painted: colors by number and by name, images and atlases.
local MARKS = { "|c%x%x%x%x%x%x%x%x", "|cn[^:]*:", "|r", "|T.-|t", "|A.-|a" }

local Report = {}
ns.Report = Report

--- Builds the result of the measures.
--- @return table summary
---   total   milliseconds that the game was frozen
---   game    the part that was not of any addon
---   own     milliseconds that AddonCheckup itself took, frozen or not
---   addons  of each one: name, and in milliseconds freeze, worst (its longest frame) and load
function Report:Build()
    local summary = { total = 0, game = 0, own = Freeze.own, addons = {} }
    local byName = {}
    local function Find(name)
        if not byName[name] then
            byName[name] = { name = name, freeze = 0, worst = 0, load = 0 }
            summary.addons[#summary.addons + 1] = byName[name]
        end
        return byName[name]
    end

    for _, load in ipairs(Clock.loads) do
        Find(load.name).load = load.milliseconds
    end
    for _, frame in ipairs(Freeze.frames) do
        if not frame.isBehindScreen then
            summary.total = summary.total + frame.milliseconds
            summary.game = summary.game + frame.milliseconds - frame.overall
            for name, milliseconds in pairs(frame.addons) do
                local addon = Find(name)
                addon.freeze = addon.freeze + milliseconds
                addon.worst = math.max(addon.worst, milliseconds)
            end
        end
    end
    return summary
end

--- Writes in the summary the kilobytes that each addon had the last time that they were counted.
function Report:AddMemory(summary)
    local memory = Profiler:GetMemory()
    for _, addon in ipairs(summary.addons) do
        addon.memory = memory[addon.name] or 0
    end
end

--- Writes in the summary who created each addon, or an empty text if it does not say, and its family: the game joins
--- the addons that are parts of one, and the family of any other is its own name.
function Report:Describe(summary)
    for _, addon in ipairs(summary.addons) do
        local creator = C_AddOns.GetAddOnMetadata(addon.name, "Author") or ""
        for _, mark in ipairs(MARKS) do
            creator = creator:gsub(mark, "")
        end
        addon.creator = creator:match("^%s*(.-)%s*$")
        addon.family = C_AddOns.GetAddOnMetadata(addon.name, "Group") or addon.name
    end
end

--- Whether the player is told without asking: the game was frozen for long, leaving out the addons that they skip, and
--- some addon that they do not skip has to do with it.
--- @return boolean
function Report:IsWorthWarning(summary)
    local frozen, hasHeavyAddon = summary.total, false
    for _, addon in ipairs(summary.addons) do
        if self:IsSkipped(addon) then
            frozen = frozen - addon.freeze
        elseif addon.freeze >= HEAVY_ADDON and addon.name ~= ADDON_NAME then
            hasHeavyAddon = true
        end
    end
    return hasHeavyAddon and frozen > WARNING_TIME
end

--- What the player reads of an addon. The marks that make this one load the first look like an alarm.
--- @param name string
function Report:GetTitle(name)
    return name == ADDON_NAME and TITLE or name
end

--- Whether the player skips an addon. A group is never skipped, although one of its addons can have its name.
--- @param addon table of a summary, or a group: see Groups
function Report:IsSkipped(addon)
    return not addon.addons and Database:GetAnswer(addon.name) == Database.SKIP
end

--- Orders the addons by one of their fields, the worst first, or by name. The skipped ones go last, also when the order
--- is turned around.
--- @param order table { field, isReversed }: the field is "name", "score", "freeze", "load" or "memory"
function Report:Sort(summary, order)
    local field = order.field
    table.sort(summary.addons, function(one, other)
        local isOneSkipped, isOtherSkipped = self:IsSkipped(one), self:IsSkipped(other)
        if isOneSkipped ~= isOtherSkipped then
            return isOtherSkipped
        end
        if order.isReversed then
            one, other = other, one
        end
        if field ~= "name" and one[field] ~= other[field] then
            if field == "score" then
                return one.score < other.score -- the only one that is worse when it is lower
            end
            return one[field] > other[field]
        end
        return self:GetTitle(one.name) < self:GetTitle(other.name)
    end)
end

--- The addon to ask about: of the ones that the player was never asked, the one that froze the game the most. It is one
--- at a time, so that a first warning is not a list of questions.
--- @return string|nil name nil if there is nothing to ask
function Report:GetQuestion(summary)
    local found
    for _, addon in ipairs(summary.addons) do
        local isAsked = addon.freeze >= HEAVY_ADDON and addon.name ~= ADDON_NAME and not Database:GetAnswer(addon.name)
        if isAsked and (not found or addon.freeze > found.freeze) then
            found = addon
        end
    end
    return found and found.name
end
