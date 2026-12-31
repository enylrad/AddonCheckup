--[[----------------------------------------------------------------------------
    AddonCheckup - Findings
    What happened in a place, in words: one line for each thing worth telling.
------------------------------------------------------------------------------]]

local _, ns = ...
local Format, L, Pieces, Report, Theme = ns.Format, ns.L, ns.Pieces, ns.Report, ns.Theme

local MARGIN = 10
local ROW_HEIGHT = 33 -- the six that there can be fit without scrolling
local TITLE_TOP, HELP_TOP = 4, 18 -- from the top of the row
local DOT_SIZE, DOT_GAP = 8, 10
local LINK_ROOM = 70

local Findings = {}
ns.Findings = Findings

local frame, empty, onSee
local rows = {}

--- How many of the freezes. When there were too many, only the longest are kept, and it says so.
local function DescribeFreezes(finding, view)
    if view.isLeast or view.freezeCount > finding.total then
        return L.FREEZES_LONGEST:format(finding.count, finding.total)
    end
    return finding.total == 1 and L.FREEZES_ONLY or L.FREEZES_OF:format(finding.count, finding.total)
end

--- By the kind of the finding: see PlaceReport:GetFindings.
local DESCRIBE = {}

function DESCRIBE.BLAMED(finding, view)
    local help = L.FOUND_BLAMED_HELP:format(Format:Seconds(finding.worst, 2))
    if view.moment == ns.PlaceReport.WHOLE then
        local where = L.FOUND_SOME_COMBAT:format(finding.inCombat)
        if finding.inCombat == 0 then
            where = L.FOUND_NO_COMBAT
        elseif finding.inCombat == finding.count then
            where = L.FOUND_ALL_COMBAT
        end
        help = help .. " " .. where
    end
    return L.FOUND_BLAMED:format(Report:GetTitle(finding.name), DescribeFreezes(finding, view)), help
end

function DESCRIBE.GAME(finding, view)
    return L.FOUND_GAME:format(DescribeFreezes(finding, view)), L.FOUND_GAME_HELP
end

function DESCRIBE.RATE(finding)
    return L.FOUND_RATE:format(Format:Whole(finding.lowRate)), L.FOUND_RATE_HELP:format(Format:Whole(finding.rate))
end

function DESCRIBE.SHARE(finding)
    local name = Report:GetTitle(finding.name)
    local cost, overall = Format:Milliseconds(finding.cost, 2), Format:Milliseconds(finding.overall, 2)
    return L.FOUND_SHARE:format(Format:Percent(finding.share)), L.FOUND_SHARE_HELP:format(name, cost, overall)
end

function DESCRIBE.GROWTH(finding)
    local name = Report:GetTitle(finding.name)
    return L.FOUND_GROWTH:format(name, Format:Megabytes(finding.growth)), L.FOUND_GROWTH_HELP
end

function DESCRIBE.LATENCY(finding)
    local title = finding.grade == "GOOD" and L.FOUND_LATENCY or L.FOUND_LATENCY_SLOW
    local worst = Format:Milliseconds(finding.worst, 0)
    return title:format(Format:Milliseconds(finding.average, 0)), L.FOUND_LATENCY_HELP:format(worst)
end

--- @return string title
--- @return string help
function Findings:Describe(finding, view)
    return DESCRIBE[finding.kind](finding, view)
end

local function CreateRow(position)
    local row = CreateFrame("Frame", nil, frame)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", 0, -(position - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", 0, -(position - 1) * ROW_HEIGHT)
    if position % 2 == 0 then
        Pieces:AddColor(row, "BACKGROUND", Theme.STRIPE):SetAllPoints()
    end
    row.dot = row:CreateTexture(nil, "ARTWORK")
    row.dot:SetSize(DOT_SIZE, DOT_SIZE)
    row.dot:SetPoint("LEFT", MARGIN, 0)
    local left = MARGIN + DOT_SIZE + DOT_GAP
    row.title = Pieces:AddText(row, Theme.TEXT_FONT, "LEFT")
    row.title:SetPoint("TOPLEFT", left, -TITLE_TOP)
    row.title:SetPoint("RIGHT", -LINK_ROOM, 0)
    row.help = Pieces:AddText(row, Theme.FAINT_FONT, "LEFT")
    row.help:SetPoint("TOPLEFT", left, -HELP_TOP)
    row.help:SetPoint("RIGHT", -LINK_ROOM, 0)
    row.see = Pieces:AddLink(row, Theme.HEADER_FONT, function()
        onSee(row.finding)
    end)
    row.see:SetPoint("RIGHT", -MARGIN, 0)
    Pieces:SetLinkText(row.see, L.FOUND_SEE)
    rows[position] = row
    return row
end

--- @param findings table[] of PlaceReport:GetFindings
--- @param canSee function called with a finding: whether there is something more to see of it
function Findings:Show(findings, view, canSee)
    for i, finding in ipairs(findings) do
        local row = rows[i] or CreateRow(i)
        local title, help = self:Describe(finding, view)
        row.finding = finding
        row.dot:SetColorTexture(unpack(Theme.GRADES[finding.grade]))
        row.title:SetText(title)
        row.help:SetText(help)
        row.see:SetShown(canSee(finding))
        row:Show()
    end
    for i = #findings + 1, #rows do
        rows[i]:Hide()
    end
    empty:SetShown(#findings == 0)
    frame:Show()
end

function Findings:Hide()
    frame:Hide()
end

--- Creates them inside `parent`, which they fill.
--- @param onSeen function called with the finding that the player wants to see more of
function Findings:Create(parent, onSeen)
    onSee = onSeen
    frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    empty = Pieces:AddText(frame, Theme.TEXT_FONT, "CENTER")
    empty:SetPoint("CENTER")
    empty:SetText(L.FOUND_NOTHING)
end
