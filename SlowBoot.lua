--[[----------------------------------------------------------------------------
    SlowBoot - Bootstrap
    Loaded last. When the measure is over it opens the window if it is worth it,
    and never in combat. /slowboot opens it at any moment.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, Freeze, History, L, Report, Window = ns.Database, ns.Freeze, ns.History, ns.L, ns.Report, ns.Window

local isAsked = false -- whether the player typed the command before the measure was over
local waiting -- the frame that hears the end of the combat, once it has been needed

local function Open()
    local summary = Report:Build()
    Report:CountMemory(summary)
    History:Score(summary)
    Window:Show(summary)
end

--- Opens the window now, or when the combat ends.
--- @return boolean isOpen
local function OpenOutOfCombat()
    if not InCombatLockdown() then
        Open()
        return true
    end
    if not waiting then
        waiting = CreateFrame("Frame")
        waiting:SetScript("OnEvent", function()
            waiting:UnregisterAllEvents()
            Open()
        end)
    end
    waiting:RegisterEvent("PLAYER_REGEN_ENABLED")
    return false
end

-- A /reload is something that the player does on purpose, so it is not a reason to interrupt them.
Freeze:OnFinished(function()
    local isWarning = Freeze.isLogin and Database:IsWarningOn() and Report:IsWorthWarning(Report:Build())
    if isAsked or isWarning then
        OpenOutOfCombat()
    end
end)

SLASH_SLOWBOOT1 = "/slowboot"
SlashCmdList.SLOWBOOT = function()
    if not C_AddOnProfiler.IsEnabled() then
        print(L.COMMAND_NO_PROFILER)
    elseif not Freeze.isFinished then
        isAsked = true
        print(L.COMMAND_MEASURING)
    elseif not Window:Hide() and not OpenOutOfCombat() then
        print(L.COMMAND_COMBAT)
    end
end
