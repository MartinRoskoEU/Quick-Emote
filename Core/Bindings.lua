local AddonName, Addon = ...

local Bindings = {}
Addon.Core.Bindings = Bindings

BINDING_HEADER_QUICKEMOTE = "Quick Emote"
BINDING_NAME_QUICKEMOTE_OPEN = "Open Quick Emote"

function Bindings:OnBindingChanged(isDown)
    local wheel = Addon.UI.Wheel

    if not wheel then
        return
    end

    if isDown then
        wheel:Open()
    else
        wheel:Close()
    end
end

function QuickEmote_OnBinding(isDown)
    Bindings:OnBindingChanged(isDown)
end