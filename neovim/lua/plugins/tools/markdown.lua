local _RenderMarkdown = {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },
    lazy = false,
    keys = require("keymaps.tools.markdown"),
    opts = {
        code = {
            disable_background = true,
            inline = false,
        },
    },
}

return {
    _RenderMarkdown,
}
