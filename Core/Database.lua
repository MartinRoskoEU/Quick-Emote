local AddonName, Addon = ...

local Database = {}
Addon.Core.Database = Database

Database.EmoteLayout = {
    GLOBAL = "global",
    PER_CHARACTER = "perCharacter",
}

Database.WheelScale = {
    MIN = -25,
    MAX = 25,
    STEP = 1,
    DEFAULT = 0,
    BASE = 0.70,
}

local function NormalizeWheelScaleOffset(value)
    local range = Database.WheelScale

    if type(value) ~= "number" or value ~= value then
        return range.DEFAULT
    end

    return math.floor(math.max(range.MIN, math.min(range.MAX, value)) + 0.5)
end

function Database:Initialize()
    local db = QuickEmoteDB

    if type(db) ~= "table" then
        db = {}
        QuickEmoteDB = db
    end

    if type(db.slots) ~= "table" then
        db.slots = {}
    end

    if type(QuickEmoteCharacterDB) ~= "table" then
        QuickEmoteCharacterDB = {}
    end

    if type(QuickEmoteCharacterDB.slots) ~= "table" then
        QuickEmoteCharacterDB.slots = {}
    end

    db.wheelScaleOffset = NormalizeWheelScaleOffset(db.wheelScaleOffset)

    Addon.DB = db
end

function Database:GetEmoteLayout()
    if Addon.DB.emoteLayout == self.EmoteLayout.PER_CHARACTER then
        return self.EmoteLayout.PER_CHARACTER
    end

    return self.EmoteLayout.GLOBAL
end

function Database:SetEmoteLayout(layout)
    Addon.DB.emoteLayout = layout
end

function Database:GetActiveSlots()
    if self:GetEmoteLayout() == self.EmoteLayout.PER_CHARACTER then
        return QuickEmoteCharacterDB.slots
    end

    return Addon.DB.slots
end

function Database:GetWheelScaleOffset()
    return Addon.DB.wheelScaleOffset
end

function Database:SetWheelScaleOffset(value)
    Addon.DB.wheelScaleOffset = NormalizeWheelScaleOffset(value)
end

function Database:GetWheelScale()
    return self.WheelScale.BASE + self:GetWheelScaleOffset() / 100
end
