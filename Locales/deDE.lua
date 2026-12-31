-- AddonCheckup - German texts.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.deDE = {
    WINDOW_FROZEN = "Das Spiel war beim Einloggen %s eingefroren",
    WINDOW_SMOOTH = "Das Spiel ist beim Einloggen nicht eingefroren",
    PART_OTHERS = "Andere Addons %s",
    PART_GAME = "Das Spiel selbst %s",

    FILTER_SEARCH = "Addon oder Ersteller suchen",
    FILTER_BUTTON = "Filter",
    FILTER_BUTTON_COUNT = "Filter (%d)",
    FILTER_CREATOR = "Ersteller",
    FILTER_NO_CREATOR = "Ohne Ersteller",
    FILTER_HIDE = "Ausblenden",
    FILTER_QUIET = "Die nicht einfrieren",
    FILTER_SKIPPED = "Die ausgelassenen",
    FILTER_CLEAR = "Filter löschen",
    FILTER_EMPTY = "Kein Addon passt zum Filter.",

    GROUP_BUTTON = "Gruppieren",
    GROUP_NONE = "Nicht gruppieren",
    GROUP_FAMILY = "Nach Familie",
    GROUP_CREATOR = "Nach Ersteller",

    GRADE_POOR = "Rot: mehr als eine Sekunde",
    GRADE_FAIR = "Orange: man merkt es",
    GRADE_GOOD = "Grün: kaum zu merken",

    SUM_ALL = "%d Addons · AddonCheckup brauchte %s",
    SUM_SEEN = "%d von %d Addons · Ruckler %s · Laden %s · %s",

    COLUMN_SCORE = "Note",
    COLUMN_NAME = "Addon",
    COLUMN_FREEZE = "Ruckler",
    COLUMN_LOAD = "Laden",
    COLUMN_MEMORY = "Speicher",
    COLUMN_HISTORY = "Zuletzt",

    HELP_SCORE = "Von 0 bis 100, je nachdem, wie lange das Addon das Spiel beim Einloggen meistens einfriert.",
    HELP_GRADES = "Grün: kaum zu merken. Orange: bis zu einer Sekunde. Rot: mehr als eine Sekunde.",
    HELP_FREEZE = "Wie lange es das Spiel eingefroren hat, nachdem der Ladebildschirm weg war.",
    HELP_LOAD = "Wie lange seine Dateien hinter dem Ladebildschirm geladen haben.",
    HELP_MEMORY = "Der Speicher, den es jetzt belegt.",
    HELP_HISTORY = "Die letzten Anmeldungen, die neueste rechts.",
    HELP_PATTERN = "Immer rot: Es passiert immer. Nur eine: Es war nur dieses Mal. Ein /reload zählt nicht.",

    ROW_CREATOR = "Ersteller: %s",
    ROW_WORST = "Sein längster Ruckler: %s",
    ROW_USUAL = "Üblich bei den letzten Anmeldungen: %s",
    ROW_SHARED = "Die Arbeit einer Bibliothek, die sich mehrere Addons teilen, wird nur bei einem davon gezählt.",

    SKIP_QUESTION = "Dieses Addon bei der Prüfung auslassen?",
    SKIP_YES = "Auslassen",
    SKIP_NO = "Weiter warnen",
    SKIP_NAME = "%s (ausgelassen)",
    SKIP_NOTE = "Es löst keine Warnung aus.",
    SKIP_UNDO = "Wieder warnen",

    COPY_BUTTON = "Bericht kopieren",
    COPY_HELP = "Drückt Strg+C, um zu kopieren, was die Liste zeigt.",
    COPY_CLOSE = "Schließen",

    OPTION_WARN = "Beim Einloggen warnen, wenn das Spiel eingefroren war",

    COMMAND_MEASURING = "AddonCheckup misst noch. Das Fenster öffnet sich danach.",
    COMMAND_COMBAT = "AddonCheckup: Das Fenster öffnet sich nach dem Kampf.",
    COMMAND_NO_PROFILER = "AddonCheckup: Dieses Spiel misst seine Addons nicht, daher gibt es nichts zu zeigen.",
    COMMAND_DEMO = "AddonCheckup: Dies ist ein Beispiel, und diese Addons gibt es nicht. Eure zeigt /checkup.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_MEGABYTES = "%s MB",
}
