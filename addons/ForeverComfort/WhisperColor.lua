local _, addon = ...

local Settings = addon.Settings

local WhisperColor = {}
addon.WhisperColor = WhisperColor

local BLUE = { r = 0.3, g = 0.65, b = 1 }
-- The game keeps one colour for whispers you get and another for those you send, but its own
-- chat settings always change both together. Battle.net whispers have their own pair.
local SENT = { WHISPER = "WHISPER_INFORM", BN_WHISPER = "BN_WHISPER_INFORM" }

Settings.RegisterCategory({
    key = "messages",
    name = "Messages",
    description = "Helpers for the chat window.",
    icon = [[Interface\Icons\UI_Chat]],
    settings = {
        {
            key = "whisperSentBlue",
            type = "toggle",
            label = "Show the whispers you send in blue",
            description = "Whispers you receive keep the color from the game's chat settings.",
            default = true,
        },
    },
})

-- ChangeChatColor is what the chat settings use. The game remembers the colour for each
-- character, so we note where we changed it and only ever undo our own change.
local function apply(characterSaved)
    local on = Settings.Get("whisperSentBlue")
    if not on then
        if not characterSaved.whisperSentBlue then return end
        for received in pairs(SENT) do
            if not ChatTypeInfo[received].r then return end -- not loaded yet, its event calls us again
        end
    end
    for received, sent in pairs(SENT) do
        local color = on and BLUE or ChatTypeInfo[received]
        ChangeChatColor(sent, color.r, color.g, color.b)
    end
    characterSaved.whisperSentBlue = on or nil
end

function WhisperColor.Start(characterSaved)
    local function update() apply(characterSaved) end
    Settings.OnChange(function(key)
        if key == "whisperSentBlue" then update() end
    end)
    -- The chat settings, and the game itself while logging in, set the received colour and then
    -- the sent one. So ours is set again once they are done. Watching only the received colour
    -- means we never argue with another add-on about the sent one.
    local waiting = false
    local events = CreateFrame("Frame")
    events:RegisterEvent("UPDATE_CHAT_COLOR")
    events:SetScript("OnEvent", function(_, _, name)
        if waiting or not SENT[name:upper()] then return end
        waiting = true
        C_Timer.After(0, function()
            waiting = false
            update()
        end)
    end)
    update()
end
