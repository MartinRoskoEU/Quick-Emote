local AddonName, Addon = ...

local Core = Addon.Core

local function InitializeSavedVariables()
    local db = rawget(_G, "QuickEmoteDB")

    if type(db) ~= "table" then
        db = {}
        rawset(_G, "QuickEmoteDB", db)
    end

    Addon.DB = db
end

local function RegisterSettings()
    local settingsFrame = CreateFrame("Frame")
    settingsFrame.name = "Quick Emote"

    local category = Settings.RegisterCanvasLayoutCategory(
        settingsFrame,
        "Quick Emote"
    )

    Settings.RegisterAddOnCategory(category)

    Addon.SettingsFrame = settingsFrame
    Addon.SettingsCategory = category
end

function Core:Initialize()
    InitializeSavedVariables()
    RegisterSettings()
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")

eventFrame:SetScript("OnEvent", function(self, event, addonName)
    if addonName ~= AddonName then
        return
    end

    self:UnregisterEvent(event)

    Core:Initialize()
end)