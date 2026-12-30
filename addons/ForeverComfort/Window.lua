local _, addon = ...

local Settings = addon.Settings

local Window = {}
addon.Window = Window

local WIDTH, HEIGHT = 760, 480
local SIDEBAR_WIDTH = 190
local ROW_WIDTH = WIDTH - SIDEBAR_WIDTH - 60

local frame, searchBox, heading, subheading, headingIcon, noResults
local categoryButtons = {}
local rows = {}
local selected = Settings.categories[1]
local inCombat = false

local function addText(parent, font, width)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetJustifyH("LEFT")
    if width then text:SetWidth(width) end
    return text
end

local function createToggle(row, setting)
    local checkbox = CreateFrame("CheckButton", nil, row, "SettingsCheckboxTemplate")
    checkbox:SetPoint("TOPLEFT", 0, 0)
    checkbox:Init(Settings.Get(setting.key), function()
        SettingsTooltip:SetText(setting.label)
        SettingsTooltip:AddLine(setting.description, 1, 1, 1, true)
    end)
    checkbox:RegisterCallback(SettingsCheckboxMixin.Event.OnValueChanged, function(_, value)
        PlaySound(value and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
        Settings.Set(setting.key, value and true or false)
    end, row)

    row.label:SetPoint("TOPLEFT", 40, -2)
    row.refresh = function()
        local available = Settings.IsAvailable(setting)
        checkbox:SetValue(Settings.Get(setting.key))
        checkbox:SetEnabled(available)
        row.label:SetFontObject(available and "GameFontHighlight" or "GameFontDisable")
    end
end

local function createSlider(row, setting)
    local slider = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
    slider:SetPoint("TOPRIGHT", -50, 4)
    slider:SetWidth(210)
    slider:Init(Settings.Get(setting.key), setting.min, setting.max, (setting.max - setting.min) / setting.step, {
        [MinimalSliderWithSteppersMixin.Label.Right] = function(value)
            return string.format("%d%%", value + 0.5)
        end,
    })
    slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
        Settings.Set(setting.key, math.floor(value + 0.5))
    end, row)

    row.label:SetPoint("TOPLEFT", 40, -2)
    row.refresh = function() slider:SetEnabled(Settings.Get(setting.parent)) end
end

-- The game's own color square. A click opens the game's color picker.
local function createColor(row, setting)
    local swatch = CreateFrame("Button", nil, row, "SettingsColorSwatchTemplate")
    swatch:SetPoint("TOPLEFT", ROW_WIDTH - 260, 0)
    swatch:Init(Settings.Get(setting.key), function()
        SettingsTooltip:SetText(setting.label)
        SettingsTooltip:AddLine(setting.description, 1, 1, 1, true)
    end, function() return CreateColorFromHexString(Settings.Get(setting.key)) end)
    swatch:RegisterCallback(SettingsColorSwatchMixin.Event.OnValueChanged, function(_, value)
        Settings.Set(setting.key, value)
    end, row)

    row.label:SetPoint("TOPLEFT", 40, -2)
    row.refresh = function()
        local enabled = Settings.Get(setting.parent)
        swatch:SetValue(Settings.Get(setting.key))
        swatch:SetEnabled(enabled)
        swatch:SetAlpha(enabled and 1 or 0.4)
    end
end

local CONTROLS = { toggle = createToggle, slider = createSlider, color = createColor }

-- An optional line that says what is true now, with an optional button under it.
local function addStatus(row, setting, above, textWidth)
    local status = addText(row, "GameFontHighlightSmall", textWidth)
    status:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -5)

    local button
    if setting.button then
        button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        button:SetSize(120, 22)
        button:SetPoint("TOPLEFT", status, "BOTTOMLEFT", 0, -6)
        button:SetText(setting.button.text)
        button:SetScript("OnClick", function()
            if not InCombatLockdown() then setting.button.click() end
        end)
    end

    local refreshControl, height = row.refresh, row:GetHeight()
    row.refresh = function()
        refreshControl()
        status:SetText(setting.status())
        local buttonShown = button ~= nil and setting.button.shown()
        if button then
            button:SetShown(buttonShown)
            button:SetEnabled(not inCombat)
        end
        row:SetHeight(height + 18 + (buttonShown and 28 or 0))
    end
end

local function createRow(setting)
    local row = CreateFrame("Frame", nil, frame)
    local textWidth = setting.type == "toggle" and ROW_WIDTH - 50 or ROW_WIDTH - 320
    row.label = addText(row, "GameFontHighlight", textWidth)
    row.label:SetText(setting.label)
    CONTROLS[setting.type](row, setting)

    local description = addText(row, "GameFontDisableSmall", textWidth)
    description:SetPoint("TOPLEFT", row.label, "BOTTOMLEFT", 0, -3)
    description:SetText(setting.description)

    local height, lowest = 48, description
    local warning = setting.warning and setting.warning()
    if warning then
        local note = addText(row, "GameFontNormalSmall", textWidth)
        note:SetPoint("TOPLEFT", description, "BOTTOMLEFT", 0, -5)
        note:SetText(warning)
        height, lowest = 66, note
    end
    row:SetSize(ROW_WIDTH, height)
    if setting.status then addStatus(row, setting, lowest, textWidth) end
    return row
