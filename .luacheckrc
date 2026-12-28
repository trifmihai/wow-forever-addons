std = "lua51"
max_line_length = 130
globals = {
    "QualityOfLifeDB", "QualityOfLife_OnAddonCompartmentClick",
    "SLASH_QUALITYOFLIFE1", "SLASH_QUALITYOFLIFE2", "SlashCmdList",
}
-- Only names confirmed in Blizzard's Forever interface code go here.
read_globals = {
    "C_AddOns", "CreateFrame", "EventUtil", "IsPlayerMoving",
    "MinimalSliderWithSteppersMixin", "PlaySound", "SOUNDKIT", "SettingsCheckboxMixin",
    "SettingsTooltip", "UIParent", "UISpecialFrames", "WorldMapFrame", "hooksecurefunc", "strtrim",
}
-- The tests stand in for the game, so they define its functions themselves.
files["tests"] = {
    globals = {
        "C_AddOns", "CreateFrame", "EventUtil", "IsPlayerMoving", "MinimalSliderWithSteppersMixin",
        "PlaySound", "SOUNDKIT", "SettingsCheckboxMixin", "UIParent", "UISpecialFrames",
        "WorldMapFrame", "hooksecurefunc", "strtrim",
    },
}
files["boilerplate"] = { globals = { "MyAddonDB", "SLASH_MYADDON1", "SlashCmdList" } }
