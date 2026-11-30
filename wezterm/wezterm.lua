local Config = require('config')

--require('utils.backdrops')
--   :set_focus('#000000')
--   :set_images_dir(require('wezterm').home_dir .. '/Pictures/Wallpapers/')
--   :set_images()
--   :random()

require('events.left_status').setup()
require('events.right_status').setup({ date_format = '%a %H:%M:%S' })
require('events.tab_title').setup({ hide_active_tab_unseen = false, unseen_icon = 'circle' })
require('events.new_tab_button').setup()

return Config:init()
    :append(require('config.appearance'))
    :append(require('config.bindings'))
    :append(require('config.domains'))
    :append(require('config.fonts'))
    :append(require('config.general'))
    :append(require('config.launch')).options
