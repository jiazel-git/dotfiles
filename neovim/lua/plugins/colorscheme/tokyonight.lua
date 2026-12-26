local opts = {}

opts.transparent = true

opts.plugins = {
    all = true,
}

opts.styles = {
    floats = "transparent",
    sidebars = "transparent",
}

return {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = opts,
    config = function(_, opts)
        require("tokyonight").setup(opts)
    end,
}
