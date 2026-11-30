local wezterm = require('wezterm')

---@alias PlatformType 'windows' | 'linux' | 'mac'

---Check whether `needle` occurs in `haystack` as a plain substring (no Lua patterns)
---@param haystack string
---@param needle string
---@return boolean
local function contains(haystack, needle)
    return string.find(haystack, needle, 1, true) ~= nil
end

local triple = wezterm.target_triple

---@type PlatformType
local os_name

if contains(triple, 'windows') then
    os_name = 'windows'
elseif contains(triple, 'linux') then
    os_name = 'linux'
elseif contains(triple, 'apple') then
    os_name = 'mac'
else
    error('utils.platform: unrecognized wezterm target_triple: ' .. tostring(triple))
end

return {
    os = os_name,
    is_win = os_name == 'windows',
    is_linux = os_name == 'linux',
    is_mac = os_name == 'mac',
}