end

local function countEnabled(category)
    local on, total = 0, 0
    for _, setting in ipairs(category.settings) do
        if setting.type == "toggle" then
            total = total + 1
            if Settings.Get(setting.key) then on = on + 1 end
        end
    end
    return on, total
end

local function refresh()
    local query = strtrim(searchBox:GetText())
    local searching = query ~= ""

    headingIcon:SetShown(not searching)
    headingIcon:SetTexture(selected.icon)
    heading:SetText(searching and "Search results" or selected.name)
    subheading:SetText(searching and "" or selected.description)

    for category, button in pairs(categoryButtons) do
        button.count:SetFormattedText("%d/%d", countEnabled(category))
        button.active:SetShown(category == selected and not searching)
    end

    local y, shown = -112, 0
    for _, category in ipairs(Settings.categories) do
        for _, setting in ipairs(category.settings) do
            local row = rows[setting.key]
            local visible = (searching or category == selected) and Settings.Matches(setting, query)
            row:SetShown(visible)
            if visible then
                row:ClearAllPoints()
                row:SetPoint("TOPLEFT", SIDEBAR_WIDTH + 30, y)
                row.refresh()
                y = y - row:GetHeight()
                shown = shown + 1
            end
        end
    end
    noResults:SetShown(shown == 0)
end

local function createCategoryButton(category, index)
    local button = CreateFrame("Button", nil, frame)
    button:SetSize(SIDEBAR_WIDTH - 20, 26)
    button:SetPoint("TOPLEFT", 16, -70 - (index - 1) * 28)

    button.active = button:CreateTexture(nil, "BACKGROUND")
    button.active:SetAtlas("Options_List_Active")
    button.active:SetAllPoints()
    button:SetHighlightAtlas("Options_List_Hover")

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", 6, 0)
    icon:SetTexture(category.icon)

    local label = addText(button, "GameFontNormal")
    label:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    label:SetText(category.name)

    button.count = addText(button, "GameFontDisableSmall")
    button.count:SetPoint("RIGHT", -8, 0)

    button:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        selected = category
        searchBox:SetText("")
        searchBox:ClearFocus()
        refresh()
    end)
    categoryButtons[category] = button
end

local function create()
    frame = CreateFrame("Frame", "ForeverComfortWindow", UIParent, "DefaultPanelTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame.TitleContainer.TitleText:SetText("Forever Comfort")
    CreateFrame("Button", nil, frame, "UIPanelCloseButtonDefaultAnchors")
    table.insert(UISpecialFrames, "ForeverComfortWindow") -- closes with Escape

    local divider = frame:CreateTexture(nil, "ARTWORK")
    divider:SetColorTexture(1, 0.82, 0, 0.25)
    divider:SetSize(1, HEIGHT - 80)
    divider:SetPoint("TOPLEFT", SIDEBAR_WIDTH + 10, -50)

    searchBox = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
    searchBox:SetSize(200, 22)
    searchBox:SetPoint("TOPRIGHT", -24, -44)

    headingIcon = frame:CreateTexture(nil, "ARTWORK")
    headingIcon:SetSize(32, 32)
    headingIcon:SetPoint("TOPLEFT", SIDEBAR_WIDTH + 30, -50)
    heading = addText(frame, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", headingIcon, "TOPRIGHT", 10, 0)
    subheading = addText(frame, "GameFontHighlightSmall")
    subheading:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -4)

    noResults = addText(frame, "GameFontDisable")
    noResults:SetPoint("TOPLEFT", SIDEBAR_WIDTH + 30, -112)
    noResults:SetText("No settings match your search.")

    for index, category in ipairs(Settings.categories) do
        createCategoryButton(category, index)
        for _, setting in ipairs(category.settings) do rows[setting.key] = createRow(setting) end
    end

    searchBox:HookScript("OnTextChanged", refresh)
    frame:SetScript("OnShow", function()
        inCombat = InCombatLockdown()
        refresh()
    end)
    -- The first event comes just before the combat lock, so the event decides, not the lock.
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:SetScript("OnEvent", function(self, event)
        inCombat = event == "PLAYER_REGEN_DISABLED"
        if self:IsShown() then refresh() end
    end)
    Settings.OnChange(refresh)
    frame:Hide()
end

function Window.Toggle()
    if not frame then create() end
    frame:SetShown(not frame:IsShown())
end
