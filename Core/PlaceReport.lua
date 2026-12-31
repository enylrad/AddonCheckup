--[[----------------------------------------------------------------------------
    AddonCheckup - PlaceReport
    What a place of Play tells the player: the whole of it, or only its combats,
    what was out of them, or a boss.
------------------------------------------------------------------------------]]

local _, ns = ...

local MILLISECONDS_PER_SECOND = 1000

-- An addon that always takes a little is in every freeze, and is not the reason of any.
local PART_TO_BLAME = 0.25 -- of a freeze
local PART_OF_GAME = 0.5 -- when all the addons together took less, the freeze is of the game itself

local HIGH_SHARE = 0.15 -- of each frame, for all the addons
local LOW_RATE = 0.6 -- of the average, for the worst seconds
local HIGH_LATENCY = 150 -- milliseconds

local PlaceReport = {
    -- The moments of a place. A boss is its position in place.fights.
    WHOLE = "WHOLE",
    COMBAT = "COMBAT",
    QUIET = "QUIET",
    HIGH_GROWTH = 10 * 1024, -- kilobytes that an addon grew in a place
}
ns.PlaceReport = PlaceReport

local function GetRate(tally)
    return tally.seconds > 0 and tally.frames / tally.seconds or 0
end

--- @return number rate frames per second, on average
function PlaceReport:GetRate(place)
    return GetRate(place)
end

local function IsToBlame(freeze, taken)
    return taken >= freeze.milliseconds * PART_TO_BLAME
end

--- @return boolean whether the addons were not the reason of a freeze
function PlaceReport:IsOfGame(freeze)
    return freeze.overall < freeze.milliseconds * PART_OF_GAME
end

--- @return table counts { [name] = in how many freezes it is to blame }
--- @return table worst { [name] = the milliseconds that it took of the worst of them }
local function CountFreezes(freezes)
    local counts, worst = {}, {}
    for _, freeze in ipairs(freezes) do
        for name, taken in pairs(freeze.addons) do
            if IsToBlame(freeze, taken) then
                counts[name], worst[name] = (counts[name] or 0) + 1, math.max(worst[name] or 0, taken)
            end
        end
    end
    return counts, worst
end

--- The addon to blame for the most freezes. Between two with the same ones, the one with the worst.
--- @return string|nil name nil if there is none
function PlaceReport:GetMostFrequent(place)
    local counts, worst = CountFreezes(place.freezes)
    local chosen
    for name, count in pairs(counts) do
        local isMore = not chosen or count > counts[chosen]
        if isMore or count == counts[chosen] and worst[name] > worst[chosen] then
            chosen = name
        end
    end
    return chosen
end

--------------------------------------------------------------------------------
-- A moment
--------------------------------------------------------------------------------

--- What was out of the combats: the place without them. Its worst seconds are not known.
local function GetQuiet(place)
    local combat = place.combat
    local quiet = { seconds = place.seconds - combat.seconds, frames = place.frames - combat.frames, costs = {} }
    local frames = math.max(quiet.frames, 1)
    quiet.overall = math.max(place.overall * place.frames - combat.overall * combat.frames, 0) / frames
    for name, cost in pairs(place.costs) do
        quiet.costs[name] = math.max(cost * place.frames - (combat.costs[name] or 0) * combat.frames, 0) / frames
    end
    return quiet
end

local function GetTally(place, moment)
    if moment == PlaceReport.WHOLE then
        return place
    elseif moment == PlaceReport.COMBAT then
        return place.combat
    elseif moment == PlaceReport.QUIET then
        return GetQuiet(place)
    end
    return place.fights[moment]
end

local function IsInMoment(place, moment, freeze)
    if moment == PlaceReport.WHOLE then
        return true
    elseif moment == PlaceReport.COMBAT or moment == PlaceReport.QUIET then
        return freeze.isInCombat == (moment == PlaceReport.COMBAT)
    end
    local fight = place.fights[moment]
    return freeze.at >= fight.from and freeze.at <= fight.to
end

