local _Opts = {}

_Opts.cmake_compile_commands_options = {
    action = "none",
}

return {
    "Civitasv/cmake-tools.nvim",
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "neovim/nvim-lspconfig",
        "mfussenegger/nvim-dap",
    },
    lazy = true,
    init = function()
        local group = vim.api.nvim_create_augroup("CmakeToolsLoad", { clear = true })
        local function check()
            if vim.fn.filereadable("CMakeLists.txt") == 1 then
                vim.api.nvim_del_augroup_by_id(group)
                require("lazy").load({ plugins = { "cmake-tools.nvim" } })
            end
        end
        vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged" }, {
            group = group,
            callback = check,
        })
    end,
    opts = _Opts,
}
