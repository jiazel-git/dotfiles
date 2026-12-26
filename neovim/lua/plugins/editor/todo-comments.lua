local opts = {}

-- TODO:
-- FIX:
-- INFO:
-- WARN:
-- HACK:
-- PERF:
-- NOTE:
-- TEST:

return {
    "folke/todo-comments.nvim",
    event = "BufReadPost",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = opts,
    keys = require("keymaps.todo-comments"),
}
