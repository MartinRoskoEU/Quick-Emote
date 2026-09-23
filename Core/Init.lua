local AddonName, Addon = ...

local Core = Addon.Core

function Core:Initialize()
    Addon.Core.Database:Initialize()
    Addon.UI.Settings:Initialize()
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