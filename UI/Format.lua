--[[----------------------------------------------------------------------------
    SlowBoot - Format
    How the numbers are written in the language of the player.
------------------------------------------------------------------------------]]

local _, ns = ...
local L = ns.L

local MILLISECONDS_PER_SECOND = 1000
local KILOBYTES_PER_MEGABYTE = 1024

local Format = {}
ns.Format = Format

local function Number(value, decimals)
    return (("%%.%df"):format(decimals):format(value):gsub("%.", L.DECIMAL_SEPARATOR))
end

--- @param decimals number 2 for a list, where the small ones are told apart
function Format:Seconds(milliseconds, decimals)
    return L.UNIT_SECONDS:format(Number(milliseconds / MILLISECONDS_PER_SECOND, decimals or 1))
end

function Format:Milliseconds(milliseconds)
    return L.UNIT_MILLISECONDS:format(Number(milliseconds, 1))
end

function Format:Megabytes(kilobytes)
    return L.UNIT_MEGABYTES:format(Number(kilobytes / KILOBYTES_PER_MEGABYTE, 1))
end
