--[[----------------------------------------------------------------------------
    AddonCheckup - Clock
    How long each addon takes to load.

    This is the first file of the first addon, so its frame hears each
    ADDON_LOADED before any other one. The game loads one addon after another
    without a pause: what goes by between two of those events is the second one.

    What an addon does when it hears its own ADDON_LOADED comes after this frame
    heard it, so it is counted in the next one. It is little: a tenth of a second
    among a hundred addons.
------------------------------------------------------------------------------]]

local _, ns = ...

local MILLISECONDS_PER_SECOND = 1000

-- The game loads some of its own addons last, once the server answers. What goes by until then is not theirs.
local BLIZZARD_PREFIX = "^Blizzard_"

local Clock = {
    loads = {}, -- { name, milliseconds } of each addon of the player, in the order they loaded
}
ns.Clock = Clock

--- Milliseconds since some moment before the game was opened. Unlike debugprofilestop, no other addon can restart it.
--- @return number
function Clock:Now()
    return GetTimePreciseSec() * MILLISECONDS_PER_SECOND
end

local lastLoadedAt = Clock:Now()

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then
        -- From here on the addons that load do it on demand, with pauses between them.
        frame:UnregisterAllEvents()
        return
    end
    local now = Clock:Now()
    if not name:find(BLIZZARD_PREFIX) then
        Clock.loads[#Clock.loads + 1] = { name = name, milliseconds = now - lastLoadedAt }
    end
    lastLoadedAt = now
end)
