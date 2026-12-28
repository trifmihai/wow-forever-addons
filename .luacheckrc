std = "lua51"
max_line_length = 130
globals = {
    "ForeverComfortDB", "ForeverComfortCharDB", "ForeverComfort_OnAddonCompartmentClick",
    "SLASH_FOREVERCOMFORT1", "SLASH_FOREVERCOMFORT2", "SLASH_FOREVERCOMFORT3", "SlashCmdList",
}
-- Only names confirmed in Blizzard's Forever interface code go here.
read_globals = {
    "C_AddOns", "CreateFrame", "Enum", "EventUtil", "InCombatLockdown", "IsPlayerMoving",
    "MinimalSliderWithSteppersMixin", "PlaySound", "ReloadUI", "SOUNDKIT", "SettingsCheckboxMixin",
    "SettingsTooltip", "UIParent", "UISpecialFrames", "UnitGUID", "WorldMapFrame", "hooksecurefunc",
    "issecretvalue", "strtrim",
}
-- The tests stand in for the game, so they define its functions themselves.
files["tests"] = {
    globals = {
        "C_AddOns", "CreateFrame", "Enum", "EventUtil", "InCombatLockdown", "IsPlayerMoving",
        "MinimalSliderWithSteppersMixin", "PlaySound", "ReloadUI", "SOUNDKIT", "SettingsCheckboxMixin",
        "UIParent", "UISpecialFrames", "UnitGUID", "WorldMapFrame", "hooksecurefunc", "issecretvalue",
        "strtrim",
    },
}
files["boilerplate"] = { globals = { "MyAddonDB", "SLASH_MYADDON1", "SlashCmdList" } }
