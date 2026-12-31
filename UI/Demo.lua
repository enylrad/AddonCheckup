--[[----------------------------------------------------------------------------
    AddonCheckup - Demo
    An example of the window, with addons that do not exist: to see what it
    tells before there is a freeze, and for the screenshots, where a real addon
    would be shown in public as the fault of a slow login.

    Only what AddonCheckup says of itself is true. The example is created when
    somebody asks for it.
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...
local Database, PlaceText, Report = ns.Database, ns.PlaceText, ns.Report

local GAME_FREEZE = 1140 -- milliseconds that were of no addon
local SKIPPED_ADDON = "YetiHairdryer"
local HOUR = 3600 -- seconds

local Demo = {}
ns.Demo = Demo

--- The made-up addons, in milliseconds and kilobytes. In each line: name, family, creator, freeze, longest freeze,
--- load, memory, and the last logins, where this one is the newest.
local function CreateAddons()
    local addons = {}
    for i, line in ipairs({
        { "MurlocKaraoke", "MurlocKaraoke", "Brasamiga", 2210, 1640, 290, 32150, { 2300, 2150, 2240, 2190, 2210 } },
        { "MurlocKaraoke_Songs", "MurlocKaraoke", "Brasamiga", 540, 310, 98, 14540, { 610, 520, 555, 530, 540 } },
        { "MurlocKaraoke_Lights", "MurlocKaraoke", "Brasamiga", 120, 75, 22, 1540, { 140, 120, 115, 120, 120 } },
        { "GoblinTaxes", "GoblinTaxes", "Doña Runa", 640, 520, 180, 21700, { 35, 20, 41, 28, 640 } },
        { "GnollYoga", "GnollYoga", "Brasamiga", 260, 140, 95, 9300, { 240, 310, 225, 270, 260 } },
        { "YetiHairdryer", "YetiHairdryer", "Tuercas", 190, 110, 60, 5100, { 180, 205, 175, 190, 190 } },
        { "TrollDentist", "TrollDentist", "", 72, 72, 130, 14800, { 60, 85, 420, 66, 72 } },
        { "TrollDentist_Braces", "TrollDentist", "", 0, 0, 12, 820, { 0, 0, 0, 0, 0 } },
        { "KoboldCandles", "KoboldCandles", "Tuercas", 18, 18, 22, 1900, { 15, 12, 20, 17, 18 } },
        { "HogSommelier", "HogSommelier", "Doña Runa", 0, 0, 45, 3600, { 0, 0, 0 } },
        { "OgreMath", "OgreMath", "Tuercas", 0, 0, 8, 240, { 0, 0, 0, 0, 0 } },
    }) do
        local name, family, creator, freeze, worst, load, memory, logins = unpack(line)
        addons[i] = {
            name = name,
            family = family,
            creator = creator,
            freeze = freeze,
            worst = worst,
            load = load,
            memory = memory,
            logins = logins,
        }
    end
    return addons
end

--- The made-up places. In each line: name, kind, hours since then, seconds, frames per second, freezes, and the addon
--- that took part in them.
local function CreatePlaces()
    local texts = {}
    for i, line in ipairs({
        { "Golem Burrow", "party", 1, 372, 75, 14, "GnollYoga" },
        { "Golem Burrow", "party", 2, 184, 75, 8, "GnollYoga" },
        { "Duckville Market", "none", 26, 768, 94, 1, "GoblinTaxes" },
        { "Tower of Naps", "raid", 75, 5460, 58, 41, "MurlocKaraoke" },
        { "Sleepy Meadow", "none", 98, 95, 120, 0 },
    }) do
        local name, kind, hours, seconds, rate, freezeCount, addon = unpack(line)
        local freeze = addon and { at = 10, milliseconds = 90, overall = 60, addons = { [addon] = 55 } }
        texts[i] = PlaceText.Write({
            id = i,
            name = name,
            kind = kind,
            startedAt = time() - hours * HOUR,
            seconds = seconds,
            frames = seconds * rate,
            overall = 0,
            costs = {},
            rates = {},
            secondsPerRate = 1,
            freezeCount = freezeCount,
            freezes = { freeze },
            combat = { seconds = 0, frames = 0, overall = 0, costs = {} },
            fights = {},
        })
    end
    return texts
end

--- What AddonCheckup measured of itself in this login.
local function GetOwnLine(summary)
    for _, addon in ipairs(summary.addons) do
        if addon.name == ADDON_NAME then
            return addon
        end
    end
end

--- Builds the example, and shows its answers, its history and its places instead of the ones of the player, which stay
--- as they are: see Database:UseExample.
--- @return table summary as the one of Report:Build, with its memory
function Demo:Build()
    Database:UseSaved()
    local real = Report:Build()
    Report:CountMemory(real)
    Report:Describe(real)
    local own = GetOwnLine(real)
    local summary = { total = GAME_FREEZE + own.freeze, game = GAME_FREEZE, own = real.own, addons = { own } }
    local answers, history = { [SKIPPED_ADDON] = Database.SKIP }, { [ADDON_NAME] = Database:GetHistory()[ADDON_NAME] }
    for _, addon in ipairs(CreateAddons()) do
        summary.total = summary.total + addon.freeze
        summary.addons[#summary.addons + 1] = addon
        history[addon.name] = addon.logins
    end
    Database:UseExample(answers, history, CreatePlaces())
    return summary
end
