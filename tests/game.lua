--[[----------------------------------------------------------------------------
    The game, as far as the addon can see it: made-up answers for its API, the
    events that a test fires and the frames that it draws.

    An API that is not here is nil: add it when the addon starts using it, with
    the answer that the client gives.
------------------------------------------------------------------------------]]

local MILLISECONDS_PER_SECOND = 1000
-- The average of an addon since the login is of more frames than the one of all of them: see docs/KNOWLEDGE.md.
local UNSEEN_FRAMES = 780

local game = {
    now = 5000000, -- an arbitrary moment, in milliseconds
    addons = {}, -- the names of the ones that are installed
    isProfilerOn = true,
    locale = "enUS",
    isInCombat = false,
    chat = {}, -- what the addon said in it
    memory = {}, -- kilobytes of each addon
    metadata = {}, -- { [name] = { [field] = what its TOC says } }
    memoryCounts = 0, -- how many times the game counted them
    place = { name = "Azeroth", kind = "none", id = 0 }, -- where the character is
    latency = 40, -- milliseconds to the world
}

local osDate, osTime = os.date, os.time -- the addon has none of them
local UTC = osTime() - osTime(osDate("!*t")) -- seconds: what is written does not depend on where the tests run

local widgets = {}
local errors = {}
-- What the game says of the last frame: { application, overall, addons = { [name] = milliseconds } }.
local lastFrame = { application = 0, overall = 0, addons = {} }
-- Milliseconds of each addon since the start, and the frames that they are of.
local session = { frames = 0, addons = {} }
local encounter = { frames = 0, addons = {} } -- the same, since the last boss began

--- The errors of the addon since the last time, which the game would have shown.
function game.takeErrors()
    local taken = errors
    errors = {}
    return taken
end

--- Closes the game, with the frames of the addon in it. The clock and what the test prepared stay.
function game.restart()
    widgets = {}
end

