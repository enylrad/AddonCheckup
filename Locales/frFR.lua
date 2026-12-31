-- SlowBoot - French texts.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.frFR = {
    WINDOW_FROZEN = "Le jeu est resté figé %s à la connexion",
    WINDOW_SMOOTH = "Le jeu ne s'est pas figé à la connexion",
    WINDOW_OWN = "SlowBoot a pris %s",
    PART_OTHERS = "Autres addons %s",
    PART_GAME = "Le jeu lui-même %s",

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

    ROW_WORST = "Son plus long blocage : %s",
    ROW_USUAL = "D'habitude, aux dernières connexions : %s",
    ROW_SHARED = "Le travail d'une bibliothèque que plusieurs addons partagent n'est compté que pour un seul.",

    SKIP_QUESTION = "Ignorer cet addon dans l'analyse ?",
    SKIP_YES = "Ignorer",
    SKIP_NO = "Continuer d'avertir",
    SKIP_NAME = "%s (ignoré)",
    SKIP_NOTE = "Il ne déclenche pas d'avertissement.",
    SKIP_UNDO = "Avertir à nouveau",

    OPTION_WARN = "M'avertir à la connexion si le jeu s'est figé",

    COMMAND_MEASURING = "SlowBoot mesure encore. La fenêtre s'ouvrira à la fin.",
    COMMAND_COMBAT = "SlowBoot : la fenêtre s'ouvrira à la fin du combat.",
    COMMAND_NO_PROFILER = "SlowBoot : ce jeu ne mesure pas ses addons, il n'y a donc rien à montrer.",
    COMMAND_DEMO = "SlowBoot : ceci est un exemple, et ces addons n'existent pas. Pour les vôtres : /slowboot.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_MEGABYTES = "%s Mo",
}
