local AddonName, Addon = ...

local Wheel = {}
Addon.UI.Wheel = Wheel

local WheelSlot = Addon.UI.Components.WheelSlot

local WHEEL_SIZE = 375

local SLOT_COUNT = 8
local SLOT_ANGLE = 360 / SLOT_COUNT

-- Base radius before the directional offsets below.
local SLOT_RADIUS = 260
local SLOT_OFFSETS = {
    { 0, -0.06 }, -- North
    { 0.08, 0 }, -- Northeast
    { 0.06, 0 }, -- East
    { 0.08, 0 }, -- Southeast
    { 0, 0.06 }, -- South
    { -0.08, 0 }, -- Southwest
    { -0.06, 0 }, -- West
    { -0.08, 0 }, -- Northwest
}

local function GetSlotPosition(index, width, height)
    -- Slot 1 is north; the remaining slots continue clockwise.
    local radians = math.rad(90 - ((index - 1) * SLOT_ANGLE))
    local offset = SLOT_OFFSETS[index]
    return SLOT_RADIUS * math.cos(radians) + offset[1] * width,
        SLOT_RADIUS * math.sin(radians) + offset[2] * height
end

-- Radius of the central selection dead zone before effective UI scaling.
local SELECTION_DEAD_ZONE = 110

local BACKGROUND_TEXTURE = "Interface\\AddOns\\QuickEmote\\Assets\\background.png"
local BASE_TEXTURE = "Interface\\AddOns\\QuickEmote\\Assets\\base.png"
local DEFAULT_EMBLEM_TEXTURE = "Interface\\AddOns\\QuickEmote\\Assets\\Emblems\\emblem_default.png"

local INTRO_DURATION = 0.20
local OUTRO_DURATION = 0.13

function Wheel:CreateSlots()
    self.Slots = {}

    for index = 1, SLOT_COUNT do
        self.Slots[index] = WheelSlot:New(self.Frame)
    end
end

function Wheel:RefreshSlots()
    if not self.Slots then
        return
    end

    local assignments = Addon.Core.Database:GetActiveSlots()
    for index = 1, SLOT_COUNT do
        local slot = self.Slots[index]
        slot:SetToken(assignments[index])

        if slot:IsOccupied() then
            local x, y = GetSlotPosition(index, slot.IconWidth, slot.IconHeight)

            slot:SetPoint(
                "CENTER",
                self.Frame,
                "CENTER",
                x,
                y
            )

            if self.SelectionActive and self.SelectedSlotIndex == index then
                slot:SetSelected(true)
            end
        end
    end
end

function Wheel:SetSelectedSlot(index)
    if self.SelectedSlotIndex == index then
        return
    end

    if self.SelectedSlotIndex then
        self.Slots[self.SelectedSlotIndex]:SetSelected(false)
    end

    self.SelectedSlotIndex = index

    if not index then
        return
    end

    local slot = self.Slots[index]

    if slot and slot:IsOccupied() then
        slot:SetSelected(true)
        PlaySound(SOUNDKIT.GAMEPAD_RADIAL_MENU_HIGHLIGHT)
    end
end

function Wheel:UpdateSelection()
    if not self.SelectionActive then
        return
    end

    local cursorX, cursorY = GetCursorPosition()

    local deltaX = cursorX - self.OriginCursorX
    local deltaY = cursorY - self.OriginCursorY

    local effectiveScale = self.Frame:GetEffectiveScale()
    local deadZone = SELECTION_DEAD_ZONE * effectiveScale

    local distanceSquared =
        (deltaX * deltaX) +
        (deltaY * deltaY)

    if distanceSquared <= deadZone * deadZone then
        self:SetSelectedSlot(nil)
        return
    end

    local degrees = math.deg(math.atan2(deltaY, deltaX))

    if degrees < 0 then
        degrees = degrees + 360
    end

    local clockwiseFromTop = (90 - degrees) % 360

    local index =
        math.floor(
            (clockwiseFromTop + (SLOT_ANGLE / 2))
            / SLOT_ANGLE
        ) % SLOT_COUNT + 1

    self:SetSelectedSlot(index)
end

function Wheel:Create()
    if self.Frame then
        return
    end

    local frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(WHEEL_SIZE, WHEEL_SIZE)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:Hide()

    -- The padded 700px base has a central ring sized for the 190px background.
    local background = frame:CreateTexture(nil, "BACKGROUND", nil, 0)
    background:SetSize(190, 190)
    background:SetPoint("CENTER", frame, "CENTER")
    background:SetTexture(BACKGROUND_TEXTURE)

    local emblem = frame:CreateTexture(nil, "ARTWORK", nil, 0)
    emblem:SetSize(220, 147)
    emblem:SetPoint("CENTER", frame, "CENTER")
    emblem:SetTexture(DEFAULT_EMBLEM_TEXTURE)

    local base = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    base:SetSize(700, 700)
    base:SetPoint("CENTER", frame, "CENTER")
    base:SetTexture(BASE_TEXTURE)

    self.Frame = frame
    self.Background = background
    self.Base = base

    self:CreateSlots()

    local intro = frame:CreateAnimationGroup()
    intro:SetToFinalAlpha(true)

    local introAlpha = intro:CreateAnimation("Alpha")
    introAlpha:SetFromAlpha(0)
    introAlpha:SetToAlpha(1)
    introAlpha:SetDuration(INTRO_DURATION)
    introAlpha:SetOrder(1)

    local outro = frame:CreateAnimationGroup()
    outro:SetToFinalAlpha(true)

    local outroAlpha = outro:CreateAnimation("Alpha")
    outroAlpha:SetFromAlpha(1)
    outroAlpha:SetToAlpha(0)
    outroAlpha:SetDuration(OUTRO_DURATION)
    outroAlpha:SetOrder(1)

    outro:SetScript("OnFinished", function()
        if self.PreviewAnchor then
            self:ShowPreview(self.PreviewAnchor)
        else
            frame:Hide()
            frame:SetAlpha(1)
        end
    end)

    frame:SetScript("OnUpdate", function()
        Wheel:UpdateSelection()
    end)

    self.IntroAnim = intro
    self.OutroAnim = outro

    self:SetScale(self:GetScale())
