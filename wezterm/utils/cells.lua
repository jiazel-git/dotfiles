--[[ FormatItems: Begin ]]
---@class FormatItem.Text
---@field Text string

---@class FormatItem.Attribute.Intensity
---@field Intensity 'Bold'|'Half'|'Normal'

---@class FormatItem.Attribute.Italic
---@field Italic boolean

---@class FormatItem.Attribute.Underline
---@field Underline 'None'|'Single'|'Double'|'Curly'

---@class FormatItem.Attribute
---@field Attribute FormatItem.Attribute.Intensity|FormatItem.Attribute.Italic|FormatItem.Attribute.Underline

---@class FormatItem.Foreground
---@field Background {Color: string}

---@class FormatItem.Background
---@field Foreground {Color: string}

---@alias FormatItem.Reset 'ResetAttributes'

---@alias FormatItem FormatItem.Text|FormatItem.Attribute|FormatItem.Foreground|FormatItem.Background|FormatItem.Reset
--[[ FormatItems: End ]]

local attr = {}

---@param level 'Bold'|'Half'|'Normal'
---@return {Attribute: FormatItem.Attribute.Intensity}
attr.intensity = function(level)
    return { Attribute = { Intensity = level } }
end

---@return {Attribute: FormatItem.Attribute.Italic}
attr.italic = function()
    return { Attribute = { Italic = true } }
end

---@param level 'None'|'Single'|'Double'|'Curly'
---@return {Attribute: FormatItem.Attribute.Underline}
attr.underline = function(level)
    return { Attribute = { Underline = level } }
end

---@alias Cells.SegmentColors {bg?: string|'UNSET', fg?: string|'UNSET'}

---A segment holds *styling state*, not a pre-built FormatItem list.
---
---Keeping the state structured (rather than splicing into a flat item array)
---means updating a colour or a string can never shift another field out of
---place: the FormatItem list is built from scratch on every `render()`.
---@class Cells.Segment
---@field text string
---@field bg string? nil when the segment has no background colour
---@field fg string? nil when the segment has no foreground colour
---@field attrs FormatItem.Attribute[]

---Format item generator for `wezterm.format` (ref: <https://wezfurlong.org/wezterm/config/lua/wezterm/format.html>)
---@class Cells
---@field segments table<string|number, Cells.Segment>
---@field order (string|number)[] segment ids, in insertion order
local Cells = {}
Cells.__index = Cells

---Attribute generator for `wezterm.format` (ref: <https://wezfurlong.org/wezterm/config/lua/wezterm/format.html>)
---@class Cells.Attributes
---@field intensity fun(level: 'Bold'|'Half'|'Normal'): {Attribute: FormatItem.Attribute.Intensity}
---@field underline fun(level: 'None'|'Single'|'Double'|'Curly'): {Attribute: FormatItem.Attribute.Underline}
---@field italic fun(): {Attribute: FormatItem.Attribute.Italic}
---@overload fun(...: FormatItem.Attribute): FormatItem.Attribute[]
Cells.attr = setmetatable(attr, {
    __call = function(_, ...)
        return { ... }
    end,
})

---Create a new, empty Cells
---@return Cells
function Cells:new()
    return setmetatable({
        segments = {},
        order = {},
    }, self)
end

---Add a new segment with unique `segment_id` to the cells.
---Re-adding an existing id replaces it in place and keeps its position.
---@param segment_id string|number the segment id
---@param text string the text to push
---@param color? Cells.SegmentColors the bg and fg colors for text
---@param attributes? FormatItem.Attribute[] e.g. `attr(attr.intensity('Bold'))`
---@return Cells
function Cells:add_segment(segment_id, text, color, attributes)
    color = color or {}

    assert(
        color.bg ~= 'UNSET',
        'Cannot use UNSET when adding new segment: ' .. tostring(segment_id)
    )
    assert(
        color.fg ~= 'UNSET',
        'Cannot use UNSET when adding new segment: ' .. tostring(segment_id)
    )

    if self.segments[segment_id] == nil then
        table.insert(self.order, segment_id)
    end

    ---@type Cells.Segment
    self.segments[segment_id] = {
        text = text,
        bg = color.bg,
        fg = color.fg,
        attrs = attributes or {},
    }

    return self
end

---Look up a segment, raising when it does not exist
---@private
---@param segment_id string|number
---@return Cells.Segment
function Cells:_check_segment(segment_id)
    local segment = self.segments[segment_id]
    if not segment then
        error('Segment "' .. tostring(segment_id) .. '" not found')
    end
    return segment
end

---Update the text of a segment, leaving its colours and attributes untouched
---@param segment_id string|number the segment id
---@param text string the text to push
---@return Cells
function Cells:update_segment_text(segment_id, text)
    self:_check_segment(segment_id).text = text
    return self
end

---Update the colours of a segment.
---Pass `'UNSET'` as a colour to remove it; a key that is absent is left as-is.
---@param segment_id string|number the segment id
---@param color Cells.SegmentColors the bg and fg colors for text
---@return Cells
function Cells:update_segment_colors(segment_id, color)
    assert(type(color) == 'table', 'Color must be a table')

    local segment = self:_check_segment(segment_id)

    if color.bg ~= nil then
        segment.bg = color.bg ~= 'UNSET' and color.bg or nil
    end

    if color.fg ~= nil then
        segment.fg = color.fg ~= 'UNSET' and color.fg or nil
    end

    return self
end

---Turn a single segment into FormatItems, in the fixed order:
---`[Background?][Foreground?][...attributes][Text][ResetAttributes]`
---@param segment Cells.Segment
---@return FormatItem[]
local function segment_to_items(segment)
    local items = {}

    if segment.bg then
        table.insert(items, { Background = { Color = segment.bg } })
    end
    if segment.fg then
        table.insert(items, { Foreground = { Color = segment.fg } })
    end
    for _, attribute in ipairs(segment.attrs) do
        table.insert(items, attribute)
    end

    table.insert(items, { Text = segment.text })
    table.insert(items, 'ResetAttributes')

    return items
end

---Convert specific segments into a format that `wezterm.format` can use.
---Segments are rendered in the order of the `ids` table.
---@param ids (string|number)[]
---@return FormatItem[]
function Cells:render(ids)
    local items = {}

    for _, id in ipairs(ids) do
        for _, item in ipairs(segment_to_items(self:_check_segment(id))) do
            table.insert(items, item)
        end
    end

    return items
end

---Convert all segments into a format that `wezterm.format` can use.
---Order is the order the segments were added in.
---@return FormatItem[]
function Cells:render_all()
    return self:render(self.order)
end

---Remove every segment
---@return Cells
function Cells:reset()
    self.segments = {}
    self.order = {}
    return self
end

return Cells
