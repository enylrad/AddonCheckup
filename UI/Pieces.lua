--[[----------------------------------------------------------------------------
    AddonCheckup - Pieces
    The small pieces that several parts of the window are made of.
------------------------------------------------------------------------------]]

local _, ns = ...
local Theme = ns.Theme

local BUTTON_HEIGHT = 20
local BUTTON_PADDING = 24 -- of a button, for its text

local Pieces = {
    BUTTON_HEIGHT = BUTTON_HEIGHT,
}
ns.Pieces = Pieces

--- A text of one line.
function Pieces:AddText(parent, font, align)
    local text = parent:CreateFontString(nil, "ARTWORK", font)
    text:SetJustifyH(align)
    text:SetWordWrap(false)
    return text
end

--- A button as wide as its text.
function Pieces:AddButton(parent, text, onClick)
    local button = CreateFrame("Button", nil, parent, Theme.BUTTON)
    button:SetScript("OnClick", onClick)
    self:SetButtonText(button, text)
    return button
end

function Pieces:SetButtonText(button, text)
    button:SetText(text)
    button:SetSize(button:GetTextWidth() + BUTTON_PADDING, BUTTON_HEIGHT)
end
