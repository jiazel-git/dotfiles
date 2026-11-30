---@class Opt.boolean
---@field name string
---@field type 'boolean'
---@field default boolean
---@field required? boolean

---@class Opt.number
---@field name string
---@field type 'number'
---@field default number
---@field required? boolean
---@field enum? number[]

---@class Opt.string
---@field name string
---@field type 'string'
---@field default string
---@field required? boolean
---@field enum? string[]

---@class Opt.table
---@field name string
---@field type 'table'
---@field table_of 'string' | 'number' | 'boolean'
---@field default table
---@field required? boolean

---@alias OptsSchema (Opt.boolean | Opt.number | Opt.string | Opt.table)[]

---Check whether a list-like table contains `value`
---@param list any[]
---@param value any
---@return boolean
local function contains(list, value)
    for _, v in ipairs(list) do
        if v == value then
            return true
        end
    end
    return false
end

---Validate the schema itself.
---This runs once, from `OptsValidator:new(schema)`, so a malformed schema blows up
---while the config is loading instead of silently mis-validating later on.
---@param schema OptsSchema
local function validate_opts_schema(schema)
    local field_names = {}

    for _, opt in ipairs(schema) do
        assert(type(opt.name) == 'string', 'name must be a string')
        assert(
            not contains(field_names, opt.name),
            'name must be unique, got duplicate: ' .. tostring(opt.name)
        )
        table.insert(field_names, opt.name)

        assert(
            type(opt.required) == 'boolean' or type(opt.required) == 'nil',
            'required must be a boolean'
        )
        assert(
            opt.type == 'boolean'
                or opt.type == 'number'
                or opt.type == 'string'
                or opt.type == 'table',
            'type must be one of boolean, number, string, table'
        )
        assert(type(opt.default) == opt.type, 'default must be a ' .. opt.type)

        if opt.type == 'table' then
            assert(
                opt.table_of == 'string' or opt.table_of == 'number' or opt.table_of == 'boolean',
                'table_of must be one of string, number, boolean'
            )
            for _, v in ipairs(opt.default) do
                assert(type(v) == opt.table_of, 'default values must be ' .. opt.table_of)
            end
        end

        if opt.enum then
            assert(type(opt.enum) == 'table', 'enum must be a table')
            for _, v in ipairs(opt.enum) do
                assert(type(v) == opt.type, 'enum values must be ' .. opt.type)
            end
            assert(
                contains(opt.enum, opt.default),
                'default for "' .. tostring(opt.name) .. '" must be one of its enum values'
            )
        end
    end
end

---Event options validation class
---@class OptsValidator
---@field schema OptsSchema
local OptsValidator = {}
OptsValidator.__index = OptsValidator

---Create a new instance of OptsValidator
---@param schema OptsSchema
---@return OptsValidator
function OptsValidator:new(schema)
    validate_opts_schema(schema)
    return setmetatable({ schema = schema }, self)
end

---Validate the options passed to an event's `setup()` against the schema.
---
---Contract: this never raises. Invalid or missing fields fall back to their
---default so the caller always gets a usable options table; problems are
---collected into a single message for the caller to log.
---@generic T
---@param opts T
---@return T
---@return string|nil err nil when every field is valid
function OptsValidator:validate(opts)
    local errors = {}
    local valid_opts = {}
    local declared = {}

    for _, opt in ipairs(self.schema) do
        declared[opt.name] = true
        local value = opts[opt.name]

        if value == nil then
            if opt.required then
                table.insert(errors, string.format('Field "%s" is required', opt.name))
            end
            valid_opts[opt.name] = opt.default
        else
            local has_error = false

            if type(value) ~= opt.type then
                table.insert(
                    errors,
                    string.format('Field "%s" must be of type "%s"', opt.name, opt.type)
                )
                has_error = true
            else
                if
                    (opt.type == 'string' or opt.type == 'number')
                    and opt.enum ~= nil
                    and not contains(opt.enum, value)
                then
                    table.insert(
                        errors,
                        string.format(
                            'Field "%s" must be one of [%s]',
                            opt.name,
                            table.concat(opt.enum, ', ')
                        )
                    )
                    has_error = true
                end

                if opt.type == 'table' then
                    for _, v in ipairs(value) do
                        if type(v) ~= opt.table_of then
                            table.insert(
                                errors,
                                string.format(
                                    'Items in field "%s" must be of type "%s"',
                                    opt.name,
                                    opt.table_of
                                )
                            )
                            has_error = true
                            break
                        end
                    end
                end
            end

            if has_error then
                valid_opts[opt.name] = opt.default
            else
                valid_opts[opt.name] = value
            end
        end
    end

    -- Report anything the caller passed that no schema entry declares. Without
    -- this a typo in a setup() call is dropped on the floor with no warning,
    -- which is exactly the mistake this module exists to catch.
    for key in pairs(opts) do
        if not declared[key] then
            table.insert(errors, string.format('Unknown field "%s"', tostring(key)))
        end
    end

    if #errors == 0 then
        return valid_opts, nil
    end

    local err_msg = '\n~~EventOpts ERRORS~~\n'
    for _, err in ipairs(errors) do
        err_msg = err_msg .. '- ' .. err .. '\n'
    end

    return valid_opts, err_msg
end

return OptsValidator
