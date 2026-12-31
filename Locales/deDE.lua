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

    SUM_ALL = "Eure %d Addons belegen %s Speicher und verlängern das Einloggen um %s. AddonCheckup: %s",
    SUM_SEEN = "%d Eurer %d Addons belegen %s Speicher und verlängern das Einloggen um %s",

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

    TAB_LOGIN = "Beim Einloggen",
    TAB_PLAY = "Beim Spielen",

    PLACES_TITLE = "Wo Ihr gespielt habt",
    PLACES_HELP = "AddonCheckup misst, während Ihr spielt, und speichert jeden Ort, wenn Ihr ihn verlasst.",
    PLACES_EMPTY = "Noch ist nichts gespeichert. Ein Ort wird es beim Verlassen, wenn Ihr eine Minute dort wart.",
    PLACES_DELETE = "Löschen",
    PLACES_SURE = "Sicher?",
    PLACES_SIZE = "Das Protokoll belegt %s, und nie mehr als %s.",
    PLACES_CLEAR = "Alles löschen",
    PLACES_CLEAR_SURE = "Sicher? Alles löschen",

    RESULT_BACK = "Zurück",

    CARD_RATE = "FPS im Schnitt",
    CARD_LOW = "FPS im Tief",
    CARD_FREEZES = "Ruckler",
    CARD_SHARE = "brauchen die Addons",
    CARD_LATENCY = "Netzwerk",

    MOMENT_WHOLE = "Der ganze Ort",
    MOMENT_COMBAT = "Im Kampf",
    MOMENT_QUIET = "Außerhalb des Kampfes",

    FREEZES_OF = "%d der %d Ruckler",
    FREEZES_LONGEST = "%d der %d längsten Ruckler",
    FREEZES_ONLY = "den einzigen Ruckler",

    FOUND_BLAMED = "%s beeinflusste %s",
    FOUND_BLAMED_HELP = "Der schlimmste: %s.",
    FOUND_ALL_COMBAT = "Alle im Kampf.",
    FOUND_SOME_COMBAT = "%d im Kampf.",
    FOUND_NO_COMBAT = "Keiner im Kampf.",
    FOUND_GAME = "Das Spiel selbst verursachte %s",
    FOUND_GAME_HELP = "Addons zu entfernen würde daran kaum etwas ändern.",
    FOUND_RATE = "In den schlimmsten Momenten hattet Ihr %s FPS",
    FOUND_RATE_HELP = "Im Durchschnitt waren es %s.",
    FOUND_SHARE = "Eure Addons brauchen %s jedes Bildes",
    FOUND_SHARE_HELP = "Am meisten %s: %s von %s.",
    FOUND_GROWTH = "%s ist um %s gewachsen",
    FOUND_GROWTH_HELP = "Das kann normal sein. Wächst es an jedem Ort, sagt es seinem Ersteller.",
    FOUND_LATENCY = "Das Netzwerk war gut: %s",
    FOUND_LATENCY_SLOW = "Das Netzwerk war langsam: %s",
    FOUND_LATENCY_HELP = "Der schlimmste Moment: %s.",
    FOUND_NOTHING = "Zu diesem Moment gibt es nichts zu sagen.",
    FOUND_SEE = "Ansehen",

    FREEZE_TITLE = "Bei %s stand das Spiel %s still",
    FREEZE_GAME = "Das Spiel selbst",
    FREEZE_OTHERS = "Andere Addons",

    COLUMN_WHEN = "Wann",
    COLUMN_WHERE = "Wo",
    COLUMN_LENGTH = "Dauer",
    COLUMN_RATE = "FPS",
    COLUMN_FREEZES = "Ruckler",
    COLUMN_MOST = "Meiste Ruckler",

    HELP_RATE = "Die Bilder pro Sekunde im Durchschnitt.",
    HELP_FREEZES = "Die Bilder, die viel länger als üblich gedauert haben.",
    HELP_MOST = "Das Addon, das bei den meisten Rucklern mindestens ein Viertel brauchte. Ohne Namen war es keines.",

    DAY_TODAY = "Heute %s",
    DAY_YESTERDAY = "Gestern %s",

    OPTION_WARN = "Beim Einloggen warnen, wenn das Spiel eingefroren war",

    COMMAND_MEASURING = "AddonCheckup misst noch. Das Fenster öffnet sich danach.",
    COMMAND_COMBAT = "AddonCheckup: Das Fenster öffnet sich nach dem Kampf.",
    COMMAND_NO_PROFILER = "AddonCheckup: Dieses Spiel misst seine Addons nicht, daher gibt es nichts zu zeigen.",
    COMMAND_DEMO = "AddonCheckup: Dies ist ein Beispiel, und diese Addons gibt es nicht. Eure zeigt /checkup.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_PERCENT = "%s %%",
    UNIT_KILOBYTES = "%s KB",
    UNIT_MEGABYTES = "%s MB",
}
