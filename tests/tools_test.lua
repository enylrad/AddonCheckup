local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000
local SEARCH = "Search addon or creator"

--- Logs in without other addons, and opens the example.
local function OpenDemo()
    game.addons = { "!!!AddonCheckup" }
    local ns = suite.login()
    game.quiet(QUIET_TIME)
    _G.SlashCmdList.ADDONCHECKUP("demo")
    return ns
end

test(
    "without a filter it says what all the addons use, how much they delay the login and what AddonCheckup took",
    function()
        OpenDemo()
        equal(
            screen.has("Your 12 addons use 103.2 MB of memory and make your login 5.0 s longer. AddonCheckup: 0.0 ms"),
            true
        )
    end
)

test("searching leaves the addons that match, and says what they add up to", function()
    OpenDemo()
    screen.write(SEARCH, "karaoke")
    equal(screen.has("GoblinTaxes"), false)
    equal(screen.getLine("MurlocKaraoke_Songs").order, 3, "after the first one and its question")
    equal(screen.has("3 of your 12 addons use 47.1 MB of memory and make your login 3.3 s longer"), true)
    equal(screen.has("MurlocKaraoke 2.2 s"), true, "the bar is still the one of the whole login")
end)

test("the menu has the scores, the creators with their numbers and what can be hidden", function()
    OpenDemo()
    local texts = {}
    for i, line in ipairs(screen.openMenu("Filter")) do
        texts[i] = type(line) == "table" and line.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") or line
    end
    equal(texts, {
        "Score",
        "Red: more than a second",
        "Orange: it is noticed",
        "Green: hardly noticed",
        "Creator",
        "Brasamiga  4 · 3.1 s",
        "Doña Runa  2 · 0.6 s",
        "Tuercas  3 · 0.2 s",
        "No creator  3 · 0.1 s",
        "Hide",
        "The ones that do not freeze",
        "The skipped ones",
    })
end)

test("the button counts what is chosen, and its cross clears it with the search", function()
    OpenDemo()
    screen.choose("Filter", "Tuercas")
    screen.choose("Filter (1)", "The skipped ones")
    equal(screen.has("YetiHairdryer (skipped)"), false)
    equal(screen.has("KoboldCandles"), true)
    equal(screen.has("GoblinTaxes"), false)
    screen.write(SEARCH, "ogre")
    equal(screen.has("KoboldCandles"), false)
    screen.reset("Filter (2)")
    equal(screen.has("Filter"), true)
    equal(screen.has("GoblinTaxes"), true)
end)

test("if no addon matches it says so, and the filter can be cleared there", function()
    OpenDemo()
    equal(screen.has("Clear filters"), false)
    screen.write(SEARCH, "nobody")
    equal(screen.has("No addon matches the filter."), true)
    screen.click("Clear filters")
    equal(screen.has("No addon matches the filter."), false)
    equal(screen.has("GoblinTaxes"), true)
end)

test("each time that the window opens every addon is there", function()
    OpenDemo()
    screen.choose("Filter", "Tuercas")
    _G.SlashCmdList.ADDONCHECKUP("demo")
    _G.SlashCmdList.ADDONCHECKUP("demo")
    equal(screen.has("GoblinTaxes"), true)
    equal(screen.has("Filter"), true)
end)

test("pointing at an addon tells its creator, if it says so", function()
    OpenDemo()
    equal(screen.point("GoblinTaxes")[2], "Creator: Doña Runa")
    equal(screen.point("TrollDentist")[2], "Its longest freeze: 0.07 s")
end)

test("a long name is cut by letters, and not by bytes", function()
    local format = suite.load().Format
    equal(format:Shorten("Doña", 3), "Doñ...")
    equal(format:Shorten("Doña", 4), "Doña")
end)
