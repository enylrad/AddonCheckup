local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

test("each addon took what went by since the one before", function()
    local ns = suite.load()
    game.loadAddOn("!!!AddonCheckup", 1)
    game.loadAddOn("GnollYoga", 250)
    game.loadAddOn("OgreMath", 30)
    equal(ns.Clock.loads, {
        { name = "!!!AddonCheckup", milliseconds = 1 },
        { name = "GnollYoga", milliseconds = 250 },
        { name = "OgreMath", milliseconds = 30 },
    })
end)

test("the addons of Blizzard, which wait for the server, are not counted", function()
    local ns = suite.load()
    game.loadAddOn("OgreMath", 30)
    game.loadAddOn("Blizzard_BattlefieldMap", 17936)
    game.loadAddOn("TrollDentist", 20)
    equal(ns.Clock.loads, { { name = "OgreMath", milliseconds = 30 }, { name = "TrollDentist", milliseconds = 20 } })
end)

test("what loads on demand, once the character is there, is not counted", function()
    local ns = suite.load()
    game.loadAddOn("OgreMath", 30)
    game.fire("PLAYER_LOGIN")
    game.loadAddOn("YetiHairdryer_Options", 90000)
    equal(#ns.Clock.loads, 1)
end)
