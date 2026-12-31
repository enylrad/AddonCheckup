local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000

--- Logs in without other addons, and opens the example.
local function OpenDemo()
    game.addons = { "!!!AddonCheckup" }
    local ns = suite.login()
    game.quiet(QUIET_TIME)
    _G.SlashCmdList.ADDONCHECKUP("demo")
    return ns
end

test("a family is one line with the sum of its addons, and a family of one is the addon", function()
    OpenDemo()
    screen.choose("Group", "By family")
    equal(screen.getLine("+ MurlocKaraoke (3)"), {
        order = 1,
        score = "32",
        name = "+ MurlocKaraoke (3)",
        freeze = "2.87 s",
        load = "0.41 s",
        memory = "47.1 MB",
    })
    equal(screen.has("+ TrollDentist (2)"), true)
    equal(screen.has("GoblinTaxes"), true)
    equal(screen.has("      MurlocKaraoke_Songs"), false)
end)

test("a click opens a group with its addons and their questions, and another one closes it", function()
    OpenDemo()
    screen.choose("Group", "By family")
    screen.click("+ MurlocKaraoke (3)")
    equal(screen.getLine("      MurlocKaraoke").order, 2)
    equal(screen.has("Skip this addon in the check?"), true)
    equal(screen.getLine("      MurlocKaraoke_Songs").order, 4)
    screen.click("- MurlocKaraoke (3)")
    equal(screen.has("      MurlocKaraoke"), false)
end)

test("by creator every addon is in a group, and the ones without it are together", function()
    OpenDemo()
    screen.choose("Group", "By creator")
    equal(screen.getLine("+ Brasamiga (4)").freeze, "3.13 s")
    equal(screen.has("+ Doña Runa (2)"), true)
    equal(screen.has("+ No creator (3)"), true)
    equal(screen.point("+ No creator (3)")[1], "No creator")
end)

test("a group has only the addons that are seen", function()
    OpenDemo()
    screen.choose("Group", "By creator")
    screen.choose("Filter", "Red")
    equal(screen.has("+ Brasamiga (1)"), true)
    equal(screen.has("+ Doña Runa (2)"), false)
end)

test("skipping an addon does not skip the group that has its name", function()
    local ns = OpenDemo()
    screen.click("Skip")
    screen.choose("Group", "By family")
    equal(screen.getLine("+ MurlocKaraoke (3)").order, 1)
    screen.click("+ MurlocKaraoke (3)")
    equal(screen.getLine("      MurlocKaraoke (skipped)").order, 4, "after the other two of its family")
    equal(ns.Database:GetAnswer("MurlocKaraoke"), "SKIP")
end)

test("the logins of a group are the ones of its addons together, from the newest back", function()
    local history = suite.login({ history = { MurlocKaraoke = { 10, 20, 30 }, OgreMath = { 5 } } }).History
    local addons = { { name = "MurlocKaraoke" }, { name = "OgreMath" }, { name = "GnollYoga" } }
    equal(history:Join(addons), { 10, 20, 35 })
end)
