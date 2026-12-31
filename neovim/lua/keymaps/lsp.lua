-- lspconfig keymaps (lsp/init.lua)
return {
    {
        "K",
        vim.lsp.buf.hover,
        desc = "Hover Documentation",
    },
    {
        "<space>rn",
        vim.lsp.buf.rename,
        desc = "Rename",
    },
    {
        "<leader>cf",
        function()
            vim.lsp.buf.format({ async = true })
        end,
        desc = "Format File",
        mode = { "n", "v" },
    },
    {
        "<leader>so",
        function()
            if vim.fn.exists(":LspClangdSwitchSourceHeader") > 0 then
                vim.cmd("LspClangdSwitchSourceHeader")
            else
                vim.notify("clangd is not attached", vim.log.levels.WARN)
            end
        end,
        ft = { "c", "c.doxygen", "cpp", "cpp.doxygen", "objc", "objcpp", "cuda" },
        desc = "Switch between source/header",
    },
    {
        "<leader>sh",
        function()
            if vim.fn.exists(":LspClangdShowSymbolInfo") > 0 then
                vim.cmd("LspClangdShowSymbolInfo")
            else
                vim.notify("clangd is not attached", vim.log.levels.WARN)
            end
        end,
        ft = { "c", "c.doxygen", "cpp", "cpp.doxygen", "objc", "objcpp", "cuda" },
        desc = "Show symbol info",
    },
    {
        "<leader>ca",
        function()
            ---@diagnostic disable-next-line: missing-fields
            vim.lsp.buf.code_action({ context = { only = { "quickfix" } } })
        end,
        desc = "Code Action",
    },
}
