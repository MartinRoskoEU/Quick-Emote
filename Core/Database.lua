local AddonName, Addon = ...

local Database = {}
Addon.Core.Database = Database

function Database:Initialize()
    local db = QuickEmoteDB

    if type(db) ~= "table" then
        db = {}
        QuickEmoteDB = db
    end

    if type(db.slots) ~= "table" then
        db.slots = {}
    end

    Addon.DB = db
end