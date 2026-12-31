--[[----------------------------------------------------------------------------
    SlowBoot - Theme
    The looks of the window. Its pieces are the ones of the game, so there is no
    image of the addon to load.
------------------------------------------------------------------------------]]

local _, ns = ...

ns.Theme = {
    -- Pieces of the game.
    WINDOW = "DefaultPanelTemplate",
    CLOSE_BUTTON = "UIPanelCloseButtonNoScripts",
    CHECK_BOX = "UICheckButtonTemplate",

    TITLE_FONT = "GameFontHighlightLarge",
    TEXT_FONT = "GameFontHighlightSmall",

    -- How much an addon freezes the game: see History:GetGrade.
    GRADES = {
        GOOD = { 0.31, 0.82, 0.42 },
        FAIR = { 1, 0.69, 0.18 },
        POOR = { 1, 0.35, 0.3 },
    },

    -- The parts of the freeze.
    WORST_ADDON = { 0.78, 0.18, 0.15 },
    OTHER_ADDONS = { 0.78, 0.53, 0.13 },
    THE_GAME = { 0.33, 0.38, 0.5 },

    FAINT_TEXT = { 0.5, 0.5, 0.5 }, -- of the notes
}
