--[[----------------------------------------------------------------------------
    AddonCheckup - Profiler
    What the game says of each addon. It measures their time by itself: here it is
    only asked. Their memory it counts when it is told to.
------------------------------------------------------------------------------]]

local _, ns = ...

local Profiler = {
    SLOW_FRAME = 50, -- milliseconds, 20 frames per second: from here on it is noticed
}
ns.Profiler = Profiler

local names
local counted = {} -- the last memory that was counted

local function GetNames()
    if not names then
        names = {}
        for i = 1, C_AddOns.GetNumAddOns() do
            names[i] = C_AddOns.GetAddOnName(i)
        end
    end
    return names
end

--- @param metric number one of Enum.AddOnProfilerMetric
--- @return table values { [name] = what the game says of that addon }, without the ones that did nothing
function Profiler:Read(metric)
    local values, getMetric = {}, C_AddOnProfiler.GetAddOnMetric
    for _, name in ipairs(GetNames()) do
        local value = getMetric(name, metric)
        if value > 0 then
            values[name] = value
        end
    end
    return values
end

--- Stops the game for some tenths of a second, so it is only done behind a loading screen.
--- @return table memory { [name] = the kilobytes of that addon }, without the ones that are not loaded
function Profiler:CountMemory()
    UpdateAddOnMemoryUsage()
    local memory = {}
    for _, name in ipairs(GetNames()) do
        local kilobytes = GetAddOnMemoryUsage(name)
        if kilobytes > 0 then
            memory[name] = kilobytes
        end
    end
    counted = memory
    return memory
end

--- @return table memory the one of the last time that it was counted, which stops nothing
function Profiler:GetMemory()
    return counted
end
