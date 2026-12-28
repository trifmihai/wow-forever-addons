local addonName, addon = ...

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        if type(QualityOfLifeDB) ~= "table" then QualityOfLifeDB = {} end
        addon.Settings.Load(QualityOfLifeDB)
    elseif event == "PLAYER_LOGIN" then
        -- Every add-on that loads at login is present now, so other map add-ons can be found.
        EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", function()
            addon.WorldMap.Start(WorldMapFrame)
        end)
    end
end)

SLASH_QUALITYOFLIFE1 = "/qol"
SLASH_QUALITYOFLIFE2 = "/qualityoflife"
SlashCmdList.QUALITYOFLIFE = addon.Window.Toggle

QualityOfLife_OnAddonCompartmentClick = addon.Window.Toggle
