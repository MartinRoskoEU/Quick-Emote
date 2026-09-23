local AddonName, Addon = ...

local WheelSlot = {}
WheelSlot.__index = WheelSlot

Addon.UI.Components.WheelSlot = WheelSlot

function WheelSlot:New(parent, index, size)
    local instance = setmetatable({}, WheelSlot)

    instance.Index = index

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(size, size)

    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()

    instance.Frame = frame
    instance.Icon = icon

    return instance
end

function WheelSlot:SetIcon(texture)
    self.Icon:SetTexture(texture)
end

function WheelSlot:SetPoint(...)
    self.Frame:ClearAllPoints()
    self.Frame:SetPoint(...)
end

function WheelSlot:SetSize(size)
    self.Frame:SetSize(size, size)
end

function WheelSlot:Show()
    self.Frame:Show()
end

function WheelSlot:Hide()
    self.Frame:Hide()
end