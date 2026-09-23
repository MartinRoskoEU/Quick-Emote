local AddonName, Addon = ...

local Wheel = {}
Addon.UI.Wheel = Wheel

local WheelSlot = Addon.UI.Components.WheelSlot

local WHEEL_SIZE = 375
local DEFAULT_SCALE = 1.0

local SLOT_COUNT = 8
local SLOT_ANGLE = 360 / SLOT_COUNT

local SLOT_RADIUS = 130
local HIGHLIGHT_DISTANCE = 150

local SELECTION_DEAD_ZONE = 62

local BACKGROUND_ATLAS = "gamepad-radial-menu-wheelbg"
local FOCUS_ATLAS = "gamepad-radial-menu-selected"

local INTRO_DURATION = 0.20
local OUTRO_DURATION = 0.13

local ICON_ALPHA_NORMAL = 0.5
local ICON_ALPHA_SELECTED = 1.0

-- New icon tuning
local ICON_SIZE = 94
local ICON_DISTANCE = 32

function Wheel:CreateSlots()
    self.Slots = {}

    for index = 1, SLOT_COUNT do
        local slot = WheelSlot:New(self.Frame, index)

        -- Slot 1 = north, then clockwise.
        local degrees = 90 - ((index - 1) * SLOT_ANGLE)
        local radians = math.rad(degrees)

        local x = SLOT_RADIUS * math.cos(radians)
        local y = SLOT_RADIUS * math.sin(radians)

        slot:SetPoint(
            "CENTER",
            self.Background,
            "CENTER",
            x,
            y
        )

        -- Push icon outward from the center of the wheel.
        local iconX = ICON_DISTANCE * math.cos(radians)
        local iconY = ICON_DISTANCE * math.sin(radians)

        slot:SetIconSize(ICON_SIZE)
        slot:SetIconOffset(iconX, iconY)

        self.Slots[index] = slot
    end
end

function Wheel:RefreshSlots()
    if not self.Slots then
        return
    end

    for index = 1, SLOT_COUNT do
        local slot = self.Slots[index]
        local token = Addon.DB.slots[index]

        slot:SetToken(token)

        if slot:IsOccupied() then
            slot.Icon:SetAlpha(ICON_ALPHA_NORMAL)
        end
    end
end

function Wheel:SetSelectedSlot(index)
    if self.SelectedSlotIndex == index then
        return
    end

    if self.SelectedSlotIndex then
        local previousSlot = self.Slots[self.SelectedSlotIndex]

        if previousSlot and previousSlot:IsOccupied() then
            previousSlot.Icon:SetAlpha(ICON_ALPHA_NORMAL)
        end
    end

    self.SelectedSlotIndex = index

    if not index then
        self.Focus:Hide()
        return
    end

    local slot = self.Slots[index]

    if slot and slot:IsOccupied() then
        slot.Icon:SetAlpha(ICON_ALPHA_SELECTED)
    end

    local degrees = 90 - ((index - 1) * SLOT_ANGLE)
    local radians = math.rad(degrees)

    local x = HIGHLIGHT_DISTANCE * math.cos(radians)
    local y = HIGHLIGHT_DISTANCE * math.sin(radians)

    self.Focus:ClearAllPoints()
    self.Focus:SetPoint(
        "CENTER",
        self.Background,
        "CENTER",
        x,
        y
    )

    local rotation = math.rad(degrees - 270)

    self.Focus:SetRotation(rotation)
    self.Focus:Show()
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
            (clockwiseFromTop + (SLOT_ANGLE / 2)) / SLOT_ANGLE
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

    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("CENTER")
    background:SetAtlas(BACKGROUND_ATLAS, true)

    local focus = frame:CreateTexture(nil, "BORDER")
    focus:SetAtlas(FOCUS_ATLAS, true)
    focus:Hide()

    self.Frame = frame
    self.Background = background
    self.Focus = focus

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
        frame:Hide()
        frame:SetAlpha(1)
    end)

    frame:SetScript("OnUpdate", function()
        Wheel:UpdateSelection()
    end)

    self.IntroAnim = intro
    self.OutroAnim = outro

    self:SetScale(0.90)
end

function Wheel:SetScale(scale)
    self.Scale = scale

    if self.Frame then
        self.Frame:SetScale(scale)
    end
end

function Wheel:GetScale()
    return self.Scale or DEFAULT_SCALE
end

function Wheel:Open()
    self:Create()

    self.OutroAnim:Stop()
    self.IntroAnim:Stop()

    self:RefreshSlots()

    local cursorX, cursorY = GetCursorPosition()
    local scale = self.Frame:GetEffectiveScale()

    self.OriginCursorX = cursorX
    self.OriginCursorY = cursorY

    local positionX = cursorX / scale
    local positionY = cursorY / scale

    self.Frame:ClearAllPoints()
    self.Frame:SetPoint(
        "CENTER",
        UIParent,
        "BOTTOMLEFT",
        positionX,
        positionY
    )

    self.SelectedSlotIndex = nil
    self.SelectionActive = true

    self.Focus:Hide()

    self.Frame:SetAlpha(1)
    self.Frame:Show()

    self.IntroAnim:Play()
end

function Wheel:Close()
    if not self.Frame or not self.Frame:IsShown() then
        return
    end

    self.SelectionActive = false

    -- Perform the selected emote before clearing the selection.
    self:PerformSelectedEmote()

    self.IntroAnim:Stop()
    self.OutroAnim:Stop()

    self:SetSelectedSlot(nil)

    self.Frame:SetAlpha(1)
    self.OutroAnim:Play()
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