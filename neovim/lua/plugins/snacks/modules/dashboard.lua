math.randomseed(os.time())

local header = require("plugins.snacks.modules.dashboard_header").header

return {
    enabled = true,
    preset = {
        header = header[math.random(#header)],
    },
}
