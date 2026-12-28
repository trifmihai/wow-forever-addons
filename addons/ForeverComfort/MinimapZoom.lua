local _, addon = ...

local Settings, Coexistence = addon.Settings, addon.Coexistence

local MinimapZoom = {}
addon.MinimapZoom = MinimapZoom

local STEP = 1.25 -- how much further one notch of the wheel goes
local MAP_CHECK = 0.5 -- seconds between checks for a new zone
local MASK = [[Interface\CharacterFrame\TempPortraitAlphaMask]]
local ARROW = [[Interface\Minimap\MinimapArrow]]

local function rotates()
    return GetCVarBool("rotateMinimap") == true
end

Settings.RegisterCategory({
    key = "minimap",
    name = "Minimap",
    description = "Helpers for the small round map.",
    icon = [[Interface\Icons\inv_misc_spyglass_03]],
    settings = {
        {
            key = "minimapWide",
            type = "toggle",
            label = "Zoom the minimap out further",
            description = "Keep scrolling out on the minimap to see more of the zone.",
            default = function() return Coexistence.OtherWideMinimaps() == nil end,
            warning = function()
                local others = Coexistence.OtherWideMinimaps()
                if others then return "Use only one add-on for this. Also running: " .. others end
            end,
            status = function()
                if rotates() then return "Not possible while the game's Rotate Minimap option is on." end
                return "Past the game's limit you see only the map and yourself."
            end,
        },
        {
            key = "minimapReach",
            type = "slider",
            label = "Furthest zoom",
            description = "200% shows twice as far.",
            parent = "minimapWide",
            min = 150, max = 1000, step = 50, default = 400,
        },
    },
})

-- The next zoom after one notch: 1 is the game's own furthest view, 2 shows twice as far.
function MinimapZoom.Next(reach, delta, furthest)
    if delta < 0 then return math.min(reach * STEP, furthest) end
    local closer = reach / STEP
    return closer < 1.01 and 1 or closer
end

-- Scale of a map picture that is `pixels` wide and covers `yards`, on a round map
-- `width` across that shows `radius` yards to each side.
function MinimapZoom.Scale(width, radius, yards, pixels)
    return width / (2 * radius) * yards / pixels
end

-- One map picture: the game's own tiles plus the parts this character has explored.
local function createPicture(view, mask, level)
    local canvas = CreateFrame("Frame", nil, view)
    canvas:SetFrameLevel(level)
    local textures, used = {}, 0
    local picture = { canvas = canvas }

    local function add(file, sublevel, x, y, width, height, right, bottom)
        used = used + 1
        local texture = textures[used]
        if not texture then
            texture = canvas:CreateTexture()
            texture:AddMaskTexture(mask)
            textures[used] = texture
        end
        texture:SetDrawLayer("ARTWORK", sublevel)
        texture:SetTexture(file, nil, nil, "TRILINEAR")
        texture:SetTexCoord(0, right, 0, bottom)
        texture:SetSize(width, height)
        texture:ClearAllPoints()
        texture:SetPoint("TOPLEFT", x, -y)
        texture:Show()
    end

    -- The last tile of an explored area is cut off inside a file whose size is a power of two.
    local function part(total, index, tile)
        local size = math.min(tile, total - (index - 1) * tile)
        if size == tile then return size, 1 end
        local file = 16
        while file < size do file = file * 2 end
        return size, size / file
    end

    -- Returns whether the game has a picture and a real size for this map.
    function picture.Load(mapID)
        for index = 1, used do textures[index]:Hide() end
        used = 0
        picture.mapID = nil
        local layers = mapID and C_Map.GetMapArtLayers(mapID)
        local files = layers and layers[1] and C_Map.GetMapArtLayerTextures(mapID, 1)
        local yards = files and C_Map.GetMapWorldSize(mapID)
        if not yards or yards <= 0 then return false end

        local layer = layers[1]
        picture.mapID, picture.yards = mapID, yards
        picture.width, picture.height = layer.layerWidth, layer.layerHeight
        canvas:SetSize(layer.layerWidth, layer.layerHeight)
        local columns = math.ceil(layer.layerWidth / layer.tileWidth)
        for index, file in ipairs(files) do
            local column, row = (index - 1) % columns, math.floor((index - 1) / columns)
            add(file, 0, column * layer.tileWidth, row * layer.tileHeight, layer.tileWidth, layer.tileHeight, 1, 1)
        end

        for _, area in ipairs(C_MapExplorationInfo.GetExploredMapTextures(mapID) or {}) do
            local wide = math.ceil(area.textureWidth / layer.tileWidth)
            for index, file in ipairs(area.isShownByMouseOver and {} or area.fileDataIDs) do
                local column, row = (index - 1) % wide + 1, math.floor((index - 1) / wide) + 1
                local width, right = part(area.textureWidth, column, layer.tileWidth)
                local height, bottom = part(area.textureHeight, row, layer.tileHeight)
                add(file, area.isDrawOnTopLayer and 2 or 1, area.offsetX + (column - 1) * layer.tileWidth,
                    area.offsetY + (row - 1) * layer.tileHeight, width, height, right, bottom)
            end
        end
        return true
    end

    -- Puts the point x, y (0 to 1) of the picture in the middle of the round map.
    function picture.Place(x, y, width, radius)
        canvas:SetScale(MinimapZoom.Scale(width, radius, picture.yards, picture.width))
        canvas:ClearAllPoints()
        canvas:SetPoint("TOPLEFT", view, "CENTER", -x * picture.width, y * picture.height)
    end
    return picture
