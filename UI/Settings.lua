local AddonName, Addon = ...

local SettingsModule = {}
Addon.UI.Settings = SettingsModule

local SlotSelector = Addon.UI.Components.SlotSelector
local WHEEL_BINDING = "QUICKEMOTE_OPEN"

function SettingsModule:CreateScrollContainer()
    local scroll = CreateFrame("ScrollFrame", nil, self.Frame)
    scroll:SetPoint("TOPLEFT", self.Frame, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", self.Frame, "BOTTOMRIGHT", -32, 14)
    scroll:EnableMouseWheel(true)

    local scrollBar = CreateFrame("EventFrame", nil, self.Frame, "MinimalScrollBar")
    scrollBar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 8, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 8, 0)
    scrollBar:SetHideIfUnscrollable(true)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    content:SetPoint("TOPLEFT")
    scroll:SetScrollChild(content)

    self.ScrollFrame = scroll
    self.ScrollBar = scrollBar
    self.Content = content

    local syncingScrollBar = false
    scroll:SetScript("OnVerticalScroll", function(_, offset)
        if not syncingScrollBar then
            local range = scroll:GetVerticalScrollRange()
            syncingScrollBar = true
            scrollBar:SetScrollPercentage(range > 0 and offset / range or 0,
                ScrollBoxConstants.NoScrollInterpolation)
            syncingScrollBar = false
        end
    end)
    scrollBar:RegisterCallback("OnScroll", function(_, percentage)
        if not syncingScrollBar then
            scroll:SetVerticalScroll(percentage * scroll:GetVerticalScrollRange())
        end
    end, self)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        if not KeybindListener:OnForwardMouseWheel(delta) then
            scrollBar:ScrollStepInDirection(-delta)
        end
    end)
    scroll:SetScript("OnSizeChanged", function() self:UpdateScrollLayout() end)
end

function SettingsModule:UpdateScrollLayout()
    local scroll, content = self.ScrollFrame, self.Content
    content:SetWidth(math.max(1, scroll:GetWidth()))

    if not self.WheelScaleDescription then
        return
    end

    self.WheelScaleDescription:SetWidth(math.max(1, math.min(620, content:GetWidth() - 58)))
    local top, bottom = content:GetTop(), self.WheelScaleDescription:GetBottom()
    if top and bottom then
        content:SetHeight(math.max(1, top - bottom + 24))
    end

    scroll:UpdateScrollChildRect()
    local range = math.max(0, scroll:GetVerticalScrollRange())
    self.ScrollBar:SetVisibleExtentPercentage(math.min(1, scroll:GetHeight() / content:GetHeight()))
    self.ScrollBar:SetPanExtentPercentage(range > 0 and math.min(1, 36 / range) or 0)
    scroll:SetVerticalScroll(math.min(scroll:GetVerticalScroll(), range))
    self.ScrollBar:SetScrollPercentage(range > 0 and scroll:GetVerticalScroll() / range or 0,
        ScrollBoxConstants.NoScrollInterpolation)
end

function SettingsModule:CreateBindingsSection()
    local header = CreateFrame("Frame", nil, self.Content, "SettingsListSectionHeaderTemplate")
    header:SetPoint("TOPLEFT", self.Content, "TOPLEFT", 0, -60)
    header:SetPoint("RIGHT", self.Content, "RIGHT", 0, 0)
    header.Title:SetText("Bindings")

    local row = CreateFrame("Frame", nil, self.Content, "KeyBindingFrameBindingTemplate")
    row:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -8)
    row:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -8)

    -- Canvas categories hide SettingsList, so use the visible panel input blocker.
    row.ReparentBindingsToInputBlocker = function(bindingRow)
        KeyBindingFrameBindingTemplateMixin.ReparentBindingsToInputBlocker(
            bindingRow, SettingsPanel.InputBlocker)
    end

    self.BindingsHeader = header
    self.BindingRow = row
end

function SettingsModule:InitializeBindingRow()
    local bindingIndex = C_KeyBindings.GetBindingIndex(WHEEL_BINDING)
    self.BindingRow:Init(CreateKeybindingEntryInitializer(bindingIndex))
end

function SettingsModule:ReleaseBindingRow()
    local row = self.BindingRow
    if row.initializer.selectedIndex then
        KeybindListener:StopListening()
    end
    row:Release()
    row.highlightHandle:Unregister()
    row.highlightHandle = nil
end

function SettingsModule:ShowWheelScalePreview()
    if self.Frame:IsShown() then
        Addon.UI.Wheel:ShowPreview(SettingsPanel)
    end
end

function SettingsModule:HideWheelScalePreview()
    Addon.UI.Wheel:HidePreview()
end

function SettingsModule:RefreshWheelScale()
    self.SyncingWheelScale = true
    self.WheelScaleSlider:SetValue(Addon.Core.Database:GetWheelScaleOffset())
    self.SyncingWheelScale = false
end

