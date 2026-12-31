local suite = ...
local test, equal, game = suite.test, suite.equal, suite.game

--- Logs in, and returns a summary made by hand: name, creator, family, score and freeze.
local function Prepare(saved)
    local ns = suite.login(saved)
    local addons = {}
    for i, line in ipairs({
        { "MurlocKaraoke", "Brasamiga", "MurlocKaraoke", 38, 2200 },
        { "Murloc_Songs", "Brasamiga", "MurlocKaraoke", 61, 540 },
        { "GoblinTaxes", "Doña Runa", "GoblinTaxes", 97, 640 },
        { "OgreMath", "", "OgreMath", 100, 0.4 },
    }) do
        local name, creator, family, score, freeze = unpack(line)
        addons[i] =
            { name = name, creator = creator, family = family, score = score, freeze = freeze, load = 10, memory = 100 }
    end
    return ns.Filter, addons, ns.Database
end

local function Names(addons)
    local names = {}
    for i, addon in ipairs(addons) do
        names[i] = addon.name
    end
    return table.concat(names, " ")
end

test("without a filter every addon is seen", function()
    local filter, addons = Prepare()
    equal(#filter:Apply(addons), 4)
    equal(filter:IsOn(), false)
end)

test("the text is looked for in the name, the creator and the family, as it is written", function()
    local filter, addons = Prepare()
    filter:SetText("  goblin ")
    equal(Names(filter:Apply(addons)), "GoblinTaxes")
    filter:SetText("BRASA")
    equal(Names(filter:Apply(addons)), "MurlocKaraoke Murloc_Songs")
    filter:SetText("karaoke")
    equal(Names(filter:Apply(addons)), "MurlocKaraoke Murloc_Songs")
    filter:SetText("%a")
    equal(Names(filter:Apply(addons)), "", "it is not a pattern")
    equal(filter:IsOn(), true)
end)

test("several of the same kind add addons, and different kinds take them away", function()
    local filter, addons = Prepare()
    filter:Toggle("grades", "POOR")
    filter:Toggle("grades", "GOOD")
    equal(Names(filter:Apply(addons)), "MurlocKaraoke GoblinTaxes OgreMath")
    filter:Toggle("creators", "Brasamiga")
    equal(Names(filter:Apply(addons)), "MurlocKaraoke")
    equal(filter:Count(), 3)
    filter:Toggle("grades", "POOR")
    filter:Toggle("grades", "GOOD")
    equal(filter:IsChosen("grades", "GOOD"), false)
    equal(Names(filter:Apply(addons)), "MurlocKaraoke Murloc_Songs")
end)

test("the ones without a creator can be chosen", function()
    local filter, addons = Prepare()
    filter:Toggle("creators", filter.NO_CREATOR)
    equal(Names(filter:Apply(addons)), "OgreMath")
end)

test("the ones that read 0.00 s and the skipped ones can be hidden", function()
    local filter, addons = Prepare({ answers = { GoblinTaxes = "SKIP" } })
    filter:Toggle("hidden", filter.QUIET)
    equal(Names(filter:Apply(addons)), "MurlocKaraoke Murloc_Songs GoblinTaxes")
    filter:Toggle("hidden", filter.SKIPPED)
    equal(Names(filter:Apply(addons)), "MurlocKaraoke Murloc_Songs")
    filter:Clear()
    equal(#filter:Apply(addons), 4)
end)

test("the creators go by what they froze the game, and nobody at the end", function()
    local filter, addons = Prepare()
    equal(filter:GetCreators(addons), {
        { name = "Brasamiga", count = 2, freeze = 2740 },
        { name = "Doña Runa", count = 1, freeze = 640 },
        { name = "", count = 1, freeze = 0.4 },
    })
end)

test("the sum is the one of the addons that are given", function()
    local filter, addons = Prepare()
    filter:SetText("murloc")
    equal(filter:Sum(filter:Apply(addons)), { freeze = 2740, load = 20, memory = 200 })
end)

test("the creator is read without its colors, and the family is the one that the game says", function()
    game.addons = { "!!!AddonCheckup", "Murloc_Songs", "OgreMath" }
    game.metadata = {
        Murloc_Songs = {
            Author = " |cffff0000Brasa|r|cnRED_FONT_COLOR:miga|r|TInterface\\Star:0|t ",
            Group = "MurlocKaraoke",
        },
        OgreMath = { Author = "|r" },
    }
    local report = suite.login().Report
    local summary = report:Build()
    report:Describe(summary)
    equal({ summary.addons[2].creator, summary.addons[2].family }, { "Brasamiga", "MurlocKaraoke" })
    equal({ summary.addons[3].creator, summary.addons[3].family }, { "", "OgreMath" })
end)
