return {
    {
        "<leader>e",
        function()
            local picker =
                require("snacks.picker").get({ source = "explorer" })[1]
            if picker then
                picker:focus()
            else
                require("snacks").explorer()
            end
        end,
        desc = "File Explorer",
    },
}
