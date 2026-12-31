--[[----------------------------------------------------------------------------
    SlowBoot - Format
    How the numbers are written in the language of the player.
------------------------------------------------------------------------------]]

local _, ns = ...
local L = ns.L

local MILLISECONDS_PER_SECOND = 1000

local Format = {}
ns.Format = Format

local function Number(value)
    return (("%.1f"):format(value):gsub("%.", L.DECIMAL_SEPARATOR))
end

function Format:Seconds(milliseconds)
    return L.UNIT_SECONDS:format(Number(milliseconds / MILLISECONDS_PER_SECOND))
end

function Format:Milliseconds(milliseconds)
    return L.UNIT_MILLISECONDS:format(Number(milliseconds))
end
