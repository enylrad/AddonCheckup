local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

test("each addon took what went by since the one before", function()
    local ns = suite.load()
    game.loadAddOn("!!!SlowBoot", 1)
    game.loadAddOn("Attune", 250)
    game.loadAddOn("Pawn", 30)
    equal(ns.Clock.loads, {
        { name = "!!!SlowBoot", milliseconds = 1 },
        { name = "Attune", milliseconds = 250 },
        { name = "Pawn", milliseconds = 30 },
    })
end)

test("the addons of Blizzard, which wait for the server, are not counted", function()
    local ns = suite.load()
    game.loadAddOn("Pawn", 30)
    game.loadAddOn("Blizzard_BattlefieldMap", 17936)
    game.loadAddOn("WIM", 20)
    equal(ns.Clock.loads, { { name = "Pawn", milliseconds = 30 }, { name = "WIM", milliseconds = 20 } })
end)

test("what loads on demand, once the character is there, is not counted", function()
    local ns = suite.load()
    game.loadAddOn("Pawn", 30)
    game.fire("PLAYER_LOGIN")
    game.loadAddOn("HidingBar_Options", 90000)
    equal(#ns.Clock.loads, 1)
end)
