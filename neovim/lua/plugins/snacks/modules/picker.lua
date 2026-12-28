local diagnostics = require("util.icons").diagnostics_by_name

return {
    enabled = true,
    icons = {
        diagnostics = diagnostics,
    },
    sources = {
        explorer = {
            title = "Explorer 󰐰",
        },
    },
}
