local AddonName, Addon = ...

local Emotes = {}
Addon.Core.Emotes = Emotes

local EMOTES = {
    {
        token = "WAVE",
        name = "Wave",

        icons = {
            Alliance = "Interface\\AddOns\\QuickEmote\\Assets\\Emotes\\wave_alliance.png",
            Horde = "Interface\\AddOns\\QuickEmote\\Assets\\Emotes\\wave_horde.png",
        },
    },
    
    {
        token = "THANK",
        name = "Thank",

        icons = {
            Alliance = "Interface\\AddOns\\QuickEmote\\Assets\\Emotes\\thank_alliance.png",
            Horde = "Interface\\AddOns\\QuickEmote\\Assets\\Emotes\\thank_horde.png",
        },
    },
}

local EMOTES_BY_TOKEN = {}

for _, emote in ipairs(EMOTES) do
    EMOTES_BY_TOKEN[emote.token] = emote
end

function Emotes:GetAll()
    return EMOTES
end

function Emotes:Get(token)
    return EMOTES_BY_TOKEN[token]
end

function Emotes:GetIcon(token)
    local emote = self:Get(token)

    if not emote then
        return nil
    end

    local faction = UnitFactionGroup("player")

    return emote.icons[faction]
end