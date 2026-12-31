-- AddonCheckup - English texts. The other languages have the same keys, in the same place.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.enUS = {
    WINDOW_FROZEN = "The game was frozen for %s when you logged in",
    WINDOW_SMOOTH = "The game did not freeze when you logged in",
    PART_OTHERS = "Other addons %s",
    PART_GAME = "The game itself %s",

    FILTER_SEARCH = "Search addon or creator",
    FILTER_BUTTON = "Filter",
    FILTER_BUTTON_COUNT = "Filter (%d)",
    FILTER_CREATOR = "Creator",
    FILTER_NO_CREATOR = "No creator",
    FILTER_HIDE = "Hide",
    FILTER_QUIET = "The ones that do not freeze",
    FILTER_SKIPPED = "The skipped ones",
    FILTER_CLEAR = "Clear filters",
    FILTER_EMPTY = "No addon matches the filter.",

    GROUP_BUTTON = "Group",
    GROUP_NONE = "Do not group",
    GROUP_FAMILY = "By family",
    GROUP_CREATOR = "By creator",

    GRADE_POOR = "Red: more than a second",
    GRADE_FAIR = "Orange: it is noticed",
    GRADE_GOOD = "Green: hardly noticed",

    SUM_ALL = "Your %d addons use %s of memory and make your login %s longer. AddonCheckup: %s",
    SUM_SEEN = "%d of your %d addons use %s of memory and make your login %s longer",

    COLUMN_SCORE = "Score",
    COLUMN_NAME = "Addon",
    COLUMN_FREEZE = "Freeze",
    COLUMN_LOAD = "Load",
    COLUMN_MEMORY = "Memory",
    COLUMN_HISTORY = "Latest",

    HELP_SCORE = "From 0 to 100, by how long the addon usually freezes the game when you log in.",
    HELP_GRADES = "Green: hardly noticed. Orange: up to a second. Red: more than a second.",
    HELP_FREEZE = "How long it froze the game once the loading screen was gone.",
    HELP_LOAD = "How long its files took to load, behind the loading screen.",
    HELP_MEMORY = "The memory that it uses now.",
    HELP_HISTORY = "The last logins, the latest one at the right.",
    HELP_PATTERN = "Always red: it always happens. Only one: it was just that time. A /reload does not count.",

    ROW_CREATOR = "Creator: %s",
    ROW_WORST = "Its longest freeze: %s",
    ROW_USUAL = "Usual in the last logins: %s",
    ROW_SHARED = "The work of a library that several addons share is counted in only one of them.",

    SKIP_QUESTION = "Skip this addon in the check?",
    SKIP_YES = "Skip",
    SKIP_NO = "Keep warning",
    SKIP_NAME = "%s (skipped)",
    SKIP_NOTE = "It is not a reason to warn.",
    SKIP_UNDO = "Warn again",

    COPY_BUTTON = "Copy report",
    COPY_HELP = "Press Ctrl+C to copy what the list shows.",
    COPY_CLOSE = "Close",

    TAB_LOGIN = "At login",
    TAB_PLAY = "Playing",

    PLACES_TITLE = "Where you played",
    PLACES_HELP = "AddonCheckup measures while you play, and saves each place when you leave it.",
    PLACES_EMPTY = "Nothing is saved yet. A place is saved when you leave it, if you were there for a minute.",
    PLACES_DELETE = "Delete",
    PLACES_SURE = "Sure?",
    PLACES_SIZE = "The log takes %s, and never more than %s.",
    PLACES_CLEAR = "Delete all",
    PLACES_CLEAR_SURE = "Sure? Delete all",

    RESULT_BACK = "Back",

    CARD_RATE = "FPS on average",
    CARD_LOW = "FPS at the worst",
    CARD_FREEZES = "freezes",
    CARD_SHARE = "taken by the addons",
    CARD_LATENCY = "of network",

    MOMENT_WHOLE = "The whole place",
    MOMENT_COMBAT = "In combat",
    MOMENT_QUIET = "Out of combat",

    FREEZES_OF = "%d of the %d freezes",
    FREEZES_LONGEST = "%d of the %d longest freezes",
    FREEZES_ONLY = "the only freeze",

    FOUND_BLAMED = "%s had a part in %s",
    FOUND_BLAMED_HELP = "The worst, of %s.",
    FOUND_ALL_COMBAT = "All of them in combat.",
    FOUND_SOME_COMBAT = "%d in combat.",
    FOUND_NO_COMBAT = "None in combat.",
    FOUND_GAME = "The game itself made %s",
    FOUND_GAME_HELP = "To take addons out would hardly change them.",
    FOUND_RATE = "In the worst moments you had %s FPS",
    FOUND_RATE_HELP = "On average they were %s.",
    FOUND_SHARE = "Your addons take %s of each frame",
    FOUND_SHARE_HELP = "The most, %s: %s of %s.",
    FOUND_GROWTH = "%s grew %s",
    FOUND_GROWTH_HELP = "It can be normal. If it grows in every place, tell its creator.",
    FOUND_LATENCY = "The network was fine: %s",
    FOUND_LATENCY_SLOW = "The network was slow: %s",
    FOUND_LATENCY_HELP = "The worst moment was %s.",
    FOUND_NOTHING = "There is nothing to tell of this moment.",
    FOUND_SEE = "See",

    FREEZE_TITLE = "At %s the game stopped for %s",
    FREEZE_GAME = "The game itself",
    FREEZE_OTHERS = "Other addons",

    COLUMN_WHEN = "When",
    COLUMN_WHERE = "Where",
    COLUMN_LENGTH = "Lasted",
    COLUMN_RATE = "FPS",
    COLUMN_FREEZES = "Freezes",
    COLUMN_MOST = "Most freezes",

    HELP_RATE = "The frames per second, on average.",
    HELP_FREEZES = "The frames that took much longer than the usual ones.",
    HELP_MOST = "The addon that took at least a quarter of the most freezes. Without a name, no addon did.",

    DAY_TODAY = "Today %s",
    DAY_YESTERDAY = "Yesterday %s",

    OPTION_WARN = "Warn me when I log in if there was a freeze",

    COMMAND_MEASURING = "AddonCheckup is still measuring. The window opens when it ends.",
    COMMAND_COMBAT = "AddonCheckup: the window opens when the combat ends.",
    COMMAND_NO_PROFILER = "AddonCheckup: this game does not measure its addons, so there is nothing to show.",
    COMMAND_DEMO = "AddonCheckup: this is an example, and these addons do not exist. Type /checkup to see yours.",

    DECIMAL_SEPARATOR = ".",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_PERCENT = "%s%%",
    UNIT_KILOBYTES = "%s KB",
    UNIT_MEGABYTES = "%s MB",
}
