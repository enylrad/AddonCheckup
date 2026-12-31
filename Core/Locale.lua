--[[----------------------------------------------------------------------------
    AddonCheckup - Localization
    Gives the texts in the language of the client, and in English when there is
    no translation. The files of Locales/ load before this one.
------------------------------------------------------------------------------]]

local _, ns = ...

local LOCALE_ALIASES = { esMX = "esES" } -- languages of the client that are served by another one

local locale = GetLocale()
local baseTexts = ns.Locales.enUS
local texts = ns.Locales[LOCALE_ALIASES[locale] or locale] or baseTexts

--- A key that nobody wrote gives its own name, so that it is seen and breaks nothing.
ns.L = setmetatable({}, {
    __index = function(_, key)
        return texts[key] or baseTexts[key] or key
    end,
})
