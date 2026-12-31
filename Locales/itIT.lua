-- AddonCheckup - Italian texts.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.itIT = {
    WINDOW_FROZEN = "Il gioco è rimasto bloccato per %s all'accesso",
    WINDOW_SMOOTH = "Il gioco non si è bloccato all'accesso",
    PART_OTHERS = "Altri addon %s",
    PART_GAME = "Il gioco stesso %s",

    FILTER_SEARCH = "Cerca addon o creatore",
    FILTER_BUTTON = "Filtro",
    FILTER_BUTTON_COUNT = "Filtro (%d)",
    FILTER_CREATOR = "Creatore",
    FILTER_NO_CREATOR = "Senza creatore",
    FILTER_HIDE = "Nascondi",
    FILTER_QUIET = "Quelli che non bloccano",
    FILTER_SKIPPED = "Quelli ignorati",
    FILTER_CLEAR = "Togli i filtri",
    FILTER_EMPTY = "Nessun addon corrisponde al filtro.",

    GROUP_BUTTON = "Raggruppa",
    GROUP_NONE = "Non raggruppare",
    GROUP_FAMILY = "Per famiglia",
    GROUP_CREATOR = "Per creatore",

    GRADE_POOR = "Rosso: più di un secondo",
    GRADE_FAIR = "Arancione: si nota",
    GRADE_GOOD = "Verde: si nota appena",

    SUM_ALL = "I tuoi %d addon occupano %s di memoria e allungano l'accesso di %s. AddonCheckup: %s",
    SUM_SEEN = "%d dei tuoi %d addon occupano %s di memoria e allungano l'accesso di %s",

    COLUMN_SCORE = "Voto",
    COLUMN_NAME = "Addon",
    COLUMN_FREEZE = "Blocchi",
    COLUMN_LOAD = "Carica",
    COLUMN_MEMORY = "Memoria",
    COLUMN_HISTORY = "Ultimi",

    HELP_SCORE = "Da 0 a 100, in base a quanto l'addon blocca di solito il gioco all'accesso.",
    HELP_GRADES = "Verde: si nota appena. Arancione: fino a un secondo. Rosso: più di un secondo.",
    HELP_FREEZE = "Per quanto ha bloccato il gioco, finita la schermata di caricamento.",
    HELP_LOAD = "Quanto hanno impiegato i suoi file a caricarsi, dietro la schermata di caricamento.",
    HELP_MEMORY = "La memoria che usa adesso.",
    HELP_HISTORY = "Gli ultimi accessi, il più recente a destra.",
    HELP_PATTERN = "Sempre rosso: succede sempre. Uno solo: è stato solo quella volta. Un /reload non conta.",

    ROW_CREATOR = "Creatore: %s",
    ROW_WORST = "Il suo blocco più lungo: %s",
    ROW_USUAL = "Di solito, negli ultimi accessi: %s",
    ROW_SHARED = "Il lavoro di una libreria condivisa da più addon viene contato in uno solo di essi.",

    SKIP_QUESTION = "Ignorare questo addon nel controllo?",
    SKIP_YES = "Ignora",
    SKIP_NO = "Continua ad avvisare",
    SKIP_NAME = "%s (ignorato)",
    SKIP_NOTE = "Non è un motivo per avvisare.",
    SKIP_UNDO = "Avvisa di nuovo",

    COPY_BUTTON = "Copia resoconto",
    COPY_HELP = "Premi Ctrl+C per copiare ciò che mostra la lista.",
    COPY_CLOSE = "Chiudi",

    TAB_LOGIN = "All'accesso",
    TAB_PLAY = "In gioco",

    PLACES_TITLE = "Le tue partite",
    PLACES_HELP = "AddonCheckup misura mentre giochi e salva ogni luogo quando lo lasci.",
    PLACES_EMPTY = "Non c'è ancora nulla di salvato. Un luogo si salva quando lo lasci, se ci sei stato un minuto.",
    PLACES_DELETE = "Elimina",
    PLACES_SURE = "Sicuro?",
    PLACES_SIZE = "Il registro occupa %s, e mai più di %s.",
    PLACES_CLEAR = "Elimina tutto",
    PLACES_CLEAR_SURE = "Sicuro? Elimina tutto",

    RESULT_BACK = "Indietro",

    CARD_RATE = "FPS in media",
    CARD_LOW = "FPS al peggio",
    CARD_FREEZES = "blocchi",
    CARD_SHARE = "usano gli addon",
    CARD_LATENCY = "di rete",

    MOMENT_WHOLE = "Tutta la partita",
    MOMENT_COMBAT = "In combattimento",
    MOMENT_QUIET = "Fuori dal combattimento",

    FREEZES_OF = "%d dei %d blocchi",
    FREEZES_LONGEST = "%d dei %d blocchi più lunghi",
    FREEZES_ONLY = "un solo blocco",

    FOUND_BLAMED = "%s ha pesato in %s",
    FOUND_BLAMED_HELP = "Il peggiore, di %s.",
    FOUND_ALL_COMBAT = "Tutti in combattimento.",
    FOUND_SOME_COMBAT = "%d in combattimento.",
    FOUND_NO_COMBAT = "Nessuno in combattimento.",
    FOUND_GAME = "Il gioco stesso ha causato %s",
    FOUND_GAME_HELP = "Togliere addon non cambierebbe quasi nulla.",
    FOUND_RATE = "Nei momenti peggiori avevi %s FPS",
    FOUND_RATE_HELP = "In media erano %s.",
    FOUND_SHARE = "I tuoi addon usano il %s di ogni fotogramma",
    FOUND_SHARE_HELP = "Il più pesante, %s: %s su %s.",
    FOUND_GROWTH = "%s è cresciuto di %s",
    FOUND_GROWTH_HELP = "Può essere normale. Se cresce in ogni partita, avvisa il suo creatore.",
    FOUND_LATENCY = "La rete andava bene: %s",
    FOUND_LATENCY_SLOW = "La rete era lenta: %s",
    FOUND_LATENCY_HELP = "Il momento peggiore è stato di %s.",
    FOUND_NOTHING = "Non c'è nulla da dire di questo momento.",
    FOUND_SEE = "Vedi",

    FREEZE_TITLE = "A %s il gioco si è fermato per %s",
    FREEZE_GAME = "Il gioco stesso",
    FREEZE_OTHERS = "Altri addon",

    COLUMN_WHEN = "Quando",
    COLUMN_WHERE = "Dove",
    COLUMN_LENGTH = "Durata",
    COLUMN_RATE = "FPS",
    COLUMN_FREEZES = "Blocchi",
    COLUMN_MOST = "Più blocchi",

    HELP_RATE = "I fotogrammi al secondo, in media.",
    HELP_FREEZES = "I fotogrammi che hanno impiegato molto più del solito.",
    HELP_MOST = "L'addon che ha occupato almeno un quarto di più blocchi. Senza nome, non è stato nessuno.",

    DAY_TODAY = "Oggi %s",
    DAY_YESTERDAY = "Ieri %s",

    OPTION_WARN = "Avvisami all'accesso se il gioco si è bloccato",

    COMMAND_MEASURING = "AddonCheckup sta ancora misurando. La finestra si aprirà alla fine.",
    COMMAND_COMBAT = "AddonCheckup: la finestra si aprirà alla fine del combattimento.",
    COMMAND_NO_PROFILER = "AddonCheckup: questo gioco non misura i suoi addon, quindi non c'è nulla da mostrare.",
    COMMAND_DEMO = "AddonCheckup: questo è un esempio, e questi addon non esistono. Scrivi /checkup per vedere i tuoi.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_PERCENT = "%s%%",
    UNIT_KILOBYTES = "%s KB",
    UNIT_MEGABYTES = "%s MB",
}
