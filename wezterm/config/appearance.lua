local gpu_adapter_manager = require('utils.gpu_adapter')
local background_manager = require('utils.background')
local fonts = require('config.fonts')
local custom_colors = require('colors')

return {
    max_fps = 120,
    front_end = 'WebGpu',
    webgpu_power_preference = 'HighPerformance',
    webgpu_preferred_adapter = gpu_adapter_manager:pick_best(),
    -- webgpu_preferred_adapter = gpu_adapter_manager:pick_manual('Dx12', 'IntegratedGpu'),
    -- webgpu_preferred_adapter = gpu_adapter_manager:pick_manual('Gl', 'Other'),
    underline_thickness = '1pt',

    -- cursor
    animation_fps = 120,
    cursor_blink_ease_in = 'EaseIn',
    cursor_blink_ease_out = 'EaseOut',
    default_cursor_style = 'BlinkingBlock',
    cursor_blink_rate = 0,

    -- color scheme
    colors = custom_colors,

    -- background
    --background = background_manager:initial_options(false), -- set to true if you want wezterm to start on focus mode
    window_background_opacity = 0.9,

    -- scrollbar
    enable_scroll_bar = false,

    -- tab bar
    enable_tab_bar = true,
    hide_tab_bar_if_only_one_tab = true,
    use_fancy_tab_bar = false,
    tab_max_width = 30,
    show_tab_index_in_tab_bar = false,
    switch_to_last_active_tab_when_closing_tab = true,

    -- window
    window_padding = {
        left = 0,
        right = 0,
        top = 10,
        bottom = 7.5,
    },
    adjust_window_size_when_changing_font_size = false,
    window_close_confirmation = 'NeverPrompt',
    window_frame = {
        active_titlebar_bg = '#090909',
    },
    inactive_pane_hsb = {
        saturation = 0.9,
        brightness = 0.65,
    },

    visual_bell = {
        fade_in_function = 'EaseIn',
        fade_in_duration_ms = 250,
        fade_out_function = 'EaseOut',
        fade_out_duration_ms = 250,
        target = 'CursorColor',
    },

    command_palette_font = fonts.font,
    command_palette_font_size = fonts.font_size,
    command_palette_line_height = 1.5,
    command_palette_bg_color = custom_colors.background, -- 背景色
    command_palette_fg_color = custom_colors.foreground, -- 文字颜色
    ui_key_cap_rendering = 'AppleSymbols',
}
