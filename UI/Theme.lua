--[[----------------------------------------------------------------------------
    AddonCheckup - Theme
    The looks of the window. Its pieces are the ones of the game, so there is no
    image of the addon to load.
------------------------------------------------------------------------------]]

local _, ns = ...

ns.Theme = {
    -- Pieces of the game.
    WINDOW = "DefaultPanelTemplate",
    CLOSE_BUTTON = "UIPanelCloseButtonNoScripts",
    BUTTON = "UIPanelButtonTemplate", -- the red one
    CHECK_BOX = "UICheckButtonTemplate",
    TAB = "PanelTabButtonTemplate",
    INSET = "InsetFrameTemplate", -- what the list is in
    SEARCH_BOX = "SearchBoxTemplate",
    FILTER_BUTTON = "WowStyle1FilterDropdownTemplate",
    TEXT_BOX = "InputScrollFrameTemplate", -- of several lines
    LIST = "WowScrollBoxList",
    SCROLL_BAR = "MinimalScrollBar",
    SORT_ARROW = "auctionhouse-ui-sortarrow",

    TITLE_FONT = "GameFontHighlightLarge",
    TEXT_FONT = "GameFontHighlightSmall",
    HEADER_FONT = "GameFontNormalSmall", -- the yellow one, also for a question
    FAINT_FONT = "GameFontDisableSmall",
    BUTTON_FONT = "GameFontNormal", -- the one that a button has, in yellow
    OTHER_BUTTON_FONT = "GameFontHighlight", -- of the ways to see something that are not chosen, in white

    -- How much an addon freezes the game: see History:GetGrade.
    GRADES = {
        GOOD = { 0.31, 0.82, 0.42 },
        FAIR = { 1, 0.69, 0.18 },
        POOR = { 1, 0.35, 0.3 },
    },
    NO_DATA = { 0.25, 0.23, 0.2 }, -- a login that the addon was not there for

    -- The parts of the freeze.
    WORST_ADDON = { 0.78, 0.18, 0.15 },
    OTHER_ADDONS = { 0.78, 0.53, 0.13 },
    THE_GAME = { 0.33, 0.38, 0.5 },

    -- The line of time of a place.
    RATE_LINE = { 0.5, 0.7, 0.9 },
    FIGHT = { 1, 1, 1, 0.08 },
    CHOSEN_FIGHT = { 1, 0.82, 0, 0.15 },
    CHOSEN_MARK = { 1, 0.82, 0, 0.4 },

    TEXT = { 1, 1, 1 },
    GROUP_TEXT = { 1, 0.82, 0 }, -- the yellow of the game
    FAINT_TEXT = { 0.5, 0.5, 0.5 }, -- of a skipped addon, and of the notes
    ROW_FILL = { 0.6, 0.1, 0.08, 0.55 }, -- behind an addon, as long as its part of the freeze
    STRIPE = { 1, 1, 1, 0.04 }, -- behind one of every two addons
    LIGHT = { 1, 1, 1, 0.1 }, -- behind the line that the mouse is over
    QUESTION = { 0.5, 0.1, 0.05, 0.3 },
    COPY_BACK = { 0.06, 0.05, 0.04 }, -- behind the text to copy, over the list
}
