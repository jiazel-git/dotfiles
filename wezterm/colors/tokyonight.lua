-- stylua: ignore
local night = {
    bg             = '#1a1b26',
    bg_dark        = '#16161e',
    bg_highlight   = '#292e42',
    terminal_black = '#414868',
    fg             = '#c0caf5',
    fg_dark        = '#a9b1d6',
    comment        = '#545c7e',
    blue           = '#7aa2f7',
    cyan           = '#7dcfff',
    magenta        = '#bb9af7',
    orange         = '#ff9e64',
    yellow         = '#e0af68',
    green          = '#9ece6a',
    red            = '#f7768e',
}

local colorscheme = {
    foreground = night.fg,
    background = night.bg,
    cursor_bg = night.fg,
    cursor_border = night.fg,
    cursor_fg = night.bg,
    selection_bg = '#283457',
    selection_fg = night.fg,
    ansi = {
        '#15161e', -- black
        '#f7768e', -- red
        '#9ece6a', -- green
        '#e0af68', -- yellow
        '#7aa2f7', -- blue
        '#bb9af7', -- magenta/purple
        '#7dcfff', -- cyan
        '#a9b1d6', -- white
    },
    brights = {
        '#414868', -- black
        '#ff899d', -- red
        '#9fe044', -- green
        '#faba4a', -- yellow
        '#8db0ff', -- blue
        '#c7a9ff', -- magenta/purple
        '#a4daff', -- cyan
        '#c0caf5', -- white
    },
    tab_bar = {
        background = night.bg,
        inactive_tab_edge = night.bg_dark,
        active_tab = {
            bg_color = night.blue,
            fg_color = night.bg_dark,
        },
        inactive_tab = {
            bg_color = night.bg_highlight,
            fg_color = night.comment,
        },
        inactive_tab_hover = {
            bg_color = night.bg_highlight,
            fg_color = night.blue,
        },
        new_tab = {
            bg_color = night.bg,
            fg_color = night.blue,
        },
        new_tab_hover = {
            bg_color = night.bg,
            fg_color = night.blue,
            intensity = 'Bold',
        },
    },
    visual_bell = night.red,
    indexed = {
        [16] = night.orange,
        [17] = night.fg_dark,
    },
    scrollbar_thumb = night.bg_highlight,
    split = night.blue,
    compose_cursor = night.orange,
}

return colorscheme
