-- SlowBoot - Portuguese texts, the ones of Brazil: the client has no others.
local _, ns = ...

ns.Locales = ns.Locales or {}
ns.Locales.ptBR = {
    WINDOW_FROZEN = "O jogo ficou congelado por %s ao entrar",
    WINDOW_SMOOTH = "O jogo não congelou ao entrar",
    WINDOW_OWN = "O SlowBoot gastou %s",
    PART_OTHERS = "Outros addons %s",
    PART_GAME = "O próprio jogo %s",

    OPTION_WARN = "Avisar ao entrar se o jogo congelou",

    COMMAND_MEASURING = "O SlowBoot ainda está medindo. A janela abrirá no final.",
    COMMAND_COMBAT = "SlowBoot: a janela abrirá quando o combate acabar.",
    COMMAND_NO_PROFILER = "SlowBoot: este jogo não mede seus addons, então não há nada para mostrar.",

    DECIMAL_SEPARATOR = ",",
    UNIT_SECONDS = "%s s",
    UNIT_MILLISECONDS = "%s ms",
}
