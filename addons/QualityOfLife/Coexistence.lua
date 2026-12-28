local _, addon = ...

local Coexistence = {}
addon.Coexistence = Coexistence

-- Matches by name or title because the folder name can differ between releases.
local function isOneForAll(text)
    if type(text) ~= "string" then return false end
    local plain = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("%s", "")
    return plain:lower():find("oneforall", 1, true) ~= nil
end

function Coexistence.IsOneForAllRunning()
    for index = 1, C_AddOns.GetNumAddOns() do
        local name, title = C_AddOns.GetAddOnInfo(index)
        if (isOneForAll(name) or isOneForAll(title)) and C_AddOns.IsAddOnLoaded(index) then
            return true
        end
    end
    return false
end
