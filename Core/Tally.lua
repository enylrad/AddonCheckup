--[[----------------------------------------------------------------------------
    AddonCheckup - Tally
    What some stretch of the play added up to: a whole place, or a part of it.
    It can stop and start again, as with a loading screen.
------------------------------------------------------------------------------]]

local _, ns = ...

local LOW_SHARE = 0.05 -- the part of the seconds, the worst ones, that the low rate is of

local Tally = {}
ns.Tally = Tally

--- @return table tally once it is closed, it has:
---   seconds, frames  that were measured
---   overall          milliseconds of each frame that all the addons took
---   costs            { [name] = milliseconds of each frame that it took }
---   lowRate          frames per second, the average of the worst seconds, or nil if there was not a whole one
function Tally.New()
    -- Until it is closed, `overall` and `costs` are sums. While it runs, `before` has the averages of its start.
    return { seconds = 0, frames = 0, overall = 0, costs = {}, secondsByRate = {} }
end

--- @param averages table { frame, ratio, values }: the average of each addon, the frame when it was read, and among how
---   many times the frames that went by it is shared out
function Tally.Start(tally, averages)
    tally.before = tally.before or averages
end

--- An average by its frames is a sum, and what one sum has more than another is what an addon took between them.
--- @param earlierFrames number the ones that the averages have from before the first frame
function Tally.Stop(tally, averages, earlierFrames)
    local before, costs = tally.before, tally.costs
    if not before then
        return
    end
    tally.before = nil
    local framesBefore = (earlierFrames + before.frame) * before.ratio
    local framesAfter = (earlierFrames + averages.frame) * averages.ratio
    for name, average in pairs(averages.values) do
        local taken = average * framesAfter - (before.values[name] or 0) * framesBefore
        costs[name] = (costs[name] or 0) + math.max(taken, 0)
    end
end

--- @return boolean
function Tally.IsRunning(tally)
    return tally.before ~= nil
end

--- @param seconds number how long the frame was
--- @param overall number milliseconds of it that all the addons took
function Tally.AddFrame(tally, seconds, overall)
    tally.seconds, tally.frames = tally.seconds + seconds, tally.frames + 1
    tally.overall = tally.overall + overall
end

--- @param rate number the frames per second that a whole second had
function Tally.AddSecond(tally, rate)
    local rounded = math.floor(rate + 0.5)
    tally.secondsByRate[rounded] = (tally.secondsByRate[rounded] or 0) + 1
end

local function GetLowRate(secondsByRate)
    local rates, seconds = {}, 0
    for rate, count in pairs(secondsByRate) do
        rates[#rates + 1] = rate
        seconds = seconds + count
    end
    if seconds == 0 then
        return nil
    end
    table.sort(rates)
    local worst = math.ceil(seconds * LOW_SHARE)
    local left, sum = worst, 0
    for _, rate in ipairs(rates) do
        local taken = math.min(left, secondsByRate[rate])
        left, sum = left - taken, sum + taken * rate
    end
    return sum / worst
end

--- What it adds up to until now, closed, while it goes on.
--- @param averages table as the ones of Stop
--- @return table tally another one, which has everything else that this one has
function Tally.Snapshot(tally, averages, earlierFrames)
    local snapshot = {}
    for field, value in pairs(tally) do
        snapshot[field] = value
    end
    snapshot.costs = {}
    for name, taken in pairs(tally.costs) do
        snapshot.costs[name] = taken
    end
    Tally.Stop(snapshot, averages, earlierFrames)
    Tally.Close(snapshot)
    return snapshot
end

--- Turns the sums into averages. Nothing can be added later.
function Tally.Close(tally)
    local frames = math.max(tally.frames, 1)
    tally.overall = tally.overall / frames
    for name, taken in pairs(tally.costs) do
        tally.costs[name] = taken / frames
    end
    tally.lowRate = GetLowRate(tally.secondsByRate)
    tally.secondsByRate = nil
end
