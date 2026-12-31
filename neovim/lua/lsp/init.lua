-- LSP 层入口（lazy spec）
-- 约定：lsp/ 顶层只放本文件；服务器配置放 lsp/servers/
local icons = require("util.icons")

-- Mason
local mason_opts = {}

mason_opts.ensure_installed = {
    "lua-language-server",
    "stylua",
    "gopls",
    "clangd",
    "cmake-language-server",
    "cmakelang",
    "cmakelint",
    "ruff",
    "pyright",
    "json-lsp",
    "typescript-language-server",
    "rust-analyzer",
    "bash-language-server",
    "marksman",
    "shfmt",
    "prettier",
}

mason_opts.ui = {
    icons = {
        package_installed = icons.PACKAGE_INSTALLED,
        package_pending = icons.PACKAGE_PENDING,
        package_uninstalled = icons.PACKAGE_UNINSTALLED,
    },
}

-- LSP options
local lsp_opts = {}

lsp_opts.diagnostics = {
    underline = true,
    update_in_insert = false,
    virtual_text = {
        spacing = 4,
        source = "if_many",
        prefix = function(diagnostic)
            return icons.diagnostics_by_severity[diagnostic.severity] or "● "
        end,
    },
    severity_sort = true,
    signs = {
        text = icons.diagnostics_by_severity,
    },
}

lsp_opts.servers = {
    lua_ls = require("lsp.servers.lua_ls"),
    gopls = require("lsp.servers.gopls"),
    clangd = require("lsp.servers.clangd"),
    cmake = {},
    ruff = require("lsp.servers.ruff"),
    pyright = {},
    jsonls = {},
    ts_ls = {},
    rust_analyzer = {},
    bashls = {},
    marksman = {},
}

return {
    -- mason
    {
        "williamboman/mason.nvim",
        event = { "BufReadPre", "BufNewFile" },
        cmd = "Mason",
        opts = mason_opts,
        config = function(_, opts)
            require("mason").setup(opts)
            local mr = require("mason-registry")

            mr.refresh(function()
                for _, tool in ipairs(opts.ensure_installed) do
                    local pkg = mr.get_package(tool)
                    if not pkg:is_installed() then
                        pkg:install()
                    end
                end
            end)
        end,
    },

    -- lspconfig
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "saghen/blink.cmp",
        },
        opts = lsp_opts,
        config = function(_, opts)
            vim.diagnostic.config(vim.deepcopy(opts.diagnostics))

            local servers = opts.servers
            local capabilities = require("blink.cmp").get_lsp_capabilities(
                opts.capabilities,
                true
            )

            vim.lsp.config("*", { capabilities = capabilities })
            for server, server_opts in pairs(servers) do
                vim.lsp.config(server, server_opts)
            end
            vim.lsp.enable(vim.tbl_keys(servers))
        end,
        keys = require("keymaps.lsp"),
    },
}
