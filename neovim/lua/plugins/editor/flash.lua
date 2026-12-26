local opts = {}

opts.prompt = {
    enabled = false,
}

return {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = opts,
    keys = require("keymaps.flash"),
}
