local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000
local QUESTION = "Skip this addon in the check?"

--- Logs in with a freeze of 5 seconds: 3 of GnollYoga, 0.4 of OgreMath, and 1.6 of the game. `options` can have what
--- was saved, whether it is a /reload, and a function to call before the measure ends.
local function LogIn(options)
    options = options or {}
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath", "TrollDentist" }
    game.memory = { GnollYoga = 2048, OgreMath = 512 }
    local ns = suite.login(options.saved, options.isReload)
    if options.before then
        options.before()
    end
    game.frame(4000, { GnollYoga = 2500, OgreMath = 400 })
    game.frame(1000, { GnollYoga = 500 })
    game.quiet(QUIET_TIME)
    return ns
end

local function Command()
    _G.SlashCmdList.ADDONCHECKUP("")
end

test("after a freeze it says how long it was and whose fault it was", function()
    LogIn()
    equal(screen.has("The game was frozen for |cffff594c5.0 s|r when you logged in"), true)
    equal(screen.has("GnollYoga 3.0 s"), true)
    equal(screen.has("Other addons 0.4 s"), true)
    equal(screen.has("The game itself 1.6 s"), true)
end)

test("each addon has its numbers, the worst first", function()
    LogIn()
    equal(
        screen.getLine("GnollYoga"),
        { order = 1, score = "31", name = "GnollYoga", freeze = "3.00 s", load = "0.00 s", memory = "2.0 MB" }
    )
    equal(screen.getLine("OgreMath").order, 3, "after the question")
    equal(screen.getLine("OgreMath").score, "66")
end)

test("the numbers are written as in the language of the player", function()
    game.locale = "esES"
    LogIn()
    equal(screen.getLine("GnollYoga").freeze, "3,00 s")
    equal(screen.has("El propio juego 1,6 s"), true)
end)

test("the last logins are told apart by their color, and a missing one too", function()
    local ns = LogIn({ saved = { history = { GnollYoga = { 0, 500 } } } })
    local _, row = screen.getLine("GnollYoga")
    local colors = {}
    for i, login in ipairs(row.logins) do
        colors[i] = login.color
    end
    local grades, noData = ns.Theme.GRADES, ns.Theme.NO_DATA
    equal(colors, { noData, noData, grades.GOOD, grades.FAIR, grades.POOR })
end)

test("clicking a column orders by it", function()
    LogIn()
    screen.click("Addon")
    equal(screen.getLine("!!!AddonCheckup").order, 1)
    screen.click("Memory")
    equal(screen.getLine("GnollYoga").order, 1)
end)

test("clicking the same column again turns the order around, with the skipped ones still last", function()
    LogIn()
    screen.click("Skip")
    screen.click("Keep warning")
    screen.click("Addon")
    equal({ screen.getLine("!!!AddonCheckup").order, screen.getLine("TrollDentist").order }, { 1, 3 })
    screen.click("Addon")
    equal({ screen.getLine("!!!AddonCheckup").order, screen.getLine("TrollDentist").order }, { 3, 1 })
    equal(screen.getLine("GnollYoga (skipped)").order, 4)
    screen.click("Addon")
    equal(screen.getLine("!!!AddonCheckup").order, 1)
end)

test("a skipped addon goes last and faint, and the next one is asked about", function()
    local ns = LogIn()
    equal(screen.has(QUESTION), true)
    screen.click("Skip")
    equal(ns.Database:GetAnswer("GnollYoga"), "SKIP")
    equal(screen.getLine("OgreMath").order, 1)
    equal(screen.getLine("GnollYoga (skipped)").order, 5)
    equal(screen.getColor("GnollYoga (skipped)"), ns.Theme.FAINT_TEXT)
    equal(screen.has(QUESTION), true, "about OgreMath")
    screen.click("Keep warning")
    equal(ns.Database:GetAnswer("OgreMath"), "WARN")
    equal(screen.has(QUESTION), false)
end)

test("skipping is undone in its own line, and it does not ask again", function()
    local ns = LogIn({ saved = { answers = { GnollYoga = "SKIP", OgreMath = "WARN" } }, before = Command })
    screen.click("Warn again")
    equal(ns.Database:GetAnswer("GnollYoga"), "WARN")
    equal(screen.getLine("GnollYoga").order, 1)
    equal(screen.getColor("GnollYoga"), ns.Theme.TEXT)
    equal(screen.has(QUESTION), false)
end)

test("pointing at an addon tells its longest freeze, and at a column what it is", function()
    LogIn()
    equal(screen.point("GnollYoga")[2], "Its longest freeze: 2.50 s")
    equal(#screen.point("Score"), 3)
end)

test("nothing of the window is created if there was no freeze", function()
    local widgets = screen.count()
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
    suite.login()
    game.quiet(QUIET_TIME)
    equal(screen.count(), widgets)
    equal(game.memoryCounts, 1)
    equal(game.countBusyWidgets(), suite.ALWAYS_BUSY)
end)

test("to open it stops nothing: the memory was counted behind the loading screen", function()
    LogIn()
    Command()
    Command()
    screen.click("Playing")
    equal(game.memoryCounts, 1)
end)

test("the command opens it without a freeze, and closes it", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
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
        { saved = { answers = { GnollYoga = "SKIP", OgreMath = "SKIP" } } },
        { isReload = true },
    }
    for i, options in ipairs(quiet) do
        game.restart()
        LogIn(options)
        equal(screen.has("GnollYoga 3.0 s"), false, "case " .. i)
    end
end)

test("in combat it waits for the end", function()
    game.isInCombat = true
    LogIn()
    equal(screen.has("GnollYoga 3.0 s"), false)
    equal(game.memoryCounts, 1)
    game.isInCombat = false
    game.fire("PLAYER_REGEN_ENABLED")
    equal(screen.has("GnollYoga 3.0 s"), true)
    equal(game.countBusyWidgets(), suite.ALWAYS_BUSY)
end)

test("the command in the middle of the measure opens it when it ends", function()
    LogIn({ isReload = true, before = Command })
    equal(game.chat, { "AddonCheckup is still measuring. The window opens when it ends." })
    equal(screen.has("GnollYoga 3.0 s"), true)
end)

test("without the profiler of the game the command says why there is nothing", function()
    game.isProfilerOn = false
    LogIn()
    Command()
    equal(#game.chat, 1)
    equal(screen.has("Addon"), false)
end)

test("a part that would read 0.0 s is not shown", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    suite.login()
    game.frame(100.1, { GnollYoga = 40.1, OgreMath = 0.3 })
    game.frame(2000.2, { GnollYoga = 1000.3 })
    game.quiet(QUIET_TIME)
    equal(screen.has("GnollYoga 1.0 s"), true)
    equal(screen.has("Other addons 0.0 s"), false)
end)

test("it also opens when there is no other addon", function()
    game.addons = { "!!!AddonCheckup" }
    suite.login()
    game.frame(2000, {})
    game.quiet(QUIET_TIME)
    Command()
    equal(screen.has("The game itself 2.0 s"), true)
end)

test("a button opens the list of addons of the game, but not in combat", function()
    game.addons = { "!!!AddonCheckup" }
    suite.login()
    game.quiet(3000)
    _G.SlashCmdList.ADDONCHECKUP("")
    game.isInCombat = true
    screen.click("Addon list")
    equal({ _G.AddonList:IsShown(), screen.has("Addon list") }, { false, true })
    equal(game.chat[#game.chat], "AddonCheckup: the list of addons cannot be opened in combat.")
    game.isInCombat = false
    screen.click("Addon list")
    equal({ _G.AddonList:IsShown(), screen.has("Addon list") }, { true, false })
end)
