--[[----------------------------------------------------------------------------
    AddonCheckup - History
    What each addon froze the game in the last logins, to tell the one that does
    it always from the one that did it once, and the score that comes out of it.

    A /reload is not written down: the game has everything at hand then, so it is
    not like a login.
------------------------------------------------------------------------------]]

local _, ns = ...
local Clock, Database, Freeze, Report = ns.Clock, ns.Database, ns.Freeze, ns.Report

local MAX_LOGINS = 10

-- The score goes from 100, for who does not freeze the game, to 0. Up to 100 milliseconds hardly anybody notices. From
-- there on, each time that the freeze is ten times longer takes 40 points: a second has 50, and ten seconds have 10.
local BEST_SCORE = 100
local NOTICED_TIME, NOTICED_SCORE = 100, 90 -- milliseconds, and the score that they have
local POINTS_FOR_TEN_TIMES = 40
local FAIR_SCORE = 50 -- the one of a second

local History = {}
ns.History = History

--- The milliseconds of an addon in its last logins, the oldest first. Empty if there is none.
--- @param name string
--- @return number[]
function History:Get(name)
    return Database:GetHistory()[name] or {}
end

--- The logins of an addon of a summary, or the ones of a group: see Groups.
--- @return number[]
function History:GetLogins(addon)
    return addon.logins or self:Get(addon.name)
end

--- What several addons froze the game all together in each login. The last one is the same for all of them.
--- @return number[] milliseconds as many as the addon that has more
function History:Join(addons)
    local newestFirst = {}
    for _, addon in ipairs(addons) do
        local logins = self:GetLogins(addon)
        for i = 1, #logins do
            newestFirst[i] = (newestFirst[i] or 0) + logins[#logins - i + 1]
        end
    end
    local joined = {}
    for i = #newestFirst, 1, -1 do
        joined[#joined + 1] = newestFirst[i]
    end
    return joined
end

--- What an addon usually freezes the game: the middle one of its logins, so that a single bad one does not count.
--- @param addon table of a summary, see Report:Build, or a group
--- @return number milliseconds of this time if it has no logins
function History:GetUsual(addon)
    local ordered = { unpack(self:GetLogins(addon)) }
    if #ordered == 0 then
        return addon.freeze
    end
    table.sort(ordered)
    local half = #ordered / 2
    return (ordered[math.floor(half + 0.5)] + ordered[math.floor(half) + 1]) / 2
end

--- The score of who freezes the game for so long.
--- @param milliseconds number
--- @return number score a whole number from 0 to 100, the best
function History:Rate(milliseconds)
    local score
    if milliseconds <= NOTICED_TIME then
        score = BEST_SCORE - (BEST_SCORE - NOTICED_SCORE) * milliseconds / NOTICED_TIME
    else
        score = NOTICED_SCORE - POINTS_FOR_TEN_TIMES * math.log10(milliseconds / NOTICED_TIME)
    end
    return math.max(0, math.floor(score + 0.5))
end

--- What a score means.
--- @return string grade "GOOD" if nobody notices, "FAIR" up to a second, or "POOR"
function History:GetGrade(score)
    return score >= NOTICED_SCORE and "GOOD" or score >= FAIR_SCORE and "FAIR" or "POOR"
end

--- Writes in the summary the score of each addon, by what it usually freezes the game.
function History:Score(summary)
    for _, addon in ipairs(summary.addons) do
        addon.score = self:Rate(self:GetUsual(addon))
    end
end

--- Writes this login down, and forgets the addons that are not installed any more.
local function Write()
    if not Freeze.isLogin then
        return
    end
    local history = Database:GetHistory()
    for name in pairs(history) do
        if not C_AddOns.DoesAddOnExist(name) then
            history[name] = nil
        end
    end
    local freezes = {}
    for _, addon in ipairs(Report:Build().addons) do
        freezes[addon.name] = addon.freeze
    end
    for _, load in ipairs(Clock.loads) do
        local logins = history[load.name] or {}
        logins[#logins + 1] = math.floor(freezes[load.name] + 0.5)
        if #logins > MAX_LOGINS then
            table.remove(logins, 1)
        end
        history[load.name] = logins
    end
end

Freeze:OnFinished(Write)
