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

test("what the cards of a place say fits in them", function()
    local longest = 17 -- letters, which was seen in the game
    local ns = suite.load()
    for language, texts in pairs(ns.Locales) do
        for _, key in ipairs({ "CARD_RATE", "CARD_LOW", "CARD_FREEZES", "CARD_SHARE", "CARD_LATENCY" }) do
            equal(ns.Format:Shorten(texts[key], longest), texts[key], language)
        end
    end
end)
