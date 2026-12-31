--[[----------------------------------------------------------------------------
    AddonCheckup - PlaceText
    A place of Play as a text, and back. A text takes a fifth of the memory of
    the tables that it stands for.

    Each line is a record, with its kind first and tabs between its fields. A
    field without a value is empty.
      V  version
      P  id, name, kind, startedAt, seconds, frames, overall, lowRate, average and worst latency, freezeCount
      R  secondsPerRate, and each point of the line of the frame rate
      C  the combats: seconds, frames, overall, lowRate
      B  a boss: name, from, to, isWon, seconds, frames, overall, lowRate
      A  an addon: name, memory before and after, its cost in the place, in the combats and in each boss
      F  a freeze: at, milliseconds, overall, isInCombat, and for each addon to blame its position and its part
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...

local VERSION = "1"
local MAX_ADDONS = 20
local MAX_BLAMED = 5 -- addons of a freeze
local YES, NO = "1", "0"

local PlaceText = {}
ns.PlaceText = PlaceText

--------------------------------------------------------------------------------
-- Which addons are kept
--------------------------------------------------------------------------------

--- The names of a table { [name] = number }, the highest number first, without the ones that are not over zero.
local function Rank(values)
    local names = {}
    for name, value in pairs(values) do
        if value > 0 then
            names[#names + 1] = name
        end
    end
    table.sort(names, function(one, other)
        if values[one] ~= values[other] then
            return values[one] > values[other]
        end
        return one < other
    end)
    return names
end

local function SumFreezes(place)
    local sums = {}
    for _, freeze in ipairs(place.freezes) do
        for name, taken in pairs(freeze.addons) do
            sums[name] = (sums[name] or 0) + taken
        end
    end
    return sums
end

local function GetGrowth(place)
    local growth = {}
    if place.memory then
        for name, after in pairs(place.memory.after) do
            growth[name] = after - (place.memory.before[name] or 0)
        end
    end
    return growth
end

--- AddonCheckup, which has to be there, and in turns the ones that freeze the game, take or grow the most.
local function ChooseAddons(place)
    local names, isChosen = { ADDON_NAME }, { [ADDON_NAME] = true }
    local rankings = { Rank(SumFreezes(place)), Rank(place.costs), Rank(GetGrowth(place)) }
    local longest = math.max(#rankings[1], #rankings[2], #rankings[3])
    for i = 1, longest do
        for ranking = 1, #rankings do
            local name = rankings[ranking][i]
            if name and not isChosen[name] and #names < MAX_ADDONS then
                names[#names + 1] = name
                isChosen[name] = true
            end
        end
    end
    return names
end

--------------------------------------------------------------------------------
-- Writing
--------------------------------------------------------------------------------

local function Whole(value)
    return value and ("%.0f"):format(value) or ""
end

--- With three decimals at most, and none that is not needed.
local function Short(value)
    return value and ("%g"):format(math.floor(value * 1000 + 0.5) / 1000) or ""
end

local function Flag(value)
    return value == nil and "" or value and YES or NO
end

--- The fields that every tally has.
local function WriteTally(tally)
    return Whole(tally.seconds), Whole(tally.frames), Short(tally.overall), Short(tally.lowRate)
end

local function WriteAddon(place, name)
    local memory = place.memory or { before = {}, after = {} }
    local fields = { "A", name, Whole(memory.before[name]), Whole(memory.after[name]) }
    fields[#fields + 1] = Short(place.costs[name] or 0)
    fields[#fields + 1] = Short(place.combat.costs[name] or 0)
    for _, fight in ipairs(place.fights) do
        fields[#fields + 1] = Short(fight.costs[name] or 0)
    end
    return fields
end

local function WriteFreeze(freeze, positions)
    local fields = { "F", Whole(freeze.at), Whole(freeze.milliseconds), Whole(freeze.overall), Flag(freeze.isInCombat) }
    local blamed = 0
    for _, name in ipairs(Rank(freeze.addons)) do
        if positions[name] and blamed < MAX_BLAMED then
            blamed = blamed + 1
            fields[#fields + 1] = positions[name]
            fields[#fields + 1] = Whole(freeze.addons[name])
        end
    end
    return fields
end

--- @param place table one that Play has finished
--- @return string text
function PlaceText.Write(place)
    local lines = {}
    local function Add(fields)
        lines[#lines + 1] = table.concat(fields, "\t")
    end

    Add({ "V", VERSION })
    local latency = place.latency or {}
    local seconds, frames, overall, lowRate = WriteTally(place)
    Add({
        "P",
        Whole(place.id),
        place.name,
        place.kind,
        Whole(place.startedAt),
        seconds,
        frames,
        overall,
        lowRate,
        Whole(latency.average),
        Whole(latency.worst),
        Whole(place.freezeCount),
    })
    local rates = { "R", Whole(place.secondsPerRate) }
    for _, rate in ipairs(place.rates) do
        rates[#rates + 1] = Whole(rate)
    end
    Add(rates)
    Add({ "C", WriteTally(place.combat) })
    for _, fight in ipairs(place.fights) do
        Add({ "B", fight.name, Whole(fight.from), Whole(fight.to), Flag(fight.isWon), WriteTally(fight) })
    end
    local positions = {}
    for i, name in ipairs(ChooseAddons(place)) do
        positions[name] = i
        Add(WriteAddon(place, name))
    end
    for _, freeze in ipairs(place.freezes) do
        Add(WriteFreeze(freeze, positions))
    end
    return table.concat(lines, "\n")
end

--------------------------------------------------------------------------------
-- Reading
--------------------------------------------------------------------------------

local function ReadFlag(field)
    if field == YES or field == NO then
        return field == YES
    end
    return nil
end

--- Writes in a tally the fields that every one has, which begin at `first`.
local function ReadTally(tally, fields, first)
    tally.seconds, tally.frames = tonumber(fields[first]) or 0, tonumber(fields[first + 1]) or 0
    tally.overall, tally.lowRate = tonumber(fields[first + 2]) or 0, tonumber(fields[first + 3])
    tally.costs = {}
    return tally
end

local READERS = {}

function READERS.P(place, fields)
    place.id, place.name, place.kind, place.startedAt =
        tonumber(fields[2]), fields[3] or "", fields[4] or "", tonumber(fields[5]) or 0
    ReadTally(place, fields, 6)
    local average, worst = tonumber(fields[10]), tonumber(fields[11])
    place.latency = average and worst and { average = average, worst = worst } or nil
    place.freezeCount = tonumber(fields[12]) or 0
end

function READERS.R(place, fields)
    place.secondsPerRate = tonumber(fields[2]) or 1
    for i = 3, #fields do
        place.rates[i - 2] = tonumber(fields[i]) or 0
    end
end

function READERS.C(place, fields)
    ReadTally(place.combat, fields, 2)
end

function READERS.B(place, fields)
    local fight = { name = fields[2] or "", from = tonumber(fields[3]) or 0, to = tonumber(fields[4]) or 0 }
    fight.isWon = ReadFlag(fields[5])
    table.insert(place.fights, ReadTally(fight, fields, 6))
end

function READERS.A(place, fields, names)
    local name = fields[2] or ""
    names[#names + 1] = name
    local before, after = tonumber(fields[3]), tonumber(fields[4])
    if before or after then
        place.memory = place.memory or { before = {}, after = {} }
        place.memory.before[name], place.memory.after[name] = before, after
    end
    local tallies = { place, place.combat, unpack(place.fights) }
    for i, tally in ipairs(tallies) do
        local cost = tonumber(fields[4 + i]) or 0
        tally.costs[name] = cost > 0 and cost or nil
    end
end

function READERS.F(place, fields, names)
    local addons = {}
    for i = 6, #fields - 1, 2 do
        local name = names[tonumber(fields[i])]
        if name then
            addons[name] = tonumber(fields[i + 1])
        end
    end
    table.insert(place.freezes, {
        at = tonumber(fields[2]) or 0,
        milliseconds = tonumber(fields[3]) or 0,
        overall = tonumber(fields[4]) or 0,
        isInCombat = ReadFlag(fields[5]) == true,
        addons = addons,
    })
end

local function Split(line)
    local fields = {}
    for field in (line .. "\t"):gmatch("([^\t]*)\t") do
        fields[#fields + 1] = field
    end
    return fields
end

--- @param text any what was saved
--- @return table|nil place as Play tells it, but with only the addons that were kept, or nil if it cannot be read
function PlaceText.Read(text)
    if type(text) ~= "string" or not text:find("^V\t" .. VERSION .. "\nP\t") then
        return nil
    end
    local place = { rates = {}, freezes = {}, fights = {}, combat = ReadTally({}, {}, 1) }
    local names = {}
    for line in text:gmatch("[^\n]+") do
        local fields = Split(line)
        local reader = READERS[fields[1]]
        if reader then
            reader(place, fields, names)
        end
    end
    return place
end
