--[[----------------------------------------------------------------------------
    SlowBoot - Demo
    An example of the window, with addons that do not exist: to see what it
    tells before there is a freeze, and for the screenshots, where a real addon
    would be shown in public as the fault of a slow login.

    Only what SlowBoot says of itself is true. The example is created when
    somebody asks for it.
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...
local Database, Report = ns.Database, ns.Report

local GAME_FREEZE = 1140 -- milliseconds that were of no addon

local Demo = {}
ns.Demo = Demo

--- The made-up addons, in milliseconds and kilobytes. `logins` are the last ones, and this one is the newest.
local function CreateAddons()
    return {
        {
            name = "MurlocKaraoke",
            freeze = 2870,
            worst = 1640,
            load = 410,
            memory = 48200,
            logins = { 3050, 2790, 2910, 2840, 2870 },
        },
        {
            name = "GoblinTaxes",
            freeze = 640,
            worst = 520,
            load = 180,
            memory = 21700,
            logins = { 35, 20, 41, 28, 640 },
        },
        {
            name = "GnollYoga",
            freeze = 260,
            worst = 140,
            load = 95,
            memory = 9300,
            logins = { 240, 310, 225, 270, 260 },
        },
        {
            name = "YetiHairdryer",
            freeze = 190,
            worst = 110,
            load = 60,
            memory = 5100,
            logins = { 180, 205, 175, 190, 190 },
            answer = Database.SKIP,
        },
        {
            name = "TrollDentist",
            freeze = 72,
            worst = 72,
            load = 130,
            memory = 14800,
            logins = { 60, 85, 420, 66, 72 },
        },
        { name = "KoboldCandles", freeze = 18, worst = 18, load = 22, memory = 1900, logins = { 15, 12, 20, 17, 18 } },
        { name = "HogSommelier", freeze = 0, worst = 0, load = 45, memory = 3600, logins = { 0, 0, 0 } },
        { name = "OgreMath", freeze = 0, worst = 0, load = 8, memory = 240, logins = { 0, 0, 0, 0, 0 } },
    }
end

--- What SlowBoot measured of itself in this login.
local function GetOwnLine(summary)
    for _, addon in ipairs(summary.addons) do
        if addon.name == ADDON_NAME then
            return addon
        end
    end
end

--- Builds the example, and puts its answers and its history in the place of the ones of the player, which stay as they
--- are: see Database:UseExample.
--- @return table summary as the one of Report:Build, with its memory
function Demo:Build()
    Database:UseSaved()
    local real = Report:Build()
    Report:CountMemory(real)
    local own = GetOwnLine(real)
    local summary = { total = GAME_FREEZE + own.freeze, game = GAME_FREEZE, own = real.own, addons = { own } }
    local answers, history = {}, { [ADDON_NAME] = Database:GetHistory()[ADDON_NAME] }
    for _, addon in ipairs(CreateAddons()) do
        summary.total = summary.total + addon.freeze
        summary.addons[#summary.addons + 1] = addon
        answers[addon.name], history[addon.name] = addon.answer, addon.logins
    end
    Database:UseExample(answers, history)
    return summary
end
