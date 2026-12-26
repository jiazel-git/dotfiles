-- Noice options
local noice_opts = {}

noice_opts.popupmenu = {
    enable = false,
    backend = "nui",
}

noice_opts.lsp = {
    override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = true,
    },
    signature = {
        enabled = false,
    },
}

noice_opts.views = {
    cmdline_popup = {
        position = {
            row = 3,
            col = "50%",
        },
        size = {
            width = 60,
            height = "auto",
        },
    },
}

noice_opts.cmdline = {
    enabled = true,
    view = "cmdline_popup",
}

noice_opts.presets = {
    bottom_search = false,
    command_palette = true,
    long_message_to_split = true,
    lsp_doc_border = true,
}

noice_opts.routes = {
    {
        filter = { event = "msg_show", kind = "search_count" },
        opts = { skip = true },
    },
    {
        filter = { event = "msg_show", kind = "" },
        opts = { skip = true },
    },
}

return {
    "folke/noice.nvim",
    event = "VeryLazy",
    opts = noice_opts,
    keys = require("keymaps.noice"),
    dependencies = {
        "MunifTanjim/nui.nvim",
    },
}
