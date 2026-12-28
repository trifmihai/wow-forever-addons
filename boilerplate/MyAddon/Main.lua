local addonName = ...

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
    if name ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    if type(MyAddonDB) ~= "table" then MyAddonDB = {} end
end)

SLASH_MYADDON1 = "/myaddon"
SlashCmdList.MYADDON = function()
    MyAddonDB.uses = (MyAddonDB.uses or 0) + 1
    print(("%s works. Used %d times."):format(addonName, MyAddonDB.uses))
end
