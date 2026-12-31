--[[----------------------------------------------------------------------------
    AddonCheckup - Play
    What happens while the player plays, place by place: the frame rate, the
    freezes and what each addon takes of a frame.

    It is always on, unless the player turns it off, so it does little: in each
    frame it only adds up, and it asks for each addon only when a frame was slow.
    How much each one takes comes from the averages that the game already has, read
    when a place, a combat or a boss begins and ends.

    It starts when the measure of the login is over, or when the player asks for
    it. What goes on behind a loading screen is not counted.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, Freeze, Profiler, Tally = ns.Database, ns.Freeze, ns.Profiler, ns.Tally

local MILLISECONDS_PER_SECOND = 1000
local SECONDS_OF_RATE = 1
local MAX_RATES = 120 -- of the line of the frame rate: a raid of three hours takes the same as a dungeon
local MAX_FREEZES = 30 -- the longest ones of a place
local MAX_FIGHTS = 20 -- the last ones of a place

-- To count the memory makes a loading screen some tenths of a second longer, so it is done only where it is worth it.
local HAS_MEMORY = { party = true, raid = true }
local LEAST_PART = 1 -- milliseconds of a freeze: an addon that took less is not to blame

-- For who always plays with slow frames, a freeze is much longer than the usual frame. The usual one follows the last
-- ones little by little, so a freeze hardly moves it. It never gets so short that a frame nobody notices is a freeze.
local TIMES_THE_USUAL = 2
local WEIGHT_OF_LAST = 0.1
local SHORTEST_USUAL = Profiler.SLOW_FRAME / TIMES_THE_USUAL

local LEAST_DIFFERENCE = 100 -- milliseconds: with less, the frames before the /reload cannot be told

local Play = {}
ns.Play = Play

local listeners = {}
local frame -- nil if the game does not measure
local isOn = false
local place -- the one where the player is, or nil if it is not on: see Play:OnPlaceFinished
local fight -- the one of the boss that is going on, also behind a loading screen
local isBehindScreen = true
local frameCount = 0 -- since the login or the /reload
local earlierFrames = 0 -- the ones before the /reload, which the averages of the game also have
local first -- { frame, average }: what the average of all the addons was when the first place began
local spent = 0 -- milliseconds that all the addons took since then
local bestDifference = LEAST_DIFFERENCE -- the one that earlierFrames came from
local usual = SHORTEST_USUAL -- milliseconds of a frame
local secondTime, secondFrames -- of the second that is going on
local rateSum, rateCount -- of the point of the line that is not complete yet

--- Calls `run` with each place that the player leaves. It is a closed Tally, which also has:
---   id, name, kind   as GetInstanceInfo calls them: the kind is "none" in the world, "party" in a dungeon, "raid"...
---   startedAt        the time of the game
---   rates            the line of the frame rate: each point is the average of `secondsPerRate`
---   latency          { average, worst } in milliseconds, or nil if there was not a whole second
---   freezes          the longest ones, in order: { at, milliseconds, overall, isInCombat, addons }, which has the part
---                    of each one by its name
---   freezeCount      all of them
---   combat           a closed Tally of all its combats together
---   fights           the last bosses, in order: closed Tallies with name, from and to, which are seconds of the place,
---                    and isWon, or nil if the player left before the end
---   memory           { before, after }: the kilobytes of each addon by its name when the player came in and when they
---                    left. Only of a dungeon or a raid, and nil if the player logged in or out there
function Play:OnPlaceFinished(run)
    listeners[#listeners + 1] = run
end

--------------------------------------------------------------------------------
-- The place
--------------------------------------------------------------------------------

--- @param memory table|nil the one of each addon, if it was counted
local function StartPlace(memory)
    local name, kind, _, _, _, _, _, id = GetInstanceInfo()
    place = Tally.New()
    place.id, place.name, place.kind, place.startedAt = id, name, kind, time()
    place.rates, place.secondsPerRate = {}, SECONDS_OF_RATE
    place.freezes, place.freezeCount = {}, 0
    place.combat, place.fights = Tally.New(), {}
    place.memory = memory and HAS_MEMORY[kind] and { before = memory } or nil
    secondTime, secondFrames, rateSum, rateCount = 0, 0, 0, 0
end

--- @param isWon boolean|nil
local function FinishFight(isWon)
    if fight and fight.frames > 0 then
        Tally.Close(fight)
        fight.to, fight.isWon = place.seconds, isWon
        fight.costs = Profiler:Read(Enum.AddOnProfilerMetric.EncounterAverageTime)
        table.insert(place.fights, fight)
        if #place.fights > MAX_FIGHTS then
            table.remove(place.fights, 1)
        end
    end
    fight = nil
end

--- @param memory table|nil the one of each addon, if it was counted
--- @return table|nil finished the place, or nil if nothing was measured
local function FinishPlace(memory)
    FinishFight()
    local finished = place
    place = nil -- who listens could ask for the current one
    if finished.frames == 0 then
        return nil
    end
    Tally.Close(finished)
    Tally.Close(finished.combat)
    finished.memory = finished.memory and memory and { before = finished.memory.before, after = memory } or nil
    for i = 1, #listeners do
        listeners[i](finished)
    end
    return finished
end

local function ReadAverageOfAll()
    return C_AddOnProfiler.GetOverallMetric(Enum.AddOnProfilerMetric.SessionAverageTime)
end

--- The averages of the game go on after a /reload, and it does not say of how many frames they are. But an average that
--- changes slowly while the addons take much more or much less than it says is of many frames. The further away that
--- what they took is from what the average said, the surer.
local function CountEarlierFrames()
    local average = ReadAverageOfAll()
    local frames = frameCount - first.frame
    local difference = average * frames - spent
    if math.abs(difference) > bestDifference and average ~= first.average then
        bestDifference = math.abs(difference)
        earlierFrames = math.max(difference / (first.average - average) - first.frame, 0)
    end
end

--- The game shares out the time of each addon among more frames than the ones that went by, and does not say how many.
--- But the average of all of them together is of the ones that went by, and it has to be the same time.
local function ReadAverages()
    local values, sum = Profiler:Read(Enum.AddOnProfilerMetric.SessionAverageTime), 0
    for _, average in pairs(values) do
        sum = sum + average
    end
    local ratio = sum > 0 and ReadAverageOfAll() / sum or 1
    return { frame = frameCount, ratio = ratio, values = values }
end

--------------------------------------------------------------------------------
-- The frames
--------------------------------------------------------------------------------

--- Adds a second to the line. When it is full, each two points become one that lasts twice as long.
local function AddRate(rate)
    rateSum, rateCount = rateSum + rate, rateCount + 1
    if rateCount * SECONDS_OF_RATE < place.secondsPerRate then
        return
    end
    local rates = place.rates
    rates[#rates + 1] = rateSum / rateCount
    rateSum, rateCount = 0, 0
    if #rates == MAX_RATES then
        local joined = {}
        for i = 1, MAX_RATES, 2 do
            joined[#joined + 1] = (rates[i] + rates[i + 1]) / 2
        end
        place.rates, place.secondsPerRate = joined, place.secondsPerRate * 2
    end
end

local function AddLatency()
    local _, _, _, world = GetNetStats()
    local latency = place.latency or { average = 0, worst = 0, count = 0 }
    latency.count = latency.count + 1
    latency.average = latency.average + (world - latency.average) / latency.count
    latency.worst = math.max(latency.worst, world)
    place.latency = latency
end

--- Calls a function of Tally with each one that is going on.
local function AddToEach(add, ...)
    add(place, ...)
    if Tally.IsRunning(place.combat) then
        add(place.combat, ...)
    end
    if fight then
        add(fight, ...)
    end
end

local function FinishSecond()
    local rate = secondFrames / secondTime
    AddToEach(Tally.AddSecond, rate)
    AddRate(rate)
    AddLatency()
    CountEarlierFrames()
    secondTime, secondFrames = 0, 0
end

--- Takes the shortest freeze out if there is no room for one of `milliseconds`.
--- @return boolean hasRoom false if that one would be the shortest
local function MakeRoom(milliseconds)
    local freezes = place.freezes
    if #freezes < MAX_FREEZES then
        return true
    end
    local shortest = 1
    for i = 2, #freezes do
        if freezes[i].milliseconds < freezes[shortest].milliseconds then
            shortest = i
        end
    end
    if freezes[shortest].milliseconds >= milliseconds then
        return false
    end
    table.remove(freezes, shortest)
    return true
end

local function AddFreeze(milliseconds, overall)
    place.freezeCount = place.freezeCount + 1
    if not MakeRoom(milliseconds) then
        return
    end
    local addons = Profiler:Read(Enum.AddOnProfilerMetric.LastTime)
    for name, taken in pairs(addons) do
        if taken < LEAST_PART then
            addons[name] = nil
        end
    end
    table.insert(place.freezes, {
        at = place.seconds,
        milliseconds = milliseconds,
        overall = overall,
        isInCombat = Tally.IsRunning(place.combat),
        addons = addons,
    })
end

local function StartMeasuring()
    local averages = ReadAverages()
    first = first or { frame = frameCount, average = ReadAverageOfAll() }
    Tally.Start(place, averages)
    if InCombatLockdown() then
        Tally.Start(place.combat, averages)
    end
end

local function StopMeasuring()
    local averages = ReadAverages()
    Tally.Stop(place, averages, earlierFrames)
    Tally.Stop(place.combat, averages, earlierFrames)
end

--- `elapsed` is how long the last frame took, which is the one that the game tells the time of.
local function OnUpdate(_, elapsed)
    local overall = C_AddOnProfiler.GetOverallMetric(Enum.AddOnProfilerMetric.LastTime)
    frameCount = frameCount + 1
    if first then
        spent = spent + overall
    end
    if not place or isBehindScreen then
        return
    elseif not Tally.IsRunning(place) then
        StartMeasuring() -- the last frame was still behind the screen, so it is not counted
        return
    end
    local milliseconds = elapsed * MILLISECONDS_PER_SECOND
    local longest = usual * TIMES_THE_USUAL
    if milliseconds > longest then
        AddFreeze(milliseconds, overall)
    end
    usual = math.max(usual + (math.min(milliseconds, longest) - usual) * WEIGHT_OF_LAST, SHORTEST_USUAL)
    AddToEach(Tally.AddFrame, elapsed, overall)
    secondTime, secondFrames = secondTime + elapsed, secondFrames + 1
    if secondTime >= SECONDS_OF_RATE then
        FinishSecond()
    end
end

--------------------------------------------------------------------------------
-- The events
--------------------------------------------------------------------------------

local EVENTS = {}

function EVENTS.PLAYER_LEAVING_WORLD()
    isBehindScreen = true
    if place then
        StopMeasuring()
    end
end

--- What is saved is written just after it. It also comes with a /reload.
function EVENTS.PLAYER_LOGOUT()
    if place then
        StopMeasuring()
        FinishPlace()
    end
end

--- It also comes with a loading screen inside the same place, which goes on then.
function EVENTS.PLAYER_ENTERING_WORLD()
    local _, kind, _, _, _, _, _, id = GetInstanceInfo()
    if not place or place.id == id then
        return
    end
    local memory = (place.memory or HAS_MEMORY[kind]) and Profiler:CountMemory() or nil
    FinishPlace(memory)
    StartPlace(memory)
end

function EVENTS.LOADING_SCREEN_DISABLED()
    isBehindScreen = false
end

function EVENTS.PLAYER_REGEN_DISABLED()
    if place and Tally.IsRunning(place) then
        Tally.Start(place.combat, ReadAverages())
    end
end

function EVENTS.PLAYER_REGEN_ENABLED()
    if place and Tally.IsRunning(place.combat) then
        Tally.Stop(place.combat, ReadAverages(), earlierFrames)
    end
end

function EVENTS.ENCOUNTER_START(_, name)
    if place then
        FinishFight()
        fight = Tally.New()
        fight.name, fight.from = name, place.seconds
    end
end

function EVENTS.ENCOUNTER_END(_, _, _, _, success)
    FinishFight(success == 1)
end

--------------------------------------------------------------------------------
-- On and off
--------------------------------------------------------------------------------

local function Listen()
    for event in pairs(EVENTS) do
        frame:RegisterEvent(event)
    end
    frame:SetScript("OnUpdate", OnUpdate)
end

--- Nothing is left running.
local function StopListening()
    frame:UnregisterAllEvents()
    frame:SetScript("OnUpdate", nil)
end

--- @return boolean
function Play:IsOn()
    return isOn
end

--- Begins to measure here, when it was off. The frames that went by meanwhile are like the ones before a /reload.
function Play:Start()
    if isOn or not frame then
        return
    end
    isOn = true
    isBehindScreen, frameCount, earlierFrames = false, 0, 0
    first, spent, bestDifference, usual = nil, 0, LEAST_DIFFERENCE, SHORTEST_USUAL
    Listen()
    StartPlace()
end

--- Finishes the place, and leaves nothing running until Start.
--- @return table|nil place as OnPlaceFinished tells it, or nil if nothing was measured
function Play:Stop()
    isOn = false
    if not place then
        return nil
    end
    StopListening()
    StopMeasuring()
    return FinishPlace()
end

local function CopyList(list)
    local copy = {}
    for i, item in ipairs(list) do
        copy[i] = item
    end
    return copy
end

--- It asks for every addon, so it is only for when somebody is looking.
--- @return table|nil place what there is until now, as OnPlaceFinished tells it, without its memory nor the boss that
---   is going on
function Play:GetCurrent()
    if not place or place.frames == 0 then
        return nil
    end
    local averages = ReadAverages()
    local current = Tally.Snapshot(place, averages, earlierFrames)
    current.combat = Tally.Snapshot(place.combat, averages, earlierFrames)
    current.rates, current.freezes = CopyList(place.rates), CopyList(place.freezes)
    current.fights, current.memory = CopyList(place.fights), nil
    return current
end

if C_AddOnProfiler.IsEnabled() then
    frame = CreateFrame("Frame")
    frame:SetScript("OnEvent", function(_, event, ...)
        EVENTS[event](...)
    end)
    Listen() -- the averages are also of the frames of the login, so they are counted too
    Freeze:OnFinished(function()
        if Database:IsPlayMeasured() then
            isOn = true
            StartPlace()
        else
            StopListening()
        end
    end)
end
