local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

--- What the addon would say, with a text that is in English and another one that is also translated.
local function Read(locale)
    game.locale = locale
    local ns = suite.load()
    ns.Locales.enUS.ONLY_ENGLISH, ns.Locales.enUS.BOTH = "Only English", "Both"
    ns.Locales.esES.BOTH, ns.Locales.deDE.BOTH = "Ambos", "Beide"
    return { ns.L.BOTH, ns.L.ONLY_ENGLISH, ns.L.NOBODY_WROTE_THIS }
end

test("the texts are in the language of the client, and in English what is not translated", function()
    equal(Read("deDE"), { "Beide", "Only English", "NOBODY_WROTE_THIS" })
end)

test("Mexico reads the texts of Spain", function()
    equal(Read("esMX")[1], "Ambos")
end)

test("a language that the addon does not speak is English", function()
    equal(Read("koKR")[1], "Both")
end)
