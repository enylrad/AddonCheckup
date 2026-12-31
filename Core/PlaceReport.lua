--[[----------------------------------------------------------------------------
    AddonCheckup - PlaceReport
    What a place of Play tells the player.
------------------------------------------------------------------------------]]

local _, ns = ...

-- An addon that always takes a little is in every freeze, and is not the reason of any.
local PART_TO_BLAME = 0.25 -- of a freeze

local PlaceReport = {}
ns.PlaceReport = PlaceReport

--- @return number rate frames per second, on average
function PlaceReport:GetRate(place)
    return place.seconds > 0 and place.frames / place.seconds or 0
end

local function IsToBlame(freeze, taken)
    return taken >= freeze.milliseconds * PART_TO_BLAME
end

--- @return table counts { [name] = in how many freezes it is to blame }
--- @return table worst { [name] = the milliseconds that it took of the worst of them }
local function CountFreezes(freezes)
    local counts, worst = {}, {}
    for _, freeze in ipairs(freezes) do
        for name, taken in pairs(freeze.addons) do
            if IsToBlame(freeze, taken) then
                counts[name], worst[name] = (counts[name] or 0) + 1, math.max(worst[name] or 0, taken)
            end
        end
    end
    return counts, worst
end

--- The addon to blame for the most freezes. Between two with the same ones, the one with the worst.
--- @return string|nil name nil if there is none
function PlaceReport:GetMostFrequent(place)
    local counts, worst = CountFreezes(place.freezes)
    local chosen
    for name, count in pairs(counts) do
        local isMore = not chosen or count > counts[chosen]
        if isMore or count == counts[chosen] and worst[name] > worst[chosen] then
            chosen = name
        end
    end
    return chosen
end
