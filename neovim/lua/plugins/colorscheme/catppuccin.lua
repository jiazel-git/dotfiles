local opts = {}

opts.transparent_background = true

opts.float = {
    transparent = true,
    solid = true,
}

opts.integrations = {
    gitsigns = true,
    neotree = true,
    treesitter = true,
    mini = {
        enabled = true,
        indentscope_color = "",
    },
    mason = true,
    rainbow_delimiters = true,
    blink_cmp = {
        style = "bordered",
    },
    flash = true,
    markdown = true,
    noice = true,
    which_key = true,
    navic = { enabled = true, custom_bg = "" },
    snacks = {
        enabled = true,
        indentscope_color = "lavender",
    },
}

return {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    event = "VeryLazy",
    opts = opts,
    config = function(_, opts)
        require("catppuccin").setup(opts)
    end,
}
