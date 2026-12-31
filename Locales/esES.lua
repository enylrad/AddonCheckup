-- AddonCheckup - Spanish texts, the ones of Spain.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.esES = {
    WINDOW_FROZEN = "El juego se quedó congelado %s al entrar",
    WINDOW_SMOOTH = "El juego no se congeló al entrar",
    PART_OTHERS = "Otros addons %s",
    PART_GAME = "El propio juego %s",

    FILTER_SEARCH = "Buscar addon o creador",
    FILTER_BUTTON = "Filtro",
    FILTER_BUTTON_COUNT = "Filtro (%d)",
    FILTER_CREATOR = "Creador",
    FILTER_NO_CREATOR = "Sin creador",
    FILTER_HIDE = "Ocultar",
    FILTER_QUIET = "Los que no congelan",
    FILTER_SKIPPED = "Los omitidos",
    FILTER_CLEAR = "Quitar filtros",
    FILTER_EMPTY = "Ningún addon cumple el filtro.",

    GROUP_BUTTON = "Agrupar",
    GROUP_NONE = "Sin agrupar",
    GROUP_FAMILY = "Por familia",
    GROUP_CREATOR = "Por creador",

    GRADE_POOR = "Rojo: más de un segundo",
    GRADE_FAIR = "Naranja: se nota",
    GRADE_GOOD = "Verde: apenas se nota",

    SUM_ALL = "Tus %d addons ocupan %s de memoria y te retrasan la carga en %s. AddonCheckup: %s",
    SUM_SEEN = "%d de tus %d addons ocupan %s de memoria y te retrasan la carga en %s",

    COLUMN_SCORE = "Nota",
    COLUMN_NAME = "Addon",
    COLUMN_FREEZE = "Tirones",
    COLUMN_LOAD = "Carga",
    COLUMN_MEMORY = "Memoria",
    COLUMN_HISTORY = "Últimas",

    HELP_SCORE = "De 0 a 100, según cuánto congela el juego normalmente al entrar.",
    HELP_GRADES = "Verde: apenas se nota. Naranja: hasta un segundo. Rojo: más de un segundo.",
    HELP_FREEZE = "Cuánto congeló el juego, ya sin la pantalla de carga.",
    HELP_LOAD = "Cuánto tardaron en cargar sus archivos, detrás de la pantalla de carga.",
    HELP_MEMORY = "La memoria que usa ahora.",
    HELP_HISTORY = "Las últimas entradas, la más reciente a la derecha.",
    HELP_PATTERN = "Siempre rojo: pasa siempre. Uno solo: fue puntual. Un /reload no cuenta.",

    ROW_CREATOR = "Creador: %s",
    ROW_WORST = "Su tirón más largo: %s",
    ROW_USUAL = "Lo normal en las últimas entradas: %s",
    ROW_SHARED = "El trabajo de una biblioteca que comparten varios addons se cuenta solo en uno de ellos.",

    SKIP_QUESTION = "¿Omitir este addon del check?",
    SKIP_YES = "Omitir",
    SKIP_NO = "Seguir avisando",
    SKIP_NAME = "%s (omitido)",
    SKIP_NOTE = "No cuenta para avisar.",
    SKIP_UNDO = "Volver a avisar",

    COPY_BUTTON = "Copiar informe",
    COPY_HELP = "Pulsa Ctrl+C para copiar lo que muestra la lista.",
    COPY_CLOSE = "Cerrar",

    TAB_LOGIN = "Al entrar",
    TAB_PLAY = "Jugando",

    PLACES_TITLE = "Tus partidas",
    PLACES_HELP = "AddonCheckup mide mientras juegas y guarda cada sitio al salir de él.",
    PLACES_EMPTY = "Aún no hay nada guardado. Un sitio se guarda al salir de él, si has estado un minuto.",
    PLACES_DELETE = "Borrar",
    PLACES_SURE = "¿Seguro?",
    PLACES_SIZE = "El registro ocupa %s, y nunca más de %s.",
    PLACES_CLEAR = "Borrar todo",
    PLACES_CLEAR_SURE = "¿Seguro? Borrar todo",

    RESULT_BACK = "Atrás",

    CARD_RATE = "FPS de media",
    CARD_LOW = "FPS en lo peor",
    CARD_FREEZES = "tirones",
    CARD_SHARE = "gastan los addons",
    CARD_LATENCY = "de red",

    MOMENT_WHOLE = "Toda la partida",
    MOMENT_COMBAT = "En combate",
    MOMENT_QUIET = "Fuera de combate",

    FREEZES_OF = "%d de los %d tirones",
    FREEZES_LONGEST = "%d de los %d tirones más largos",
    FREEZES_ONLY = "el único tirón",

    FOUND_BLAMED = "%s pesó en %s",
    FOUND_BLAMED_HELP = "El peor, de %s.",
    FOUND_ALL_COMBAT = "Todos en combate.",
    FOUND_SOME_COMBAT = "%d en combate.",
    FOUND_NO_COMBAT = "Ninguno en combate.",
    FOUND_GAME = "El propio juego hizo %s",
    FOUND_GAME_HELP = "Quitar addons apenas los cambiaría.",
    FOUND_RATE = "En los peores momentos tuviste %s FPS",
    FOUND_RATE_HELP = "De media fueron %s.",
    FOUND_SHARE = "Tus addons gastan el %s de cada fotograma",
    FOUND_SHARE_HELP = "El que más, %s: %s de %s.",
    FOUND_GROWTH = "%s creció %s",
    FOUND_GROWTH_HELP = "Puede ser normal. Si crece en cada partida, avisa a su creador.",
    FOUND_LATENCY = "La red fue bien: %s",
    FOUND_LATENCY_SLOW = "La red fue lenta: %s",
    FOUND_LATENCY_HELP = "El peor momento fue de %s.",
    FOUND_NOTHING = "No hay nada que contar de este momento.",
    FOUND_SEE = "Ver",

    FREEZE_TITLE = "En %s el juego se paró %s",
    FREEZE_GAME = "El propio juego",
    FREEZE_OTHERS = "Otros addons",

    COLUMN_WHEN = "Cuándo",
    COLUMN_WHERE = "Dónde",
    COLUMN_LENGTH = "Duró",
    COLUMN_RATE = "FPS",
    COLUMN_FREEZES = "Tirones",
    COLUMN_MOST = "Más tirones",

    HELP_RATE = "Los fotogramas por segundo, de media.",
    HELP_FREEZES = "Los fotogramas que tardaron mucho más que los normales.",
    HELP_MOST = "El addon que se llevó al menos una cuarta parte de más tirones. Si no hay nombre, no fue ninguno.",

    DAY_TODAY = "Hoy %s",
    DAY_YESTERDAY = "Ayer %s",

    OPTION_WARN = "Avisar al entrar si hubo tirones",

    COMMAND_MEASURING = "AddonCheckup sigue midiendo. La ventana se abrirá al acabar.",
    COMMAND_COMBAT = "AddonCheckup: la ventana se abrirá cuando acabe el combate.",
    COMMAND_NO_PROFILER = "AddonCheckup: este juego no mide sus addons, así que no hay nada que mostrar.",
    COMMAND_DEMO = "AddonCheckup: esto es un ejemplo, y estos addons no existen. Escribe /checkup para ver los tuyos.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_PERCENT = "%s %%",
    UNIT_KILOBYTES = "%s KB",
    UNIT_MEGABYTES = "%s MB",
}
