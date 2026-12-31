--[[----------------------------------------------------------------------------
    What a test file receives: how to declare a test, load the addon into the
    fake game and compare a result. tests/run.test.mjs runs it, in a new Lua for
    each test, so no test sees what another one left behind.
------------------------------------------------------------------------------]]

local ADDON_NAME = "!!!AddonCheckup"

local readSource, addonFiles = ...
local traceback = debug.traceback

local function LoadFile(path, ...)
    return assert(loadstring(readSource(path), "@" .. path))(...)
end

local suite = { game = LoadFile("tests/game.lua") }
suite.screen = LoadFile("tests/widgets.lua")

--- What the addon leaves running: the frame of Play, which is always on.
suite.ALWAYS_BUSY = 1

local tests = {}

function suite.test(name, run)
    tests[#tests + 1] = { name = name, run = run }
end

--------------------------------------------------------------------------------
-- The addon
--------------------------------------------------------------------------------

--- Loads the addon as the game does, before any event. Returns the namespace.
function suite.load()
    local ns = {}
    for path in addonFiles:gmatch("[^\n]+") do
        LoadFile(path, ADDON_NAME, ns)
    end
    return ns
end

--- Logs the character in, with `saved` as the saved variables, and lets the loading screen go away. Every addon of
--- game.addons loads in a millisecond. Returns the namespace.
function suite.login(saved, isReload)
    _G.AddonCheckupDB = saved
    local ns = suite.load()
    suite.game.loadAddOn(ADDON_NAME, 1)
    for _, name in ipairs(suite.game.addons) do
        if name ~= ADDON_NAME then
            suite.game.loadAddOn(name, 1)
        end
    end
    suite.game.fire("PLAYER_LOGIN")
    suite.game.fire("PLAYER_ENTERING_WORLD", not isReload, isReload == true)
    suite.game.fire("LOADING_SCREEN_DISABLED")
    suite.game.frame(10)
    suite.namespace = ns
    return ns
end

--------------------------------------------------------------------------------
-- Comparing
--------------------------------------------------------------------------------

local function Describe(value)
    if type(value) == "string" then
        return ("%q"):format(value)
    elseif type(value) ~= "table" then
        return tostring(value)
    end
    local parts = {}
    for key, item in pairs(value) do
        parts[#parts + 1] = tostring(key) .. " = " .. Describe(item)
    end
    table.sort(parts)
    return "{ " .. table.concat(parts, ", ") .. " }"
end

local function IsSame(actual, expected)
    if type(actual) ~= "table" or type(expected) ~= "table" then
        return actual == expected
    end
    for key, value in pairs(expected) do
        if not IsSame(actual[key], value) then
            return false
        end
    end
    for key in pairs(actual) do
        if expected[key] == nil then
            return false
        end
    end
    return true
end

--- Fails the test unless both values are the same. Tables are compared by what they hold.
function suite.equal(actual, expected, what)
    if not IsSame(actual, expected) then
        local label = what and what .. ": " or ""
        error(("%sexpected %s, got %s"):format(label, Describe(expected), Describe(actual)), 2)
    end
end

--------------------------------------------------------------------------------
-- Running
--------------------------------------------------------------------------------

local runner = {}

--- Reads a test file and returns the names of its tests, one per line.
function runner.open(path)
    LoadFile(path, suite)
    local names = {}
    for i, test in ipairs(tests) do
        names[i] = test.name
    end
    return table.concat(names, "\n")
end

--- Runs one test. Returns nil, or what failed and where.
function runner.run(position)
    local ok, problem = xpcall(tests[position].run, traceback)
    if not ok then
        return problem
    end
    -- The addon goes on after an error of its own, so the test has to look for them.
    local errors = suite.game.takeErrors()
    return #errors > 0 and "error in the addon: " .. table.concat(errors, "\n") or nil
end

return runner
