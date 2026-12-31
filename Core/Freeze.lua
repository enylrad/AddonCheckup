--[[----------------------------------------------------------------------------
    SlowBoot - Freeze
    Which frames were slow as the character entered the world, and what the game
    says that each addon took of them.

    It ends when the game runs well again, and then nothing of it is left
    running.
------------------------------------------------------------------------------]]

local _, ns = ...
local Clock = ns.Clock

-- In milliseconds.
local SLOW_FRAME = 50 -- 20 frames per second: from here on it is noticed
local QUIET_TIME = 3000 -- without a slow frame, to say that it is over
local LONGEST_WATCH = 30000 -- for who always plays with slow frames

local Freeze = {
    -- The slow ones, in order:
    --   at              when it ended, in milliseconds since the character entered the world
    --   milliseconds    how long it took
    --   isBehindScreen  true if the loading screen was still there when it began
    --   application     what the game says that it worked in it, in milliseconds
    --   overall         the part of all the addons
    --   addons          { [name] = the part of each one }, without the ones that did nothing
    frames = {},
}
ns.Freeze = Freeze

local listeners = {}
local frame = CreateFrame("Frame")
local names = {}
local isScreenGone = false
local enteredAt, watchedSince, quietSince, lastFrameAt, hadScreen

--- Calls `run` once the measure is over.
function Freeze:OnFinished(run)
    listeners[#listeners + 1] = run
end

local function Finish()
    frame:SetScript("OnUpdate", nil)
    frame:UnregisterAllEvents()
    for i = 1, #listeners do
        listeners[i]()
    end
end

--- Writes down a slow frame, with what each addon took of it.
local function Record(now, milliseconds)
    local profiler, lastTime = C_AddOnProfiler, Enum.AddOnProfilerMetric.LastTime
    local addons = {}
    for i = 1, #names do
        local taken = profiler.GetAddOnMetric(names[i], lastTime)
        if taken > 0 then
            addons[names[i]] = taken
        end
    end
    Freeze.frames[#Freeze.frames + 1] = {
        at = now - enteredAt,
        milliseconds = milliseconds,
        isBehindScreen = hadScreen,
        application = profiler.GetApplicationMetric(lastTime),
        overall = profiler.GetOverallMetric(lastTime),
        addons = addons,
    }
end

local function OnUpdate()
    local now = Clock:Now()
    local milliseconds = now - lastFrameAt
    lastFrameAt = now
    if milliseconds > SLOW_FRAME then
        Record(now, milliseconds)
        quietSince = now
    end
    hadScreen = not isScreenGone
    if (isScreenGone and now - quietSince >= QUIET_TIME) or now - watchedSince >= LONGEST_WATCH then
        Finish()
    end
end

local function Start()
    for i = 1, C_AddOns.GetNumAddOns() do
        names[i] = C_AddOns.GetAddOnName(i)
    end
    enteredAt = Clock:Now()
    watchedSince, quietSince, lastFrameAt = enteredAt, enteredAt, enteredAt
    hadScreen = not isScreenGone
    frame:UnregisterEvent("PLAYER_ENTERING_WORLD") -- it also comes with each later loading screen
    frame:SetScript("OnUpdate", OnUpdate)
end

if C_AddOnProfiler.IsEnabled() then
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("LOADING_SCREEN_DISABLED")
    frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_ENTERING_WORLD" then
            Start()
            return
        end
        isScreenGone = true
        if enteredAt then
            watchedSince = Clock:Now()
            quietSince = watchedSince
        end
    end)
end
