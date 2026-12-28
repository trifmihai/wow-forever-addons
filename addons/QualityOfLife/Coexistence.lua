local _, addon = ...

local Coexistence = {}
addon.Coexistence = Coexistence

-- Add-ons that can fade the world map while moving.
local MAP_FADERS = { "OneForAll", "OpenMap", "MapWise" }

-- Compares names and titles, because a folder name can differ between releases.
local function plain(text)
    if type(text) ~= "string" then return "" end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%s", ""):lower())
end

-- Returns the names of the running add-ons that can fade the map, or nil.
function Coexistence.OtherMapFaders()
    local found = {}
    for _, fader in ipairs(MAP_FADERS) do
        for index = 1, C_AddOns.GetNumAddOns() do
            local name, title = C_AddOns.GetAddOnInfo(index)
            local text = plain(name) .. " " .. plain(title)
            if text:find(fader:lower(), 1, true) and C_AddOns.IsAddOnLoaded(index) then
                table.insert(found, fader)
                break
            end
        end
    end
    return found[1] and table.concat(found, ", ") or nil
end
