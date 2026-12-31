local suite = ...
local test, equal = suite.test, suite.equal

test("the first time it warns, and nobody has answered", function()
    local database = suite.login().Database
    equal(database:IsWarningOn(), true)
    equal(database:GetAnswer("Attune"), nil)
end)

test("what the player chose is still there the next time", function()
    local database = suite.login().Database
    database:SetWarningOn(false)
    database:SetAnswer("Attune", database.SKIP)
    equal(_G.SlowBootDB, { schema = 1, isWarningOn = false, answers = { Attune = "SKIP" }, history = {} })
    local later = suite.login(_G.SlowBootDB).Database
    equal(later:IsWarningOn(), false)
    equal(later:GetAnswer("Attune"), later.SKIP)
end)

test("damaged data is not an error", function()
    equal(suite.login("damaged").Database:IsWarningOn(), true)
    equal(suite.login({ answers = 7 }).Database:GetAnswer("Attune"), nil)
end)
