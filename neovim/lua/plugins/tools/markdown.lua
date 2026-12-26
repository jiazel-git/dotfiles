local render_markdown = {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },
    lazy = false,
    keys = require("keymaps.markdown"),
    opts = {
        code = {
            disable_background = true,
            inline = false,
        },
    },
}

return {
    render_markdown,
}
