local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

local WORLD = { name = "Azeroth", kind = "none", id = 0 }
local DUNGEON = { name = "The Sunken Kitchen", kind = "party", id = 36 }
local RAID = { name = "The Great Pantry", kind = "raid", id = 409 }
local OTHER_WORLD = { name = "Outland", kind = "none", id = 530 }

--- Logs in, waits for the end of that measure and goes into the dungeon. Returns the places that are finished later.
local function EnterDungeon()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns, places = suite.login(), {}
    game.quiet(3000)
    game.travel(DUNGEON)
    ns.Play:OnPlaceFinished(function(place)
        places[#places + 1] = place
    end)
    return places
end

local function Leave(places)
    game.travel(WORLD)
    return places[1]
end

--- Lets some seconds go by, all of them at the same frame rate.
local function Play(seconds, rate, addons)
    for _ = 1, seconds * rate do
        game.frame(1000 / rate, addons)
    end
end

--- What is worked out with fractions, with a digit that a person would read.
local function Round(value)
    return math.floor(value * 1000 + 0.5) / 1000
end

test("a place is told when the player leaves it, with how it was called and how long it was", function()
    local places = EnterDungeon()
    Play(4, 50)
    equal(places, {})
    local place = Leave(places)
    equal({ place.id, place.name, place.kind }, { 36, "The Sunken Kitchen", "party" })
    equal({ Round(place.seconds), place.frames }, { 4, 200 })
    equal(#places, 1)
end)

test("each addon has what it took of a frame there, and not what it took before", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns, places = suite.login(), {}
    ns.Play:OnPlaceFinished(function(place)
        places[#places + 1] = place
    end)
    game.quiet(3000)
    Play(10, 50, { GnollYoga = 8 })
    game.travel(DUNGEON)
    Play(2, 50, { GnollYoga = 1, OgreMath = 0.5 })
    Play(2, 50, { GnollYoga = 3 })
    game.travel(WORLD)
    local dungeon = places[2]
    equal({ Round(dungeon.costs.GnollYoga), Round(dungeon.costs.OgreMath) }, { 2, 0.25 })
    equal(Round(dungeon.overall), 2.25)
end)

test("what an addon took at the login does not count in the place that comes after", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns, places = suite.login(), {}
    ns.Play:OnPlaceFinished(function(place)
        places[#places + 1] = place
    end)
    game.frame(12000, { GnollYoga = 11000 })
    game.quiet(3000)
    game.travel(DUNGEON)
    Play(10, 50, { GnollYoga = 1, OgreMath = 0.5 })
    game.travel(WORLD)
    local dungeon = places[#places]
    equal({ Round(dungeon.costs.GnollYoga), Round(dungeon.costs.OgreMath) }, { 1, 0.5 })
end)

test("after a /reload, what an addon took before it does not count", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    game.playedBefore(20000, { GnollYoga = 3, OgreMath = 0.1 })
    local ns, places = suite.login(nil, true), {}
    ns.Play:OnPlaceFinished(function(place)
        places[#places + 1] = place
    end)
    game.quiet(3000)
    Play(10, 50, { GnollYoga = 1, OgreMath = 0.5 })
    game.setCombat(true)
    Play(4, 50, { GnollYoga = 2, OgreMath = 4 })
    game.setCombat(false)
    game.travel(DUNGEON)
    Play(10, 50, { GnollYoga = 0.5, OgreMath = 0.25 })
    game.travel(WORLD)
    local world, dungeon = places[1], places[2]
    equal({ Round(world.combat.costs.GnollYoga), Round(world.combat.costs.OgreMath) }, { 2, 4 })
    equal({ Round(dungeon.costs.GnollYoga), Round(dungeon.costs.OgreMath) }, { 0.5, 0.25 })
end)

test("a loading screen inside the same place does not finish it, and is not counted", function()
    local places = EnterDungeon()
    Play(2, 50, { GnollYoga = 2 })
    game.travel(DUNGEON)
    Play(2, 50, { GnollYoga = 4 })
    equal(places, {})
    local place = Leave(places)
    equal({ Round(place.seconds), place.frames, place.freezeCount }, { 4, 200, 0 })
    equal(Round(place.costs.GnollYoga), 3)
end)

test("a freeze has when it was, how long, and who did it", function()
    local places = EnterDungeon()
    Play(2, 50)
    game.frame(400, { GnollYoga = 300, OgreMath = 0.9 })
    local place = Leave(places)
    equal(place.freezeCount, 1)
    local freeze = place.freezes[1]
    equal({ Round(freeze.at), Round(freeze.milliseconds), freeze.overall }, { 2, 400, 300.9 })
    equal(freeze.addons, { GnollYoga = 300 })
end)

test("where every frame is slow, there is a freeze only when one is much longer", function()
    local places = EnterDungeon()
    Play(5, 10)
    game.travel(WORLD)
    Play(5, 10)
    game.frame(190)
    game.frame(250)
    game.travel(DUNGEON)
    local place = places[2]
    equal(place.freezeCount, 1)
    equal(Round(place.freezes[1].milliseconds), 250)
end)

test("when the frames become slow all at once, only the first ones are freezes", function()
    local places = EnterDungeon()
    Play(5, 100)
    Play(5, 16)
    equal(Leave(places).freezeCount, 3)
end)

test("only the thirty longest freezes are kept, in order, and all of them are counted", function()
    local places = EnterDungeon()
    for i = 1, 35 do
        Play(1, 50)
        game.frame(100 + i)
    end
    Play(1, 50)
    game.frame(60)
    local place = Leave(places)
    equal({ #place.freezes, place.freezeCount }, { 30, 36 })
    equal({ Round(place.freezes[1].milliseconds), Round(place.freezes[30].milliseconds) }, { 106, 135 })
end)

test("the low rate is the one of the worst seconds, not the average", function()
    local places = EnterDungeon()
    Play(57, 100)
    Play(3, 20)
    local place = Leave(places)
    equal(place.lowRate, 20)
    equal(#place.rates, 60)
end)

test("the line of the frame rate never has more than 120 points, however long the place is", function()
    local places = EnterDungeon()
    Play(120, 25)
    Play(120, 50)
    local place = Leave(places)
    equal({ #place.rates, place.secondsPerRate }, { 60, 4 })
    equal({ Round(place.rates[1]), Round(place.rates[60]) }, { 25, 50 })
end)

test("the latency has its average and the worst one", function()
    local places = EnterDungeon()
    Play(3, 50)
    game.latency = 200
    Play(1, 50)
    local latency = Leave(places).latency
    equal({ latency.average, latency.worst }, { 80, 200 })
end)

test("all the combats of a place are added up apart from the rest", function()
    local places = EnterDungeon()
    Play(2, 50, { GnollYoga = 1 })
    for _ = 1, 2 do
        game.setCombat(true)
        Play(2, 25, { GnollYoga = 5 })
        game.setCombat(false)
        Play(1, 50, { GnollYoga = 1 })
    end
    local combat = Leave(places).combat
    equal({ Round(combat.seconds), combat.frames, combat.lowRate }, { 4, 100, 25 })
    equal(Round(combat.costs.GnollYoga), 5)
end)

test("a place without a combat has nothing in it", function()
    local places = EnterDungeon()
    Play(2, 50, { GnollYoga = 1 })
    local combat = Leave(places).combat
    equal({ combat.seconds, combat.frames, combat.overall, combat.costs }, { 0, 0, 0, {} })
end)

test("a combat that goes on after a loading screen is still counted", function()
    local places = EnterDungeon()
    game.setCombat(true)
    Play(1, 50, { GnollYoga = 2 })
    game.travel(DUNGEON)
    Play(1, 50, { GnollYoga = 4 })
    local combat = Leave(places).combat
    equal({ Round(combat.seconds), Round(combat.costs.GnollYoga) }, { 2, 3 })
end)

test("a freeze tells whether it was in combat", function()
    local places = EnterDungeon()
    Play(1, 50)
    game.frame(400)
    game.setCombat(true)
    Play(1, 50)
    game.frame(500)
    local freezes = Leave(places).freezes
    equal({ freezes[1].isInCombat, freezes[2].isInCombat }, { false, true })
end)

test("each boss has its own numbers, when it was and whether it was won", function()
    local places = EnterDungeon()
    Play(3, 50, { GnollYoga = 1 })
    game.startBoss("The Cook")
    Play(2, 50, { GnollYoga = 4 })
    game.endBoss("The Cook", false)
    Play(1, 50)
    game.startBoss("The Cook")
    Play(2, 25, { OgreMath = 2 })
    game.endBoss("The Cook", true)
    local fights = Leave(places).fights
    equal(#fights, 2)
    equal({ fights[1].name, Round(fights[1].from), Round(fights[1].to), fights[1].isWon }, { "The Cook", 3, 5, false })
    equal({ fights[1].costs, fights[1].lowRate }, { { GnollYoga = 4 }, 50 })
    equal({ Round(fights[2].from), Round(fights[2].to), fights[2].isWon }, { 6, 8, true })
    equal({ fights[2].costs, fights[2].lowRate }, { { OgreMath = 2 }, 25 })
end)

test("a boss that the group beats while the player comes back is won", function()
    local places = EnterDungeon()
    game.startBoss("The Cook")
    Play(2, 50)
    game.travel(DUNGEON)
    Play(1, 50)
    game.endBoss("The Cook", true)
    local fights = Leave(places).fights
    equal(#fights, 1)
    equal({ Round(fights[1].seconds), fights[1].isWon }, { 3, true })
end)

test("a boss that the player leaves is neither won nor lost", function()
    local places = EnterDungeon()
    game.startBoss("The Cook")
    Play(2, 50)
    local fights = Leave(places).fights
    equal({ #fights, fights[1].isWon }, { 1, nil })
    game.endBoss("The Cook", true)
    Play(1, 50)
    game.travel(DUNGEON)
    equal(places[2].fights, {})
end)

test("only the last twenty bosses are kept", function()
    local places = EnterDungeon()
    for i = 1, 22 do
        game.startBoss("Cook " .. i)
        Play(1, 20)
        game.endBoss("Cook " .. i, false)
    end
    local fights = Leave(places).fights
    equal({ #fights, fights[1].name, fights[20].name }, { 20, "Cook 3", "Cook 22" })
end)

test("the memory of a dungeon is the one when the player came in and when they left", function()
    game.memory = { GnollYoga = 1000, OgreMath = 500 }
    local places = EnterDungeon()
    Play(1, 50)
    game.memory = { GnollYoga = 5000, OgreMath = 400 }
    equal(Leave(places).memory, {
        before = { GnollYoga = 1000, OgreMath = 500 },
        after = { GnollYoga = 5000, OgreMath = 400 },
    })
end)

test("the memory is counted only when entering and leaving a dungeon or a raid, once each time", function()
    local places = EnterDungeon()
    equal(game.memoryCounts, 2, "one more than the one of the login")
    Play(1, 50)
    game.travel(DUNGEON)
    equal(game.memoryCounts, 2)
    game.travel(RAID)
    equal(game.memoryCounts, 3)
    Play(1, 50)
    game.travel(WORLD)
    equal(game.memoryCounts, 4)
    Play(1, 50)
    game.travel(OTHER_WORLD)
    equal(game.memoryCounts, 4)
    equal(places[3].memory, nil)
end)

test("who logs in inside a dungeon has no memory to compare, so it is not counted", function()
    game.addons = { "!!!AddonCheckup", "GnollYoga" }
    game.place = DUNGEON
    local ns, places = suite.login(), {}
    ns.Play:OnPlaceFinished(function(place)
        places[#places + 1] = place
    end)
    game.quiet(4000)
    game.travel(WORLD)
    equal({ places[1].name, places[1].memory, game.memoryCounts }, { "The Sunken Kitchen", nil, 1 })
end)

test("the place where the player logs out is told too", function()
    local places = EnterDungeon()
    game.startBoss("The Cook")
    Play(2, 50, { GnollYoga = 2 })
    game.fire("PLAYER_LEAVING_WORLD")
    game.fire("PLAYER_LOGOUT")
    equal({ #places, #places[1].fights, places[1].memory }, { 1, 1, nil })
    equal(Round(places[1].costs.GnollYoga), 2)
end)

test("a place that is over before the first frame is not told", function()
    local places = EnterDungeon()
    game.travel(WORLD)
    equal(places, {})
end)

test("without the profiler of the game nothing is measured or left running", function()
    game.isProfilerOn = false
    local places = EnterDungeon()
    Play(2, 50)
    game.travel(WORLD)
    equal(places, {})
    equal(game.countBusyWidgets(), 0)
end)

--- Logs in, waits for the end of that measure and lets some time go by with an addon that takes a lot.
local function LogInAndPlay(isPlayMeasured)
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath" }
    local ns = suite.login({ isPlayMeasured = isPlayMeasured })
    game.quiet(3000)
    Play(200, 50, { GnollYoga = 5 })
    return ns.Play
end

test("the place where the player is can be read while it goes on, and that changes nothing of it", function()
    local places = EnterDungeon()
    local current = suite.namespace.Play:GetCurrent()
    equal(current, nil, "nothing was measured yet")
    game.setCombat(true)
    Play(2, 50, { GnollYoga = 2 })
    game.frame(200, { GnollYoga = 100 })
    current = suite.namespace.Play:GetCurrent()
    equal({ current.name, current.frames, current.freezeCount, #current.freezes }, { "The Sunken Kitchen", 101, 1, 1 })
    equal(Round(current.costs.GnollYoga), Round((2 * 100 + 100) / 101))
    equal(Round(current.combat.costs.GnollYoga), Round((2 * 100 + 100) / 101))
    game.setCombat(false)
    game.frame(200)
    equal(#current.freezes, 1, "what was read does not change")
    Play(2, 50, { GnollYoga = 1 })
    local place = Leave(places)
    equal({ place.frames, place.combat.frames }, { 202, 101 })
    equal(Round(place.costs.GnollYoga), Round((2 * 100 + 100 + 100) / 202))
end)

test("turned off, nothing is left running and no place is told", function()
    local play = LogInAndPlay(false)
    equal({ play:IsOn(), game.countBusyWidgets() }, { false, 0 })
    equal({ play:GetCurrent(), play:Stop() }, {})
end)

test("it can be started and stopped, and only what is between them counts", function()
    local play = LogInAndPlay(false)
    play:Start()
    equal(play:IsOn(), true)
    Play(20, 50, { GnollYoga = 1, OgreMath = 0.5 })
    local place = play:Stop()
    equal({ place.name, Round(place.seconds), Round(place.overall) }, { "Azeroth", 19.98, 1.5 })
    equal({ Round(place.costs.GnollYoga), Round(place.costs.OgreMath) }, { 1, 0.5 })
    equal({ play:IsOn(), game.countBusyWidgets() }, { false, 0 })
end)
