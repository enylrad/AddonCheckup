local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000

--- Logs in with a freeze of 5 seconds: 3 of Attune, 0.4 of Pawn, and 1.6 of the game. `options` can have what was
--- saved, whether it is a /reload, and a function to call before the measure ends.
local function LogIn(options)
    options = options or {}
    game.addons = { "!!!SlowBoot", "Attune", "Pawn", "WIM" }
    local ns = suite.login(options.saved, options.isReload)
    if options.before then
        options.before()
    end
    game.frame(4000, { Attune = 2500, Pawn = 400 })
    game.frame(1000, { Attune = 500 })
    game.quiet(QUIET_TIME)
    return ns
end

local function Command()
    _G.SlashCmdList.SLOWBOOT("")
end

test("after a freeze it says how long it was and whose fault it was", function()
    LogIn()
    equal(screen.has("The game was frozen for |cffff594c5.0 s|r when you logged in"), true)
    equal(screen.has("Attune 3.0 s"), true)
    equal(screen.has("Other addons 0.4 s"), true)
    equal(screen.has("The game itself 1.6 s"), true)
end)

test("the numbers are written as in the language of the player", function()
    game.locale = "esES"
    LogIn()
    equal(screen.has("El propio juego 1,6 s"), true)
end)

test("nothing of the window is created if there was no freeze", function()
    local widgets = screen.count()
    game.addons = { "!!!SlowBoot", "Attune" }
    suite.login()
    game.quiet(QUIET_TIME)
    equal(screen.count(), widgets)
    equal(game.countBusyWidgets(), 0)
end)

test("the command opens it without a freeze, and closes it", function()
    game.addons = { "!!!SlowBoot", "Attune" }
    suite.login()
    game.quiet(QUIET_TIME)
    Command()
    equal(screen.has("The game did not freeze when you logged in"), true)
    Command()
    equal(screen.has("The game did not freeze when you logged in"), false)
end)

test("with the warning turned off it does not open by itself", function()
    local ns = LogIn()
    screen.click("Warn me when I log in if there was a freeze")
    equal(ns.Database:IsWarningOn(), false)
end)

test("it does not open by itself with the warning off, for a skipped addon, or after a reload", function()
    local quiet = {
        { saved = { isWarningOn = false } },
        { saved = { answers = { Attune = "SKIP", Pawn = "SKIP" } } },
        { isReload = true },
    }
    for i, options in ipairs(quiet) do
        game.restart()
        LogIn(options)
        equal(screen.has("Attune 3.0 s"), false, "case " .. i)
    end
end)

test("in combat it waits for the end", function()
    game.isInCombat = true
    LogIn()
    equal(screen.has("Attune 3.0 s"), false)
    game.isInCombat = false
    game.fire("PLAYER_REGEN_ENABLED")
    equal(screen.has("Attune 3.0 s"), true)
    equal(game.countBusyWidgets(), 0)
end)

test("the command in the middle of the measure opens it when it ends", function()
    LogIn({ isReload = true, before = Command })
    equal(game.chat, { "SlowBoot is still measuring. The window opens when it ends." })
    equal(screen.has("Attune 3.0 s"), true)
end)

test("without the profiler of the game the command says why there is nothing", function()
    game.isProfilerOn = false
    LogIn()
    Command()
    equal(#game.chat, 1)
    equal(screen.has("The game did not freeze when you logged in"), false)
end)

test("a part that would read 0.0 s is not shown", function()
    game.addons = { "!!!SlowBoot", "Attune", "Pawn" }
    suite.login()
    game.frame(100.1, { Attune = 40.1, Pawn = 0.3 })
    game.frame(2000.2, { Attune = 1000.3 })
    game.quiet(QUIET_TIME)
    equal(screen.has("Attune 1.0 s"), true)
    equal(screen.has("Other addons 0.0 s"), false)
end)

test("it also opens when there is no other addon", function()
    game.addons = { "!!!SlowBoot" }
    suite.login()
    game.frame(2000, {})
    game.quiet(QUIET_TIME)
    Command()
    equal(screen.has("The game itself 2.0 s"), true)
end)
