local opts = {}

opts.status = {
    show = false,
}

opts.preset = "modern"

opts.win = {
    no_overlap = false,
    width = 0.5,
    col = 0.5,
    row = 0.5,
    title_pos = "center",
    title = "All Keymaps",
    wo = {
        winblend = 0,
    },
}

opts.show_help = false
opts.show_keys = false

opts.spec = {
    { "<leader>b", group = "buffer" },
    { "<leader>c", group = "code" },
    { "<leader>f", group = "file/find" },
    { "<leader>g", group = "git" },
    { "<leader>gh", group = "hunks" },
    { "<leader>q", group = "quit/session" },
    { "<leader>s", group = "search" },
    {
        "<leader>u",
        group = "ui",
        icon = { icon = "󰙵 ", color = "cyan" },
    },
    { "[", group = "prev" },
    { "]", group = "next" },
    { "g", group = "goto" },
    { "z", group = "fold" },
}

opts.expand = function(node)
    return not node.desc
end

return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = opts,
    keys = require("keymaps.which-key"),
}
