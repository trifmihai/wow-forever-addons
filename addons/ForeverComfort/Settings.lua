local _, addon = ...

-- Every setting is declared once by the feature that owns it. The window draws
-- itself from the same declarations, so a new feature needs no window code.
local Settings = { categories = {} }
addon.Settings = Settings

local declared = {}
local listeners = {}
local saved = {}

local function findCategory(key)
    for _, category in ipairs(Settings.categories) do
        if category.key == key then return category end
    end
end

-- A second feature joins an existing category by registering the same key with only its settings.
function Settings.RegisterCategory(category)
    local existing = findCategory(category.key)
    if not existing then table.insert(Settings.categories, category) end
    for _, setting in ipairs(category.settings) do
        assert(not declared[setting.key], "setting declared twice: " .. setting.key)
        declared[setting.key] = setting
        if existing then table.insert(existing.settings, setting) end
    end
end

local function isValid(setting, value)
    if setting.type == "toggle" then return type(value) == "boolean" end
    if setting.type == "color" then return type(value) == "string" and value:match("^%x%x%x%x%x%x%x%x$") ~= nil end
    return type(value) == "number" and value >= setting.min and value <= setting.max
end

-- Saved files can be old or edited by hand, so bad values fall back to defaults.
function Settings.Load(savedTable)
    saved = savedTable
    for key, setting in pairs(declared) do
        if saved[key] ~= nil and not isValid(setting, saved[key]) then saved[key] = nil end
    end
end

-- A setting with read and write lives in the game, not in our saved file.
function Settings.Get(key)
    local setting = declared[key]
    if setting.read then return setting.read() end
    if saved[key] ~= nil then return saved[key] end
    if type(setting.default) == "function" then return setting.default() end
    return setting.default
end

function Settings.Set(key, value)
    local setting = declared[key]
    if not isValid(setting, value) or not Settings.IsAvailable(setting) then return end
    if setting.write then setting.write(value) else saved[key] = value end
    for _, listener in ipairs(listeners) do listener(key, value) end
end

function Settings.IsAvailable(setting)
    return not setting.available or setting.available()
end

function Settings.OnChange(listener)
    table.insert(listeners, listener)
end

function Settings.Matches(setting, query)
    if query == "" then return true end
    local text = (setting.label .. " " .. setting.description):lower()
    return text:find(query:lower(), 1, true) ~= nil
end
