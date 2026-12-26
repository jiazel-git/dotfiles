local opts = {}

opts.highlight = true

opts.lsp = {
    auto_attach = true,
    preference = {
        "clangd",
        "gopls",
        "ruff",
        "lua_ls",
        "ts_ls",
        "rust_analyzer",
    },
}

return {
    "SmiteshP/nvim-navic",
    event = "LspAttach",
    dependencies = { "neovim/nvim-lspconfig" },
    opts = opts,
    init = function()
        vim.opt.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
    end,
}
