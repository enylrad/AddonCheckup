local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local MINUTE, HOUR = 60, 3600 -- seconds
local NOW = 40 * 24 * HOUR + 15 * HOUR + 30 * MINUTE -- 15:30 on February 10, 1970
local QUIET_TIME = 3000

local function Command(text)
    _G.SlashCmdList.ADDONCHECKUP(text or "")
end

--- A place as Play tells it, where the addons of `freezes` froze the game.
local function CreatePlace(name, startedAt, seconds, rate, freezes)
    local place =
        { id = 1, name = name, kind = "none", startedAt = startedAt, seconds = seconds, frames = seconds * rate }
    place.overall, place.costs, place.fights = 0, {}, {}
    place.rates, place.secondsPerRate = {}, 1
    place.combat = { seconds = 0, frames = 0, overall = 0, costs = {} }
    place.freezeCount, place.freezes = #freezes, {}
    for i, addon in ipairs(freezes) do
        place.freezes[i] = { at = i, milliseconds = 90, overall = 60, isInCombat = false, addons = { [addon] = 50 } }
    end
    return place
end

--- Logs in with these places saved, and opens the window by its tab.
local function OpenPlaces(places)
    game.now = NOW * 1000
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
    local ns = suite.login()
    game.quiet(QUIET_TIME)
    for i, place in ipairs(places) do
        _G.AddonCheckupDB.places[i] = ns.PlaceText.Write(place)
    end
    Command()
    screen.click("Playing")
    return ns
end

local function OpenThree()
    return OpenPlaces({
        CreatePlace("Kitchen", NOW - 10 * MINUTE, 372, 75, { "OgreMath", "GnollYoga", "GnollYoga" }),
        CreatePlace("Pantry", NOW - 16 * HOUR, 61, 94.4, {}),
        CreatePlace("Cellar", NOW - 40 * HOUR, 2 * HOUR + 65, 60, { "OgreMath" }),
    })
end

test("the tab of playing tells the last places, and the one of the login goes back", function()
    OpenThree()
    equal(screen.has("The game did not freeze when you logged in"), false)
    equal(screen.getLine("Kitchen"), {
        when = "Today 15:20",
        where = "Kitchen",
        length = "06:12",
        rate = "75",
        freezes = "3",
        addon = "GnollYoga",
    })
    local pantry, cellar = screen.getLine("Pantry"), screen.getLine("Cellar")
    equal({ pantry.when, pantry.rate, pantry.freezes, pantry.addon }, { "Yesterday 23:30", "94", "0", "·" })
    equal({ cellar.when, cellar.length }, { "2/8 23:30", "02:01:05" })
    screen.click("At login")
    equal({ screen.has("Kitchen"), screen.has("The game did not freeze when you logged in") }, { false, true })
end)

test("a place is deleted at the second click, and only that one", function()
    OpenThree()
    local _, row = screen.getLine("Pantry")
    row.delete.scripts.OnClick()
    equal({ screen.has("Pantry"), screen.has("Sure?") }, { true, true })
    screen.click("Sure?")
    equal({ screen.has("Kitchen"), screen.has("Pantry"), screen.has("Cellar") }, { true, false, true })
    equal({ screen.has("Sure?"), #_G.AddonCheckupDB.places }, { false, 2 })
end)

test("all the places are deleted at the second click, and it says that there is nothing", function()
    OpenThree()
    screen.click("Delete all")
    equal(#_G.AddonCheckupDB.places, 3)
    screen.click("Sure? Delete all")
    equal(_G.AddonCheckupDB.places, {})
    equal(screen.has("Nothing is saved yet. A place is saved when you leave it, if you were there for a minute."), true)
    equal(screen.has("The log takes 0 KB, and never more than 42 KB."), true)
    equal(screen.has("Delete all"), false)
end)

test("what was asked is forgotten in the other tab, or when another place is asked about", function()
    OpenThree()
    screen.click("Delete all")
    screen.click("Delete")
    equal({ screen.has("Sure? Delete all"), screen.has("Sure?") }, { false, true })
    screen.click("At login")
    screen.click("Playing")
    equal({ screen.has("Sure?"), #_G.AddonCheckupDB.places }, { false, 3 })
end)

test("a place that is saved while the list is seen goes first, and nothing is left asked", function()
    OpenThree()
    screen.click("Delete")
    for _ = 1, 61 * 20 do
        game.frame(50)
    end
    game.travel({ name = "Corridor", kind = "none", id = 7 })
    equal(screen.getLine("Azeroth").rate, "20")
    equal({ screen.has("Kitchen"), screen.has("Sure?") }, { true, false })
end)

test("the window always opens by the tab of the login", function()
    OpenThree()
    Command()
    Command()
    equal(screen.has("Kitchen"), false)
end)

test("the example has places of its own", function()
    OpenThree()
    Command("demo")
    screen.click("Playing")
    equal({ screen.has("Kitchen"), screen.has("Duckville Market") }, { false, true })
end)
