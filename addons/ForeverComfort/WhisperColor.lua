local _, addon = ...

local Settings = addon.Settings

local WhisperColor = {}
addon.WhisperColor = WhisperColor

-- The game keeps one color for whispers you get and another for those you send, but its own
-- chat settings always change both together. Battle.net whispers have their own pair.
local SENT = { WHISPER = "WHISPER_INFORM", BN_WHISPER = "BN_WHISPER_INFORM" }
local RECEIVED = { WHISPER_INFORM = "WHISPER", BN_WHISPER_INFORM = "BN_WHISPER" }

Settings.RegisterCategory({
    key = "messages",
    name = "Messages",
    description = "Helpers for the chat window.",
    icon = [[Interface\Icons\UI_Chat]],
    settings = {
        {
            key = "whisperColored",
            type = "toggle",
            label = "Color the other person's whispers",
            description = "Whispers you send keep the color from the game's chat settings.",
            default = true,
        },
        {
            key = "whisperColor",
            type = "color",
            label = "Their color",
            description = "Click the square to pick one.",
            parent = "whisperColored",
            default = "ff4da6ff",
        },
    },
})

-- ChangeChatColor is what the chat settings use. The game remembers the color for each
-- character, so we note where we changed it and only ever undo our own change.
local function apply(characterSaved)
    local on = Settings.Get("whisperColored")
    if not on then
        if not characterSaved.whisperColored then return end
        for _, sent in pairs(SENT) do
            if not ChatTypeInfo[sent].r then return end -- not loaded yet, its event calls us again
        end
    end
    local chosen = on and CreateColorFromHexString(Settings.Get("whisperColor"))
    for received, sent in pairs(SENT) do
        local color = chosen or ChatTypeInfo[sent]
        ChangeChatColor(received, color.r, color.g, color.b)
    end
    characterSaved.whisperColored = on or nil
end

function WhisperColor.Start(characterSaved)
    local function update() apply(characterSaved) end
    Settings.OnChange(function(key)
        if key == "whisperColored" or key == "whisperColor" then update() end
    end)
    -- The chat settings, and the game itself while logging in, set both colors. So ours is set
    -- again once they are done. Watching only the sent color means we never argue with another
    -- add-on about the received one.
    local waiting = false
    local events = CreateFrame("Frame")
    events:RegisterEvent("UPDATE_CHAT_COLOR")
    events:SetScript("OnEvent", function(_, _, name)
        if waiting or not RECEIVED[name:upper()] then return end
        waiting = true
        C_Timer.After(0, function()
            waiting = false
            update()
        end)
    end)
    update()
end
