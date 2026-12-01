local AddonName, Addon = ...

local WheelSlot = {}
WheelSlot.__index = WheelSlot

Addon.UI.Components.WheelSlot = WheelSlot

local SLOT_SIZE = 60
local BUBBLE_WIDTH = 215
local BUBBLE_HEIGHT = 143
local BACKGROUND_TEXTURE = "Interface\\AddOns\\QuickEmote\\Assets\\Bubbles\\empty.png"
local SELECTED_BACKGROUND_TEXTURE = "Interface\\AddOns\\QuickEmote\\Assets\\Bubbles\\empty_selected.png"
local SELECTED_SCALE = 1.2
local SELECTION_DURATION = 0.15

function WheelSlot:New(parent)
    local instance = setmetatable({}, WheelSlot)

    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(SLOT_SIZE, SLOT_SIZE)
    frame:Hide()

    local bubble = CreateFrame("Frame", nil, frame)
    bubble:SetSize(BUBBLE_WIDTH, BUBBLE_HEIGHT)
    bubble:SetPoint("CENTER")

    local background = bubble:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(bubble)
    background:SetTexture(BACKGROUND_TEXTURE)

    local icon = bubble:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(bubble)

    local animationGroup = bubble:CreateAnimationGroup()
    local scaleAnimation = animationGroup:CreateAnimation("Scale")
    scaleAnimation:SetOrigin("CENTER", 0, 0)
    scaleAnimation:SetDuration(SELECTION_DURATION)
    scaleAnimation:SetSmoothing("IN_OUT")
    scaleAnimation:SetOrder(1)
    animationGroup:SetScript("OnFinished", function()
        -- Retain the final size after the native scale transform ends.
        instance.CurrentScale = instance.TargetScale
        bubble:SetSize(
            instance.IconWidth * instance.CurrentScale,
            instance.IconHeight * instance.CurrentScale
        )
    end)

    instance.Frame = frame
    instance.Bubble = bubble
    instance.Icon = icon
    instance.Background = background
    instance.IconWidth = BUBBLE_WIDTH
    instance.IconHeight = BUBBLE_HEIGHT
    instance.CurrentScale = 1
    instance.TargetScale = 1
    instance.Selected = false
    instance.SelectionAnim = animationGroup
    instance.ScaleAnim = scaleAnimation

    return instance
end

function WheelSlot:SetPoint(...)
    self.Frame:ClearAllPoints()
    self.Frame:SetPoint(...)
end

function WheelSlot:SetSelected(selected)
    if self.Selected == selected then
        return
    end

    local currentScale = self.CurrentScale

    if self.SelectionAnim:IsPlaying() then
        local progress = self.ScaleAnim:GetSmoothProgress()
        currentScale = currentScale + (self.TargetScale - currentScale) * progress
    end

    self.SelectionAnim:Stop()
    self.Selected = selected
    self.Background:SetTexture(selected and SELECTED_BACKGROUND_TEXTURE or BACKGROUND_TEXTURE)
    self.CurrentScale = currentScale
    self.TargetScale = selected and SELECTED_SCALE or 1
    self.Bubble:SetSize(self.IconWidth * currentScale, self.IconHeight * currentScale)

    if currentScale == self.TargetScale then
        return
    end

    local scaleFactor = self.TargetScale / currentScale
    self.ScaleAnim:SetScaleFrom(1, 1)
    self.ScaleAnim:SetScaleTo(scaleFactor, scaleFactor)
    self.SelectionAnim:Play()
end

function WheelSlot:ResetSelection()
    self.SelectionAnim:Stop()
    self.Selected = false
    self.Background:SetTexture(BACKGROUND_TEXTURE)
    self.CurrentScale = 1
    self.TargetScale = 1
    self.Bubble:SetSize(self.IconWidth, self.IconHeight)
end

function WheelSlot:SetToken(token)
    self:ResetSelection()
    local emote = Addon.Core.Emotes:Get(token)
    self.Token = emote and emote.token
    self.Icon:SetTexture(emote and emote.bubble)
    self.Frame:SetShown(emote ~= nil)
end

function WheelSlot:GetToken()
    return self.Token
end

function WheelSlot:IsOccupied()
    return self.Token ~= nil
end
