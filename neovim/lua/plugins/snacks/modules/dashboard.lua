math.randomseed(os.time())

local dir = (...):match("^(.*%.)")
local header = require(dir .. "dashboard_header").header
--local art = header[math.random(#header)]
local art = header[#header]

return {
    enabled = true,
    formats = {
        header = { "%s", align = "center", hl = "footer" },
    },
    preset = {
        header = art,
    },
}
