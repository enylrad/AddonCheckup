--[[----------------------------------------------------------------------------
    AddonCheckup - Pieces
    The small pieces that several parts of the window are made of.
------------------------------------------------------------------------------]]

local _, ns = ...
local L, Theme = ns.L, ns.Theme

local BUTTON_HEIGHT = 20
local BUTTON_PADDING = 24 -- of a button, for its text
local CHECK_SIZE, CHECK_LEFT = 24, 10

local Pieces = {
    BUTTON_HEIGHT = BUTTON_HEIGHT,
    -- Of a list.
    HEADER_HEIGHT = 22,
    ROW_HEIGHT = 20,
    LIST_MARGIN = 6,
    SCROLL_BAR_ROOM = 20,
    SEARCH_BORDER = 6, -- the box of the game draws its border out of itself, on the left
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

--- A box to search in a list, as high as a button. Its place from side to side is set by who asks for it.
--- @param onChange function called with what is written, each time that it changes
function Pieces:AddSearch(parent, instructions, onChange)
    local search = CreateFrame("EditBox", nil, parent, Theme.SEARCH_BOX)
    search:SetHeight(BUTTON_HEIGHT)
    search.Instructions:SetText(instructions)
    -- The box of the game has its own script, which hides the instructions.
    search:HookScript("OnTextChanged", function()
        onChange(search:GetText())
    end)
    return search
end

--- Lights up the button of what is seen, when there are several ways to see it.
function Pieces:SetChosen(button, isChosen)
    local font = isChosen and Theme.BUTTON_FONT or Theme.OTHER_BUTTON_FONT
    button:SetNormalFontObject(font)
    button:SetHighlightFontObject(font) -- a button that is lit up has this one
    if isChosen then
        button:LockHighlight()
    else
        button:UnlockHighlight()
    end
end

--- A box to check at the foot of a page, with its text.
--- @param footHeight number
--- @param onClick function called with whether it is checked
function Pieces:AddCheck(parent, text, footHeight, onClick)
    local check = CreateFrame("CheckButton", nil, parent, Theme.CHECK_BOX)
    check:SetSize(CHECK_SIZE, CHECK_SIZE)
    check:SetPoint("BOTTOMLEFT", CHECK_LEFT, (footHeight - CHECK_SIZE) / 2)
    check.Text:SetText(text)
    check:SetHitRectInsets(0, -check.Text:GetStringWidth(), 0, 0) -- its text can be clicked too
    check:SetScript("OnClick", function()
        onClick(check:GetChecked())
    end)
    return check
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

--- A header that orders the list when it is clicked, and turns the order around when it is clicked again. ShowOrder
--- shows its arrow.
--- @param order table { field, isReversed } of the list, which it changes
--- @param onChange function called when the order is another one
function Pieces:AddSortHeader(parent, column, left, right, order, onChange)
    local header = self:AddHeader(parent, column, left, right)
    local gap = self.LIST_MARGIN / 2
    header.field = column.field
    header.arrow = header:CreateTexture(nil, "ARTWORK")
    header.arrow:SetAtlas(Theme.SORT_ARROW, true)
    local side = column.align == "LEFT" and "RIGHT" or "LEFT"
    header.arrow:SetPoint(column.align, header.label, side, column.align == "LEFT" and gap or -gap, 0)
    header.arrow:Hide()
    header:SetScript("OnClick", function()
        order.isReversed = order.field == column.field and not order.isReversed
        order.field = column.field
        onChange()
    end)
    return header
end

--- Leaves only the arrow of the column that the list is ordered by, upside down if the order is turned around.
--- @param headers table[] the ones of AddSortHeader
--- @param order table { field, isReversed }
function Pieces:ShowOrder(headers, order)
    local top, bottom = 0, 1 -- of the picture
    if order.isReversed then
        top, bottom = bottom, top
    end
    for _, header in ipairs(headers) do
        header.arrow:SetShown(header.field == order.field)
        header.arrow:SetTexCoord(0, 1, top, bottom)
    end
end

--- A list that scrolls and fills `parent`, under the room of its headers.
--- @param view table of CreateScrollBoxListLinearView, which knows how to fill a line
--- @return table top the frame for the headers
--- @return table box the list, which takes its lines with SetDataProvider
function Pieces:AddScrollList(parent, view)
    local top = CreateFrame("Frame", nil, parent)
    top:SetPoint("TOPLEFT", self.LIST_MARGIN, 0)
    top:SetPoint("TOPRIGHT", -self.SCROLL_BAR_ROOM, 0)
    top:SetHeight(self.HEADER_HEIGHT)
    local box = CreateFrame("Frame", nil, parent, Theme.LIST)
    box:SetPoint("TOPLEFT", top, "BOTTOMLEFT")
    box:SetPoint("BOTTOMRIGHT", -self.SCROLL_BAR_ROOM, self.LIST_MARGIN)
    local bar = CreateFrame("EventFrame", nil, parent, Theme.SCROLL_BAR)
    bar:SetPoint("TOPLEFT", box, "TOPRIGHT", self.LIST_MARGIN, 0)
    bar:SetPoint("BOTTOMLEFT", box, "BOTTOMRIGHT", self.LIST_MARGIN, 0)
    ScrollUtil.InitScrollBoxListWithScrollBar(box, bar, view)
    return top, box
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
