-- luacheck configuration: https://luacheck.readthedocs.io/en/stable/config.html
-- Run it with tools/bin/luacheck.exe (installed by tools/setup.ps1) or `npm run lint`.
std = "lua51"
max_line_length = 120

-- .claude/worktrees/ can hold whole copies of the repository, one for each session that works on it.
exclude_files = { ".claude/worktrees/", ".release/", "node_modules/" }

ignore = {
    -- A method that does not use its object still takes it, so that it is called like the others.
    "212/self",
}

-- What the addon saves, its command, and what the menu of addons calls.
globals = {
    "SLASH_ADDONCHECKUP1", "SLASH_ADDONCHECKUP2", "SlashCmdList", "AddonCheckupDB",
    "AddonCheckup_OnAddonCompartmentClick",
}

-- What the addon reads from the game. A name that is not here is a typo or a global by accident: add an API to
-- this list in the commit that starts using it, in alphabetical order.
read_globals = {
    "AddonList", "C_AddOnProfiler", "C_AddOns", "CreateDataProvider", "CreateFrame", "CreateScrollBoxListLinearView", "date",
    "Enum", "FormatShortDate", "GameTooltip", "GetAddOnMemoryUsage", "GetInstanceInfo", "GetLocale", "GetNetStats",
    "GetTimePreciseSec", "InCombatLockdown", "PanelTemplates_SetNumTabs", "PanelTemplates_SetTab", "ScrollBoxConstants",
    "ScrollUtil", "SecondsToClock", "ShowUIPanel", "time", "tinsert", "UIParent", "UISpecialFrames", "UpdateAddOnMemoryUsage",
}

-- The tests put the game in place, and take away what it does not have.
files["tests/"] = { globals = { "_G" } }
