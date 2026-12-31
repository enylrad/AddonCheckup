local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

local WORLD = { name = "Azeroth", kind = "none", id = 0 }
local DUNGEON = { name = "The Sunken Kitchen", kind = "party", id = 36 }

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
