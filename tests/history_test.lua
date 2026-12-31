local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

local QUIET_TIME = 3000

--- Logs in with GnollYoga freezing the game for so long, and waits for the end.
local function LogIn(milliseconds, saved, isReload)
    game.restart()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns = suite.login(saved, isReload)
    game.frame(milliseconds, { GnollYoga = milliseconds })
    game.quiet(QUIET_TIME)
    return ns
end

test("each login is written down, also when the addon did nothing", function()
    LogIn(3000)
    LogIn(400, _G.AddonCheckupDB)
    local ns = LogIn(10, _G.AddonCheckupDB)
    equal(ns.History:Get("GnollYoga"), { 3000, 400, 0 })
    equal(ns.History:Get("OgreMath"), { 0, 0, 0 })
end)

test("a reload is not a login", function()
    LogIn(3000)
    local ns = LogIn(500, _G.AddonCheckupDB, true)
    equal(ns.History:Get("GnollYoga"), { 3000 })
end)

test("only the last ten logins are kept", function()
    local ns = LogIn(3000, { history = { GnollYoga = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 } } })
    equal(ns.History:Get("GnollYoga"), { 2, 3, 4, 5, 6, 7, 8, 9, 10, 3000 })
end)

test("an addon that is not installed any more is forgotten", function()
    local ns = LogIn(10, { history = { TrollDentist = { 300 } } })
    equal(ns.History:Get("TrollDentist"), {})
end)

test("what is usual is the middle one, so that a single bad login does not count", function()
    local ns = suite.login({ history = { GnollYoga = { 20, 9000, 40 }, OgreMath = { 100, 300 } } })
    equal(ns.History:GetUsual({ name = "GnollYoga", freeze = 9000 }), 40)
    equal(ns.History:GetUsual({ name = "OgreMath", freeze = 300 }), 200)
    equal(ns.History:GetUsual({ name = "TrollDentist", freeze = 70 }), 70, "the first time")
end)

test("the score falls with how long the game is frozen", function()
    local history = suite.login().History
    local scores, grades = {}, {}
    for i, milliseconds in ipairs({ 0, 50, 100, 1000, 1200, 10000, 1000000 }) do
        scores[i] = history:Rate(milliseconds)
        grades[i] = history:GetGrade(scores[i])
    end
    equal(scores, { 100, 95, 90, 50, 47, 10, 0 })
    equal(grades, { "GOOD", "GOOD", "GOOD", "FAIR", "POOR", "POOR", "POOR" })
end)

test("the score of an addon is the one of what is usual, and the worst goes first", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns = suite.login({ history = { GnollYoga = { 1000, 1000, 0 }, OgreMath = { 0, 0, 9000 } } })
    local summary = ns.Report:Build()
    ns.History:Score(summary)
    ns.Report:Sort(summary, { field = "score" })
    equal({ summary.addons[1].name, summary.addons[1].score }, { "GnollYoga", 50 })
    equal({ summary.addons[3].name, summary.addons[3].score }, { "OgreMath", 100 })
end)
