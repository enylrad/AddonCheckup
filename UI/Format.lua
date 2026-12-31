--[[----------------------------------------------------------------------------
    AddonCheckup - Format
    How the numbers are written in the language of the player.
------------------------------------------------------------------------------]]

local _, ns = ...
local L = ns.L

local MILLISECONDS_PER_SECOND = 1000
local KILOBYTES_PER_MEGABYTE = 1024
local PERCENT = 100
local HOUR = "%H:%M"
local COLOR_CODE = "|cff%02x%02x%02x%s|r"
local MAX_BYTE = 255
local LETTER = "[%z\1-\127\194-\244][\128-\191]*" -- one, which in UTF-8 can take several bytes
local CUT = "..."

local Format = {}
ns.Format = Format

local function Number(value, decimals)
    return (("%%.%df"):format(decimals):format(value):gsub("%.", L.DECIMAL_SEPARATOR))
end

--- @param decimals number 2 for a list, where the small ones are told apart
function Format:Seconds(milliseconds, decimals)
    return L.UNIT_SECONDS:format(Number(milliseconds / MILLISECONDS_PER_SECOND, decimals or 1))
end

--- @param decimals number|nil 1 if it is not given
function Format:Milliseconds(milliseconds, decimals)
    return L.UNIT_MILLISECONDS:format(Number(milliseconds, decimals or 1))
end

function Format:Megabytes(kilobytes)
    return L.UNIT_MEGABYTES:format(Number(kilobytes / KILOBYTES_PER_MEGABYTE, 1))
end

--- What the memory of an addon grew, in megabytes, for beside the memory that has them written.
function Format:Growth(kilobytes)
    return "+" .. self:Whole(kilobytes / KILOBYTES_PER_MEGABYTE)
end

function Format:Kilobytes(kilobytes)
    return L.UNIT_KILOBYTES:format(self:Whole(kilobytes))
end

--- @param part number from 0 to 1
function Format:Percent(part)
    return L.UNIT_PERCENT:format(self:Whole(part * PERCENT))
end

--- A number without decimals.
function Format:Whole(value)
    return Number(value, 0)
end

--- The day and the hour of a time of the game, with today and yesterday by their names.
function Format:Moment(moment)
    local now, day = date("*t"), date("*t", moment)
    local hour = date(HOUR, moment)
    if moment >= time({ year = now.year, month = now.month, day = now.day, hour = 0 }) then
        return L.DAY_TODAY:format(hour)
    elseif moment >= time({ year = now.year, month = now.month, day = now.day - 1, hour = 0 }) then
        return L.DAY_YESTERDAY:format(hour)
    end
    return FormatShortDate(day.day, day.month) .. " " .. hour
end

--- @param color number[] of Theme
function Format:Paint(text, color)
    local red, green, blue = unpack(color)
    return COLOR_CODE:format(red * MAX_BYTE, green * MAX_BYTE, blue * MAX_BYTE, text)
end

--- Cuts a text that has more letters than these.
function Format:Shorten(text, letters)
    local count = 0
    for position in text:gmatch("()" .. LETTER) do
        count = count + 1
        if count > letters then
            return text:sub(1, position - 1) .. CUT
        end
    end
    return text
end
