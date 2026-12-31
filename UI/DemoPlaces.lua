--[[----------------------------------------------------------------------------
    AddonCheckup - DemoPlaces
    The places of the example: made-up ones, with addons that do not exist. They
    are written as the ones of the player, so what is seen is what there is.
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...
local PlaceText = ns.PlaceText

local HOUR = 3600 -- seconds
local MAX_RATES, MAX_FREEZES = 120, 30 -- the ones of Play
local FIGHT_RATE, FIGHT_COST = 0.75, 1.5 -- of the usual ones: a boss is hard work
local LOW_RATE = 0.45 -- of the average, in the worst seconds
local GAME_FREEZE = 3 -- one of every three is of the game itself

local ADDONS = {
    { name = "GnollYoga", cost = 0.72, before = 9500, after = 10540 },
    { name = "MurlocKaraoke", cost = 0.54, before = 32150, after = 34100 },
    { name = "TrollDentist", cost = 0.17, before = 14800, after = 40860 },
    { name = "GoblinTaxes", cost = 0.08, before = 21700, after = 21700 },
    { name = "YetiHairdryer", cost = 0.05, before = 5100, after = 5100 },
    { name = "KoboldCandles", cost = 0.03, before = 1900, after = 1900 },
    { name = "OgreMath", cost = 0.01, before = 240, after = 240 },
    { name = ADDON_NAME, cost = 0.008, before = 900, after = 900 }, -- what it was measured to take: docs/KNOWLEDGE.md
}

local PLACES = {
    {
        name = "Golem Burrow",
        kind = "party",
        hours = 1,
        seconds = 372,
        rate = 75,
        freezes = 14,
        addon = "GnollYoga",
        fights = { { "Murloc Queen", 62, 170 }, { "Rusty Golem", 222, 320 } },
    },
    { name = "Golem Burrow", kind = "party", hours = 2, seconds = 184, rate = 75, freezes = 8, addon = "GnollYoga" },
    {
        name = "Duckville Market",
        kind = "none",
        hours = 26,
        seconds = 768,
        rate = 94,
        freezes = 1,
        addon = "GoblinTaxes",
    },
    {
        name = "Tower of Naps",
        kind = "raid",
        hours = 75,
        seconds = 5460,
        rate = 58,
        freezes = 41,
        addon = "MurlocKaraoke",
        fights = { { "Baron Snore", 600, 1080 }, { "The Alarm Clock", 1900, 2500 }, { "Mother Pillow", 4300, 5100 } },
    },
    { name = "Sleepy Meadow", kind = "none", hours = 98, seconds = 95, rate = 120, freezes = 0 },
}

local CURRENT = {
    name = "Cactus Academy",
    kind = "none",
    hours = 0.1,
    seconds = 344,
    rate = 88,
    freezes = 3,
    addon = "GnollYoga",
}

local DemoPlaces = {}
ns.DemoPlaces = DemoPlaces

local function CreateTally(seconds, rate, times)
    local tally = { seconds = seconds, frames = seconds * rate, overall = 0, lowRate = rate * LOW_RATE, costs = {} }
    for _, addon in ipairs(ADDONS) do
        tally.costs[addon.name] = addon.cost * times
        tally.overall = tally.overall + addon.cost * times
    end
    return tally
end

local function IsInFight(place, second)
    for _, fight in ipairs(place.fights) do
        if second >= fight.from and second <= fight.to then
            return true
        end
    end
    return false
end

local function AddFreezes(place, line)
    place.freezeCount, place.freezes = line.freezes, {}
    for i = 1, math.min(line.freezes, MAX_FREEZES) do
        local at = math.floor(line.seconds * (i - 0.5) / line.freezes)
        local milliseconds = 90 + i * 67 % 5 * 45
        local isOfGame = i % GAME_FREEZE == 0
        place.freezes[i] = {
            at = at,
            milliseconds = milliseconds,
            overall = milliseconds * (isOfGame and 0.1 or 0.85),
            isInCombat = IsInFight(place, at),
            addons = isOfGame and {} or { [line.addon] = milliseconds * 0.7, TrollDentist = milliseconds * 0.1 },
        }
    end
end

local function AddRates(place, line)
    place.rates, place.secondsPerRate = {}, math.ceil(line.seconds / MAX_RATES)
    for i = 1, math.floor(line.seconds / place.secondsPerRate) do
        local usual = line.rate * (IsInFight(place, i * place.secondsPerRate) and FIGHT_RATE or 1)
        place.rates[i] = usual * (1 + math.sin(i * 1.7) / 25)
    end
end

local function CreatePlace(line)
    local place = CreateTally(line.seconds, line.rate, 1)
    place.id, place.name, place.kind, place.startedAt = 0, line.name, line.kind, time() - line.hours * HOUR
    place.latency = { average = 46, worst = 120 }
    place.fights = {}
    local fought = 0
    for i, fight in ipairs(line.fights or {}) do
        local name, from, to = unpack(fight)
        place.fights[i] = CreateTally(to - from, line.rate * FIGHT_RATE, FIGHT_COST)
        place.fights[i].name, place.fights[i].from, place.fights[i].to, place.fights[i].isWon = name, from, to, true
        fought = fought + to - from
    end
    place.combat = CreateTally(fought, line.rate * FIGHT_RATE, FIGHT_COST)
    if line.kind ~= "none" then
        place.memory = { before = {}, after = {} }
        for _, addon in ipairs(ADDONS) do
            place.memory.before[addon.name], place.memory.after[addon.name] = addon.before, addon.after
        end
    end
    AddFreezes(place, line)
    AddRates(place, line)
    return place
end

--- @return string[] places as the ones of Database:GetPlaces, the last one first
function DemoPlaces:Build()
    local texts = {}
    for i, line in ipairs(PLACES) do
        texts[i] = PlaceText.Write(CreatePlace(line))
    end
    return texts
end

--- @return string place the one where the player is now
function DemoPlaces:BuildCurrent()
    return PlaceText.Write(CreatePlace(CURRENT))
end
