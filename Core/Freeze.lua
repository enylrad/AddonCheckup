--[[----------------------------------------------------------------------------
    AddonCheckup - Freeze
    Which frames were slow as the character entered the world, and what the game
    says that each addon took of them.

    When an OnUpdate runs, the last frame that the game measured is the one
    before, and the events of the new one have already been answered. So how long
    a frame took is also asked to the game: with a clock looked at here, the
    freeze of a frame would go with the addons of another one, or be taken for a
    quiet moment.

    It ends when the game runs well again, and then nothing of it is left
    running.
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...

-- In milliseconds.
local SLOW_FRAME = 50 -- 20 frames per second: from here on it is noticed
local QUIET_TIME = 3000 -- without a slow frame, to say that it is over
local LONGEST_WATCH = 30000 -- for who always plays with slow frames

local Freeze = {
    -- The slow ones, in order. The first one has all that the addons did while the character logged in, behind the
    -- loading screen. Each one has:
    --   milliseconds    how long it took
    --   isBehindScreen  true if the loading screen was still there when it began
    --   overall         the part of all the addons
    --   addons          { [name] = the part of each one }, without the ones that did nothing
    frames = {},
    isFinished = false,
    isLogin = false, -- whether the character logged in, and it is not a /reload
    own = 0, -- milliseconds that this addon took while it measured
}
ns.Freeze = Freeze

local listeners = {}
local frame = CreateFrame("Frame")
local names = {}
local isScreenGone = false
local watched, quiet = 0, 0 -- milliseconds of the frames so far, and of the ones since the last slow one
local hadScreen

--- Calls `run` once the measure is over.
function Freeze:OnFinished(run)
    listeners[#listeners + 1] = run
end

local function Finish()
    frame:SetScript("OnUpdate", nil)
    frame:UnregisterAllEvents()
    Freeze.isFinished = true
    for i = 1, #listeners do
        listeners[i]()
    end
end

--- Writes down the last frame, with what each addon took of it.
local function Record(milliseconds, overall)
    local profiler, lastTime = C_AddOnProfiler, Enum.AddOnProfilerMetric.LastTime
    local addons = {}
    for i = 1, #names do
        local taken = profiler.GetAddOnMetric(names[i], lastTime)
        if taken > 0 then
            addons[names[i]] = taken
        end
    end
    Freeze.frames[#Freeze.frames + 1] = {
        milliseconds = milliseconds,
        isBehindScreen = hadScreen,
        overall = overall,
        addons = addons,
    }
end

local function OnUpdate()
    local profiler, lastTime = C_AddOnProfiler, Enum.AddOnProfilerMetric.LastTime
    Freeze.own = Freeze.own + profiler.GetAddOnMetric(ADDON_NAME, lastTime)
    local overall = profiler.GetOverallMetric(lastTime)
    -- The game does not say how long the first frame was, but it does say what the addons took of it.
    local milliseconds = math.max(profiler.GetApplicationMetric(lastTime), overall)
    if milliseconds > SLOW_FRAME then
        Record(milliseconds, overall)
        quiet = 0
    else
        quiet = quiet + milliseconds
    end
    watched = watched + milliseconds
    hadScreen = not isScreenGone
    if (isScreenGone and quiet >= QUIET_TIME) or watched >= LONGEST_WATCH then
        Finish()
    end
end

local function Start()
    for i = 1, C_AddOns.GetNumAddOns() do
        names[i] = C_AddOns.GetAddOnName(i)
    end
    hadScreen = not isScreenGone
    frame:UnregisterEvent("PLAYER_ENTERING_WORLD") -- it also comes with each later loading screen
    frame:SetScript("OnUpdate", OnUpdate)
end

if C_AddOnProfiler.IsEnabled() then
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("LOADING_SCREEN_DISABLED")
    frame:SetScript("OnEvent", function(_, event, isInitialLogin)
        if event == "PLAYER_ENTERING_WORLD" then
            Freeze.isLogin = isInitialLogin
            Start()
            return
        end
        isScreenGone = true
        watched, quiet = 0, 0
    end)
end
