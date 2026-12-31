local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000

local function Command(text)
    _G.SlashCmdList.SLOWBOOT(text)
end

--- Logs in with an addon that freezes the game for 3 seconds, and with the warning off. `before` is called before the
--- measure ends.
local function LogIn(before)
    game.addons = { "!!!SlowBoot", "RealAddon" }
    game.memory = { ["!!!SlowBoot"] = 1024, RealAddon = 1024 }
    local ns = suite.login({ isWarningOn = false })
    if before then
        before()
    end
    game.frame(3000, { RealAddon = 3000 })
    game.quiet(QUIET_TIME)
    return ns
end

test("the example shows none of the addons of the player, and tells the truth about SlowBoot", function()
    LogIn()
    Command("demo")
    equal(screen.has("RealAddon"), false)
    equal(screen.has("MurlocKaraoke 2.9 s"), true)
    equal(screen.getLine("!!!SlowBoot").memory, "1.0 MB")
    equal(game.chat, { "SlowBoot: this is an example, and these addons do not exist. Type /slowboot to see yours." })
end)

test("what is answered in the example is not saved", function()
    local ns = LogIn()
    Command("demo")
    screen.click("Skip")
    equal(ns.Database:GetAnswer("MurlocKaraoke"), "SKIP")
    equal(_G.SlowBootDB, {
        schema = 1,
        isWarningOn = false,
        answers = {},
        history = { ["!!!SlowBoot"] = { 0 }, RealAddon = { 3000 } },
    })
end)

test("the command goes from the example to the addons of the player, and back", function()
    LogIn()
    Command(" Demo ")
    Command("")
    equal(screen.has("MurlocKaraoke"), false)
    equal(screen.getLine("RealAddon").score, "31")
    Command("demo")
    equal(screen.has("RealAddon"), false)
    Command("demo")
    equal(screen.has("MurlocKaraoke"), false, "typed again it closes")
end)

test("asked for in the middle of the measure, the example waits, and the login is written down", function()
    local ns = LogIn(function()
        Command("demo")
        equal(screen.has("MurlocKaraoke"), false)
    end)
    equal(screen.has("MurlocKaraoke"), true)
    ns.Database:UseSaved()
    equal(ns.History:Get("RealAddon"), { 3000 })
end)

test("in combat the example waits for the end", function()
    LogIn()
    game.isInCombat = true
    Command("demo")
    equal(screen.has("MurlocKaraoke"), false)
    game.isInCombat = false
    game.fire("PLAYER_REGEN_ENABLED")
    equal(screen.has("MurlocKaraoke"), true)
    equal(game.countBusyWidgets(), 0)
end)

test("the example is seen also in a game that does not measure its addons", function()
    game.isProfilerOn = false
    LogIn()
    Command("demo")
    equal(screen.has("MurlocKaraoke 2.9 s"), true)
end)
