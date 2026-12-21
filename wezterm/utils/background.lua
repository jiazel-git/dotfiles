local wezterm = require('wezterm')
local colors = require('colors')

math.randomseed(os.time())

local GLOB_PATTERN = '*.{jpg,jpeg,png,gif,bmp,ico,tiff,pnm,dds,tga}'

---@class BackgroundManager
---@field current_idx_ number index of current image, shared by all windows
---@field images_ string[] background images
---@field images_dir_ string directory of background images. Default is `wezterm.config_dir .. '/backgrounds/'`
---@field focus_color_ string background color when in focus mode. Default is `colors.background`
---@field focus_on_ boolean focus mode on or off, shared by all windows
---@field scanned_ boolean whether `images_` has been populated yet
local BackgroundManager = {}
BackgroundManager.__index = BackgroundManager

---Initialise the background controller.
---
---Deliberately does *not* scan for images: `wezterm.glob` has to yield, and
---yielding is impossible while `require()`'s C frame is on the stack (it raises
---"attempt to yield across a C-call boundary"). The scan happens lazily on the
---first key binding that needs it -- see `_ensure_scanned()`.
---@private
---@return BackgroundManager
function BackgroundManager:init()
    local initial = {
        current_idx_ = 1,
        images_ = {},
        images_dir_ = wezterm.config_dir .. '/backgrounds/',
        focus_color_ = colors.background,
        focus_on_ = false,
        scanned_ = false,
    }

    return setmetatable(initial, self)
end

---@param path string directory of background images
---@return BackgroundManager
function BackgroundManager:set_images_dir(path)
    self.images_dir_ = path:gsub('/*$', '') .. '/'
    self.images_ = {}
    self.current_idx_ = 1
    self.scanned_ = false
    return self
end

---Rescan `images_dir_` for images.
---
---Runs automatically on the first key binding that needs an image; calling it
---during config evaluation fails because `wezterm.glob` cannot yield there.
---@return BackgroundManager
function BackgroundManager:set_images()
    self.images_ = wezterm.glob(self.images_dir_ .. GLOB_PATTERN)
    self.scanned_ = true

    if #self.images_ == 0 then
        wezterm.log_warn('BackgroundManager: no images found in ' .. self.images_dir_)
    end

    -- keep the current selection valid if the directory shrank
    if self.current_idx_ > #self.images_ then
        self.current_idx_ = math.max(1, #self.images_)
    end

    return self
end

---@param focus_color string
---@return BackgroundManager
function BackgroundManager:set_focus(focus_color)
    self.focus_color_ = focus_color
    return self
end

---Scan on first use.
---
---Deferred rather than done in `init()` because `wezterm.glob` has to yield and
---yielding is impossible while `require()`'s C frame is on the stack. Every
---caller of this runs from a key binding, well after the config has loaded.
---@private
function BackgroundManager:_ensure_scanned()
    if not self.scanned_ then
        self:set_images()
    end
end

---Warn that there is nothing to cycle through
---@private
---@return boolean true when an image is available
function BackgroundManager:_has_images()
    self:_ensure_scanned()

    if #self.images_ == 0 then
        return false
    end

    return true
end

---Whether `idx` is already shown as an image rather than hidden by focus mode
---@private
---@param idx number
---@return boolean
function BackgroundManager:_is_showing(idx)
    return not self.focus_on_ and idx == self.current_idx_
end

---@private
---@return table
function BackgroundManager:_create_opts()
    if #self.images_ == 0 then
        -- No image to layer on top of; emit the solid-colour layer instead so
        -- we never build a `{ File = nil }` background entry.
        return self:_create_focus_opts()
    end

    return {
        {
            source = { File = self.images_[self.current_idx_] },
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
function BackgroundManager:_create_focus_opts()
    return {
        {
            source = { Color = self.focus_color_ },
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
function BackgroundManager:initial_options(focus_on)
    focus_on = focus_on or false
    assert(type(focus_on) == 'boolean', 'BackgroundManager:initial_options - Expected a boolean')

    self.focus_on_ = focus_on
    if focus_on then
        return self:_create_focus_opts()
    end

    return self:_create_opts()
end

---Apply background overrides to `window`.
---
---Starts from the window's *current* overrides rather than building a fresh
---table, so other runtime overrides -- such as the tab bar toggle -- survive a
---background change instead of being silently dropped.
---@private
---@param window any
---@param background_opts table
function BackgroundManager:_set_opt(window, background_opts)
    local overrides = window:get_config_overrides() or {}
    overrides.background = background_opts
    window:set_config_overrides(overrides)
end

---@return { id: string, label: string }[]
function BackgroundManager:choices()
    self:_ensure_scanned()

    local choices = {}
    for idx, file in ipairs(self.images_) do
        table.insert(choices, {
            id = tostring(idx),
            label = file:match('([^/]+)$'),
        })
    end
    return choices
end

---Switch to a random image
---@param window any? Wezterm window; when nil only the selection changes
function BackgroundManager:random(window)
    if not self:_has_images() then
        return
    end

    local idx = math.random(#self.images_)
    if self:_is_showing(idx) then
        return
    end

    self.current_idx_ = idx
    if window ~= nil then
        self.focus_on_ = false
        self:_set_opt(window, self:_create_opts())
    end
end

---@param window any Wezterm
function BackgroundManager:cycle_forward(window)
    if not self:_has_images() then
        return
    end

    local idx = self.current_idx_ % #self.images_ + 1
    if self:_is_showing(idx) then
        return
    end

    self.current_idx_ = idx
    self.focus_on_ = false
    self:_set_opt(window, self:_create_opts())
end

---@param window any Wezterm
function BackgroundManager:cycle_back(window)
    if not self:_has_images() then
        return
    end

    local idx = (self.current_idx_ - 2) % #self.images_ + 1
    if self:_is_showing(idx) then
        return
    end

    self.current_idx_ = idx
    self.focus_on_ = false
    self:_set_opt(window, self:_create_opts())
end

---@param window any
---@param idx number index of the `images` array
function BackgroundManager:set_img(window, idx)
    if not self:_has_images() then
        return
    end

    if type(idx) ~= 'number' then
        wezterm.log_error('BackgroundManager: expected a numeric index, got ' .. type(idx))
        return
    end

    if idx < 1 or idx > #self.images_ then
        wezterm.log_error(
            string.format(
                'BackgroundManager: index %s out of range (1..%d)',
                tostring(idx),
                #self.images_
            )
        )
        return
    end

    if self:_is_showing(idx) then
        return
    end

    self.current_idx_ = idx
    self.focus_on_ = false
    self:_set_opt(window, self:_create_opts())
end

---@param window any Wezterm
function BackgroundManager:toggle_focus(window)
    -- Both directions need the image list: entering focus mode has to hide a
    -- real image, and leaving it has to come back to one.
    self:_ensure_scanned()

    local background_opts

    if self.focus_on_ then
        background_opts = self:_create_opts()
        self.focus_on_ = false
    else
        background_opts = self:_create_focus_opts()
        self.focus_on_ = true
    end

    self:_set_opt(window, background_opts)
end

return BackgroundManager:init()