end

local function continentOf(mapID)
    local info = C_Map.GetMapInfo(mapID)
    while info and info.mapType ~= Enum.UIMapType.Continent do
        info = info.parentMapID ~= 0 and C_Map.GetMapInfo(info.parentMapID) or nil
    end
    return info and info.mapID
end

-- The game's furthest zoom is fixed, and making the minimap bigger shows no more ground.
-- So past that point we lay the game's own zone map over it, drawn at a smaller scale. The
-- game's dots and other add-ons' pins would be in the wrong place there, so it covers them.
function MinimapZoom.Start(minimap, characterSaved)
    local driver = CreateFrame("Frame")
    local view = CreateFrame("Frame", nil, minimap)
    view:SetAllPoints(minimap)
    view:SetClipsChildren(true)
    local base = minimap:GetFrameLevel() + 100
    view:SetFrameLevel(base)
    view:Hide()

    local mask = view:CreateMaskTexture()
    mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("TOPLEFT", 3, -3)
    mask:SetPoint("BOTTOMRIGHT", -3, 3)
    local background = view:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0)
    background:AddMaskTexture(mask)

    local continent = createPicture(view, mask, base + 1)
    local zone = createPicture(view, mask, base + 2)

    local arrowFrame = CreateFrame("Frame", nil, view)
    arrowFrame:SetAllPoints()
    arrowFrame:SetFrameLevel(base + 3)
    -- Stops clicks and tooltips for the hidden dots, but only inside the circle, so the
    -- game's buttons around it still work.
    arrowFrame:EnableMouse(true)
    local arrow = arrowFrame:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture(ARROW)
    arrow:SetSize(28, 28)
    arrow:SetPoint("CENTER")

    local reach = 1
    local lastZoom = minimap:GetZoom()
    local mapID, untilCheck, hasPicture, corner, explored

    local function furthest()
        return Settings.Get("minimapReach") / 100
    end

    local function setReach(value)
        reach = value
        characterSaved.minimapReach = value > 1 and value or nil
        if value > 1 then
            untilCheck = 0
            driver:Show()
        else
            driver:Hide()
            view:Hide()
        end
    end

    local function loadMap(id)
        mapID, explored = id, false
        hasPicture = zone.Load(id)
        corner = nil
        local around = hasPicture and continentOf(id)
        if around and around ~= id and continent.Load(around) then
            local left, right, top, bottom = C_Map.GetMapRectOnMap(id, around)
            if left then corner = { left, top, right - left, bottom - top } end
        end
        continent.canvas:SetShown(corner ~= nil)
    end

    local function update()
        local position = hasPicture and C_Map.GetPlayerMapPosition(mapID, "player")
        local radius = C_Minimap.GetViewRadius()
        -- Without a map or a position, as in most dungeons, the game's own minimap stays.
        if not position or radius <= 0 or rotates() then
            view:Hide()
            return
        end
        local x, y = position:GetXY()
        local width = minimap:GetWidth()
        zone.Place(x, y, width, radius * reach)
        if corner then
            continent.Place(corner[1] + x * corner[3], corner[2] + y * corner[4], width, radius * reach)
        end
        local facing = GetPlayerFacing()
        arrow:SetShown(facing ~= nil)
        if facing then arrow:SetRotation(facing) end
        local inset = width * 0.15
        arrowFrame:SetHitRectInsets(inset, inset, inset, inset)
        view:Show()
    end

    driver:SetScript("OnUpdate", function(_, elapsed)
        -- Someone used the game's own zoom button, so the player wants the normal view.
        if minimap:GetZoom() ~= 0 then return setReach(1) end
        untilCheck = untilCheck - elapsed
        if untilCheck <= 0 then
            untilCheck = MAP_CHECK
            local current = C_Map.GetBestMapForUnit("player")
            if current ~= mapID or explored then loadMap(current) end
        end
        update()
    end)
    driver:RegisterEvent("MAP_EXPLORATION_UPDATED")
    driver:SetScript("OnEvent", function() explored = true end)

    -- Runs after the game's own handler, which has already changed the game's zoom.
    minimap:HookScript("OnMouseWheel", function(_, delta)
        local before = lastZoom
        lastZoom = minimap:GetZoom()
        if not Settings.Get("minimapWide") or rotates() then return end
        if reach > 1 then
            setReach(MinimapZoom.Next(reach, delta, furthest()))
            if lastZoom ~= 0 then
                minimap:SetZoom(0)
                lastZoom = 0
            end
        elseif delta < 0 and before == 0 and lastZoom == 0 then
            setReach(MinimapZoom.Next(reach, delta, furthest()))
        end
    end)

    Settings.OnChange(function(key)
        if key == "minimapWide" and not Settings.Get(key) then
            setReach(1)
        elseif key == "minimapReach" and reach > furthest() then
            setReach(furthest())
        end
    end)

    -- Comes back the way this character left it.
    local remembered = characterSaved.minimapReach
    local valid = type(remembered) == "number" and remembered > 1
    if valid and Settings.Get("minimapWide") and minimap:GetZoom() == 0 then
        setReach(math.min(remembered, furthest()))
    else
        setReach(1)
    end
end
