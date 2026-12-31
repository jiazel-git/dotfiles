local icons = require("util.icons")

local opts = {}

opts.ensure_installed = {
    -- LSP
    "lua-language-server",
    "gopls",
    "clangd",
    "cmake-language-server",
    "ruff",
    "pyright",
    "json-lsp",
    "typescript-language-server",
    "rust-analyzer",
    "bash-language-server",
    "marksman",
    -- formatters
    "stylua",
    "shfmt",
    "prettier",
    "cmakelang",
    -- treesitter
    "tree-sitter-cli",
}

opts.ui = {
    icons = {
        package_installed = icons.PACKAGE_INSTALLED,
        package_pending = icons.PACKAGE_PENDING,
        package_uninstalled = icons.PACKAGE_UNINSTALLED,
    },
}

return {
    "williamboman/mason.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = "Mason",
    opts = opts,
    config = function(_, plugin_opts)
        require("mason").setup(plugin_opts)
        local mr = require("mason-registry")

        mr.refresh(function()
            for _, tool in ipairs(plugin_opts.ensure_installed) do
                local pkg = mr.get_package(tool)
                if not pkg:is_installed() then
                    pkg:install()
                end
            end
        end)
    end,
}
