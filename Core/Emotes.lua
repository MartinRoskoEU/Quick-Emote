local AddonName, Addon = ...

local Emotes = {}
Addon.Core.Emotes = Emotes

local BUBBLE_PATH = "Interface\\AddOns\\QuickEmote\\Assets\\Bubbles\\"

local EMOTES = {
    { token = "APPLAUD", name = "Applaud", bubble = BUBBLE_PATH .. "applaud.png" },
    { token = "BEG", name = "Beg", bubble = BUBBLE_PATH .. "beg.png" },
    { token = "BOW", name = "Bow", bubble = BUBBLE_PATH .. "bow.png" },
    { token = "BYE", name = "Bye", bubble = BUBBLE_PATH .. "bye.png" },
    { token = "CHARGE", name = "Charge", bubble = BUBBLE_PATH .. "charge.png" },
    { token = "CHEER", name = "Cheer", bubble = BUBBLE_PATH .. "cheer.png" },
    { token = "CHICKEN", name = "Chicken", bubble = BUBBLE_PATH .. "chicken.png" },
    { token = "CONGRATULATE", name = "Congrats", bubble = BUBBLE_PATH .. "congrats.png" },
    { token = "CRY", name = "Cry", bubble = BUBBLE_PATH .. "cry.png" },
    { token = "DANCE", name = "Dance", bubble = BUBBLE_PATH .. "dance.png" },
    { token = "FLEX", name = "Flex", bubble = BUBBLE_PATH .. "flex.png" },
    { token = "FLIRT", name = "Flirt", bubble = BUBBLE_PATH .. "flirt.png" },
    { token = "HEALME", name = "Heal Me", bubble = BUBBLE_PATH .. "healme.png" },
    { token = "HELLO", name = "Hi", bubble = BUBBLE_PATH .. "hi.png" },
    { token = "INCOMING", name = "Incoming", bubble = BUBBLE_PATH .. "incoming.png" },
    { token = "KNEEL", name = "Kneel", bubble = BUBBLE_PATH .. "kneel.png" },
    { token = "LAUGH", name = "Laugh", bubble = BUBBLE_PATH .. "laugh.png" },
    { token = "NO", name = "No", bubble = BUBBLE_PATH .. "no.png" },
    { token = "OOM", name = "OOM", bubble = BUBBLE_PATH .. "oom.png" },
    { token = "ROAR", name = "Roar", bubble = BUBBLE_PATH .. "rorar.png" },
    { token = "ROFL", name = "ROFL", bubble = BUBBLE_PATH .. "rofl.png" },
    { token = "RUDE", name = "Rude", bubble = BUBBLE_PATH .. "rude.png" },
    { token = "SALUTE", name = "Salute", bubble = BUBBLE_PATH .. "salute.png" },
    { token = "JOKE", name = "Silly", bubble = BUBBLE_PATH .. "silly.png" },
    { token = "THANK", name = "Thanks", bubble = BUBBLE_PATH .. "thanks.png" },
    { token = "TRAIN", name = "Train", bubble = BUBBLE_PATH .. "train.png" },
    { token = "WAVE", name = "Wave", bubble = BUBBLE_PATH .. "wave.png" },
    { token = "WELCOME", name = "Welcome", bubble = BUBBLE_PATH .. "welcome.png" },
    { token = "NOD", name = "Yes", bubble = BUBBLE_PATH .. "yes.png" },
}

local EMOTES_BY_TOKEN = {}

for _, emote in ipairs(EMOTES) do
    EMOTES_BY_TOKEN[emote.token] = emote
end

-- Resolve assignments saved before the native token was corrected.
EMOTES_BY_TOKEN.CONGRATS = EMOTES_BY_TOKEN.CONGRATULATE

function Emotes:GetAll()
    return EMOTES
end

function Emotes:Get(token)
    return EMOTES_BY_TOKEN[token]
end
