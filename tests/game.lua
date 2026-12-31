--[[----------------------------------------------------------------------------
    The game, as far as the addon can see it: made-up answers for its API.

    An API that is not here is nil: add it when the addon starts using it, with
    the answer that the client gives.
------------------------------------------------------------------------------]]

local game = {}

local errors = {}

--- The errors of the addon since the last time, which the game would have shown.
function game.takeErrors()
    local taken = errors
    errors = {}
    return taken
end

-- The game has none of these, so code that uses one must fail here too.
for _, name in ipairs({ "debug", "dofile", "io", "loadfile", "module", "os", "package", "require" }) do
    _G[name] = nil
end

return game