function SettingsModule:CreateWheelScaleSection(anchor)
    local frame = self.Content
    local database = Addon.Core.Database
    local range = database.WheelScale

    local header = CreateFrame("Frame", nil, frame, "SettingsListSectionHeaderTemplate")
    header:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", -37, -24)
    header:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    header.Title:SetText("Appearance")

    local label = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 37, -18)
    label:SetText("Wheel Scale")

    local control = CreateFrame("Frame", nil, frame, "MinimalSliderWithSteppersTemplate")
    control:SetWidth(250)
    control:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -8)
    control:Init(database:GetWheelScaleOffset(), range.MIN, range.MAX,
        (range.MAX - range.MIN) / range.STEP, {
            [control.Label.Right] = function(value)
                value = math.floor(value + 0.5)
                return string.format(value > 0 and "+%d" or "%d", value)
            end,
            [control.Label.Min] = function() return string.format("%d", range.MIN) end,
            [control.Label.Max] = function() return string.format("+%d", range.MAX) end,
        })
    control:RegisterCallback(control.Event.OnValueChanged, function(_, value)
        if not self.SyncingWheelScale then
            database:SetWheelScaleOffset(value)
            Addon.UI.Wheel:SetScale(database:GetWheelScale())
            self:RefreshWheelScale()
            self:ShowWheelScalePreview()
        end
    end, self)

    local description = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    description:SetPoint("TOPLEFT", control, "BOTTOMLEFT", 21, -18)
    description:SetWidth(620)
    description:SetJustifyH("LEFT")
    description:SetWordWrap(true)
    description:SetText("Adjusts the wheel size relative to the default. 0 uses the default size.")

    self.AppearanceHeader = header
    self.WheelScaleLabel = label
    self.WheelScaleSlider = control
    self.WheelScaleDescription = description
end

function SettingsModule:CreateEmoteLayoutRow(anchor)
    local database = Addon.Core.Database
    local layouts = database.EmoteLayout
    local row = CreateFrame("Frame", nil, self.Content)
    row:SetSize(700, 32)
    row:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 37, -8)

    local label = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    label:SetPoint("LEFT", row, "LEFT", 0, 0)
    label:SetText("Emote Layout")

    local control = CreateFrame("Frame", nil, row, "SettingsDropdownWithButtonsTemplate")
    control:SetPoint("LEFT", row, "LEFT", 290, 0)
    control.Dropdown:SetWidth(220)
    control.Label:Hide()

    local function IsSelected(layout)
        return database:GetEmoteLayout() == layout
    end

    local function SelectLayout(layout)
        if IsSelected(layout) then
            return
        end

        database:SetEmoteLayout(layout)
        for _, selector in ipairs(self.SlotSelectors) do
            selector:Refresh()
        end
        self:ShowWheelScalePreview()
    end

    control.Dropdown:SetupMenu(function(_, rootDescription)
        rootDescription:CreateRadio("Global", IsSelected, SelectLayout, layouts.GLOBAL)
        rootDescription:CreateRadio("Per Character", IsSelected, SelectLayout, layouts.PER_CHARACTER)
    end)

    return row
end

function SettingsModule:CreateContent()
    local frame = self.Content

    local title = frame:CreateFontString(
        nil,
        "ARTWORK",
        "GameFontHighlightHuge"
    )

    title:SetPoint("TOPLEFT", 7, -22)
    title:SetText("Quick Emote")

    local divider = frame:CreateTexture(nil, "ARTWORK")
    divider:SetAtlas("Options_HorizontalDivider", true)
    divider:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        7,
        -50
    )

    self:CreateBindingsSection()

    local slotsHeader = CreateFrame(
        "Frame",
        nil,
        frame,
        "SettingsListSectionHeaderTemplate"
    )

    slotsHeader:SetPoint(
        "TOPLEFT",
        self.BindingRow,
        "BOTTOMLEFT",
        0,
        -24
    )

    slotsHeader:SetPoint(
        "RIGHT",
        frame,
        "RIGHT",
        0,
        0
    )

    slotsHeader.Title:SetText("Slots")

    self.SlotSelectors = {}

    local previous = self:CreateEmoteLayoutRow(slotsHeader)

    for slotIndex = 1, 8 do
        local selector = SlotSelector:New(
            frame,
            slotIndex,
            function() self:ShowWheelScalePreview() end
        )

        selector.Frame:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -4)

        self.SlotSelectors[slotIndex] = selector
        previous = selector.Frame
    end

    self.Title = title
    self.SlotsHeader = slotsHeader
    self:CreateWheelScaleSection(previous)
end

function SettingsModule:Initialize()
    if self.Category then
        return
    end

    local frame = CreateFrame("Frame")
    frame.name = "Quick Emote"
    frame:Hide()

    self.Frame = frame

    self:CreateScrollContainer()
    self:CreateContent()

    frame:SetScript("OnShow", function()
        self:InitializeBindingRow()
        self:UpdateScrollLayout()
        self:RefreshWheelScale()
        self:ShowWheelScalePreview()
    end)
    frame:SetScript("OnHide", function()
        self:ReleaseBindingRow()
        self:HideWheelScalePreview()
    end)

    local category = Settings.RegisterCanvasLayoutCategory(
        frame,
        "Quick Emote"
    )

    Settings.RegisterAddOnCategory(category)

    self.Category = category
end
