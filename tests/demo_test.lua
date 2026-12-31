local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000

local function Command(text)
    _G.SlashCmdList.ADDONCHECKUP(text)
end

--- Logs in with an addon that freezes the game for 3 seconds, and with the warning off. `before` is called before the
--- measure ends.
local function LogIn(before)
    game.addons = { "!!!AddonCheckup", "RealAddon" }
    game.memory = { ["!!!AddonCheckup"] = 1024, RealAddon = 1024 }
    local ns = suite.login({ isWarningOn = false })
    if before then
        before()
    end
    game.frame(3000, { RealAddon = 3000 })
    game.quiet(QUIET_TIME)
    return ns
end

test("the example shows none of the addons of the player, and tells the truth about AddonCheckup", function()
    LogIn()
    Command("demo")
    equal(screen.has("RealAddon"), false)
    equal(screen.has("MurlocKaraoke 2.2 s"), true)
    equal(screen.getLine("!!!AddonCheckup").memory, "1.0 MB")
    equal(game.chat, { "AddonCheckup: this is an example, and these addons do not exist. Type /checkup to see yours." })
end)

test("what is answered in the example is not saved", function()
    local ns = LogIn()
    Command("demo")
    screen.click("Skip")
    equal(ns.Database:GetAnswer("MurlocKaraoke"), "SKIP")
    equal(_G.AddonCheckupDB, {
        schema = 1,
        isWarningOn = false,
        isPlayMeasured = true,
        answers = {},
        history = { ["!!!AddonCheckup"] = { 0 }, RealAddon = { 3000 } },
        places = {},
    })
end)

test("the example has its own places, and what is deleted there or played meanwhile is safe", function()
    local ns = LogIn()
    _G.AddonCheckupDB.places[1] = ns.PlaceText.Write({
        id = 1,
        name = "Kitchen",
        kind = "none",
        startedAt = 0,
        seconds = 60,
        frames = 3600,
        overall = 0,
        costs = {},
        rates = {},
        secondsPerRate = 1,
        freezeCount = 0,
        freezes = {},
        combat = { seconds = 0, frames = 0, overall = 0, costs = {} },
        fights = {},
    })
    Command("demo")
    equal({ #ns.Log:GetPlaces(), ns.Log:GetPlaces()[1].name }, { 5, "Golem Burrow" })
    ns.Log:Clear()
    game.quiet(61000)
    game.travel({ name = "Corridor", kind = "none", id = 7 })
    equal(#ns.Log:GetPlaces(), 0)
    Command("")
    equal({ ns.Log:GetPlaces()[1].name, ns.Log:GetPlaces()[2].name }, { "Azeroth", "Kitchen" })
end)

test("a place of the example tells what happened in it", function()
    LogIn()
    Command("demo")
    screen.click("Playing")
    screen.click("Golem Burrow")
    equal(screen.has("GnollYoga had a part in 10 of the 14 freezes"), true)
    equal(screen.has("The game itself made 4 of the 14 freezes"), true)
    equal(screen.has("TrollDentist grew 25.4 MB"), true)
    screen.choose("The whole place", "Rusty Golem")
    equal(screen.has("56"), true)
end)

test("the example is somewhere too, and tells nothing of where the player is", function()
    LogIn()
    for _ = 1, 100 do
        game.frame(50)
    end
    Command("demo")
    screen.click("Playing")
    equal({ screen.has("Cactus Academy"), screen.has("Azeroth") }, { true, false })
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
    equal(game.countBusyWidgets(), suite.ALWAYS_BUSY)
end)

test("the example is seen also in a game that does not measure its addons", function()
    game.isProfilerOn = false
    LogIn()
    Command("demo")
    equal(screen.has("MurlocKaraoke 2.2 s"), true)
end)