end

function Wheel:SetScale(scale)
    self.Scale = scale

    if self.Frame then
        self.Frame:SetScale(scale)

        if self.Frame:IsShown() then
            if self.PreviewShown then
                self:PositionPreview()
            else
                self:PositionAtOrigin()
            end
        end
    end
end

function Wheel:GetScale()
    return self.Scale or Addon.Core.Database:GetWheelScale()
end

function Wheel:PositionAtOrigin()
    local scale = self.Frame:GetEffectiveScale()

    self.Frame:ClearAllPoints()
    self.Frame:SetPoint(
        "CENTER",
        UIParent,
        "BOTTOMLEFT",
        self.OriginCursorX / scale,
        self.OriginCursorY / scale
    )
end

function Wheel:PositionPreview()
    local parentScale = UIParent:GetEffectiveScale()
    local relativeScale = self.Frame:GetEffectiveScale() / parentScale
    local anchorScale = self.PreviewAnchor:GetEffectiveScale() / parentScale
    local screenWidth, screenHeight = UIParent:GetSize()
    local halfWidth, halfHeight = self.Base:GetSize()
    halfWidth = halfWidth / 2
    halfHeight = halfHeight / 2

    -- Include assigned bubbles when keeping the full-size preview on screen.
    for index, slot in ipairs(self.Slots) do
        if slot:IsOccupied() then
            local width, height = slot.IconWidth, slot.IconHeight
            local x, y = GetSlotPosition(index, width, height)
            halfWidth = math.max(halfWidth, math.abs(x) + width / 2)
            halfHeight = math.max(halfHeight, math.abs(y) + height / 2)
        end
    end

    halfWidth = halfWidth * relativeScale
    halfHeight = halfHeight * relativeScale

    local right = self.PreviewAnchor:GetRight() * anchorScale
    local _, centerY = self.PreviewAnchor:GetCenter()
    local x = (right + screenWidth) / 2
    local y = centerY * anchorScale
    local padding = 16
    x = math.max(halfWidth + padding, math.min(x, screenWidth - halfWidth - padding))
    y = math.max(halfHeight + padding, math.min(y, screenHeight - halfHeight - padding))

    self.Frame:ClearAllPoints()
    self.Frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / relativeScale, y / relativeScale)
end

function Wheel:ShowPreview(anchor)
    self.PreviewAnchor = anchor
    if self.SelectionActive then
        self:RefreshSlots()
        return
    end

    self:Create()
    self.IntroAnim:Stop()
    self.OutroAnim:Stop()
    self:RefreshSlots()
    self.SelectionActive = false
    self.SelectedSlotIndex = nil
    self.PreviewShown = true
    self.Frame:SetFrameStrata("DIALOG")
    self.Frame:SetAlpha(1)
    self:PositionPreview()
    self.Frame:Show()
end

function Wheel:HidePreview()
    self.PreviewAnchor = nil
    if not self.PreviewShown then
        return
    end

    self.PreviewShown = false
    self.Frame:Hide()
    self.Frame:SetFrameStrata("HIGH")
end

function Wheel:Open()
    self:Create()

    self.OutroAnim:Stop()
    self.IntroAnim:Stop()

    self.SelectedSlotIndex = nil
    self:RefreshSlots()

    local cursorX, cursorY = GetCursorPosition()

    self.OriginCursorX = cursorX
    self.OriginCursorY = cursorY

    self:PositionAtOrigin()

    self.SelectionActive = true
    self.PreviewShown = false
    self.Frame:SetFrameStrata("HIGH")

    self.Frame:SetAlpha(1)
    self.Frame:Show()

    self.IntroAnim:Play()
end

function Wheel:PerformSelectedEmote()
    local index = self.SelectedSlotIndex

    if not index then
        return
    end

    local slot = self.Slots[index]

    if not slot or not slot:IsOccupied() then
        return
    end

    local token = slot:GetToken()

    if not token then
        return
    end

    C_ChatInfo.PerformEmote(token)
end

function Wheel:Close()
    if not self.SelectionActive then
        return
    end

    self.SelectionActive = false

    self:PerformSelectedEmote()

    self.IntroAnim:Stop()
    self.OutroAnim:Stop()

    for _, slot in ipairs(self.Slots) do
        slot:ResetSelection()
    end

    self:SetSelectedSlot(nil)

    self.Frame:SetAlpha(1)
    self.OutroAnim:Play()
end
