--[[----------------------------------------------------------------------------
    AddonCheckup - Bootstrap
    Loaded last. When the measure is over it opens the window if it is worth it,
    and never in combat. /checkup and the menu of addons beside the minimap open
    it at any moment, and /checkup demo opens an example.
------------------------------------------------------------------------------]]

local _, ns = ...
local Database, Demo, Freeze, History = ns.Database, ns.Demo, ns.Freeze, ns.History
local L, Report, Window = ns.L, ns.Report, ns.Window

local DEMO = "demo" -- what is typed after the command to see the example

local asked -- how to open what the player asked for before the measure was over
local waiting -- the frame that hears the end of the combat, once it has been needed
local isDemo = false -- whether the window has the example

local function Open()
    isDemo = false
    Database:UseSaved()
    local summary = Report:Build()
    Report:CountMemory(summary)
    Report:Describe(summary)
    History:Score(summary)
    Window:Show(summary)
end

local function OpenDemo()
    isDemo = true
    local summary = Demo:Build()
    History:Score(summary)
    Window:Show(summary)
    print(L.COMMAND_DEMO)
end

--- Opens the window now, or when the combat ends.
--- @param open function Open or OpenDemo
--- @return boolean isOpen
local function OpenOutOfCombat(open)
    if not InCombatLockdown() then
        open()
        return true
    end
    if not waiting then
        waiting = CreateFrame("Frame")
    end
    waiting:SetScript("OnEvent", function()
        waiting:UnregisterAllEvents()
        open()
    end)
    waiting:RegisterEvent("PLAYER_REGEN_ENABLED")
    return false
end

-- A /reload is something that the player does on purpose, so it is not a reason to interrupt them.
Freeze:OnFinished(function()
    local isWarning = Freeze.isLogin and Database:IsWarningOn() and Report:IsWorthWarning(Report:Build())
    if asked or isWarning then
        OpenOutOfCombat(asked or Open)
    end
end)

--- Does what the player asks for, or says why not yet. Asked again, it closes what it opened.
--- @param open function Open or OpenDemo
local function Toggle(open)
    local isMeasured = C_AddOnProfiler.IsEnabled()
    if open == Open and not isMeasured then
        print(L.COMMAND_NO_PROFILER)
    elseif isMeasured and not Freeze.isFinished then
        asked = open
        print(L.COMMAND_MEASURING)
    elseif isDemo == (open == OpenDemo) and Window:Hide() then
        return
    elseif not OpenOutOfCombat(open) then
        print(L.COMMAND_COMBAT)
    end
end

SLASH_ADDONCHECKUP1 = "/addoncheckup"
SLASH_ADDONCHECKUP2 = "/checkup"
SlashCmdList.ADDONCHECKUP = function(text)
    Toggle(text:lower():match("%a+") == DEMO and OpenDemo or Open)
end

--- The game calls it from its menu of addons, by the name that is in the TOC.
function AddonCheckup_OnAddonCompartmentClick()
    Toggle(Open)
end
