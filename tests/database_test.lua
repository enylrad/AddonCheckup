local suite = ...
local test, equal = suite.test, suite.equal

test("the first time it warns, and nobody has answered", function()
    local database = suite.login().Database
    equal(database:IsWarningOn(), true)
    equal(database:GetAnswer("GnollYoga"), nil)
end)

test("what the player chose is still there the next time", function()
    local database = suite.login().Database
    database:SetWarningOn(false)
    database:SetAnswer("GnollYoga", database.SKIP)
    equal(_G.AddonCheckupDB, {
        schema = 1,
        isWarningOn = false,
        isPlayMeasured = true,
        answers = { GnollYoga = "SKIP" },
        history = {},
        places = {},
    })
    local later = suite.login(_G.AddonCheckupDB).Database
    equal(later:IsWarningOn(), false)
    equal(later:GetAnswer("GnollYoga"), later.SKIP)
end)

test("damaged data is not an error", function()
    equal(suite.login("damaged").Database:IsWarningOn(), true)
    equal(suite.login({ answers = 7 }).Database:GetAnswer("GnollYoga"), nil)
end)
