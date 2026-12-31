--[[----------------------------------------------------------------------------
    AddonCheckup - Copy
    The addons of the list as a text, to paste it somewhere else. An addon cannot
    write in the clipboard, so the text is shown selected, over the list, for the
    player to copy it.
------------------------------------------------------------------------------]]

local _, ns = ...
local Format, L, Pieces, Theme = ns.Format, ns.L, ns.Pieces, ns.Theme

local MARGIN = 14
local SCROLL_BAR_ROOM = 18
local SEPARATOR = " · "

local Copy = {}
ns.Copy = Copy

local box

--- @param title string how long the game was frozen
--- @param addons table[] the ones of the list, in its order
--- @param sum string what they add up to
--- @return string
local function BuildText(title, addons, sum)
    local columns = { L.COLUMN_FREEZE, L.COLUMN_LOAD, L.COLUMN_MEMORY, L.COLUMN_SCORE, L.COLUMN_NAME }
    local lines = { "AddonCheckup" .. SEPARATOR .. title, sum, "", table.concat(columns, SEPARATOR) }
    for _, addon in ipairs(addons) do
        lines[#lines + 1] = table.concat({
            Format:Seconds(addon.freeze, 2),
            Format:Seconds(addon.load, 2),
            Format:Megabytes(addon.memory),
            addon.score,
            addon.name,
        }, SEPARATOR)
    end
    return table.concat(lines, "\n")
end

local function Create(parent)
    box = CreateFrame("Frame", nil, parent)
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
end

--- Shows the text over `parent`, already selected.
function Copy:Show(parent, title, addons, sum)
    if not box then
        Create(parent)
    end
    box:Show()
    local editBox = box.scroll.EditBox
    editBox:SetWidth(box.scroll:GetWidth() - SCROLL_BAR_ROOM)
    editBox:SetText(BuildText(title, addons, sum))
    editBox:SetFocus()
    editBox:HighlightText()
end

function Copy:Hide()
    if box then
        box:Hide()
    end
end
