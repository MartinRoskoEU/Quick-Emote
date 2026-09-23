local AddonName, Addon = ...

local SettingsModule = {}
Addon.UI.Settings = SettingsModule

local SlotSelector = Addon.UI.Components.SlotSelector

function SettingsModule:CreateContent()
    local frame = self.Frame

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

    local slotsHeader = CreateFrame(
        "Frame",
        nil,
        frame,
        "SettingsListSectionHeaderTemplate"
    )

    slotsHeader:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        0,
        -60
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

    local previous

    for slotIndex = 1, 8 do
        local selector = SlotSelector:New(
            frame,
            slotIndex
        )

        if previous then
            selector.Frame:SetPoint(
                "TOPLEFT",
                previous.Frame,
                "BOTTOMLEFT",
                0,
                -4
            )
        else
            selector.Frame:SetPoint(
                "TOPLEFT",
                slotsHeader,
                "BOTTOMLEFT",
                37,
                -8
            )
        end

        self.SlotSelectors[slotIndex] = selector
        previous = selector
    end

    self.Title = title
    self.SlotsHeader = slotsHeader
end

function SettingsModule:Initialize()
    if self.Category then
        return
    end

    local frame = CreateFrame("Frame")
    frame.name = "Quick Emote"

    self.Frame = frame

    self:CreateContent()

    local category = Settings.RegisterCanvasLayoutCategory(
        frame,
        "Quick Emote"
    )

    Settings.RegisterAddOnCategory(category)

    self.Category = category
end