--- Calls a script of the addon. As in the game, its error does not stop the others.
local function Call(script, ...)
    local ok, problem = pcall(script, ...)
    if not ok then
        errors[#errors + 1] = tostring(problem)
    end
end

--------------------------------------------------------------------------------
-- What a test does with the game
--------------------------------------------------------------------------------

--- Fires an event for the frames that asked for it, in the order in which they did.
function game.fire(event, ...)
    local listening = {}
    for _, widget in ipairs(widgets) do
        if widget.events[event] then
            listening[#listening + 1] = widget
        end
    end
    for _, widget in ipairs(listening) do
        if widget.events[event] and widget.scripts.OnEvent then
            Call(widget.scripts.OnEvent, widget, event, ...)
        end
    end
end

--- Loads an addon that takes so many milliseconds.
function game.loadAddOn(name, milliseconds)
    game.now = game.now + milliseconds
    game.fire("ADDON_LOADED", name)
end

--- Has already played for so many frames, as before a /reload: the averages of the game go on after it.
function game.playedBefore(frames, addons)
    session.frames = frames
    for name, taken in pairs(addons) do
        session.addons[name] = taken * frames
    end
end

--- Lets a frame go by that takes so many milliseconds. `addons` is what the game says that each one took of it.
--- `ahead` is how much of the next one has already gone when the addon hears of this one: the events of a frame come
--- before its OnUpdate.
function game.frame(milliseconds, addons, ahead)
    local overall = 0
    for _, taken in pairs(addons or {}) do
        overall = overall + taken
    end
    lastFrame = { application = milliseconds, overall = overall, addons = addons or {} }
    for _, stretch in ipairs({ session, encounter }) do
        stretch.frames = stretch.frames + 1
        for name, taken in pairs(addons or {}) do
            stretch.addons[name] = (stretch.addons[name] or 0) + taken
        end
    end
    game.now = game.now + milliseconds + (ahead or 0)
    for _, widget in ipairs(widgets) do
        if widget.scripts.OnUpdate then
            Call(widget.scripts.OnUpdate, widget, milliseconds / MILLISECONDS_PER_SECOND)
        end
    end
end

--- The first frame has all that the addons did while the character logged in. The game does not say how long it was.
function game.firstFrame(addons)
    game.frame(0, addons)
end

--- Lets frames of 10 milliseconds go by, for so long.
function game.quiet(milliseconds)
    local SMOOTH_FRAME = 10
    for _ = 1, milliseconds / SMOOTH_FRAME do
        game.frame(SMOOTH_FRAME)
    end
end

--- Puts the character in combat, or out of it.
function game.setCombat(isInCombat)
    game.isInCombat = isInCombat
    game.fire(isInCombat and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
end

function game.startBoss(name)
    encounter = { frames = 0, addons = {} }
    game.fire("ENCOUNTER_START", 1, name, 1, 5)
end

function game.endBoss(name, isWon)
    game.fire("ENCOUNTER_END", 1, name, 1, 5, isWon and 1 or 0, {})
end

--- Takes the character through a loading screen to a place, or to another part of the same one.
function game.travel(place)
    game.fire("PLAYER_LEAVING_WORLD")
    game.frame(3000)
    game.place = place
    game.fire("PLAYER_ENTERING_WORLD", false, false)
    game.fire("LOADING_SCREEN_DISABLED")
    game.frame(2000) -- the last one of the screen, which is told when it is gone
end

--- How many frames of the addon still wait for an event, or run on every frame of the game.
function game.countBusyWidgets()
    local count = 0
    for _, widget in ipairs(widgets) do
        if next(widget.events) or widget.scripts.OnUpdate then
            count = count + 1
        end
    end
    return count
end

--------------------------------------------------------------------------------
-- What the addon asks the game
--------------------------------------------------------------------------------

local widgetMethods = {}
widgetMethods.__index = widgetMethods

function widgetMethods:RegisterEvent(event)
    self.events[event] = true
end

function widgetMethods:UnregisterEvent(event)
    self.events[event] = nil
end

function widgetMethods:UnregisterAllEvents()
    self.events = {}
end

function widgetMethods:SetScript(name, script)
    self.scripts[name] = script
end

--- Without a parent it is only for hearing events. tests/widgets.lua makes the ones that are seen.
function _G.CreateFrame()
    local widget = setmetatable({ events = {}, scripts = {} }, widgetMethods)
    widgets[#widgets + 1] = widget
    return widget
end

function _G.GetTimePreciseSec()
    return game.now / MILLISECONDS_PER_SECOND
end

_G.Enum = {
    AddOnProfilerMetric = {
        SessionAverageTime = 0,
        EncounterAverageTime = 2,
        LastTime = 3,
    },
}

local SESSION_AVERAGE = _G.Enum.AddOnProfilerMetric.SessionAverageTime
local ENCOUNTER_AVERAGE = _G.Enum.AddOnProfilerMetric.EncounterAverageTime
local LAST_TIME = _G.Enum.AddOnProfilerMetric.LastTime

_G.C_AddOnProfiler = {
    IsEnabled = function()
        return game.isProfilerOn
    end,
    GetAddOnMetric = function(name, metric)
        if metric == SESSION_AVERAGE or metric == ENCOUNTER_AVERAGE then
            local stretch = metric == SESSION_AVERAGE and session or encounter
            local unseen = metric == SESSION_AVERAGE and UNSEEN_FRAMES or 0
            return (stretch.addons[name] or 0) / math.max(stretch.frames + unseen, 1)
        end
        return metric == LAST_TIME and lastFrame.addons[name] or 0
    end,
    GetOverallMetric = function(metric)
        if metric == SESSION_AVERAGE then
            local sum = 0
            for _, taken in pairs(session.addons) do
                sum = sum + taken
            end
            return sum / math.max(session.frames, 1)
        end
        return metric == LAST_TIME and lastFrame.overall or 0
    end,
    GetApplicationMetric = function(metric)
        return metric == LAST_TIME and lastFrame.application or 0
    end,
}

_G.C_AddOns = {
    GetNumAddOns = function()
        return #game.addons
    end,
    DoesAddOnExist = function(name)
        for _, installed in ipairs(game.addons) do
            if installed == name then
                return true
            end
        end
        return false
    end,
    GetAddOnName = function(index)
        return game.addons[index]
    end,
    GetAddOnMetadata = function(name, field)
        return (game.metadata[name] or {})[field]
    end,
}

function _G.GetInstanceInfo()
    local place = game.place
    return place.name, place.kind, 0, "", 0, 0, false, place.id
end

--- Kilobytes in and out, and the milliseconds to the home server and to the world.
function _G.GetNetStats()
    return 0, 0, 20, game.latency
end

--- Now, or the moment that a table has the day and the hour of.
function _G.time(moment)
    return moment and osTime(moment) + UTC or math.floor(game.now / MILLISECONDS_PER_SECOND)
end

function _G.date(format, moment)
    return osDate("!" .. format, moment or _G.time())
end

function _G.FormatShortDate(day, month)
    return ("%d/%d"):format(month, day)
end

function _G.SecondsToClock(seconds)
    local MINUTE, HOUR = 60, 3600
    local minutes, left = math.floor(seconds % HOUR / MINUTE), math.floor(seconds % MINUTE)
    if seconds >= HOUR then
        return ("%.2d:%.2d:%.2d"):format(math.floor(seconds / HOUR), minutes, left)
    end
    return ("%.2d:%.2d"):format(minutes, left)
end

function _G.InCombatLockdown()
    return game.isInCombat
end

_G.SlashCmdList = {}

function _G.print(text)
    game.chat[#game.chat + 1] = text
end

function _G.GetLocale()
    return game.locale
end

--- What GetAddOnMemoryUsage answers is from the last time that this was called.
local countedMemory = {}

function _G.UpdateAddOnMemoryUsage()
    game.memoryCounts = game.memoryCounts + 1
    countedMemory = game.memory
end

function _G.GetAddOnMemoryUsage(name)
    return countedMemory[name] or 0
end

-- The game has none of these, so code that uses one must fail here too.
for _, name in ipairs({ "debug", "dofile", "io", "loadfile", "module", "os", "package", "require" }) do
    _G[name] = nil
end

return game
