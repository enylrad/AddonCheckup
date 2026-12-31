--[[----------------------------------------------------------------------------
    AddonCheckup - Log
    The last places where the character played, saved when the player leaves
    them. It never takes more than Log.MAX_SIZE: the oldest ones go away.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, PlaceText, Play = ns.Database, ns.PlaceText, ns.Play

local BYTES_PER_KILOBYTE = 1024
local MAX_PLACES = 10
local LEAST_SECONDS = 60 -- a place that is only on the way to another one says nothing

local Log = {
    MAX_SIZE = 42, -- kilobytes
}
ns.Log = Log

local function Measure(texts)
    local bytes = 0
    for _, text in ipairs(texts) do
        bytes = bytes + #text
    end
    return bytes / BYTES_PER_KILOBYTE
end

--- @return number kilobytes that it takes
function Log:GetSize()
    return Measure(Database:GetPlaces())
end

--- @return table[] places as Play tells them, the last one first
function Log:GetPlaces()
    local texts, places = Database:GetPlaces(), {}
    for i = #texts, 1, -1 do
        local place = PlaceText.Read(texts[i])
        if place then
            table.insert(places, 1, place)
        else
            table.remove(texts, i) -- it is damaged, and it would only take room
        end
    end
    return places
end

--- @return table|nil place where the player is, as it is until now
function Log:GetCurrent()
    local example = Database:GetCurrentExample()
    if example then
        return PlaceText.Read(example)
    end
    return Play:GetCurrent()
end

--- @param position number the one that it has in GetPlaces
function Log:Delete(position)
    table.remove(Database:GetPlaces(), position)
end

function Log:Clear()
    local texts = Database:GetPlaces()
    for i = #texts, 1, -1 do
        texts[i] = nil
    end
end

Play:OnPlaceFinished(function(place)
    if place.seconds < LEAST_SECONDS then
        return
    end
    local texts = Database:GetSavedPlaces()
    table.insert(texts, 1, PlaceText.Write(place))
    while #texts > MAX_PLACES or Measure(texts) > Log.MAX_SIZE do
        table.remove(texts)
    end
end)
