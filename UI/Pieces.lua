--[[----------------------------------------------------------------------------
    AddonCheckup - Pieces
    The small pieces that several parts of the window are made of.
------------------------------------------------------------------------------]]

local _, ns = ...
local L, Theme = ns.L, ns.Theme

local BUTTON_HEIGHT = 20
local BUTTON_PADDING = 24 -- of a button, for its text

local Pieces = {
    BUTTON_HEIGHT = BUTTON_HEIGHT,
    -- Of a list.
    HEADER_HEIGHT = 22,
    ROW_HEIGHT = 20,
    LIST_MARGIN = 6,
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

--- A button that is only a text, which lights up when the mouse is over it. SetLinkText writes it.
function Pieces:AddLink(parent, font, onClick)
    local link = CreateFrame("Button", nil, parent)
    link:SetNormalFontObject(font)
    link:SetHighlightFontObject(Theme.TEXT_FONT)
    link:SetScript("OnClick", onClick)
    return link
end

function Pieces:SetLinkText(link, text)
    link:SetText(text)
    link:SetSize(link:GetTextWidth(), BUTTON_HEIGHT)
end

function Pieces:AddColor(parent, layer, color)
    local texture = parent:CreateTexture(nil, layer)
    texture:SetColorTexture(unpack(color))
    return texture
end

--- Calls `place` with each column, and how far its sides are from the ones of a line.
--- @param columns table[] from left to right. The one without a width takes what the others leave
--- @param margin number at each side of the line
function Pieces:ForEachColumn(columns, margin, place)
    local right = margin
    for i = #columns, 1, -1 do
        local column = columns[i]
        if not column.width then
            break
        end
        place(column, nil, right)
        right = right + column.width
    end
    local left = margin
    for _, column in ipairs(columns) do
        if not column.width then
            place(column, left, right)
            break
        end
        place(column, left, nil)
        left = left + column.width
    end
end

local function ShowColumnHelp(header)
    GameTooltip:SetOwner(header, "ANCHOR_TOP")
    GameTooltip:SetText(L[header.title])
    local red, green, blue = unpack(Theme.TEXT)
    for _, key in ipairs(header.help) do
        GameTooltip:AddLine(L[key], red, green, blue, true)
    end
    GameTooltip:Show()
end

function Pieces:HideHelp()
    GameTooltip:Hide()
end

--- The title of a column, in its place, which tells what the column is when the mouse is over it.
--- @param column table { title, help, width, align }: the title and each line of the help are keys of the texts
function Pieces:AddHeader(parent, column, left, right)
    local header = CreateFrame("Button", nil, parent)
    header:SetHeight(self.HEADER_HEIGHT)
    self:PlaceInColumn(header, column, left, right)
    header.title, header.help = column.title, column.help
    header.label = self:AddText(header, Theme.HEADER_FONT, column.align)
    header.label:SetPoint(column.align)
    header.label:SetText(L[column.title])
    if column.help then
        header:SetScript("OnEnter", ShowColumnHelp)
        header:SetScript("OnLeave", self.HideHelp)
    end
    return header
end

--- Puts something in its column, across the whole height of the line.
function Pieces:PlaceInColumn(region, column, left, right)
    if left then
        region:SetPoint("LEFT", left, 0)
    end
    if right then
        region:SetPoint("RIGHT", -right, 0)
    end
    if column.width then
        region:SetWidth(column.width)
    end
end
