-- Lualine color palette based on Tokyo Night
local M = {}

function M.get()
    local style = require("tokyonight.config").options.style
    local colors = require("tokyonight.colors").setup({ style = style })

    return {
        -- Base colors
        BG = "NONE",
        FG = colors.fg,

        -- Accent colors
        YELLOW = colors.yellow,
        CYAN = colors.cyan,
        DARKBLUE = colors.blue0,
        GREEN = colors.green,
        ORANGE = colors.orange,
        VIOLET = colors.magenta,
        MAGENTA = colors.purple,
        BLUE = colors.blue,
        RED = colors.red,

        -- Extra tokyonight colors
        SKY = colors.blue2,
        LAVENDER = colors.blue1,
        FLAMINGO = colors.magenta2,
        ROSEWATER = colors.red,
        MAROON = colors.red1,

        -- Git status colors (same as gitsigns)
        GIT_ADD = colors.git.add,
        GIT_CHANGE = colors.git.change,
        GIT_DELETE = colors.git.delete,

        -- Surface colors
        BASE = colors.black,
        MANTLE = colors.bg_dark,
        CRUST = colors.bg_dark1,
        SURFACE0 = colors.bg_dark,
        SURFACE1 = colors.bg_highlight,
        SURFACE2 = colors.terminal_black,
        OVERLAY0 = colors.comment,
        OVERLAY1 = colors.dark5,
        OVERLAY2 = colors.dark3,
        SUBTEXT0 = colors.fg_dark,
        SUBTEXT1 = colors.comment,
        TEXT = colors.fg,
    }
end

return M
