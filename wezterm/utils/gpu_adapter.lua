local wezterm = require('wezterm')
local platform = require('utils.platform')

---@alias WeztermGPUBackend 'Vulkan'|'Metal'|'Gl'|'Dx12'
---@alias WeztermGPUDeviceType 'DiscreteGpu'|'IntegratedGpu'|'Cpu'|'Other'

---@class WeztermGPUAdapter
---@field name string
---@field backend WeztermGPUBackend
---@field device number
---@field device_type WeztermGPUDeviceType
---@field driver? string
---@field driver_info? string
---@field vendor string

---@class GPUAdapterManager
---@field backends_ WeztermGPUBackend[]
---@field enumerated_gpus_ WeztermGPUAdapter[]
---@field adapters_ table<WeztermGPUDeviceType, WeztermGPUAdapter[]>
local GPUAdapterManager = {}
GPUAdapterManager.__index = GPUAdapterManager

---@type table<PlatformType, WeztermGPUBackend[]>
local AVAILABLE_BACKENDS = {
    windows = { 'Dx12', 'Vulkan', 'Gl' },
    linux = { 'Vulkan', 'Gl' },
    mac = { 'Metal' },
}

---@type WeztermGPUDeviceType[]
local DEVICE_PRIORITY = { 'DiscreteGpu', 'IntegratedGpu', 'Other', 'Cpu' }

---wgpu reports OpenGL as `Other`, so only use that type with `Gl`.
---@type WeztermGPUBackend[]
local OTHER_DEVICE_BACKENDS = { 'Gl' }

local FALLBACK_MESSAGE = '. Falling back to the wezterm default adapter.'

---@return GPUAdapterManager
function GPUAdapterManager:init()
    local enumerated_gpus = wezterm.gui.enumerate_gpus()
    local initial = {
        backends_ = AVAILABLE_BACKENDS[platform.os] or {},
        enumerated_gpus_ = enumerated_gpus,
        adapters_ = {},
    }

    for _, adapter in ipairs(enumerated_gpus) do
        local adapters = initial.adapters_[adapter.device_type]
        if not adapters then
            adapters = {}
            initial.adapters_[adapter.device_type] = adapters
        end
        table.insert(adapters, adapter)
    end

    for _, adapters in pairs(initial.adapters_) do
        table.sort(adapters, function(a, b)
            return a.backend < b.backend
        end)
    end

    return setmetatable(initial, self)
end

---@return string
function GPUAdapterManager:_describe()
    local found = {}

    for _, device_type in ipairs(DEVICE_PRIORITY) do
        local adapters = self.adapters_[device_type]
        if adapters then
            for _, adapter in ipairs(adapters) do
                table.insert(found, device_type .. '/' .. adapter.backend)
            end
        end
    end

    if #found == 0 then
        return 'none'
    end

    return table.concat(found, ', ')
end

---@param message string
function GPUAdapterManager:_log_fallback(message)
    wezterm.log_error(message .. FALLBACK_MESSAGE)
end

---Pick the best adapter by device type, then backend priority.
---@return WeztermGPUAdapter|nil
function GPUAdapterManager:pick_best()
    for _, device_type in ipairs(DEVICE_PRIORITY) do
        local adapters = self.adapters_[device_type]

        if adapters then
            local backends = self.backends_
            if device_type == 'Other' then
                backends = OTHER_DEVICE_BACKENDS
            end

            for _, backend in ipairs(backends) do
                for _, adapter in ipairs(adapters) do
                    if adapter.backend == backend then
                        return adapter
                    end
                end
            end
        end
    end

    self:_log_fallback(
        'No GPU adapter matched the preference order. Enumerated: ' .. self:_describe()
    )
    return nil
end

---Pick a specific adapter, returning nil and logging when it is absent.
---@param backend WeztermGPUBackend
---@param device_type WeztermGPUDeviceType
---@return WeztermGPUAdapter|nil
function GPUAdapterManager:pick_manual(backend, device_type)
    local adapters = self.adapters_[device_type]

    if not adapters then
        self:_log_fallback(
            'No GPU adapters of type "'
                .. tostring(device_type)
                .. '". Enumerated: '
                .. self:_describe()
        )
        return nil
    end

    local adapter
    for _, candidate in ipairs(adapters) do
        if candidate.backend == backend then
            adapter = candidate
            break
        end
    end

    if not adapter then
        local available = {}
        for _, candidate in ipairs(adapters) do
            table.insert(available, candidate.backend)
        end

        self:_log_fallback(
            'No "'
                .. tostring(backend)
                .. '" adapter on device type "'
                .. tostring(device_type)
                .. '". Available for that type: '
                .. table.concat(available, ', ')
        )
        return nil
    end

    return adapter
end

return GPUAdapterManager:init()
