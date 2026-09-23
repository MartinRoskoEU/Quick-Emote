local AddonName, Addon = ...

local WheelSlot = {}
WheelSlot.__index = WheelSlot

Addon.UI.Components.WheelSlot = WheelSlot

local SLOT_SIZE = 60
local ICON_SIZE = 72

function WheelSlot:New(parent, index)
    local instance = setmetatable({}, WheelSlot)

    instance.Index = index

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(SLOT_SIZE, SLOT_SIZE)

    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("CENTER")
    icon:Hide()

    instance.Frame = frame
    instance.Icon = icon
    instance.Token = nil

    return instance
end

function WheelSlot:SetPoint(...)
    self.Frame:ClearAllPoints()
    self.Frame:SetPoint(...)
end

function WheelSlot:SetIconOffset(x, y)
    self.Icon:ClearAllPoints()
    self.Icon:SetPoint("CENTER", self.Frame, "CENTER", x, y)
end

function WheelSlot:SetIconSize(size)
    self.Icon:SetSize(size, size)
end

function WheelSlot:SetToken(token)
    self.Token = nil
    self.Icon:Hide()
    self.Icon:SetTexture(nil)

    if not token then
        return
    end

    local icon = Addon.Core.Emotes:GetIcon(token)

    if not icon then
        return
    end

    self.Token = token
    self.Icon:SetTexture(icon)
    self.Icon:Show()
end

function WheelSlot:GetToken()
    return self.Token
end

function WheelSlot:IsOccupied()
    return self.Token ~= nil
end