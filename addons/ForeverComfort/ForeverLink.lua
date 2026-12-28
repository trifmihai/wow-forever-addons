local _, addon = ...

local Settings = addon.Settings

local ForeverLink = {}
addon.ForeverLink = ForeverLink

local NAME = "ForeverLink"

-- The game's functions change every character when they get no character, so nothing
-- here runs without one.
local function character()
    local guid = UnitGUID("player")
    if issecretvalue(guid) then return nil end
    return guid
end

local function isAvailable()
    return C_AddOns.DoesAddOnExist(NAME) and character() ~= nil
end

-- The game's own add-on list is the only record of whether ForeverLink is on.
local function isOn()
    return isAvailable() and C_AddOns.GetAddOnEnableState(NAME, character()) > Enum.AddOnEnableState.None
end

local function turn(on)
    if not isAvailable() then return end
    if on then
        C_AddOns.EnableAddOn(NAME, character())
    else
        C_AddOns.DisableAddOn(NAME, character())
    end
    C_AddOns.SaveAddOns()
end

local function isLoaded()
    return C_AddOns.IsAddOnLoaded(NAME) == true
end

-- Why the game would not load it even after a reload, or nil.
local function problem()
    if not isOn() or isLoaded() then return nil end
    local loadable, reason = C_AddOns.IsAddOnLoadable(NAME, character())
    if loadable then return nil end
    return reason and (_G["ADDON_" .. reason] or reason) or "unknown reason"
end

local function needsReload()
    return isAvailable() and isOn() ~= isLoaded() and problem() == nil
end

local function status()
    if not C_AddOns.DoesAddOnExist(NAME) then return "The ForeverLink add-on is not installed." end
    if not isAvailable() then return "The game does not allow this change right now." end
    if problem() then return "On, but the game can't load it: " .. problem() end
    if needsReload() then
        if isOn() then return "Turned on. It starts after a reload." end
        return "Turned off. After a reload it stops, and so do add-ons that need it."
    end
    return isOn() and "The ForeverLink add-on is on." or "The ForeverLink add-on is off."
end

Settings.RegisterCategory({
    key = "connections",
    name = "Connections",
    description = "Add-ons that share your character with other tools.",
    icon = [[Interface\Icons\inv_misc_enggizmos_19]],
    settings = {
        {
            key = "foreverLink",
            type = "toggle",
            label = "Turn on ForeverLink",
            description = "Lets your AI tools read this character. Turns the ForeverLink add-on on or off.",
            read = isOn,
            write = turn,
            available = isAvailable,
            status = status,
            button = { text = "Reload now", shown = needsReload, click = function() ReloadUI() end },
        },
    },
})

-- On by default: turned on once for each character. After that the player decides.
function ForeverLink.Start(characterSaved)
    if characterSaved.foreverLinkTurnedOn or not isAvailable() then return end
    if not isOn() then Settings.Set("foreverLink", true) end
    characterSaved.foreverLinkTurnedOn = true
end
