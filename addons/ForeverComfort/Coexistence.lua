local _, addon = ...

local Coexistence = {}
addon.Coexistence = Coexistence

-- Add-ons that can fade the world map while moving.
local MAP_FADERS = { "OneForAll", "OpenMap", "MapWise" }
-- Add-ons that can zoom the minimap out past the game's limit.
local WIDE_MINIMAPS = { "OpenMap MiniMap", "Forever Minimap", "Overlook" }

-- Compares names and titles, because a folder name can differ between releases.
local function plain(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[^%w]", ""):lower())
end

-- Returns the names from the list whose add-on is running, or nil.
local function running(list)
    local found = {}
    for _, wanted in ipairs(list) do
        for index = 1, C_AddOns.GetNumAddOns() do
            local name, title = C_AddOns.GetAddOnInfo(index)
            local text = plain(name) .. " " .. plain(title)
            if text:find(plain(wanted), 1, true) and C_AddOns.IsAddOnLoaded(index) then
                table.insert(found, wanted)
                break
            end
        end
    end
    return found[1] and table.concat(found, ", ") or nil
end

function Coexistence.OtherMapFaders() return running(MAP_FADERS) end
function Coexistence.OtherWideMinimaps() return running(WIDE_MINIMAPS) end
