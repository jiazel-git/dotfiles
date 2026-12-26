local opts = {}

opts.close_if_last_window = false
opts.popup_border_style = "rounded"
opts.enable_git_status = true
opts.enable_diagnostics = true

opts.open_files_do_not_replace_types = {
    "terminal",
    "qf",
}

opts.open_files_using_relative_paths = true

opts.default_component_configs = {
    container = {
        enable_character_fade = true,
    },
    indent = {
        indent_marker = "┆",
        last_indent_marker = "╰",
    },
    file_size = {
        enabled = false,
    },
    type = {
        enabled = false,
    },
}

opts.filesystem = {
    follow_current_file = {
        enabled = false,
    },
}

return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",
        {
            "s1n7ax/nvim-window-picker",
            version = "2.*",
            config = function()
                require("window-picker").setup({
                    filter_rules = {
                        include_current_win = false,
                        autoselect_one = true,
                        bo = {
                            filetype = {
                                "neo-tree",
                                "neo-tree-popup",
                                "notify",
                            },
                            buftype = { "terminal", "quickfix" },
                        },
                    },
                })
            end,
        },
    },
    cmd = "Neotree",
    opts = opts,
    keys = require("keymaps.neo_tree"),
}
