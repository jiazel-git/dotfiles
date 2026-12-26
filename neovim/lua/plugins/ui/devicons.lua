local opts = {}

opts.override = {
    zsh = {
        icon = "",
        color = "#428850",
        cterm_color = "65",
        name = "Zsh",
    },
}

opts.color_icons = true
opts.default = true
opts.strict = true
opts.variant = "light|dark"

opts.override_by_filename = {
    [".gitignore"] = {
        icon = "",
        color = "#f1502f",
        name = "Gitignore",
    },
}

opts.override_by_extension = {
    ["log"] = {
        icon = "",
        color = "#81e043",
        name = "Log",
    },
    ["cpp"] = {
        icon = "",
        color = "#89B4FA",
        name = "Cpp",
    },
}

return {
    "nvim-tree/nvim-web-devicons",
    opts = opts,
}
