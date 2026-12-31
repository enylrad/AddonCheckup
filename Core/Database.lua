--[[----------------------------------------------------------------------------
    AddonCheckup - Database
    Owns the saved variable AddonCheckupDB, which is one for the whole account.

    Layout:
      AddonCheckupDB = {
          schema = <number>,    -- shape of the data, for a later version that changes it
          isWarningOn = <bool>, -- whether the window opens by itself
          isPlayMeasured = <bool>, -- whether it measures while the player plays
          answers = { [addon] = "SKIP" or "WARN" }, -- what the player said of each one that froze the game
          history = { [addon] = { <milliseconds>, ... } }, -- see History
          places = { <text>, ... }, -- where the character played, the last one first: see Log and PlaceText
      }
------------------------------------------------------------------------------]]

local ADDON_NAME, ns = ...

local SCHEMA = 1

local Database = {
    SKIP = "SKIP", -- the addon is not a reason to warn
    WARN = "WARN", -- it is, and it was already asked
}
ns.Database = Database

local db
local answers, history, places -- the ones of the player, or the ones of the example
local currentExample -- the place where the player of the example is, or nil

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(_, _, name)
    if name ~= ADDON_NAME then
        return
    end
    frame:UnregisterAllEvents()
    db = type(AddonCheckupDB) == "table" and AddonCheckupDB or {}
    db.schema = db.schema or SCHEMA
    db.isWarningOn = db.isWarningOn ~= false
    db.isPlayMeasured = db.isPlayMeasured ~= false
    db.answers = type(db.answers) == "table" and db.answers or {}
    db.history = type(db.history) == "table" and db.history or {}
    db.places = type(db.places) == "table" and db.places or {}
    AddonCheckupDB = db
    Database:UseSaved()
end)

--- Works with other answers, another history and other places, which are never saved, until UseSaved.
--- @param current string the place where the player is, as the ones of `examplePlaces`
function Database:UseExample(exampleAnswers, exampleHistory, examplePlaces, current)
    answers, history, places, currentExample = exampleAnswers, exampleHistory, examplePlaces, current
end

--- Goes back to the ones of the player.
function Database:UseSaved()
    answers, history, places, currentExample = db.answers, db.history, db.places, nil
end

--- @return string|nil place where the player of the example is, or nil if it is not the example
function Database:GetCurrentExample()
    return currentExample
end

--- @return boolean
function Database:IsWarningOn()
    return db.isWarningOn
end

--- @param isOn boolean
function Database:SetWarningOn(isOn)
    db.isWarningOn = isOn
end

--- @return boolean
function Database:IsPlayMeasured()
    return db.isPlayMeasured
end

--- @param isMeasured boolean
function Database:SetPlayMeasured(isMeasured)
    db.isPlayMeasured = isMeasured
end

--- @return table history what each addon froze the game in the last logins. What is written in it is saved
function Database:GetHistory()
    return history
end

--- @return string[] places the ones to show. What is written in it is saved
function Database:GetPlaces()
    return places
end

--- @return string[] places the ones of the player, also while the example is shown. What is written in it is saved
function Database:GetSavedPlaces()
    return db.places
end

--- @param name string of an addon
--- @return string|nil answer Database.SKIP, Database.WARN, or nil if the player has not said
function Database:GetAnswer(name)
    return answers[name]
end

--- @param name string of an addon
--- @param answer string Database.SKIP or Database.WARN
function Database:SetAnswer(name, answer)
    answers[name] = answer
end
