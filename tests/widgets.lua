--[[----------------------------------------------------------------------------
    The interface of the game, made up: widgets that draw nothing, and keep what
    a player would read or could touch.

    A method that is not here is an error, as in the game. When UI/ starts using
    another one, it is added after reading in the source of the client that it
    exists. How anything looks is only seen in the game.
------------------------------------------------------------------------------]]

local LETTER_WIDTH = 6
local LIST_WIDTH = 500

local screen = {}
local widgets = {} -- in the order they were created
local methods = {}
local metatable = {
    __index = function(_, name)
        -- The addon starts its own fields in lower case, and asks if they are there.
        if type(name) == "string" and name:match("^%u") then
            return methods[name] or error("the game has no " .. name, 2)
        end
    end,
}

local function NewWidget(kind, parent)
    local widget = setmetatable({ kind = kind, parent = parent, isShown = true, scripts = {} }, metatable)
    widgets[#widgets + 1] = widget
    return widget
end

-- What only changes where something is, or how it looks.
for _, name in ipairs({
    "EnableMouse",
    "RegisterForDrag",
    "SetAllPoints",
    "SetAtlas",
    "SetClampedToScreen",
    "SetFrameStrata",
    "SetHeight",
    "SetHitRectInsets",
    "SetJustifyH",
    "SetMovable",
    "SetPoint",
    "SetSize",
    "SetWordWrap",
    "StartMoving",
    "StopMovingOrSizing",
}) do
    methods[name] = function() end
end

function methods:CreateTexture()
    return NewWidget("Texture", self)
end

function methods:CreateFontString()
    return NewWidget("FontString", self)
end

function methods:SetText(text)
    self.text = tostring(text)
end

function methods:GetStringWidth()
    return #(self.text or "") * LETTER_WIDTH
end
methods.GetTextWidth = methods.GetStringWidth

function methods:SetTextColor(red, green, blue)
    self.color = { red, green, blue }
end
methods.SetColorTexture = methods.SetTextColor

function methods:SetWidth(width)
    assert(width > 0, "a width of 0 is no width for the game")
    self.width = width
end

function methods:GetWidth()
    return self.width or LIST_WIDTH
end

function methods:SetScript(name, script)
    self.scripts[name] = script
end

function methods:IsShown()
    return self.isShown
end

function methods:SetShown(isShown)
    assert(type(isShown) == "boolean", "SetShown takes true or false")
    self.isShown = isShown
end

function methods:Show()
    self.isShown = true
end

function methods:Hide()
    self.isShown = false
end

function methods:SetChecked(isChecked)
    self.isChecked = isChecked
end

function methods:GetChecked()
    return self.isChecked
end

local function IsVisible(widget)
    while widget do
        if not widget.isShown then
            return false
        end
        widget = widget.parent
    end
    return true
end

--------------------------------------------------------------------------------
-- What the game brings
--------------------------------------------------------------------------------

local createEventFrame = _G.CreateFrame

function _G.CreateFrame(kind, _, parent, template)
    if not parent then
        return createEventFrame()
    end
    local frame = NewWidget(kind, parent)
    if template == "DefaultPanelTemplate" then
        frame.TitleContainer = NewWidget("Frame", frame)
        frame.TitleContainer.TitleText = NewWidget("FontString", frame.TitleContainer)
    elseif template == "UICheckButtonTemplate" then
        frame.Text = NewWidget("FontString", frame)
    end
    return frame
end

_G.UIParent = NewWidget("Frame")
_G.UISpecialFrames = {}
_G.tinsert = table.insert

local help = {} -- what the game shows beside what the mouse points at
_G.GameTooltip = {
    SetOwner = function() end,
    SetText = function(_, text)
        help = { text }
    end,
    AddLine = function(_, text)
        help[#help + 1] = text
    end,
    Show = function() end,
    Hide = function()
        help = {}
    end,
}

-- The list that scrolls. Here every line is seen, and as in the game they are used again for other data.
function _G.CreateDataProvider(items)
    return items
end

_G.ScrollBoxConstants = { RetainScrollPosition = true }

function _G.CreateScrollBoxListLinearView()
    return {
        SetElementExtentCalculator = function(view, calculate)
            view.calculate = calculate
        end,
        SetElementFactory = function(view, factory)
            view.factory = factory
        end,
    }
end

_G.ScrollUtil = {
    InitScrollBoxListWithScrollBar = function(box, _, view)
        local pools = {}
        box.SetDataProvider = function(_, items)
            local used = {}
            for _, pool in pairs(pools) do
                for _, line in ipairs(pool) do
                    line:Hide()
                end
            end
            for i, item in ipairs(items) do
                assert(view.calculate(i, item) > 0, "every line needs a height")
                view.factory(function(kind, fill)
                    pools[kind] = pools[kind] or {}
                    used[kind] = (used[kind] or 0) + 1
                    local line = pools[kind][used[kind]] or NewWidget(kind, box)
                    pools[kind][used[kind]] = line
                    line.order = i
                    line:Show()
                    fill(line, item)
                end, item)
            end
        end
    end,
}

--------------------------------------------------------------------------------
-- The player
--------------------------------------------------------------------------------

--- The first widget on the screen that says this, or nil.
local function Find(text)
    for _, widget in ipairs(widgets) do
        if widget.text == text and IsVisible(widget) then
            return widget
        end
    end
end

--- Whether something on the screen says this.
function screen.has(text)
    return Find(text) ~= nil
end

--- The color of a text.
function screen.getColor(text)
    return assert(Find(text), "nothing says " .. text).color
end

--- What the line of the list says that has this name in it, by the fields of an addon.
function screen.getLine(name)
    local row = assert(Find(name), "nothing says " .. name).parent
    local line = { order = row.order }
    for field, text in pairs(row.texts) do
        line[field] = text.text
    end
    return line, row
end

--- Clicks what says this, or what it is in.
function screen.click(text)
    local widget = assert(Find(text), "nothing says " .. text)
    while not widget.scripts.OnClick do
        widget = assert(widget.parent, text .. " cannot be clicked")
    end
    if widget.kind == "CheckButton" then
        widget.isChecked = not widget.isChecked
    end
    widget.scripts.OnClick(widget)
end

--- Points at what says this, and returns what the game shows beside it.
function screen.point(text)
    local widget = assert(Find(text), "nothing says " .. text)
    while not widget.scripts.OnEnter do
        widget = assert(widget.parent, text .. " has no help")
    end
    widget.scripts.OnEnter(widget)
    return help
end

--- How many widgets there are.
function screen.count()
    return #widgets
end

return screen
