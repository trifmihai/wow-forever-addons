local _, addon = ...

local Settings, Fade, Coexistence = addon.Settings, addon.Fade, addon.Coexistence

local WorldMap = {}
addon.WorldMap = WorldMap

Settings.RegisterCategory({
    key = "worldMap",
    name = "World Map",
    description = "Helpers for the large map.",
    icon = [[Interface\Icons\inv_misc_map02]],
    settings = {
        {
            key = "mapFade",
            type = "toggle",
            label = "Dim the map while moving",
            description = "Changes how visible the world map is when you move and when you stand still.",
            default = function() return not Coexistence.IsOneForAllRunning() end,
            warning = function()
                if Coexistence.IsOneForAllRunning() then
                    return "OneForAll is running. Turn off its see-through map before you use this one."
                end
            end,
        },
        {
            key = "mapMovingOpacity",
            type = "slider",
            label = "Visible while moving",
            description = "0% hides the map. 100% shows it fully.",
            parent = "mapFade",
            min = 0, max = 100, step = 5, default = 50,
        },
        {
            key = "mapStillOpacity",
            type = "slider",
            label = "Visible while standing still",
            description = "The map is always fully visible under your mouse.",
            parent = "mapFade",
            min = 0, max = 100, step = 5, default = 100,
        },
    },
})

-- The game has its own fader, which sets the map to 50% while moving. We leave it
-- and its setting alone: a secure hook reapplies our value after every change the
-- game makes. Writing to the game's fader instead would taint the map.
function WorldMap.Start(map)
    local driver = CreateFrame("Frame")
    local current = 1
    local applying = false
    driver:Hide()

    local function apply()
        applying = true
        map:SetAlpha(current)
        applying = false
    end

    local function target()
        return Fade.Target(IsPlayerMoving(), map:IsMouseOver(),
            Settings.Get("mapMovingOpacity"), Settings.Get("mapStillOpacity"))
    end

    hooksecurefunc(map, "SetAlpha", function()
        if not applying and driver:IsShown() then apply() end
    end)

    driver:SetScript("OnUpdate", function(_, elapsed)
        local wanted = target()
        if current ~= wanted then
            current = Fade.Step(current, wanted, elapsed)
            apply()
        end
    end)

    local function refresh()
        if Settings.Get("mapFade") and map:IsShown() then
            if not driver:IsShown() then
                current = target()
                driver:Show()
                apply()
            end
        elseif driver:IsShown() then
            driver:Hide()
            current = 1
            apply()
        end
    end

    map:HookScript("OnShow", refresh)
    map:HookScript("OnHide", refresh)
    Settings.OnChange(function(key)
        if key == "mapFade" then refresh() end
    end)
    refresh()
end
