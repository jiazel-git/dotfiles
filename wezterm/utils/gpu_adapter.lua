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

---@alias AdapterMap { [WeztermGPUBackend]: WeztermGPUAdapter|nil }|nil

---@class GpuAdapters
---@field __backends WeztermGPUBackend[] backends worth trying, best first
---@field ENUMERATED_GPUS WeztermGPUAdapter[] every adapter wezterm can see
---@field DiscreteGpu AdapterMap
---@field IntegratedGpu AdapterMap
---@field Cpu AdapterMap
---@field Other AdapterMap
local GpuAdapters = {}
GpuAdapters.__index = GpuAdapters

---See `https://github.com/gfx-rs/wgpu#supported-platforms` for more info on available backends
---@type table<PlatformType, WeztermGPUBackend[]>
GpuAdapters.AVAILABLE_BACKENDS = {
    windows = { 'Dx12', 'Vulkan', 'Gl' },
    linux = { 'Vulkan', 'Gl' },
    mac = { 'Metal' },
}

---Device types considered by `pick_best()`, most capable first.
---@type WeztermGPUDeviceType[]
GpuAdapters.DEVICE_PRIORITY = { 'DiscreteGpu', 'IntegratedGpu', 'Other', 'Cpu' }

---wgpu reports its OpenGL implementation under the `Other` device type, so that
---type is only ever interesting together with the `Gl` backend.
---@type WeztermGPUBackend[]
GpuAdapters.OTHER_DEVICE_BACKENDS = { 'Gl' }

---Enumerate the GPUs once and index them by device type, then backend.
---@return GpuAdapters
---@private
function GpuAdapters:init()
    local initial = {
        __backends = self.AVAILABLE_BACKENDS[platform.os] or {},
        ENUMERATED_GPUS = wezterm.gui.enumerate_gpus(),
        DiscreteGpu = nil,
        IntegratedGpu = nil,
        Cpu = nil,
        Other = nil,
    }

    for _, adapter in ipairs(initial.ENUMERATED_GPUS) do
        if not initial[adapter.device_type] then
            initial[adapter.device_type] = {}
        end
        initial[adapter.device_type][adapter.backend] = adapter
    end

    return setmetatable(initial, self)
end

---Describe what was actually enumerated, for use in error messages.
---@private
---@return string
function GpuAdapters:_describe()
    local found = {}

    for _, device_type in ipairs(self.DEVICE_PRIORITY) do
        local adapters = self[device_type]
        if adapters then
            for backend in pairs(adapters) do
                table.insert(found, device_type .. '/' .. backend)
            end
        end
    end

    if #found == 0 then
        return 'none'
    end

    return table.concat(found, ', ')
end

---Pick the best available adapter by walking two priority lists:
---  1. device type:  Discrete > Integrated > Other > Cpu
---  2. graphics API: whatever `AVAILABLE_BACKENDS` ranks first for this platform
---     (Vulkan > Gl on Linux, Dx12 > Vulkan > Gl on Windows, Metal on macOS)
---
---Unlike a "grab the top device type, then hope its first backend exists"
---approach, this keeps scanning when a combination is missing, so a discrete GPU
---that only exposes Gl still beats falling back to wezterm's default adapter.
---
---Returns `nil` when nothing matches, letting wezterm choose for itself.
---@return WeztermGPUAdapter|nil
function GpuAdapters:pick_best()
    for _, device_type in ipairs(self.DEVICE_PRIORITY) do
        local adapters = self[device_type]

        if adapters then
            local backends = self.__backends
            if device_type == 'Other' then
                backends = self.OTHER_DEVICE_BACKENDS
            end

            for _, backend in ipairs(backends) do
                local adapter = adapters[backend]
                if adapter then
                    return adapter
                end
            end
        end
    end

    wezterm.log_error(
        'No GPU adapter matched the preference order. '
            .. 'Enumerated: '
            .. self:_describe()
            .. '. Falling back to the wezterm default adapter.'
    )
    return nil
end

---Manually pick an adapter by backend and device type.
---Returns `nil` (and logs what was available) when the combination is absent,
---so wezterm still gets to choose a default.
---@param backend WeztermGPUBackend
---@param device_type WeztermGPUDeviceType
---@return WeztermGPUAdapter|nil
function GpuAdapters:pick_manual(backend, device_type)
    local adapters = self[device_type]

    if not adapters then
        wezterm.log_error(
            'No GPU adapters of type "'
                .. tostring(device_type)
                .. '". '
                .. 'Enumerated: '
                .. self:_describe()
                .. '. Falling back to the wezterm default adapter.'
        )
        return nil
    end

    local adapter = adapters[backend]

    if not adapter then
        wezterm.log_error(
            'No "'
                .. tostring(backend)
                .. '" adapter on device type "'
                .. tostring(device_type)
                .. '". Available for that type: '
                .. table.concat(
                    (function()
                        local list = {}
                        for b in pairs(adapters) do
                            table.insert(list, b)
                        end
                        table.sort(list)
                        return list
                    end)(),
                    ', '
                )
                .. '. Falling back to the wezterm default adapter.'
        )
        return nil
    end

    return adapter
end

return GpuAdapters:init()
