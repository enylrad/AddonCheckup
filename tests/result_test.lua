local suite = ...
local test, equal, game, screen = suite.test, suite.equal, suite.game, suite.screen

local QUIET_TIME = 3000

--- Six minutes with two bosses, where GnollYoga froze the game in the first one and the game by itself before it.
local function CreatePlace()
    local function Freeze(at, milliseconds, overall, isInCombat, addons)
        return { at = at, milliseconds = milliseconds, overall = overall, isInCombat = isInCombat, addons = addons }
    end
    local function Fight(name, from, to)
        return { name = name, from = from, to = to, seconds = to - from, frames = 3000, overall = 3, costs = {} }
    end
    return {
        id = 1,
        name = "Kitchen",
        kind = "party",
        startedAt = 0,
        seconds = 360,
        frames = 27000,
        overall = 1.6,
        lowRate = 34,
        costs = { GnollYoga = 0.72, OgreMath = 0.2 },
        latency = { average = 46, worst = 120 },
        rates = { 80, 82, 60, 58 },
        secondsPerRate = 90,
        freezeCount = 3,
        freezes = {
            Freeze(20, 200, 10, false, { OgreMath = 8 }),
            Freeze(84, 300, 255, true, { GnollYoga = 225, OgreMath = 20 }),
            Freeze(90, 230, 150, true, { GnollYoga = 140 }),
        },
        combat = { seconds = 100, frames = 6000, overall = 3, lowRate = 30, costs = { GnollYoga = 2 } },
        fights = { Fight("Big Ogre", 60, 110), Fight("Old Troll", 200, 250) },
        memory = { before = { TrollDentist = 1024 }, after = { TrollDentist = 26624 } },
    }
end

--- Logs in, and opens this place from the list.
local function OpenPlace(place)
    game.now = 100000000
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns = suite.login()
    game.quiet(QUIET_TIME)
    _G.AddonCheckupDB.places[1] = ns.PlaceText.Write(place)
    _G.SlashCmdList.ADDONCHECKUP("")
    screen.click("Playing")
    screen.click(place.name)
    return ns
end

local function HasAll(texts)
    for _, text in ipairs(texts) do
        equal(screen.has(text), true, text)
    end
end

test("a click on a place tells its numbers and what happened, and there is a way back", function()
    OpenPlace(CreatePlace())
    HasAll({ "Kitchen, 06:00", "75", "34", "3", "12%", "46 ms" })
    HasAll({
        "GnollYoga had a part in 2 of the 3 freezes",
        "The worst, of 0.23 s. All of them in combat.",
        "The game itself made 1 of the 3 freezes",
        "In the worst moments you had 34 FPS",
        "On average they were 75.",
        "Your addons take 12% of each frame",
        "The most, GnollYoga: 0.72 ms of 1.60 ms.",
        "TrollDentist grew 25.0 MB",
        "The network was fine: 46 ms",
        "The worst moment was 120 ms.",
    })
    screen.click("Back")
    equal({ screen.has("Kitchen, 06:00"), screen.has("Kitchen") }, { false, true })
end)

test("each moment has its own numbers, and what is not known of it is not told", function()
    OpenPlace(CreatePlace())
    local names = {}
    for i, line in ipairs(screen.openMenu("The whole place")) do
        names[i] = line.text
    end
    local expected = { "The whole place", "In combat", "Out of combat", "Big Ogre (01:00)", "Old Troll (03:20)" }
    equal(names, expected)
    screen.choose("The whole place", "In combat")
    HasAll({ "60", "30", "2", "18%", "·", "GnollYoga had a part in 2 of the 2 freezes", "The worst, of 0.23 s." })
    equal({ screen.has("The network was fine: 46 ms"), screen.has("TrollDentist grew 25.0 MB") }, { false, false })
    screen.choose("In combat", "Old Troll")
    HasAll({ "0", "18%" })
end)

test("a freeze tells who took each part of it, and there is a way back", function()
    OpenPlace(CreatePlace())
    screen.clickFreeze(20)
    HasAll({ "At 00:20 the game stopped for 0.20 s", "Out of combat" })
    HasAll({ "The game itself", "190 ms", "OgreMath", "8 ms", "Other addons", "2 ms" })
    equal(screen.has("The network was fine: 46 ms"), false)
    screen.click("Back")
    equal({ screen.has("The network was fine: 46 ms"), screen.has("190 ms") }, { true, false })
end)

test("when there were more freezes than the ones kept, it says that they are the longest", function()
    local place = CreatePlace()
    place.freezeCount = 70
    OpenPlace(place)
    HasAll({ "70", "GnollYoga had a part in 2 of the 3 longest freezes" })
    screen.choose("The whole place", "In combat")
    HasAll({ "2+", "GnollYoga had a part in 2 of the 2 longest freezes" })
end)

