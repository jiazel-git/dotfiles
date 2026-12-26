local opts = {}

opts.signs = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
    untracked = { text = "▎" },
}

opts.signs_staged = {
    add = { text = "▎" },
    change = { text = "▎" },
    delete = { text = "" },
    topdelete = { text = "" },
    changedelete = { text = "▎" },
}

opts.current_line_blame = true

return {
    "lewis6991/gitsigns.nvim",
    event = "BufReadPost",
    opts = opts,
    keys = require("keymaps.gitsigns"),
}
