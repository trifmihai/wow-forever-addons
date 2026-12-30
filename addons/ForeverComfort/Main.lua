local addonName, addon = ...

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        if type(ForeverComfortDB) ~= "table" then ForeverComfortDB = {} end
        if type(ForeverComfortCharDB) ~= "table" then ForeverComfortCharDB = {} end
        addon.Settings.Load(ForeverComfortDB)
    elseif event == "PLAYER_LOGIN" then
        addon.ForeverLink.Start(ForeverComfortCharDB)
        addon.MinimapZoom.Start(Minimap, ForeverComfortCharDB)
        addon.WhisperColor.Start(ForeverComfortCharDB)
        -- Every add-on that loads at login is present now, so other map add-ons can be found.
        EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", function()
            addon.WorldMap.Start(WorldMapFrame)
        end)
    end
end)

SLASH_FOREVERCOMFORT1 = "/comfort"
SLASH_FOREVERCOMFORT2 = "/forevercomfort"
SLASH_FOREVERCOMFORT3 = "/qol" -- the command from before the rename
SlashCmdList.FOREVERCOMFORT = addon.Window.Toggle

ForeverComfort_OnAddonCompartmentClick = addon.Window.Toggle
