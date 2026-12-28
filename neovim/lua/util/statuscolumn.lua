local M = {}

function M.get()
    local ret = require("snacks.statuscolumn").get()
    if vim.v.relnum == 0 then
        ret = ret:gsub("%%=(%d+) ", "%%=%1  ", 1)
    end
    return ret
end

return M
