local AddonName, Addon = ...

local SlotSelector = {}
SlotSelector.__index = SlotSelector

Addon.UI.Components.SlotSelector = SlotSelector

local EMPTY_SLOT = ""

function SlotSelector:New(parent, slotIndex, onValueChanged)
    local instance = setmetatable({}, SlotSelector)

    instance.SlotIndex = slotIndex
    instance.OnValueChanged = onValueChanged

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(700, 32)

    local label = frame:CreateFontString(
        nil,
        "ARTWORK",
        "GameFontNormal"
    )

    label:SetPoint("LEFT", frame, "LEFT", 0, 0)
    label:SetText("Slot " .. slotIndex)

    local control = CreateFrame(
        "Frame",
        nil,
        frame,
        "SettingsDropdownWithButtonsTemplate"
    )

    control:SetPoint(
        "LEFT",
        frame,
        "LEFT",
        290,
        0
    )

    control.Dropdown:SetWidth(220)

    if control.Label then
        control.Label:Hide()
    end

    instance.Frame = frame
    instance.Label = label
    instance.Control = control
    instance.Dropdown = control.Dropdown

    instance:SetupMenu()

    return instance
end

function SlotSelector:GetValue()
    local slots = Addon.Core.Database:GetActiveSlots()
    local token = slots[self.SlotIndex]
    local emote = Addon.Core.Emotes:Get(token)

    return emote and emote.token or token or EMPTY_SLOT
end

function SlotSelector:SetValue(token)
    local slots = Addon.Core.Database:GetActiveSlots()
    if token == EMPTY_SLOT then
        slots[self.SlotIndex] = nil
    else
        slots[self.SlotIndex] = token
    end

    if self.Control.UpdateSteppers then
        self.Control:UpdateSteppers()
    end

    if self.OnValueChanged then
        self.OnValueChanged()
    end
end

function SlotSelector:Refresh()
    self.Dropdown:SignalUpdate()
end

function SlotSelector:SetupMenu()
    self.Dropdown:SetupMenu(function(_, rootDescription)
        rootDescription:CreateRadio(
            "Empty",
            function(token)
                return self:GetValue() == token
            end,
            function(token)
                self:SetValue(token)
            end,
            EMPTY_SLOT
        )

        for _, emote in ipairs(Addon.Core.Emotes:GetAll()) do
            rootDescription:CreateRadio(
                emote.name,
                function(token)
                    return self:GetValue() == token
                end,
                function(token)
                    self:SetValue(token)
                end,
                emote.token
            )
        end
    end)

    if self.Control.UpdateSteppers then
        self.Control:UpdateSteppers()
    end
end