--- @return table moments the ones that this place has, the whole of it first
function PlaceReport:GetMoments(place)
    local moments = { self.WHOLE }
    if place.combat.frames > 0 then
        moments[#moments + 1] = self.COMBAT
        if place.frames > place.combat.frames then
            moments[#moments + 1] = self.QUIET
        end
    end
    for i in ipairs(place.fights) do
        moments[#moments + 1] = i
    end
    return moments
end

local function GetAddons(place, tally, freezes)
    local counts, worst = CountFreezes(freezes)
    local memory = place.memory or { before = {}, after = {} }
    local names, addons = {}, {}
    for _, list in ipairs({ tally.costs, counts, memory.after }) do
        for name in pairs(list) do
            names[name] = true
        end
    end
    for name in pairs(names) do
        local cost, after = tally.costs[name] or 0, memory.after[name]
        addons[#addons + 1] = {
            name = name,
            cost = cost,
            share = tally.overall > 0 and math.min(cost / tally.overall, 1) or 0,
            count = counts[name] or 0,
            worst = worst[name] or 0,
            memory = after,
            growth = after and after - (memory.before[name] or 0),
        }
    end
    return addons
end

--- @param moment string|number one of GetMoments
--- @return table view what happened in it:
---   moment, seconds, rate, lowRate   lowRate is nil when it is not known
---   overall, share                   milliseconds of each frame that all the addons took, and its part of the frame
---   freezes                          the ones that are kept, in order
---   freezeCount, isLeast             how many there were, or at least, as only the longest ones are kept
---   addons                           { name, cost, share, count, worst, memory, growth }: the last two can be nil
function PlaceReport:GetView(place, moment)
    local tally, freezes = GetTally(place, moment), {}
    for _, freeze in ipairs(place.freezes) do
        if IsInMoment(place, moment, freeze) then
            freezes[#freezes + 1] = freeze
        end
    end
    local isWhole = moment == self.WHOLE
    local taken = tally.overall * tally.frames / MILLISECONDS_PER_SECOND
    return {
        moment = moment,
        seconds = tally.seconds,
        rate = GetRate(tally),
        lowRate = tally.lowRate,
        overall = tally.overall,
        share = tally.seconds > 0 and math.min(taken / tally.seconds, 1) or 0,
        freezes = freezes,
        freezeCount = isWhole and place.freezeCount or #freezes,
        isLeast = not isWhole and place.freezeCount > #place.freezes,
        addons = GetAddons(place, tally, freezes),
    }
end

--------------------------------------------------------------------------------
-- What a player would want to be told
--------------------------------------------------------------------------------

--- The addon with the most of something, or nil if none has any.
local function GetFirst(addons, field, other)
    local first
    for _, addon in ipairs(addons) do
        local value, best = addon[field] or 0, first and first[field] or 0
        if value > best or value > 0 and value == best and other and addon[other] > first[other] then
            first = addon
        end
    end
    return first
end

local function CountInCombat(view, name)
    local count = 0
    for _, freeze in ipairs(view.freezes) do
        local taken = freeze.addons[name]
        if freeze.isInCombat and taken and IsToBlame(freeze, taken) then
            count = count + 1
        end
    end
    return count
end

--- Each one has its kind, its grade (see Theme.GRADES) and the numbers of its text. In their order:
---   BLAMED   name, count, total, worst, inCombat   the addon to blame for the most of the freezes that are kept
---   GAME     count, total, freeze                  the freezes of the game itself, and the longest of them
---   RATE     lowRate, rate                         the worst seconds were much worse than the others
---   SHARE    share, overall, name, cost            what the addons take, and the one that takes the most
---   GROWTH   name, growth                          the addon that grew the most, if it was a lot
---   LATENCY  average, worst                        the network, which is only known for the whole place
--- @param view table see GetView
--- @return table[] findings
function PlaceReport:GetFindings(place, view)
    local findings = {}
    local function Add(kind, grade, finding)
        finding.kind, finding.grade = kind, grade
        findings[#findings + 1] = finding
    end
    local total = #view.freezes
    local blamed = GetFirst(view.addons, "count", "worst")
    if blamed then
        local inCombat = CountInCombat(view, blamed.name)
        local finding = { name = blamed.name, count = blamed.count, worst = blamed.worst }
        finding.total, finding.inCombat = total, inCombat
        Add("BLAMED", "POOR", finding)
    end
    local ofGame, longest = 0, nil
    for _, freeze in ipairs(view.freezes) do
        if self:IsOfGame(freeze) then
            ofGame = ofGame + 1
            longest = longest and longest.milliseconds >= freeze.milliseconds and longest or freeze
        end
    end
    if longest then
        Add("GAME", "FAIR", { count = ofGame, total = total, freeze = longest })
    end
    if view.lowRate and view.lowRate < view.rate * LOW_RATE then
        Add("RATE", "FAIR", { lowRate = view.lowRate, rate = view.rate })
    end
    local heaviest = GetFirst(view.addons, "cost")
    if heaviest then
        local finding = { share = view.share, overall = view.overall, name = heaviest.name, cost = heaviest.cost }
        Add("SHARE", view.share > HIGH_SHARE and "FAIR" or "GOOD", finding)
    end
    local isWhole = view.moment == self.WHOLE
    local grown = isWhole and GetFirst(view.addons, "growth")
    if grown and grown.growth > self.HIGH_GROWTH then
        Add("GROWTH", "FAIR", { name = grown.name, growth = grown.growth })
    end
    local latency = isWhole and place.latency
    if latency then
        local grade = latency.average > HIGH_LATENCY and "FAIR" or "GOOD"
        Add("LATENCY", grade, { average = latency.average, worst = latency.worst })
    end
    return findings
end
