--[[----------------------------------------------------------------------------
    The interface of the game, made up: widgets that draw nothing, and keep what
    a player would read or could touch.

    A method that is not here is an error, as in the game. When UI/ starts using
    another one, it is added after reading in the source of the client that it
    exists. How anything looks is only seen in the game.
------------------------------------------------------------------------------]]

local LETTER_WIDTH = 6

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

function methods:SetTextColor(red, green, blue)
    self.color = { red, green, blue }
end
methods.SetColorTexture = methods.SetTextColor

function methods:SetWidth(width)
    assert(width > 0, "a width of 0 is no width for the game")
    self.width = width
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

--- How many widgets there are.
function screen.count()
    return #widgets
end

return screen
