-- Runs every add-on file against small stand-ins for the game. Usage: lua5.1 tests/run.lua
local folder = "addons/ForeverComfort/"
local failures, passed = 0, 0

local function test(name, run)
    local ok, message = pcall(run)
    if ok then passed = passed + 1 else
        failures = failures + 1
        print("FAILED " .. name .. "\n  " .. tostring(message))
    end
end

local function near(actual, expected, what)
    if math.abs(actual - expected) > 0.01 then
        error(("%s: expected %s, got %s"):format(what or "value", expected, actual), 2)
    end
end

local function newFrame()
    local frame = { shown = true, scripts = {}, alpha = 1 }
    function frame:Show() self.shown = true end
    function frame:Hide() self.shown = false end
    function frame:IsShown() return self.shown end
    function frame.RegisterEvent() end
    function frame:SetScript(name, handler) self.scripts[name] = handler end
    function frame:HookScript(name, handler) self.scripts[name] = handler end
    function frame:SetAlpha(alpha) self.alpha = alpha end
    function frame:IsMouseOver() return self.hovered == true end
    return frame
end

-- A fresh game: installed add-ons, an open or closed map, and the add-on loaded into it.
local function start(options)
    options = options or {}
    local game = {
        addons = options.addons or {}, moving = false, frames = {},
        guid = options.guid or "me", listSaves = 0, reloads = 0,
    }
    local function find(id)
        if type(id) == "number" then return game.addons[id] end
        for _, entry in ipairs(game.addons) do
            if entry.name == id then return entry end
        end
    end
    -- Without a character the real functions change every character.
    local function oneCharacter(guid)
        assert(type(guid) == "string" and guid ~= "secret", "a change must name one character")
        return guid
    end
    C_AddOns = {
        GetNumAddOns = function() return #game.addons end,
        GetAddOnInfo = function(i) return game.addons[i].name, game.addons[i].title end,
        IsAddOnLoaded = function(id) return (find(id) or {}).loaded or false end,
        DoesAddOnExist = function(name) return find(name) ~= nil end,
        GetAddOnEnableState = function(name, guid) return find(name).on[oneCharacter(guid)] and 2 or 0 end,
        EnableAddOn = function(name, guid) find(name).on[oneCharacter(guid)] = true end,
        DisableAddOn = function(name, guid) find(name).on[oneCharacter(guid)] = false end,
        IsAddOnLoadable = function(name) return not find(name).problem, find(name).problem end,
        SaveAddOns = function() game.listSaves = game.listSaves + 1 end,
    }
    Enum = { AddOnEnableState = { None = 0, Some = 1, All = 2 } }
    UnitGUID = function() return game.guid end
    issecretvalue = function(value) return value == "secret" end
    InCombatLockdown = function() return game.combat == true end
    ReloadUI = function() game.reloads = game.reloads + 1 end
    IsPlayerMoving = function() return game.moving end
    GetCVarBool = function(name) return name == "rotateMinimap" and game.rotating == true end
    CreateFrame = function()
        local frame = newFrame()
        table.insert(game.frames, frame)
        return frame
    end
    -- The game's chat colors. Every change is announced, and a timer of 0 runs on the next frame.
    game.timers, game.colors = {}, options.colors or {}
    for name, red in pairs({ WHISPER = 1, WHISPER_INFORM = 1, BN_WHISPER = 0, BN_WHISPER_INFORM = 0 }) do
        game.colors[name] = game.colors[name] or { r = red, g = 0.5, b = 1 }
    end
    CreateColorFromHexString = function(hex)
        local function part(from) return tonumber(hex:sub(from, from + 1), 16) / 255 end
        return { r = part(3), g = part(5), b = part(7) }
    end
    ChatTypeInfo = game.colors
    ChangeChatColor = function(name, r, g, b)
        game.colors[name] = { r = r, g = g, b = b }
        game.colorChanges = (game.colorChanges or 0) + 1
        if game.chatEvents then game.chatEvents.scripts.OnEvent(game.chatEvents, "UPDATE_CHAT_COLOR", name, r, g, b) end
    end
    C_Timer = { After = function(_, callback) table.insert(game.timers, callback) end }
    function game:nextFrame()
        local timers = self.timers
        self.timers = {}
        for _, callback in ipairs(timers) do callback() end
    end
    hooksecurefunc = function(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            original(...)
            hook(...)
        end
    end

    game.addon = {}
    for _, file in ipairs({ "Settings", "Coexistence", "Fade", "WorldMap", "MinimapZoom", "WhisperColor", "ForeverLink" }) do
        assert(loadfile(folder .. file .. ".lua"))("ForeverComfort", game.addon)
    end
    game.saved = options.saved or {}
    game.addon.Settings.Load(game.saved)
    game.characterSaved = options.characterSaved or {}
    game.addon.ForeverLink.Start(game.characterSaved)

    game.map = newFrame()
    game.map.shown = options.open ~= false
    game.addon.WorldMap.Start(game.map)
    game.driver = game.frames[1]

    -- One second of play. The game's own fader runs every frame, before or after ours.
    function game:play(blizzardLast)
        for _ = 1, 60 do
            local function blizzard()
                local goal = self.moving and not self.map.hovered and 0.5 or 1
                self.map:SetAlpha(self.map.alpha + (goal - self.map.alpha) * 0.1)
            end
            if not blizzardLast then blizzard() end
            if self.driver.shown then self.driver.scripts.OnUpdate(self.driver, 1 / 60) end
            if blizzardLast then blizzard() end
        end
        return self.map.alpha
    end
    function game:open() self.map.shown = true; self.map.scripts.OnShow(self.map) end
    function game:close() self.map.shown = false; self.map.scripts.OnHide(self.map) end
    return game
end

local oneForAll = { name = "SomeFolder", title = "|cffffd100OneForAll|r - Forever", loaded = true }

for _, blizzardLast in ipairs({ false, true }) do
    test("dims to the chosen amount while the game's fader also runs", function()
        local game = start({ saved = { mapMovingOpacity = 20, mapStillOpacity = 80 } })
        near(game:play(blizzardLast), 0.8, "standing still")
        game.moving = true
        near(game:play(blizzardLast), 0.2, "moving")
        game.map.hovered = true
        near(game:play(blizzardLast), 1, "under the mouse")
        game.map.hovered = false
        game.moving = false
        near(game:play(blizzardLast), 0.8, "standing still again")
    end)
end

test("0% and 100% are reached exactly", function()
    local game = start({ saved = { mapMovingOpacity = 0 } })
    assert(game:play() == 1)
    game.moving = true
    assert(game:play() == 0)
end)

test("fades at the same speed at 30 and 240 frames per second", function()
    local Fade = start().addon.Fade
    local slow, fast = 1, 1
    for _ = 1, 3 do slow = Fade.Step(slow, 0, 1 / 30) end
    for _ = 1, 24 do fast = Fade.Step(fast, 0, 1 / 240) end
    near(slow, fast)
end)

test("does no work while the map is closed", function()
    local game = start({ open = false })
    assert(not game.driver.shown)
    game:open()
    assert(game.driver.shown)
    game:close()
    assert(not game.driver.shown)
end)

test("the map opens at the right level without a flash", function()
    local game = start({ open = false, saved = { mapMovingOpacity = 30 } })
    game.moving = true
    game:open()
    near(game.map.alpha, 0.3)
end)

test("switching off gives the map back to the game", function()
    local game = start({ saved = { mapMovingOpacity = 0 } })
    game.moving = true
    game:play()
    game.addon.Settings.Set("mapFade", false)
    assert(game.map.alpha == 1)
    near(game:play(), 0.5, "the game's own fade")
end)

test("slider changes apply straight away", function()
    local game = start()
    game.moving = true
    game:play()
    game.addon.Settings.Set("mapMovingOpacity", 10)
    near(game:play(), 0.1)
end)

test("starts on without OneForAll", function()
    assert(start().addon.Settings.Get("mapFade") == true)
end)

test("starts off with OneForAll, and says why", function()
    local game = start({ addons = { { name = "Other", loaded = true }, oneForAll } })
    assert(game.addon.Settings.Get("mapFade") == false)
    assert(not game.driver.shown)
    assert(game.addon.Settings.categories[1].settings[1].warning():find("OneForAll"))
    assert(next(game.saved) == nil, "the automatic choice must not be saved")
end)

test("starts off with any add-on that fades the map, and names each one", function()
    local game = start({ addons = {
        { name = "MapWise", title = "MapWise", loaded = true },
        { name = "OpenMap", title = "OpenMap", loaded = true },
        { name = "OpenMap_Data", title = "OpenMap Data", loaded = true },
    } })
    assert(game.addon.Settings.Get("mapFade") == false)
    local warning = game.addon.Settings.categories[1].settings[1].warning()
    assert(warning:find("OpenMap, MapWise$"), warning)
end)

test("ignores OneForAll when it is installed but not running", function()
    local game = start({ addons = { { name = "OneForAll", title = "OneForAll", loaded = false } } })
    assert(game.addon.Settings.Get("mapFade") == true)
end)

test("the player's choice wins over the OneForAll rule", function()
    local game = start({ addons = { oneForAll }, saved = { mapFade = true } })
    assert(game.driver.shown)
end)

test("damaged saved values fall back to defaults", function()
    local game = start({ saved = { mapFade = "yes", mapMovingOpacity = 900, mapStillOpacity = 0 / 0 } })
    local Settings = game.addon.Settings
    assert(Settings.Get("mapFade") == true and Settings.Get("mapMovingOpacity") == 40)
    assert(Settings.Get("mapStillOpacity") == 100)
end)

test("search finds settings by name and description", function()
    local Settings = start().addon.Settings
    local slider = Settings.categories[1].settings[2]
    assert(Settings.Matches(slider, "MOVING") and Settings.Matches(slider, "hides"))
    assert(not Settings.Matches(slider, "minimap") and not Settings.Matches(slider, "%d"))
end)

test("a second feature can join an existing category", function()
    local Settings = start().addon.Settings
    local before = #Settings.categories
    Settings.RegisterCategory({ key = "maps", settings = {
        { key = "another", type = "toggle", label = "Another", description = "", default = true },
    } })
    assert(#Settings.categories == before and Settings.Get("another") == true)
    assert(Settings.categories[1].settings[#Settings.categories[1].settings].key == "another")
end)

local function foreverLink(on, loaded)
    return { name = "ForeverLink", title = "ForeverLink", loaded = loaded, on = { me = on, other = on } }
end

local function linkSetting(game)
    for _, category in ipairs(game.addon.Settings.categories) do
        if category.key == "connections" then return category.settings[1] end
    end
end

test("ForeverLink is turned on once, for this character only", function()
    local link = foreverLink(false, false)
    local game = start({ addons = { link } })
    assert(link.on.me == true and link.on.other == false)
    assert(game.listSaves == 1, "the game's list is saved")
    assert(game.characterSaved.foreverLinkTurnedOn == true)
    assert(next(game.saved) == nil, "its state is not copied into our settings")
    assert(game.reloads == 0, "never reloads by itself")
end)

test("ForeverLink stays off when the player turned it off", function()
    local link = foreverLink(true, true)
    local game = start({ addons = { link } })
    assert(game.listSaves == 0, "nothing to change when it is already on")
    game.addon.Settings.Set("foreverLink", false)
    assert(link.on.me == false and link.on.other == true)
    link.loaded = false
    start({ addons = { link }, characterSaved = game.characterSaved })
    assert(link.on.me == false)
end)

test("ForeverLink is turned on for the next character too", function()
    local link = foreverLink(false, false)
    start({ addons = { link } })
    start({ addons = { link }, guid = "other" })
    assert(link.on.other == true)
end)

test("a missing ForeverLink disables the switch and is not marked as done", function()
    local game = start()
    local setting = linkSetting(game)
    assert(not game.addon.Settings.IsAvailable(setting))
    assert(setting.status():find("not installed") and not setting.button.shown())
    game.addon.Settings.Set("foreverLink", true)
    assert(game.addon.Settings.Get("foreverLink") == false)
    assert(game.characterSaved.foreverLinkTurnedOn == nil)
end)

test("ForeverLink is left alone when the game hides who the player is", function()
    local link = foreverLink(false, false)
    local game = start({ addons = { link }, guid = "secret" })
    assert(link.on.me == false and link.on.other == false)
    assert(not game.addon.Settings.IsAvailable(linkSetting(game)))
    assert(game.characterSaved.foreverLinkTurnedOn == nil)
end)

test("ForeverLink asks for a reload only while a change is waiting", function()
    local link = foreverLink(true, true)
    local game = start({ addons = { link } })
    local setting = linkSetting(game)
    assert(setting.status():find("is on") and not setting.button.shown())
    game.addon.Settings.Set("foreverLink", false)
    assert(setting.status():find("reload") and setting.button.shown())
    game.addon.Settings.Set("foreverLink", true)
    assert(setting.status():find("is on") and not setting.button.shown())
    link.on.me, link.loaded = false, false -- turned off in the game's list, then reloaded
    assert(game.addon.Settings.Get("foreverLink") == false)
    assert(setting.status():find("is off") and not setting.button.shown())
end)

test("ForeverLink says why when a reload would not help", function()
    local link = foreverLink(true, false)
    link.problem = "INTERFACE_VERSION"
    local setting = linkSetting(start({ addons = { link } }))
    assert(setting.status():find("can't load") and not setting.button.shown())
end)

-- A minimap 200 across whose furthest view is 250 yards, in a zone of 4000 yards that fills
-- the top left quarter of its continent. The player stands at 50, 25 in the zone.
local function wideMinimap(options)
    options = options or {}
    local game = start(options)
    game.bestMap, game.position = 10, { 0.5, 0.25 }
    Enum.UIMapType = { Continent = 2, Zone = 3 }
    GetPlayerFacing = function() return 1 end
    C_Minimap = { GetViewRadius = function() return 250 end }
    C_MapExplorationInfo = { GetExploredMapTextures = function(id)
        return id == 10 and { { textureWidth = 300, textureHeight = 100, offsetX = 40, offsetY = 60, fileDataIDs = { 1, 2 } } }
    end }
    C_Map = {
        GetBestMapForUnit = function() return game.bestMap end,
        GetPlayerMapPosition = function(id)
            assert(id, "a position needs a map")
            return game.position and { GetXY = function() return game.position[1], game.position[2] end }
        end,
        GetMapArtLayers = function() return { { layerWidth = 1000, layerHeight = 500, tileWidth = 256, tileHeight = 256 } } end,
        GetMapArtLayerTextures = function() return { 1, 2, 3, 4, 5, 6, 7, 8 } end,
        GetMapWorldSize = function(id) return id == 10 and 4000 or 8000 end,
        GetMapInfo = function(id) return { mapID = id, mapType = id == 10 and 3 or 2, parentMapID = id == 10 and 1 or 0 } end,
        GetMapRectOnMap = function() return 0, 0.5, 0, 0.5 end,
    }
    local created = {}
    local kind = {}
    kind.__index = function(_, key) return kind[key] or function() end end
    local function new(parent)
        local object = setmetatable({ shown = true, scripts = {}, parent = parent }, kind)
        table.insert(created, object)
        return object
    end
    function kind:Show() self.shown = true end
    function kind:Hide() self.shown = false end
    function kind:SetShown(shown) self.shown = shown end
    function kind:SetScript(name, handler) self.scripts[name] = handler end
    function kind:HookScript(name, handler) self.scripts[name] = handler end
    function kind:SetScale(scale) self.scale = scale end
    function kind:SetPoint(_, ...) self.point = { ... } end
    function kind:SetSize(width, height) self.size = { width, height } end
    function kind:SetTexCoord(...) self.coords = { ... } end
    function kind:CreateTexture() return new(self) end
    function kind:CreateMaskTexture() return new(self) end
    CreateFrame = function(_, _, parent) return new(parent) end

    local map = new()
    map.zoom = options.zoom or 0
    function map.GetZoom() return map.zoom end
    function map.SetZoom(_, zoom) map.zoom = zoom end
    function map.GetWidth() return 200 end
    function map.GetFrameLevel() return 5 end
    game.minimap, game.minimapSaved = map, options.minimapSaved or {}
    game.addon.MinimapZoom.Start(map, game.minimapSaved)
    game.wideDriver, game.view = created[2], created[3]
    game.continent, game.zone = created[6], created[7]
    game.created = created

    function game.frame() -- luacheck: ignore self
        if game.wideDriver.shown then game.wideDriver.scripts.OnUpdate(game.wideDriver, 1) end
    end
    -- One notch: the game's own handler runs first and stops at zoom 0.
    function game.wheel(delta)
        map.zoom = math.max(0, map.zoom + delta)
        map.scripts.OnMouseWheel(map, delta)
        game.frame()
    end
    return game
end

test("scrolling out goes past the game's furthest zoom, up to the chosen limit", function()
    local game = wideMinimap({ zoom = 1, saved = { minimapReach = 200 } })
    game.wheel(-1)
    assert(not game.view.shown, "the game's own last step comes first")
    game.wheel(-1)
    assert(game.view.shown)
    near(game.minimapSaved.minimapReach, 1.25)
    for _ = 1, 10 do game.wheel(-1) end
    near(game.minimapSaved.minimapReach, 2, "the limit")
end)

test("the wider map has the right scale and is centred on the player", function()
    local game = wideMinimap({ saved = { minimapReach = 200 } })
    for _ = 1, 10 do game.wheel(-1) end
    -- 200 units for 2 x 500 yards is 0.2 a yard, and a zone pixel is 4 yards.
    near(game.zone.scale, 0.8)
    near(game.zone.point[3], -500)
    near(game.zone.point[4], 125)
    -- The same place on the continent: 25, 12.5 at 8 yards a pixel.
    near(game.continent.scale, 1.6)
    near(game.continent.point[3], -250)
    near(game.continent.point[4], 62.5)
end)

test("explored areas are cut from their files correctly", function()
    local game = wideMinimap()
    game.wheel(-1)
    local last
    for _, object in ipairs(game.created) do
        if object.parent == game.zone and object.coords then last = object end
    end
    assert(last.size[1] == 44 and last.size[2] == 100)
    near(last.coords[2], 44 / 64)
    near(last.coords[4], 100 / 128)
    assert(last.point[1] == 296 and last.point[2] == -60)
end)

test("scrolling back in returns to the game's own minimap step by step", function()
    local game = wideMinimap()
    game.wheel(-1)
    game.wheel(-1)
    game.wheel(1)
    assert(game.view.shown and game.minimap.zoom == 0)
    game.wheel(1)
    assert(not game.view.shown and game.minimap.zoom == 0 and game.minimapSaved.minimapReach == nil)
    game.wheel(1)
    assert(game.minimap.zoom == 1, "then the game's own zoom")
end)

test("the game's zoom button and our switch both end the wider view", function()
    local game = wideMinimap()
    game.wheel(-1)
    game.minimap.zoom = 1
    game.frame()
    assert(not game.view.shown and not game.wideDriver.shown)
    game = wideMinimap()
    game.wheel(-1)
    game.addon.Settings.Set("minimapWide", false)
    assert(not game.view.shown and not game.wideDriver.shown)
    game.wheel(-1)
    assert(not game.view.shown)
end)

test("a lower limit applies at once", function()
    local game = wideMinimap()
    for _ = 1, 10 do game.wheel(-1) end
    near(game.minimapSaved.minimapReach, 4)
    game.addon.Settings.Set("minimapReach", 150)
    near(game.minimapSaved.minimapReach, 1.5)
end)

test("the game's minimap comes back where there is no position, then the wide view returns", function()
    local game = wideMinimap()
    game.wheel(-1)
    local position = game.position
    game.position = nil
    game.frame()
    assert(not game.view.shown)
    game.position, game.bestMap = position, nil
    game.frame()
    assert(not game.view.shown)
    game.bestMap = 10
    game.frame()
    assert(game.view.shown)
    game.wideDriver.scripts.OnEvent()
    game.frame()
    assert(game.view.shown, "still there after exploring")
end)

test("a rotating minimap is left alone, and the window says why", function()
    local game = wideMinimap()
    game.rotating = true
    game.wheel(-1)
    assert(not game.view.shown)
    local setting = game.addon.Settings.categories[1].settings[4]
    assert(setting.key == "minimapWide" and setting.status():find("Rotate Minimap"))
end)

test("the wider view is remembered, and damaged values are ignored", function()
    local game = wideMinimap({ minimapSaved = { minimapReach = 3 } })
    game.frame()
    assert(game.view.shown and game.minimapSaved.minimapReach == 3)
    near(wideMinimap({ minimapSaved = { minimapReach = 90 } }).minimapSaved.minimapReach, 4)
    assert(wideMinimap({ minimapSaved = { minimapReach = "far" } }).minimapSaved.minimapReach == nil)
end)

test("both map helpers share the Maps category", function()
    local categories = start({}).addon.Settings.categories
    assert(#categories == 3 and categories[1].name == "Maps" and categories[3].name == "Connections")
    local keys = {}
    for _, setting in ipairs(categories[1].settings) do table.insert(keys, setting.key) end
    assert(table.concat(keys, " ") == "mapFade mapMovingOpacity mapStillOpacity minimapWide minimapReach")
end)

local function chat(options)
    local game = start(options)
    game.characterSaved = (options or {}).characterSaved or {}
    game.addon.WhisperColor.Start(game.characterSaved)
    game.chatEvents = game.frames[#game.frames]
    return game
end
local function isBlue(color)
    return math.abs(color.r - 0.3) < 0.01 and math.abs(color.g - 0.65) < 0.01 and color.b == 1
end

test("the other person's whispers are blue at first, and yours keep their color", function()
    local colors = chat().colors
    assert(isBlue(colors.WHISPER) and isBlue(colors.BN_WHISPER))
    assert(colors.WHISPER_INFORM.r == 1 and colors.BN_WHISPER_INFORM.r == 0)
end)

test("a picked color applies straight away, and a broken saved one falls back", function()
    local game = chat()
    game.addon.Settings.Set("whisperColor", "ffff0000")
    for _, name in ipairs({ "WHISPER", "BN_WHISPER" }) do
        local color = game.colors[name]
        assert(color.r == 1 and color.g == 0 and color.b == 0)
    end
    assert(isBlue(chat({ saved = { whisperColor = "red" } }).colors.WHISPER))
end)

test("switching the color off gives both sides the same color again", function()
    local game = chat()
    game.addon.Settings.Set("whisperColored", false)
    assert(game.colors.WHISPER.r == 1 and game.colors.BN_WHISPER.r == 0)
    assert(game.characterSaved.whisperColored == nil)
end)

test("the color is undone on a character that still has it, and left alone on one that never did", function()
    local off, red = { whisperColored = false }, { r = 0.9, g = 0, b = 0 }
    local game = chat({ saved = off, characterSaved = { whisperColored = true }, colors = { WHISPER = red } })
    assert(game.colors.WHISPER.r == 1)
    game = chat({ saved = off, colors = { WHISPER = red } })
    assert(game.colors.WHISPER.r == 0.9 and not game.colorChanges, "the player's own color")
end)

test("waits for the game's colors when they are not there yet", function()
    local waiting = { whisperColored = true }
    local game = chat({ saved = { whisperColored = false }, characterSaved = waiting, colors = { WHISPER_INFORM = {} } })
    assert(not game.colorChanges and game.characterSaved.whisperColored)
    ChangeChatColor("WHISPER_INFORM", 1, 0.5, 1)
    game:nextFrame()
    assert(game.colors.WHISPER.r == 1 and not game.characterSaved.whisperColored)
end)

test("a new whisper color in the chat settings only changes your side", function()
    local game = chat()
    ChangeChatColor("WHISPER", 0, 1, 0)
    ChangeChatColor("WHISPER_INFORM", 0, 1, 0)
    game:nextFrame()
    assert(game.colors.WHISPER_INFORM.g == 1 and isBlue(game.colors.WHISPER))
    assert(#game.timers == 0, "and then it rests")
    ChangeChatColor("WHISPER", 1, 0, 0)
    assert(#game.timers == 0, "another add-on's choice is not fought")
end)

test("the wider minimap starts off next to another add-on that does it, but not next to OpenMap itself", function()
    local companion = { name = "OpenMap_MiniMap", title = "OpenMap - MiniMap", loaded = true }
    local game = start({ addons = { companion } })
    assert(game.addon.Settings.Get("minimapWide") == false)
    assert(game.addon.Settings.categories[1].settings[4].warning():find("OpenMap MiniMap"))
    assert(start({ addons = { { name = "OpenMap", loaded = true } } }).addon.Settings.Get("minimapWide") == true)
end)

-- Loads the whole add-on in .toc order and uses its window. The stand-in frames accept
-- any method, so this finds broken logic but not misspelt game functions.
test("the window opens, searches, switches and closes", function()
    local link = foreverLink(false, false)
    local game = start({ addons = { link } })
    link.on.me = false
    local created = {}
    local widget = {}
    widget.__index = function(_, key)
        if widget[key] then return widget[key] end
        if key:match("^%l") then return nil end
        return function() end
    end
    local function new(template)
        local object = setmetatable({ shown = true, scripts = {}, callbacks = {}, template = template }, widget)
        table.insert(created, object)
        return object
    end
    function widget.CreateTexture() return new() end
    function widget.CreateFontString() return new() end
    function widget:SetShown(shown)
        local opening = shown and not self.shown
        self.shown = shown and true or false
        if opening and self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function widget:Hide() self.shown = false end
    function widget:IsShown() return self.shown end
    function widget:SetScript(name, handler) self.scripts[name] = handler end
    function widget:HookScript(name, handler) self.scripts[name] = handler end
    function widget:RegisterCallback(_, handler) self.callbacks[1] = handler end
    function widget:SetText(text) self.text = text end
    function widget:SetTexture(texture) self.texture = texture end
    function widget:GetText() return self.text or "" end
    function widget:SetSize(_, height) self.height = height end
    function widget:SetHeight(height) self.height = height end
    function widget:GetHeight() return self.height end
    function widget:SetFormattedText(format, ...) self.text = format:format(...) end
    function widget:SetValue(value) self.value = value end
    function widget:SetEnabled(enabled) self.enabled = enabled end
    function widget.IsMouseOver() return false end

    CreateFrame = function(_, _, _, template)
        local object = new(template)
        object.TitleContainer = { TitleText = new() }
        return object
    end
    UIParent, UISpecialFrames, SlashCmdList, SOUNDKIT = {}, {}, {}, {}
    PlaySound = function() end
    strtrim = function(text) return text:match("^%s*(.-)%s*$") end
    SettingsCheckboxMixin, SettingsColorSwatchMixin = { Event = {} }, { Event = {} }
    MinimalSliderWithSteppersMixin = { Event = {}, Label = { Right = 2 } }
    WorldMapFrame, Minimap = new(), new()
    function Minimap.GetZoom() return 0 end
    function Minimap.GetFrameLevel() return 5 end
    function widget.CreateMaskTexture() return new() end
    EventUtil = { ContinueOnAddOnLoaded = function(_, callback) callback() end }
    ForeverComfortDB, ForeverComfortCharDB = nil, nil

    local addon = {}
    for line in io.lines(folder .. "ForeverComfort.toc") do
        if line:match("%.lua$") then assert(loadfile(folder .. line))("ForeverComfort", addon) end
    end
    local events
    for _, object in ipairs(created) do
        if object.scripts.OnEvent then events = object end
    end
    events.scripts.OnEvent(events, "ADDON_LOADED", "ForeverComfort")
    events.scripts.OnEvent(events, "PLAYER_LOGIN")

    local function find(template)
        local found = {}
        for _, object in ipairs(created) do
            if object.template == template then table.insert(found, object) end
        end
        return found
    end

    SlashCmdList.FOREVERCOMFORT()
    local window = find("DefaultPanelTemplate")[1]
    assert(window.shown, "opens")
    local sliders = find("MinimalSliderWithSteppersTemplate")
    assert(#sliders == 3 and sliders[1].enabled)

    find("SettingsCheckboxTemplate")[1].callbacks[1](nil, false)
    assert(ForeverComfortDB.mapFade == false, "the switch is saved")
    assert(not sliders[1].enabled, "sliders are off with the switch")
    sliders[1].callbacks[1](nil, 25)
    assert(ForeverComfortDB.mapMovingOpacity == 25, "the slider is saved")

    local function shows(text)
        for _, object in ipairs(created) do
            if object.text == text and object.shown then return true end
        end
    end
    assert(ForeverComfortCharDB.foreverLinkTurnedOn and link.on.me, "ForeverLink is turned on at login")
    local categories = {}
    for _, object in ipairs(created) do
        if object.scripts.OnClick and not object.template then table.insert(categories, object) end
    end
    categories[2].scripts.OnClick(categories[2])
    local swatch = find("SettingsColorSwatchTemplate")[1]
    assert(swatch.enabled and swatch.value == "ff4da6ff", "shows the color")
    swatch.callbacks[1](nil, "ff00ff00")
    assert(ForeverComfortDB.whisperColor == "ff00ff00" and swatch.value == "ff00ff00", "the picked color is saved and shown")
    find("SettingsCheckboxTemplate")[3].callbacks[1](nil, false)
    assert(not swatch.enabled, "the color is off with its switch")
    find("SettingsCheckboxTemplate")[3].callbacks[1](nil, true)
    categories[3].scripts.OnClick(categories[3])
    assert(shows("Connections"), "switches category")
    local icons = 0
    for _, object in ipairs(created) do
        if object.texture == game.addon.Settings.categories[3].icon then icons = icons + 1 end
    end
    assert(icons == 2, "the heading shows the category's own icon")
    local reload = find("UIPanelButtonTemplate")[1]
    assert(reload.shown and reload.enabled, "offers a reload")
    assert(shows("1/2") and shows("1/1"), "counts each category")
    game.combat = true
    reload.scripts.OnClick(reload)
    window.scripts.OnEvent(window, "PLAYER_REGEN_DISABLED")
    assert(not reload.enabled and game.reloads == 0, "no reload in combat")
    game.combat = false
    window.scripts.OnEvent(window, "PLAYER_REGEN_ENABLED")
    assert(reload.enabled)
    reload.scripts.OnClick(reload)
    assert(game.reloads == 1, "reloads on a click")
    find("SettingsCheckboxTemplate")[4].callbacks[1](nil, false)
    assert(link.on.me == false and not reload.shown, "off again, so nothing to reload")
    assert(ForeverComfortDB.foreverLink == nil, "no second copy of the state")

    local search = find("SearchBoxTemplate")[1]
    search:SetText("nothing like this")
    search.scripts.OnTextChanged(search)
    local message
    for _, object in ipairs(created) do
        if object.text == "No settings match your search." then message = object end
    end
    assert(message.shown, "says when nothing matches")

    SlashCmdList.FOREVERCOMFORT()
    assert(not window.shown, "closes")
end)

print(("%d passed, %d failed"):format(passed, failures))
os.exit(failures == 0 and 0 or 1)
