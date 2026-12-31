local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

--- Logs in with a freeze of 5 seconds: 3 of GnollYoga in two frames, 0.4 of OgreMath, and 1.6 of the game.
local function Freeze(saved)
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath", "TrollDentist" }
    local ns = suite.login(saved)
    game.frame(4000, { GnollYoga = 2500, OgreMath = 400 })
    game.frame(1000, { GnollYoga = 500 })
    return ns.Report, ns.Report:Build(), ns.Database
end

local function Names(summary)
    local names = {}
    for i, addon in ipairs(summary.addons) do
        names[i] = addon.name
    end
    return names
end

test("the freeze is shared out between the addons and the game", function()
    local report, summary = Freeze()
    report:Sort(summary, { field = "freeze" })
    equal({ summary.total, summary.game }, { 5000, 1600 })
    equal(summary.addons[1], { name = "GnollYoga", freeze = 3000, worst = 2500, load = 1 })
    equal(summary.addons[2], { name = "OgreMath", freeze = 400, worst = 400, load = 1 })
end)

test("what the loading screen hides is not a freeze", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
    local ns = suite.load()
    game.loadAddOn("!!!AddonCheckup", 1)
    game.fire("PLAYER_ENTERING_WORLD", true, false)
    game.firstFrame({ GnollYoga = 900 })
    equal(ns.Report:Build().total, 0)
end)

test("an addon that only took long to load is there too", function()
    game.addons = { "!!!AddonCheckup", "TrollDentist" }
    local ns = suite.load()
    game.loadAddOn("!!!AddonCheckup", 1)
    game.loadAddOn("TrollDentist", 600)
    local summary = ns.Report:Build()
    ns.Report:Sort(summary, { field = "load" })
    equal(summary.addons[1], { name = "TrollDentist", freeze = 0, worst = 0, load = 600 })
end)

test("it tells what AddonCheckup took, also in the frames that were not slow", function()
    local ns = suite.login()
    game.frame(10, { ["!!!AddonCheckup"] = 0.25 })
    game.frame(2000, { ["!!!AddonCheckup"] = 0.5 })
    equal(ns.Report:Build().own, 0.75)
end)

test("the memory is the one of the login, and nothing counts it again", function()
    game.memory = { GnollYoga = 13209 }
    local report, summary = Freeze()
    equal(game.memoryCounts, 1)
    report:AddMemory(summary)
    report:Sort(summary, { field = "memory" })
    equal(game.memoryCounts, 1)
    equal({ summary.addons[1].name, summary.addons[1].memory }, { "GnollYoga", 13209 })
end)

test("more than a second frozen is worth a warning, and a second is not", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
    local ns = suite.login()
    game.frame(1000, { GnollYoga = 900 })
    equal(ns.Report:IsWorthWarning(ns.Report:Build()), false)
    game.frame(60, { GnollYoga = 50 })
    equal(ns.Report:IsWorthWarning(ns.Report:Build()), true)
end)

test("a freeze of the game alone is not worth a warning", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
    local ns = suite.login()
    game.frame(5000, { GnollYoga = 99 })
    equal(ns.Report:IsWorthWarning(ns.Report:Build()), false)
end)

test("an addon that the player skips is not a reason to warn, and another one still is", function()
    local report, summary, database = Freeze()
    database:SetAnswer("GnollYoga", database.SKIP)
    equal(report:IsWorthWarning(summary), true, "2000 are left, and 400 of them are of OgreMath")
    database:SetAnswer("OgreMath", database.SKIP)
    equal(report:IsWorthWarning(summary), false)
    database:SetAnswer("GnollYoga", database.WARN)
    equal(report:IsWorthWarning(summary), true)
end)

test("the skipped ones go last, whatever the order", function()
    local report, summary, database = Freeze()
    database:SetAnswer("GnollYoga", database.SKIP)
    report:Sort(summary, { field = "freeze" })
    equal(Names(summary), { "OgreMath", "!!!AddonCheckup", "TrollDentist", "GnollYoga" })
    report:Sort(summary, { field = "name" })
    equal(Names(summary), { "!!!AddonCheckup", "OgreMath", "TrollDentist", "GnollYoga" })
end)

test("it asks once about each heavy addon, the heaviest first", function()
    local report, summary, database = Freeze()
    equal(report:GetQuestion(summary), "GnollYoga")
    database:SetAnswer("GnollYoga", database.WARN)
    equal(report:GetQuestion(summary), "OgreMath")
    database:SetAnswer("OgreMath", database.SKIP)
    equal(report:GetQuestion(summary), nil)
end)

test("it does not ask again the next time", function()
    local report, summary = Freeze({ answers = { GnollYoga = "WARN", OgreMath = "SKIP" } })
    equal(report:GetQuestion(summary), nil)
end)
