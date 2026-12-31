-- AddonCheckup - Portuguese texts, the ones of Brazil: the client has no others.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.ptBR = {
    WINDOW_FROZEN = "O jogo ficou congelado por %s ao entrar",
    WINDOW_SMOOTH = "O jogo não congelou ao entrar",
    PART_OTHERS = "Outros addons %s",
    PART_GAME = "O próprio jogo %s",

    FILTER_SEARCH = "Buscar addon ou criador",
    FILTER_BUTTON = "Filtro",
    FILTER_BUTTON_COUNT = "Filtro (%d)",
    FILTER_CREATOR = "Criador",
    FILTER_NO_CREATOR = "Sem criador",
    FILTER_HIDE = "Ocultar",
    FILTER_QUIET = "Os que não congelam",
    FILTER_SKIPPED = "Os ignorados",
    FILTER_CLEAR = "Limpar filtros",
    FILTER_EMPTY = "Nenhum addon atende ao filtro.",

    GROUP_BUTTON = "Agrupar",
    GROUP_NONE = "Não agrupar",
    GROUP_FAMILY = "Por família",
    GROUP_CREATOR = "Por criador",

    GRADE_POOR = "Vermelho: mais de um segundo",
    GRADE_FAIR = "Laranja: dá para notar",
    GRADE_GOOD = "Verde: quase não se nota",

    SUM_ALL = "Seus %d addons ocupam %s de memória e atrasam a entrada em %s. AddonCheckup: %s",
    SUM_SEEN = "%d dos seus %d addons ocupam %s de memória e atrasam a entrada em %s",

    COLUMN_SCORE = "Nota",
    COLUMN_NAME = "Addon",
    COLUMN_FREEZE = "Travadas",
    COLUMN_LOAD = "Carga",
    COLUMN_MEMORY = "Memória",
    COLUMN_HISTORY = "Últimas",

    HELP_SCORE = "De 0 a 100, conforme o tempo que o addon costuma congelar o jogo ao entrar.",
    HELP_GRADES = "Verde: quase não se nota. Laranja: até um segundo. Vermelho: mais de um segundo.",
    HELP_FREEZE = "Quanto tempo congelou o jogo, já sem a tela de carregamento.",
    HELP_LOAD = "Quanto tempo seus arquivos levaram para carregar, atrás da tela de carregamento.",
    HELP_MEMORY = "A memória que ele usa agora.",
    HELP_HISTORY = "As últimas entradas, a mais recente à direita.",
    HELP_PATTERN = "Sempre vermelho: acontece sempre. Só um: foi só dessa vez. Um /reload não conta.",

    ROW_CREATOR = "Criador: %s",
    ROW_WORST = "Sua travada mais longa: %s",
    ROW_USUAL = "O normal nas últimas entradas: %s",
    ROW_SHARED = "O trabalho de uma biblioteca que vários addons compartilham é contado em apenas um deles.",

    SKIP_QUESTION = "Ignorar este addon na verificação?",
    SKIP_YES = "Ignorar",
    SKIP_NO = "Continuar avisando",
    SKIP_NAME = "%s (ignorado)",
    SKIP_NOTE = "Ele não é motivo para avisar.",
    SKIP_UNDO = "Voltar a avisar",

    COPY_BUTTON = "Copiar relatório",
    COPY_HELP = "Pressione Ctrl+C para copiar o que a lista mostra.",
    COPY_CLOSE = "Fechar",

    TAB_LOGIN = "Ao entrar",
    TAB_PLAY = "Jogando",

    PLACES_TITLE = "Suas partidas",
    PLACES_HELP = "O AddonCheckup mede enquanto você joga e salva cada lugar quando você sai dele.",
    PLACES_EMPTY = "Ainda não há nada salvo. Um lugar é salvo quando você sai dele, se ficou lá um minuto.",
    PLACES_DELETE = "Excluir",
    PLACES_SURE = "Certeza?",
    PLACES_SIZE = "O registro ocupa %s, e nunca mais de %s.",
    PLACES_CLEAR = "Excluir tudo",
    PLACES_CLEAR_SURE = "Certeza? Excluir tudo",

    RESULT_BACK = "Voltar",

    CARD_RATE = "QPS em média",
    CARD_LOW = "QPS no pior",
    CARD_FREEZES = "travadas",
    CARD_SHARE = "gastam os addons",
    CARD_LATENCY = "de rede",

    MOMENT_WHOLE = "A partida toda",
    MOMENT_COMBAT = "Em combate",
    MOMENT_QUIET = "Fora de combate",

    FREEZES_OF = "%d das %d travadas",
    FREEZES_LONGEST = "%d das %d travadas mais longas",
    FREEZES_ONLY = "uma só travada",

    FOUND_BLAMED = "%s pesou em %s",
    FOUND_BLAMED_HELP = "A pior, de %s.",
    FOUND_ALL_COMBAT = "Todas em combate.",
    FOUND_SOME_COMBAT = "%d em combate.",
    FOUND_NO_COMBAT = "Nenhuma em combate.",
    FOUND_GAME = "O próprio jogo causou %s",
    FOUND_GAME_HELP = "Tirar addons quase não mudaria isso.",
    FOUND_RATE = "Nos piores momentos você teve %s QPS",
    FOUND_RATE_HELP = "Em média foram %s.",
    FOUND_SHARE = "Seus addons gastam %s de cada quadro",
    FOUND_SHARE_HELP = "O que mais gasta, %s: %s de %s.",
    FOUND_GROWTH = "%s cresceu %s",
    FOUND_GROWTH_HELP = "Pode ser normal. Se crescer em cada partida, avise o criador.",
    FOUND_LATENCY = "A rede foi bem: %s",
    FOUND_LATENCY_SLOW = "A rede foi lenta: %s",
    FOUND_LATENCY_HELP = "O pior momento foi de %s.",
    FOUND_NOTHING = "Não há nada a contar deste momento.",
    FOUND_SEE = "Ver",

    FREEZE_TITLE = "Em %s o jogo parou por %s",
    FREEZE_GAME = "O próprio jogo",
    FREEZE_OTHERS = "Outros addons",

    COLUMN_WHEN = "Quando",
    COLUMN_WHERE = "Onde",
    COLUMN_LENGTH = "Durou",
    COLUMN_RATE = "QPS",
    COLUMN_FREEZES = "Travadas",
    COLUMN_MOST = "Mais travadas",

    HELP_RATE = "Os quadros por segundo, em média.",
    HELP_FREEZES = "Os quadros que demoraram muito mais que os normais.",
    HELP_MOST = "O addon que ocupou ao menos um quarto de mais travadas. Sem nome, não foi nenhum.",

    DAY_TODAY = "Hoje %s",
    DAY_YESTERDAY = "Ontem %s",

    OPTION_WARN = "Avisar ao entrar se o jogo congelou",

    COMMAND_MEASURING = "O AddonCheckup ainda está medindo. A janela abrirá no final.",
    COMMAND_COMBAT = "AddonCheckup: a janela abrirá quando o combate acabar.",
    COMMAND_NO_PROFILER = "AddonCheckup: este jogo não mede seus addons, então não há nada para mostrar.",
    COMMAND_DEMO = "AddonCheckup: isto é um exemplo, e estes addons não existem. Digite /checkup para ver os seus.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
    UNIT_PERCENT = "%s%%",
    UNIT_KILOBYTES = "%s KB",
    UNIT_MEGABYTES = "%s MB",
}
