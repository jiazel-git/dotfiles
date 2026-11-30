local M = {}

---Clamp `x` into the inclusive range [`min`, `max`]
---@param x number
---@param min number
---@param max number
---@return number
function M.clamp(x, min, max)
    if x < min then
        return min
    end

    if x > max then
        return max
    end

    return x
end

---Round `x` to the nearest integer.
---When `increment` is given, `x` is first snapped to a multiple of `increment`.
---@param x number
---@param increment? number
---@return number
function M.round(x, increment)
    if increment then
        return M.round(x / increment) * increment
    end

    if x >= 0 then
        return math.floor(x + 0.5)
    end

    return math.ceil(x - 0.5)
end

return M
