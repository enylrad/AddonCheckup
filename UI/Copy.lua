--[[----------------------------------------------------------------------------
    AddonCheckup - Copy
    A text to paste somewhere else. An addon cannot write in the clipboard, so
    the text is shown selected, over the list, for the player to copy it.
------------------------------------------------------------------------------]]

local _, ns = ...
local Format, L, Pieces, Report, Theme = ns.Format, ns.L, ns.Pieces, ns.Report, ns.Theme

local MARGIN = 14
local SCROLL_BAR_ROOM = 18

local Copy = {
    SEPARATOR = " · ",
}
ns.Copy = Copy

local boxes = {} -- { [what it is over] = the box }

--- The list of the login as a text.
--- @param title string how long the game was frozen
--- @param addons table[] the ones of the list, in its order
--- @param sum string what they add up to
--- @return string
function Copy:DescribeLogin(title, addons, sum)
    local separator = self.SEPARATOR
    local columns = { L.COLUMN_FREEZE, L.COLUMN_LOAD, L.COLUMN_MEMORY, L.COLUMN_SCORE, L.COLUMN_NAME }
    local lines = { "AddonCheckup" .. separator .. title, sum, "", table.concat(columns, separator) }
    for _, addon in ipairs(addons) do
        lines[#lines + 1] = table.concat({
            Format:Seconds(addon.freeze, 2),
            Format:Seconds(addon.load, 2),
            Format:Megabytes(addon.memory),
            addon.score,
            Report:GetTitle(addon.name),
        }, separator)
    end
    return table.concat(lines, "\n")
end

local function Create(parent)
    local box = CreateFrame("Frame", nil, parent)
    box:SetAllPoints()
    box:SetFrameStrata("DIALOG")
    box:EnableMouse(true) -- or the list below would hear the mouse
    local back = box:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    back:SetColorTexture(unpack(Theme.COPY_BACK))

    local help = Pieces:AddText(box, Theme.HEADER_FONT, "LEFT")
    help:SetPoint("TOPLEFT", MARGIN, -MARGIN)
    help:SetText(L.COPY_HELP)
    local close = Pieces:AddButton(box, L.COPY_CLOSE, function()
        Copy:Hide()
    end)
    close:SetPoint("BOTTOMRIGHT", -MARGIN, MARGIN)

    box.scroll = CreateFrame("ScrollFrame", nil, box, Theme.TEXT_BOX)
    box.scroll:SetPoint("TOPLEFT", help, "BOTTOMLEFT", 0, -MARGIN)
    box.scroll:SetPoint("BOTTOMRIGHT", close, "TOPRIGHT", 0, MARGIN)
    box.scroll.CharCount:Hide()
    boxes[parent] = box
    return box
end

--- Shows the text over `parent`, already selected.
function Copy:Show(parent, text)
    local box = boxes[parent] or Create(parent)
    box:Show()
    local editBox = box.scroll.EditBox
    editBox:SetWidth(box.scroll:GetWidth() - SCROLL_BAR_ROOM)
    editBox:SetText(text)
    editBox:SetFocus()
    editBox:HighlightText()
end

function Copy:Hide()
    for _, box in pairs(boxes) do
        box:Hide()
    end
end
