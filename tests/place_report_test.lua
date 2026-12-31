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
