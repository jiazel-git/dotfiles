-- todo-comments.nvim (plugins/editor/todo-comments.lua)
return {
    {
        "]t",
        function()
            require("todo-comments").jump_next()
        end,
        desc = "Next Todo",
    },
    {
        "[t",
        function()
            require("todo-comments").jump_prev()
        end,
        desc = "Prev Todo",
    },
    {
        "<leader>st",
        function()
            Snacks.picker.todo_comments()
        end,
        desc = "Todo",
    },
    {
        "<leader>sT",
        function()
            Snacks.picker.todo_comments({
                keywords = { "TODO", "FIX", "FIXME" },
            })
        end,
        desc = "Todo/Fix/Fixme",
    },
}
