local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

local OWN = "!!!AddonCheckup"

local lastId = 0

--- Logs in, and waits for the end of that measure.
local function Start(saved, addons)
    game.addons = addons or { OWN, "GnollYoga", "OgreMath" }
    local ns = suite.login(saved)
    game.quiet(3000)
    return ns
end

--- Plays in a place that is only this one, for so many seconds.
local function PlayIn(name, seconds, addons)
    local FRAMES_PER_SECOND = 20
    lastId = lastId + 1
    game.travel({ name = name, kind = "none", id = lastId })
    for _ = 1, seconds * FRAMES_PER_SECOND do
        game.frame(1000 / FRAMES_PER_SECOND, addons)
    end
end

local function GetNames(log)
    local names = {}
    for i, place in ipairs(log:GetPlaces()) do
        names[i] = place.name
    end
    return names
end

test("the places are saved when the player leaves them, the last one first, and are there the next time", function()
    local ns = Start()
    PlayIn("Kitchen", 61, { GnollYoga = 2 })
    PlayIn("Pantry", 90)
    equal(GetNames(ns.Log), { "Kitchen" })
    game.fire("PLAYER_LEAVING_WORLD")
    game.fire("PLAYER_LOGOUT")
    game.restart()
    local log = Start(_G.AddonCheckupDB).Log
    equal(GetNames(log), { "Pantry", "Kitchen" })
    equal(log:GetPlaces()[2].costs, { GnollYoga = 2 })
end)

test("a place of less than a minute is not saved", function()
    local ns = Start()
    PlayIn("Corridor", 50)
    PlayIn("Kitchen", 1)
    equal(GetNames(ns.Log), {})
end)

test("only the last ten places are kept", function()
    local ns = Start()
    for i = 1, 13 do
        PlayIn("Kitchen " .. i, 61)
    end
    local names = GetNames(ns.Log)
    equal({ #names, names[1], names[10] }, { 10, "Kitchen 12", "Kitchen 3" })
end)

test("one place can be deleted, and all of them", function()
    local ns = Start()
    for _, name in ipairs({ "Kitchen", "Pantry", "Cellar", "Corridor" }) do
        PlayIn(name, 61)
    end
    ns.Log:Delete(2)
    equal(GetNames(ns.Log), { "Cellar", "Kitchen" })
    ns.Log:Clear()
    equal({ GetNames(ns.Log), ns.Log:GetSize(), _G.AddonCheckupDB.places }, { {}, 0, {} })
end)

test("a saved place that is damaged is taken out, and the others stay", function()
    local ns = Start()
    PlayIn("Kitchen", 61)
    PlayIn("Pantry", 1)
    table.insert(_G.AddonCheckupDB.places, 1, "damaged")
    equal(GetNames(ns.Log), { "Kitchen" })
    equal(#_G.AddonCheckupDB.places, 1)
end)

test("the log never passes its limit, however much happens in each place", function()
    local FRAME, FREEZE = 50, 400
    local addons, small, big = { OWN }, {}, {}
    for i = 1, 25 do
        local name = "AnAddonWithAVeryLongName_Module" .. i
        addons[#addons + 1] = name
        small[name], big[name] = 0.123 + i / 1000, 10.5 + i
        game.memory[name] = 100000 + i
    end
    local ns = Start(nil, addons)
    for place = 1, 12 do
        game.travel({ name = "The Sunken Kitchen of the Ogres", kind = "raid", id = place })
        for boss = 1, 20 do
            game.startBoss("The Great Cook of the Sunken Kitchen " .. boss)
            for _ = 1, 6 * 20 do
                game.frame(FRAME, small)
            end
            game.frame(FREEZE, big)
            game.frame(FREEZE, big)
            game.endBoss("", false)
        end
        local size = ns.Log:GetSize()
        equal(size <= ns.Log.MAX_SIZE, true, "size " .. size)
    end
    local places = ns.Log:GetPlaces()
    equal(#places[1].fights, 20)
    equal(#places[1].freezes, 30)
    equal(#places >= 6, true, "places " .. #places)
end)
