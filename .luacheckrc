std = "lua51"
max_line_length = 130
globals = {
    "ForeverComfortDB", "ForeverComfortCharDB", "ForeverComfort_OnAddonCompartmentClick",
    "SLASH_FOREVERCOMFORT1", "SLASH_FOREVERCOMFORT2", "SLASH_FOREVERCOMFORT3", "SlashCmdList",
}
-- Only names confirmed in Blizzard's Forever interface code go here.
read_globals = {
    "C_AddOns", "C_Map", "C_MapExplorationInfo", "C_Minimap", "C_Timer", "ChangeChatColor", "ChatTypeInfo",
    "CreateColorFromHexString", "CreateFrame", "Enum", "EventUtil",
    "GetCVarBool", "GetPlayerFacing", "InCombatLockdown", "IsPlayerMoving", "Minimap",
    "MinimalSliderWithSteppersMixin", "PlaySound", "ReloadUI", "SOUNDKIT", "SettingsCheckboxMixin",
    "SettingsColorSwatchMixin", "SettingsTooltip", "UIParent", "UISpecialFrames", "UnitGUID", "WorldMapFrame", "hooksecurefunc",
    "issecretvalue", "strtrim",
}
-- The tests stand in for the game, so they define its functions themselves.
files["tests"] = {
    globals = {
        "C_AddOns", "C_Map", "C_MapExplorationInfo", "C_Minimap", "C_Timer", "ChangeChatColor", "ChatTypeInfo",
        "CreateColorFromHexString", "CreateFrame", "Enum", "EventUtil",
        "GetCVarBool", "GetPlayerFacing", "InCombatLockdown", "IsPlayerMoving", "Minimap",
        "MinimalSliderWithSteppersMixin", "PlaySound", "ReloadUI", "SOUNDKIT", "SettingsCheckboxMixin",
        "SettingsColorSwatchMixin", "UIParent", "UISpecialFrames", "UnitGUID", "WorldMapFrame", "hooksecurefunc", "issecretvalue",
        "strtrim",
    },
}
files["boilerplate"] = { globals = { "MyAddonDB", "SLASH_MYADDON1", "SlashCmdList" } }
