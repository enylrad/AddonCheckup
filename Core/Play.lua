--[[----------------------------------------------------------------------------
    AddonCheckup - Play
    What happens while the player plays, place by place: the frame rate, the
    freezes and what each addon takes of a frame.

    It is always on, so it does little: in each frame it only adds up, and it
    asks for each addon only when a frame was slow. How much each one takes comes
    from the averages that the game already has, read when it begins to measure a
    place and when it stops.

    It starts when the measure of the login is over. What goes on behind a
    loading screen is not counted.
------------------------------------------------------------------------------]]

local _, ns = ...
local Freeze, Profiler, Tally = ns.Freeze, ns.Profiler, ns.Tally

local MILLISECONDS_PER_SECOND = 1000
local SECONDS_OF_RATE = 1
local MAX_RATES = 120 -- of the line of the frame rate: a raid of three hours takes the same as a dungeon
local MAX_FREEZES = 30 -- the longest ones of a place
local LEAST_PART = 1 -- milliseconds of a freeze: an addon that took less is not to blame

-- For who always plays with slow frames, a freeze is much longer than the usual frame. The usual one follows the last
-- ones little by little, so a freeze hardly moves it. It never gets so short that a frame nobody notices is a freeze.
local TIMES_THE_USUAL = 2
local WEIGHT_OF_LAST = 0.1
local SHORTEST_USUAL = Profiler.SLOW_FRAME / TIMES_THE_USUAL

local Play = {}
ns.Play = Play

local listeners = {}
local place -- the one where the player is: see Play:OnPlaceFinished
local isBehindScreen = true
local frameCount = 0 -- since the login, as the averages of the game are since then
local usual = SHORTEST_USUAL -- milliseconds of a frame
local secondTime, secondFrames -- of the second that is going on
local rateSum, rateCount -- of the point of the line that is not complete yet

--- Calls `run` with each place that the player leaves. It is a closed Tally, which also has:
---   id, name, kind   as GetInstanceInfo calls them: the kind is "none" in the world, "party" in a dungeon, "raid"...
---   startedAt        the time of the game
---   rates            the line of the frame rate: each point is the average of `secondsPerRate`
---   latency          { average, worst } in milliseconds, or nil if there was not a whole second
---   freezes          the longest ones, in order: { at, milliseconds, overall, addons = { [name] = its part } }
---   freezeCount      all of them
function Play:OnPlaceFinished(run)
    listeners[#listeners + 1] = run
end

--------------------------------------------------------------------------------
-- The place
--------------------------------------------------------------------------------

local function StartPlace()
    local name, kind, _, _, _, _, _, id = GetInstanceInfo()
    place = Tally.New()
    place.id, place.name, place.kind, place.startedAt = id, name, kind, time()
    place.rates, place.secondsPerRate = {}, SECONDS_OF_RATE
    place.freezes, place.freezeCount = {}, 0
    secondTime, secondFrames, rateSum, rateCount = 0, 0, 0, 0
end

local function FinishPlace()
    if place.frames == 0 then
        return
    end
    Tally.Close(place)
    for i = 1, #listeners do
        listeners[i](place)
    end
end

local function ReadAverages()
    return { frame = frameCount, values = Profiler:Read(Enum.AddOnProfilerMetric.SessionAverageTime) }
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

local function FinishSecond()
    local rate = secondFrames / secondTime
    Tally.AddSecond(place, rate)
    AddRate(rate)
    AddLatency()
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
        addons = addons,
    })
end

--- `elapsed` is how long the last frame took, which is the one that the game tells the time of.
local function OnUpdate(_, elapsed)
    frameCount = frameCount + 1
    if not place or isBehindScreen then
        return
    elseif not Tally.IsRunning(place) then
        Tally.Start(place, ReadAverages()) -- the last frame was still behind the screen, so it is not counted
        return
    end
    local milliseconds = elapsed * MILLISECONDS_PER_SECOND
    local overall = C_AddOnProfiler.GetOverallMetric(Enum.AddOnProfilerMetric.LastTime)
    local longest = usual * TIMES_THE_USUAL
    if milliseconds > longest then
        AddFreeze(milliseconds, overall)
    end
    usual = math.max(usual + (math.min(milliseconds, longest) - usual) * WEIGHT_OF_LAST, SHORTEST_USUAL)
    Tally.AddFrame(place, elapsed, overall)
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
        Tally.Stop(place, ReadAverages())
    end
end

--- It also comes with a loading screen inside the same place, which goes on then.
function EVENTS.PLAYER_ENTERING_WORLD()
    local id = select(8, GetInstanceInfo())
    if place and place.id ~= id then
        FinishPlace()
        StartPlace()
    end
end

function EVENTS.LOADING_SCREEN_DISABLED()
    isBehindScreen = false
end

if C_AddOnProfiler.IsEnabled() then
    local frame = CreateFrame("Frame")
    for event in pairs(EVENTS) do
        frame:RegisterEvent(event)
    end
    frame:SetScript("OnEvent", function(_, event)
        EVENTS[event]()
    end)
    frame:SetScript("OnUpdate", OnUpdate)
    Freeze:OnFinished(StartPlace)
end