test("with only one freeze it says so", function()
    local place = CreatePlace()
    place.freezes, place.freezeCount = { place.freezes[2] }, 1
    OpenPlace(place)
    HasAll({ "GnollYoga had a part in the only freeze" })
end)

test("a place without anything has nothing to tell", function()
    local place = CreatePlace()
    place.freezes, place.freezeCount, place.costs, place.lowRate, place.latency = {}, 0, {}, nil, nil
    place.memory, place.name = nil, "Pantry"
    OpenPlace(place)
    HasAll({ "Pantry, 06:00", "There is nothing to tell of this moment." })
end)

test("a freeze is closed with another click on its mark, and the others open theirs", function()
    OpenPlace(CreatePlace())
    screen.clickFreeze(20)
    screen.clickFreeze(84)
    HasAll({ "At 01:24 the game stopped for 0.30 s", "225 ms", "20 ms", "10 ms", "45 ms", "In combat" })
    screen.clickFreeze(84)
    equal(screen.has("The network was fine: 46 ms"), true)
end)

test("a click on a boss of the line of time tells only its fight, and another one the whole place", function()
    OpenPlace(CreatePlace())
    screen.click("Old Troll")
    HasAll({ "Old Troll (03:20)" })
    screen.click("Old Troll")
    HasAll({ "The whole place" })
end)

test("the addons of the place are in a list that can be ordered", function()
    OpenPlace(CreatePlace())
    screen.click("Addon by addon")
    local yoga = screen.getLine("GnollYoga")
    equal(yoga, {
        order = 1,
        name = "GnollYoga",
        cost = "0.72 ms",
        share = "45%",
        count = "2",
        worst = "0.23 s",
        growth = "·",
    })
    equal(screen.getLine("OgreMath").count, "·", "it was there, and it was not to blame")
    equal(screen.getLine("OgreMath").order, 2)
    screen.click("Memory")
    equal(screen.getLine("TrollDentist").order, 1)
    screen.click("Addon")
    equal(screen.getLine("TrollDentist").order, 3)
    screen.click("Addon")
    equal(screen.getLine("TrollDentist").order, 1, "clicked again, the order is turned around")
    screen.click("Freezes")
    equal(screen.getLine("GnollYoga").order, 1, "another column starts with the most")
    screen.click("What happened")
    equal({ screen.has("OgreMath"), screen.has("The network was fine: 46 ms") }, { false, true })
end)

test("an addon is searched by its name, also for the report", function()
    OpenPlace(CreatePlace())
    equal(screen.has("Search addon"), false)
    screen.click("Addon by addon")
    screen.write("Search addon", "YOGA")
    equal({ screen.has("GnollYoga"), screen.has("OgreMath") }, { true, false })
    screen.click("Copy report")
    equal(screen.selected:find("OgreMath", 1, true), nil)
    screen.write("Search addon", "nobody")
    equal(
        { screen.has("No addon matches the filter."), screen.has("GnollYoga"), screen.has("Close") },
        { true, false, false }
    )
    screen.click("Back")
    screen.click("Kitchen")
    screen.click("Addon by addon")
    equal(screen.has("OgreMath"), true, "another place starts with all of them")
end)

test("what an addon grew is beside its memory", function()
    OpenPlace(CreatePlace())
    screen.click("Addon by addon")
    equal(screen.getLine("TrollDentist").growth:gsub("|c%x%x%x%x%x%x%x%x", ""), "26.0 MB +25|r")
end)

test("to see more of an addon opens the list, ordered by what was told of it", function()
    OpenPlace(CreatePlace())
    screen.click("See")
    equal(screen.getLine("GnollYoga").order, 1)
    equal(screen.has("The network was fine: 46 ms"), false)
end)

test("the report of a place has what happened and what each addon took", function()
    local place = CreatePlace()
    place.memory, place.latency, place.lowRate, place.freezes = nil, nil, nil, { place.freezes[2] }
    place.freezeCount = 1
    OpenPlace(place)
    screen.click("Copy report")
    equal(
        screen.selected,
        table.concat({
            "AddonCheckup · Kitchen, 06:00 · The whole place",
            "GnollYoga had a part in the only freeze. The worst, of 0.23 s. All of them in combat.",
            "Your addons take 12% of each frame. The most, GnollYoga: 0.72 ms of 1.60 ms.",
            "",
            "Per frame · Part · Freezes · The worst · Addon",
            "0.72 ms · 45% · 1 · 0.23 s · GnollYoga",
            "0.20 ms · 12% · 0 · 0.00 s · OgreMath",
        }, "\n")
    )
    screen.click("Close")
    screen.click("Addon by addon")
    equal(screen.has("Close"), false)
end)

test("another tab closes the place, and the list is there again", function()
    OpenPlace(CreatePlace())
    screen.click("At login")
    equal(screen.has("Kitchen, 06:00"), false)
    screen.click("Playing")
    equal({ screen.has("Kitchen, 06:00"), screen.has("Kitchen") }, { false, true })
end)
