local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

local QUIET_TIME = 3000

--- Logs in with Attune freezing the game for so long, and waits for the end.
local function LogIn(milliseconds, saved, isReload)
    game.restart()
    game.addons = { "!!!SlowBoot", "Attune", "Pawn" }
    local ns = suite.login(saved, isReload)
    game.frame(milliseconds, { Attune = milliseconds })
    game.quiet(QUIET_TIME)
    return ns
end

test("each login is written down, also when the addon did nothing", function()
    LogIn(3000)
    LogIn(400, _G.SlowBootDB)
    local ns = LogIn(10, _G.SlowBootDB)
    equal(ns.History:Get("Attune"), { 3000, 400, 0 })
    equal(ns.History:Get("Pawn"), { 0, 0, 0 })
end)

test("a reload is not a login", function()
    LogIn(3000)
    local ns = LogIn(500, _G.SlowBootDB, true)
    equal(ns.History:Get("Attune"), { 3000 })
end)

test("only the last ten logins are kept", function()
    local ns = LogIn(3000, { history = { Attune = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 } } })
    equal(ns.History:Get("Attune"), { 2, 3, 4, 5, 6, 7, 8, 9, 10, 3000 })
end)

test("an addon that is not installed any more is forgotten", function()
    local ns = LogIn(10, { history = { WIM = { 300 } } })
    equal(ns.History:Get("WIM"), {})
end)

test("what is usual is the middle one, so that a single bad login does not count", function()
    local ns = suite.login({ history = { Attune = { 20, 9000, 40 }, Pawn = { 100, 300 } } })
    equal(ns.History:GetUsual({ name = "Attune", freeze = 9000 }), 40)
    equal(ns.History:GetUsual({ name = "Pawn", freeze = 300 }), 200)
    equal(ns.History:GetUsual({ name = "WIM", freeze = 70 }), 70, "the first time")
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
    game.addons = { "!!!SlowBoot", "Attune", "Pawn" }
    local ns = suite.login({ history = { Attune = { 1000, 1000, 0 }, Pawn = { 0, 0, 9000 } } })
    local summary = ns.Report:Build()
    ns.History:Score(summary)
    ns.Report:Sort(summary, "score")
    equal({ summary.addons[1].name, summary.addons[1].score }, { "Attune", 50 })
    equal({ summary.addons[3].name, summary.addons[3].score }, { "Pawn", 100 })
end)
