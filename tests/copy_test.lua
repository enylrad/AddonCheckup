local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000

--- Logs in without other addons, and opens the example.
local function OpenDemo()
    game.addons = { "!!!AddonCheckup" }
    suite.login()
    game.quiet(QUIET_TIME)
    _G.SlashCmdList.ADDONCHECKUP("demo")
end

test("the report has what the list shows, selected to be copied and without colors", function()
    OpenDemo()
    screen.write("Search addon or creator", "murloc")
    screen.choose("Filter", "Orange")
    screen.click("Copy report")
    equal(
        screen.selected,
        table.concat({
            "AddonCheckup · The game was frozen for 5.2 s when you logged in",
            "2 of your 12 addons use 15.7 MB of memory and make your login 0.8 s longer",
            "",
            "Freeze · Load · Memory · Score · Addon",
            "0.54 s · 0.10 s · 14.2 MB · 61 · MurlocKaraoke_Songs",
            "0.12 s · 0.02 s · 1.5 MB · 87 · MurlocKaraoke_Lights",
        }, "\n")
    )
end)

test("the report closes with its button, and with the window", function()
    OpenDemo()
    screen.click("Copy report")
    screen.click("Close")
    equal(screen.has("Close"), false)
    screen.click("Copy report")
    _G.SlashCmdList.ADDONCHECKUP("demo")
    _G.SlashCmdList.ADDONCHECKUP("demo")
    equal(screen.has("Close"), false)
end)

test("the report closes when the list changes, since it would tell what is not there any more", function()
    OpenDemo()
    screen.click("Copy report")
    screen.write("Search addon or creator", "murloc")
    equal(screen.has("Close"), false)
end)
