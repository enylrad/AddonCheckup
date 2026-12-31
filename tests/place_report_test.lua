local suite = ...
local test, equal = suite.test, suite.equal

--- A freeze of 100 milliseconds. What the addons took is the sum of `addons`, unless `overall` says another thing.
local function Freeze(at, isInCombat, addons, overall)
    local sum = 0
    for _, taken in pairs(addons) do
        sum = sum + taken
    end
    return { at = at, milliseconds = 100, overall = overall or sum, isInCombat = isInCombat, addons = addons }
end

--- A minute at 50 frames per second, with a boss in its last 20 seconds, which were in combat and at 25.
local function CreatePlace()
    return {
        seconds = 60,
        frames = 2500,
        overall = 2,
        lowRate = 20,
        costs = { GnollYoga = 1.4, OgreMath = 0.4 },
        latency = { average = 40, worst = 90 },
        freezeCount = 4,
        freezes = {
            Freeze(5, false, { OgreMath = 80 }),
            Freeze(12, false, { GnollYoga = 3 }),
            Freeze(45, true, { GnollYoga = 60, OgreMath = 10 }),
            Freeze(55, true, { GnollYoga = 30 }),
        },
        combat = { seconds = 20, frames = 500, overall = 6, lowRate = 18, costs = { GnollYoga = 5, OgreMath = 0.4 } },
        fights = {
            {
                name = "Big Ogre",
                from = 50,
                to = 60,
                seconds = 10,
                frames = 250,
                overall = 7,
                costs = { GnollYoga = 6 },
            },
        },
    }
end

local function GetAddon(view, name)
    for _, addon in ipairs(view.addons) do
        if addon.name == name then
            return addon
        end
    end
end

local function GetKinds(findings)
    local kinds = {}
    for i, finding in ipairs(findings) do
        kinds[i] = finding.kind .. " " .. finding.grade
    end
    return kinds
end

test("the frame rate of a place is the average, and a place without time has none", function()
    local report = suite.load().PlaceReport
    equal(report:GetRate({ seconds = 40, frames = 3000 }), 75)
    equal(report:GetRate({ seconds = 0, frames = 0 }), 0)
end)

test("an addon is to blame for a freeze when it took a quarter of it, not for being there", function()
    local report = suite.load().PlaceReport
    local freezes = {
        Freeze(1, false, { OgreMath = 90, GnollYoga = 5 }),
        Freeze(2, false, { GnollYoga = 24 }),
        Freeze(3, false, { GnollYoga = 24, TrollDentist = 25 }),
        Freeze(4, false, { TrollDentist = 25 }),
    }
    equal(report:GetMostFrequent({ freezes = freezes }), "TrollDentist")
    equal(report:GetMostFrequent({ freezes = { freezes[2] } }), nil)
    equal(report:GetMostFrequent({ freezes = {} }), nil)
end)

test("a place has the moments that happened in it", function()
    local report = suite.load().PlaceReport
    local place = CreatePlace()
    equal(report:GetMoments(place), { "WHOLE", "COMBAT", "QUIET", 1 })
    place.combat.frames, place.fights = 0, {}
    equal(report:GetMoments(place), { "WHOLE" })
end)

test("the whole place tells its numbers, and what the addons took of each frame", function()
    local report = suite.load().PlaceReport
    local view = report:GetView(CreatePlace(), report.WHOLE)
    equal({ view.seconds, view.lowRate, view.freezeCount, view.isLeast, #view.freezes }, { 60, 20, 4, false, 4 })
    equal(math.floor(view.share * 1000 + 0.5), 83, "2500 frames of 2 milliseconds are 5 seconds of 60")
    local addon = GetAddon(view, "GnollYoga")
    equal({ addon.cost, addon.share, addon.count, addon.worst, addon.memory }, { 1.4, 0.7, 2, 60, nil })
end)

test("the combat, a boss and what is out of the combat have their own numbers", function()
    local report = suite.load().PlaceReport
    local place = CreatePlace()
    local combat, quiet, fight =
        report:GetView(place, report.COMBAT), report:GetView(place, report.QUIET), report:GetView(place, 1)
    equal({ combat.rate, combat.freezeCount, GetAddon(combat, "GnollYoga").count }, { 25, 2, 2 })
    equal({ quiet.rate, quiet.lowRate, quiet.overall, quiet.freezeCount }, { 50, nil, 1, 2 })
    equal(GetAddon(quiet, "GnollYoga").cost, 0.5)
    equal({ fight.rate, fight.freezeCount, fight.freezes[1].at }, { 25, 1, 55 })
end)

test("when only the longest freezes are kept, the ones of a moment are at least those", function()
    local report = suite.load().PlaceReport
    local place = CreatePlace()
    place.freezeCount = 70
    local whole, combat = report:GetView(place, report.WHOLE), report:GetView(place, report.COMBAT)
    equal({ whole.freezeCount, whole.isLeast, combat.freezeCount, combat.isLeast }, { 70, false, 2, true })
end)

test("it says who is to blame, the freezes of the game, the slow moments, the addons and the network", function()
    local report = suite.load().PlaceReport
    local place = CreatePlace()
    local findings = report:GetFindings(place, report:GetView(place, report.WHOLE))
    equal(GetKinds(findings), { "BLAMED POOR", "GAME FAIR", "RATE FAIR", "SHARE GOOD", "LATENCY GOOD" })
    local blamed, game = findings[1], findings[2]
    equal({ blamed.name, blamed.count, blamed.total, blamed.worst, blamed.inCombat }, { "GnollYoga", 2, 4, 60, 2 })
    equal({ game.count, game.freeze.at }, { 2, 12 })
end)

test("a place where all went well only says so", function()
    local report = suite.load().PlaceReport
    local place = CreatePlace()
    place.freezes, place.freezeCount, place.lowRate = {}, 0, 38
    equal(GetKinds(report:GetFindings(place, report:GetView(place, report.WHOLE))), { "SHARE GOOD", "LATENCY GOOD" })
end)

test("much of a frame, much memory and a slow network are noticed, and the last two only of the whole place", function()
    local report = suite.load().PlaceReport
    local place = CreatePlace()
    place.overall, place.latency.average = 5, 200
    place.combat.overall = 12
    place.memory = { before = { GnollYoga = 1000 }, after = { GnollYoga = 30000, OgreMath = 200 } }
    local whole = report:GetFindings(place, report:GetView(place, report.WHOLE))
    equal(GetKinds(whole), { "BLAMED POOR", "GAME FAIR", "RATE FAIR", "SHARE FAIR", "GROWTH FAIR", "LATENCY FAIR" })
    equal({ whole[5].name, whole[5].growth }, { "GnollYoga", 29000 })
    local combat = report:GetFindings(place, report:GetView(place, report.COMBAT))
    equal(GetKinds(combat), { "BLAMED POOR", "GAME FAIR", "SHARE FAIR" })
end)

test("a place without any addon or frame is not an error", function()
    local report = suite.load().PlaceReport
    local nothing = { seconds = 0, frames = 0, overall = 0, costs = {} }
    local place = { seconds = 0, frames = 0, overall = 0, costs = {}, freezes = {}, freezeCount = 0, fights = {} }
    place.combat = nothing
    equal(report:GetFindings(place, report:GetView(place, report.WHOLE)), {})
end)
