--[[----------------------------------------------------------------------------
    AddonCheckup - Profiler
    What the game says of each addon. It measures them by itself: here it is only
    asked.
------------------------------------------------------------------------------]]

local _, ns = ...

local Profiler = {
    SLOW_FRAME = 50, -- milliseconds, 20 frames per second: from here on it is noticed
}
ns.Profiler = Profiler

local names

--- @param metric number one of Enum.AddOnProfilerMetric
--- @return table values { [name] = what the game says of that addon }, without the ones that did nothing
function Profiler:Read(metric)
    if not names then
        names = {}
        for i = 1, C_AddOns.GetNumAddOns() do
            names[i] = C_AddOns.GetAddOnName(i)
        end
    end
    local values, getMetric = {}, C_AddOnProfiler.GetAddOnMetric
    for i = 1, #names do
        local value = getMetric(names[i], metric)
        if value > 0 then
            values[names[i]] = value
        end
    end
    return values
end
