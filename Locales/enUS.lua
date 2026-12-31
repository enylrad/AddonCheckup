-- SlowBoot - English texts. The other languages have the same keys, in the same place.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.enUS = {
    WINDOW_FROZEN = "The game was frozen for %s when you logged in",
    WINDOW_SMOOTH = "The game did not freeze when you logged in",
    WINDOW_OWN = "SlowBoot took %s",
    PART_OTHERS = "Other addons %s",
    PART_GAME = "The game itself %s",

    OPTION_WARN = "Warn me when I log in if there was a freeze",

    COMMAND_MEASURING = "SlowBoot is still measuring. The window opens when it ends.",
    COMMAND_COMBAT = "SlowBoot: the window opens when the combat ends.",
    COMMAND_NO_PROFILER = "SlowBoot: this game does not measure its addons, so there is nothing to show.",

    DECIMAL_SEPARATOR = ".",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
}
