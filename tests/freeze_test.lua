local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

--- Loads the addon and brings the character into the world. Returns Freeze, and a list that gets a line at the end.
local function Enter()
    game.addons = { "!!!AddonCheckup", "GnollYoga", "OgreMath", "TrollDentist" }
    local ns, finished = suite.load(), {}
    ns.Freeze:OnFinished(function()
        finished[#finished + 1] = "finished"
    end)
    game.loadAddOn("!!!AddonCheckup", 1)
    game.fire("PLAYER_LOGIN")
    game.fire("PLAYER_ENTERING_WORLD", true, false)
    return ns.Freeze, finished
end

test("a freeze is told apart between the addons and the game", function()
    local freeze = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.frame(10)
    game.frame(5000, { GnollYoga = 3200, OgreMath = 800 })
    equal(freeze.frames, {
        {
            milliseconds = 5000,
            isBehindScreen = false,
            overall = 4000,
            addons = { GnollYoga = 3200, OgreMath = 800 },
        },
    })
end)

test("a freeze goes with the addons of its own frame, not with the ones of the frame before", function()
    local freeze = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.frame(20, { OgreMath = 15 }, 5000)
    game.frame(5000, { GnollYoga = 4900 })
    equal(#freeze.frames, 1)
    equal(freeze.frames[1].milliseconds, 5000)
    equal(freeze.frames[1].addons, { GnollYoga = 4900 })
end)

test("what the addons did while the character logged in is told, and it is behind the screen", function()
    local freeze = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.firstFrame({ GnollYoga = 256, OgreMath = 100 })
    equal(freeze.frames[1].milliseconds, 356)
    equal(freeze.frames[1].isBehindScreen, true)
end)

test("a frame that nobody notices is not written down", function()
    local freeze = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.frame(50, { GnollYoga = 45 })
    equal(freeze.frames, {})
end)

test("what the loading screen hides is told apart, also in the frame where it goes away", function()
    local freeze = Enter()
    game.frame(700, { GnollYoga = 600 })
    game.fire("LOADING_SCREEN_DISABLED")
    game.frame(300, { OgreMath = 200 })
    game.frame(400, { TrollDentist = 350 })
    local hidden = {}
    for i, frame in ipairs(freeze.frames) do
        hidden[i] = frame.isBehindScreen
    end
    equal(hidden, { true, true, false })
end)

test("it ends after three seconds without a slow frame, and only the measure of the play is left running", function()
    local _, finished = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.quiet(2000)
    game.frame(900, { GnollYoga = 850 })
    game.quiet(2990)
    equal(finished, {})
    game.quiet(10)
    equal(finished, { "finished" })
    equal(game.countBusyWidgets(), suite.ALWAYS_BUSY)
end)

test("a freeze that begins while it was quiet is not taken for the end", function()
    local freeze, finished = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.quiet(1000)
    game.frame(10, {}, 4000)
    equal(finished, {})
    game.frame(4000, { GnollYoga = 3900 })
    equal(freeze.frames[1].addons, { GnollYoga = 3900 })
end)

test("it does not end while the loading screen is there, however quiet it is", function()
    local _, finished = Enter()
    game.quiet(5000)
    equal(finished, {})
    game.fire("LOADING_SCREEN_DISABLED")
    game.quiet(2990)
    equal(finished, {})
    game.quiet(10)
    equal(finished, { "finished" })
end)

test("who always plays with slow frames is watched for thirty seconds", function()
    local freeze, finished = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    for _ = 1, 299 do
        game.frame(100)
    end
    equal(finished, {})
    game.frame(100)
    equal(finished, { "finished" })
    equal(#freeze.frames, 300)
end)

test("it ends even if the game never says that the loading screen went away", function()
    local _, finished = Enter()
    game.quiet(30000)
    equal(finished, { "finished" })
end)

test("a later loading screen, such as the one of a dungeon, measures nothing", function()
    local freeze, finished = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.quiet(3000)
    game.fire("PLAYER_ENTERING_WORLD", false, false)
    game.frame(4000, { GnollYoga = 3000 })
    equal(freeze.frames, {})
    equal(finished, { "finished" })
end)

test("without the profiler of the game nothing is measured", function()
    game.isProfilerOn = false
    local freeze = Enter()
    game.fire("LOADING_SCREEN_DISABLED")
    game.frame(5000)
    equal(freeze.frames, {})
end)
