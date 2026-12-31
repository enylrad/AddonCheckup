local suite = ...
local test, equal = suite.test, suite.equal

local OWN = "!!!AddonCheckup"

--- A place as Play tells it, where a boss was beaten, with one freeze. `changes` are the fields that a test needs.
local function MakePlace(changes)
    local place = {
        id = 36,
        name = "The Sunken Kitchen",
        kind = "party",
        startedAt = 1767000000,
        seconds = 600,
        frames = 60000,
        overall = 1.25,
        lowRate = 45,
        costs = { GnollYoga = 0.5, OgreMath = 0.012 },
        rates = { 100, 98, 60 },
        secondsPerRate = 8,
        latency = { average = 42, worst = 120 },
        freezes = {
            {
                at = 130,
                milliseconds = 400,
                overall = 310,
                isInCombat = true,
                addons = { GnollYoga = 300, OgreMath = 10 },
            },
        },
        freezeCount = 1,
        combat = { seconds = 200, frames = 12000, overall = 2, lowRate = 40, costs = { GnollYoga = 1.5 } },
        fights = {
            {
                name = "Cook, the Terrible",
                from = 100,
                to = 220,
                isWon = true,
                seconds = 120,
                frames = 7200,
                overall = 2.5,
                lowRate = 38,
                costs = { OgreMath = 0.25 },
            },
        },
        memory = { before = { GnollYoga = 1000, OgreMath = 500 }, after = { GnollYoga = 9000, OgreMath = 500 } },
    }
    for field, value in pairs(changes or {}) do
        place[field] = value
    end
    return place
end

test("a place is read as it was written", function()
    local text = suite.load().PlaceText
    local place = MakePlace()
    equal(text.Read(text.Write(place)), place)
end)

test("what a place does not have is still missing when it is read", function()
    local text = suite.load().PlaceText
    local place = MakePlace({ fights = {}, freezes = {}, freezeCount = 0 })
    place.memory, place.latency, place.lowRate = nil, nil, nil
    place.combat = { seconds = 0, frames = 0, overall = 0, costs = {} }
    equal(text.Read(text.Write(place)), place)
end)

test("a boss that the player left is neither won nor lost", function()
    local text = suite.load().PlaceText
    local place = MakePlace()
    place.fights[1].isWon = nil
    equal(text.Read(text.Write(place)).fights[1].isWon, nil)
end)

test("of a hundred addons, the ones that freeze, take or grow the most are kept, and AddonCheckup", function()
    local text = suite.load().PlaceText
    local costs, before, after = { [OWN] = 0.005 }, {}, {}
    for i = 1, 100 do
        costs["Addon" .. i] = i / 100
        before["Addon" .. i], after["Addon" .. i] = 1000, 1000
    end
    after.Addon3 = 50000
    local place = MakePlace({ costs = costs, memory = { before = before, after = after } })
    place.freezes[1].addons = { Addon7 = 200 }
    local read = text.Read(text.Write(place))
    local count = 0
    for _ in pairs(read.costs) do
        count = count + 1
    end
    equal(count, 20)
    equal({ read.costs[OWN], read.costs.Addon3, read.costs.Addon7, read.costs.Addon100 }, { 0.005, 0.03, 0.07, 1 })
    equal(read.freezes[1].addons, { Addon7 = 200 })
    equal(read.costs.Addon50, nil)
end)

test("what cannot be read is not a place", function()
    local text = suite.load().PlaceText
    equal({ text.Read(nil), text.Read(7), text.Read("damaged"), text.Read("V\t2\nP\t36") }, {})
    equal(text.Read("V\t1\nP\t36\nA\nF\nB\nC\nR").seconds, 0)
end)
