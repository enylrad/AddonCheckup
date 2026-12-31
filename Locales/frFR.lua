-- AddonCheckup - French texts.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.frFR = {
    WINDOW_FROZEN = "Le jeu est resté figé %s à la connexion",
    WINDOW_SMOOTH = "Le jeu ne s'est pas figé à la connexion",
    PART_OTHERS = "Autres addons %s",
    PART_GAME = "Le jeu lui-même %s",

    FILTER_SEARCH = "Chercher un addon ou un créateur",
    FILTER_BUTTON = "Filtre",
    FILTER_BUTTON_COUNT = "Filtre (%d)",
    FILTER_CREATOR = "Créateur",
    FILTER_NO_CREATOR = "Sans créateur",
    FILTER_HIDE = "Masquer",
    FILTER_QUIET = "Ceux qui ne figent pas",
    FILTER_SKIPPED = "Les ignorés",
    FILTER_CLEAR = "Effacer les filtres",
    FILTER_EMPTY = "Aucun addon ne correspond au filtre.",

    GROUP_BUTTON = "Grouper",
    GROUP_NONE = "Ne pas grouper",
    GROUP_FAMILY = "Par famille",
    GROUP_CREATOR = "Par créateur",

    GRADE_POOR = "Rouge : plus d'une seconde",
    GRADE_FAIR = "Orange : cela se remarque",
    GRADE_GOOD = "Vert : à peine perceptible",

    SUM_ALL = "Vos %d addons occupent %s de mémoire et rallongent la connexion de %s. AddonCheckup : %s",
    SUM_SEEN = "%d de vos %d addons occupent %s de mémoire et rallongent la connexion de %s",

    COLUMN_SCORE = "Note",
    COLUMN_NAME = "Addon",
    COLUMN_FREEZE = "Blocage",
    COLUMN_LOAD = "Charg.",
    COLUMN_MEMORY = "Mémoire",
    COLUMN_HISTORY = "Dernières",

    HELP_SCORE = "De 0 à 100, selon le temps pendant lequel l'addon fige d'habitude le jeu à la connexion.",
    HELP_GRADES = "Vert : à peine visible. Orange : jusqu'à une seconde. Rouge : plus d'une seconde.",
    HELP_FREEZE = "Le temps pendant lequel il a figé le jeu, une fois l'écran de chargement passé.",
    HELP_LOAD = "Le temps de chargement de ses fichiers, derrière l'écran de chargement.",
    HELP_MEMORY = "La mémoire qu'il utilise maintenant.",
    HELP_HISTORY = "Les dernières connexions, la plus récente à droite.",
    HELP_PATTERN = "Toujours rouge : cela arrive toujours. Un seul : c'était ponctuel. Un /reload ne compte pas.",

    ROW_CREATOR = "Créateur : %s",
    ROW_WORST = "Son plus long blocage : %s",
    ROW_USUAL = "D'habitude, aux dernières connexions : %s",
    ROW_SHARED = "Le travail d'une bibliothèque que plusieurs addons partagent n'est compté que pour un seul.",

    SKIP_QUESTION = "Ignorer cet addon dans l'analyse ?",
    SKIP_YES = "Ignorer",
    SKIP_NO = "Continuer d'avertir",
    SKIP_NAME = "%s (ignoré)",
    SKIP_NOTE = "Il ne déclenche pas d'avertissement.",
    SKIP_UNDO = "Avertir à nouveau",

    COPY_BUTTON = "Copier le rapport",
    COPY_HELP = "Appuyez sur Ctrl+C pour copier ce que montre la liste.",
    COPY_CLOSE = "Fermer",

    TAB_LOGIN = "À la connexion",
    TAB_PLAY = "En jeu",

    PLACES_TITLE = "Vos parties",
    PLACES_HELP = "AddonCheckup mesure pendant que vous jouez et enregistre chaque lieu quand vous le quittez.",
    PLACES_EMPTY = "Rien n'est encore enregistré. Un lieu l'est quand vous le quittez, après une minute.",
    PLACES_DELETE = "Effacer",
    PLACES_SURE = "Sûr ?",
    PLACES_SIZE = "Le journal occupe %s, et jamais plus de %s.",
    PLACES_CLEAR = "Tout effacer",
    PLACES_CLEAR_SURE = "Sûr ? Tout effacer",

    RESULT_BACK = "Retour",

    CARD_RATE = "IPS en moyenne",
    CARD_LOW = "IPS au pire",
    CARD_FREEZES = "blocages",
    CARD_SHARE = "pris par les addons",
    CARD_LATENCY = "de réseau",

    MOMENT_WHOLE = "Toute la partie",
    MOMENT_COMBAT = "En combat",
    MOMENT_QUIET = "Hors combat",

    FREEZES_OF = "%d des %d blocages",
    FREEZES_LONGEST = "%d des %d plus longs blocages",
    FREEZES_ONLY = "l'unique blocage",

    FOUND_BLAMED = "%s a pesé dans %s",
    FOUND_BLAMED_HELP = "Le pire, de %s.",
    FOUND_ALL_COMBAT = "Tous en combat.",
    FOUND_SOME_COMBAT = "%d en combat.",
    FOUND_NO_COMBAT = "Aucun en combat.",
    FOUND_GAME = "Le jeu lui-même a causé %s",
    FOUND_GAME_HELP = "Retirer des addons n'y changerait presque rien.",
    FOUND_RATE = "Aux pires moments, vous aviez %s IPS",
    FOUND_RATE_HELP = "En moyenne, il y en avait %s.",
    FOUND_SHARE = "Vos addons prennent %s de chaque image",
    FOUND_SHARE_HELP = "Le plus gourmand, %s : %s sur %s.",
    FOUND_GROWTH = "%s a grossi de %s",
    FOUND_GROWTH_HELP = "Cela peut être normal. S'il grossit à chaque partie, prévenez son créateur.",
    FOUND_LATENCY = "Le réseau allait bien : %s",
    FOUND_LATENCY_SLOW = "Le réseau était lent : %s",
    FOUND_LATENCY_HELP = "Le pire moment a été de %s.",
    FOUND_NOTHING = "Il n'y a rien à dire de ce moment.",
    FOUND_SEE = "Voir",

    FREEZE_TITLE = "À %s le jeu s'est arrêté %s",
    FREEZE_GAME = "Le jeu lui-même",
    FREEZE_OTHERS = "Autres addons",

    COLUMN_WHEN = "Quand",
    COLUMN_WHERE = "Où",
    COLUMN_LENGTH = "Durée",
    COLUMN_RATE = "IPS",
    COLUMN_FREEZES = "Blocages",
    COLUMN_MOST = "Plus de blocages",

    HELP_RATE = "Les images par seconde, en moyenne.",
    HELP_FREEZES = "Les images qui ont pris bien plus de temps que d'habitude.",
    HELP_MOST = "L'addon qui a pris au moins un quart du plus grand nombre de blocages. Sans nom, aucun ne l'a fait.",

    DAY_TODAY = "Auj. %s",
    DAY_YESTERDAY = "Hier %s",

    OPTION_WARN = "M'avertir à la connexion si le jeu s'est figé",

    COMMAND_MEASURING = "AddonCheckup mesure encore. La fenêtre s'ouvrira à la fin.",
    COMMAND_COMBAT = "AddonCheckup : la fenêtre s'ouvrira à la fin du combat.",
    COMMAND_NO_PROFILER = "AddonCheckup : ce jeu ne mesure pas ses addons, il n'y a donc rien à montrer.",
    COMMAND_DEMO = "AddonCheckup : ceci est un exemple, et ces addons n'existent pas. Pour les vôtres : /checkup.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_PERCENT = "%s %%",
    UNIT_KILOBYTES = "%s Ko",
    UNIT_MEGABYTES = "%s Mo",
}
