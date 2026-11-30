local wezterm = require('wezterm')
local colors = require('colors.custom')

math.randomseed(os.time())

local GLOB_PATTERN = '*.{jpg,jpeg,png,gif,bmp,ico,tiff,pnm,dds,tga}'

---@class BackDrops
---@field current_idx number index of current image
---@field images string[] background images
---@field images_dir string directory of background images. Default is `wezterm.config_dir .. '/backdrops/'`
---@field focus_color string background color when in focus mode. Default is `colors.background`
---@field focus_on boolean focus mode on or off
---@field _scanned boolean whether `images` has been populated yet
local BackDrops = {}
BackDrops.__index = BackDrops

---Initialise the backdrop controller.
---
---Deliberately does *not* scan for images: `wezterm.glob` has to yield, and
---yielding is impossible while `require()`'s C frame is on the stack (it raises
---"attempt to yield across a C-call boundary"). The scan happens lazily on the
---first key binding that needs it -- see `_ensure_scanned()`.
---@private
---@return BackDrops
function BackDrops:init()
    local initial = {
        current_idx = 1,
        images = {},
        images_dir = wezterm.config_dir .. '/backdrops/',
        focus_color = colors.background,
        focus_on = false,
        _scanned = false,
    }

    return setmetatable(initial, self)
end

---@param path string directory of background images
---@return BackDrops
function BackDrops:set_images_dir(path)
    self.images_dir = path:gsub('/*$', '') .. '/'
    return self
end

---Rescan `images_dir` for images.
---
---Runs automatically on the first key binding that needs an image; calling it
---during config evaluation fails because `wezterm.glob` cannot yield there.
---@return BackDrops
function BackDrops:set_images()
    self.images = wezterm.glob(self.images_dir .. GLOB_PATTERN)
    self._scanned = true

    -- keep the current selection valid if the directory shrank
    if self.current_idx > #self.images then
        self.current_idx = math.max(1, #self.images)
    end

    if #self.images == 0 then
        wezterm.log_warn('BackDrops: no images found in ' .. self.images_dir)
    end

    return self
end

---@param focus_color string
---@return BackDrops
function BackDrops:set_focus(focus_color)
    self.focus_color = focus_color
    return self
end

---Scan on first use.
---
---Deferred rather than done in `init()` because `wezterm.glob` has to yield and
---yielding is impossible while `require()`'s C frame is on the stack. Every
---caller of this runs from a key binding, well after the config has loaded.
---@private
function BackDrops:_ensure_scanned()
    if not self._scanned then
        self:set_images()
    end
end

---Warn once that there is nothing to cycle through
---@private
---@return boolean true when an image is available
function BackDrops:_has_images()
    self:_ensure_scanned()

    if #self.images == 0 then
        wezterm.log_warn(
            'BackDrops: no images available in ' .. self.images_dir .. ' - ignoring the request'
        )
        return false
    end

    return true
end

---@private
---@return table
function BackDrops:_create_opts()
    if #self.images == 0 then
        -- No image to layer on top of; emit the solid-colour layer instead so
        -- we never build a `{ File = nil }` background entry.
        return self:_create_focus_opts()
    end

    return {
        {
            source = { File = self.images[self.current_idx] },
            horizontal_align = 'Center',
        },
        {
            source = { Color = colors.background },
            height = '120%',
            width = '120%',
            vertical_offset = '-10%',
            horizontal_offset = '-10%',
            opacity = 0.96,
        },
    }
end

---@private
---@return table
function BackDrops:_create_focus_opts()
    return {
        {
            source = { Color = self.focus_color },
            height = '120%',
            width = '120%',
            vertical_offset = '-10%',
            horizontal_offset = '-10%',
            opacity = 1,
        },
    }
end

---@param focus_on boolean?
---@return table
function BackDrops:initial_options(focus_on)
    focus_on = focus_on or false
    assert(type(focus_on) == 'boolean', 'BackDrops:initial_options - Expected a boolean')

    self.focus_on = focus_on
    if focus_on then
        return self:_create_focus_opts()
    end

    return self:_create_opts()
end

---Apply background overrides to `window`.
---
---Starts from the window's *current* overrides rather than building a fresh
---table, so other runtime overrides -- such as the tab bar toggle -- survive a
---backdrop change instead of being silently dropped.
---@private
---@param window any
---@param background_opts table
function BackDrops:_set_opt(window, background_opts)
    local overrides = window:get_config_overrides() or {}
    overrides.background = background_opts
    window:set_config_overrides(overrides)
end

---@private
---@param window any
function BackDrops:_set_focus_opt(window)
    self:_set_opt(window, self:_create_focus_opts())
end

---@return { id: string, label: string }[]
function BackDrops:choices()
    self:_ensure_scanned()

    local choices = {}
    for idx, file in ipairs(self.images) do
        table.insert(choices, {
            id = tostring(idx),
            label = file:match('([^/]+)$'),
        })
    end
    return choices
end

---Switch to a random image
---@param window any? Wezterm window; when nil only the selection changes
function BackDrops:random(window)
    if not self:_has_images() then
        return
    end

    self.current_idx = math.random(#self.images)

    if window ~= nil then
        self:_set_opt(window, self:_create_opts())
    end
end

---@param window any Wezterm
function BackDrops:cycle_forward(window)
    if not self:_has_images() then
        return
    end

    if self.current_idx == #self.images then
        self.current_idx = 1
    else
        self.current_idx = self.current_idx + 1
    end

    self:_set_opt(window, self:_create_opts())
end

---@param window any Wezterm
function BackDrops:cycle_back(window)
    if not self:_has_images() then
        return
    end

    if self.current_idx == 1 then
        self.current_idx = #self.images
    else
        self.current_idx = self.current_idx - 1
    end

    self:_set_opt(window, self:_create_opts())
end

---@param window any
---@param idx number index of the `images` array
function BackDrops:set_img(window, idx)
    if not self:_has_images() then
        return
    end

    if idx < 1 or idx > #self.images then
        wezterm.log_error(
            string.format('BackDrops: index %s out of range (1..%d)', tostring(idx), #self.images)
        )
        return
    end

    self.current_idx = idx
    self:_set_opt(window, self:_create_opts())
end

---@param window any Wezterm
function BackDrops:toggle_focus(window)
    -- Both directions need the image list: entering focus mode has to hide a
    -- real image, and leaving it has to come back to one.
    self:_ensure_scanned()

    local background_opts

    if self.focus_on then
        background_opts = self:_create_opts()
        self.focus_on = false
    else
        background_opts = self:_create_focus_opts()
        self.focus_on = true
    end

    self:_set_opt(window, background_opts)
end

return BackDrops:init()
