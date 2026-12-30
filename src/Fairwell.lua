--!strict
-- Fairwell.UI core. Platform rendering is supplied through the Renderer adapter.

local Fairwell = {}

local DEFAULT_THEME = {
    Background = "#06042B",
    Sidebar = "#06042B",
    Surface = "#0B0A3A",
    Accent = "#00B7FF",
    Text = "#FFFFFF",
    MutedText = "#B9C4D8",
    Divider = "#FFFFFF",
    BorderWidth = 3,
    CornerRadius = 0,
}

local function copyTable(source)
    local result = {}
    for key, value in pairs(source) do
        result[key] = value
    end
    return result
end

local function assertNonEmptyString(value, label)
    assert(type(value) == "string" and value ~= "", label .. " must be a non-empty string")
end

local function notify(renderer, methodName, ...)
    local method = renderer and renderer[methodName]
    if type(method) == "function" then
        method(renderer, ...)
    end
end

local Window = {}
Window.__index = Window

local Group = {}
Group.__index = Group

local Element = {}
Element.__index = Element

function Fairwell:CreateWindow(config)
    config = config or {}
    local renderer = config.Renderer
    assert(type(renderer) == "table", "CreateWindow requires a Renderer adapter table")

    local theme = copyTable(DEFAULT_THEME)
    if type(config.Theme) == "table" then
        for key, value in pairs(config.Theme) do
            theme[key] = value
        end
    end

    local window = setmetatable({
        Name = config.Name or "Fairwell",
        Theme = theme,
        Renderer = renderer,
        Groups = {},
        SelectedGroup = nil,
        IsDestroyed = false,
    }, Window)

    notify(renderer, "CreateWindow", {
        Name = window.Name,
        Theme = copyTable(theme),
    }, window)

    return window
end

function Window:CreateGroup(config)
    assert(not self.IsDestroyed, "Cannot create a group on a destroyed window")
    config = config or {}
    assertNonEmptyString(config.Name, "Group Name")

    for _, existing in ipairs(self.Groups) do
        assert(existing.Name ~= config.Name, "Group names must be unique within a window")
    end

    local group = setmetatable({
        Name = config.Name,
        Window = self,
        Elements = {},
        IsSelected = false,
    }, Group)

    table.insert(self.Groups, group)
    notify(self.Renderer, "CreateGroup", group)

    if config.Selected == true or self.SelectedGroup == nil then
        self:SelectGroup(group)
    end

    return group
end

function Window:SelectGroup(groupOrName)
    assert(not self.IsDestroyed, "Cannot select a group on a destroyed window")

    local target = nil
    for _, group in ipairs(self.Groups) do
        if group == groupOrName or group.Name == groupOrName then
            target = group
            break
        end
    end

    assert(target ~= nil, "Group does not belong to this window")
    if self.SelectedGroup == target then
        return target
    end

    if self.SelectedGroup then
        self.SelectedGroup.IsSelected = false
    end

    self.SelectedGroup = target
    target.IsSelected = true
    notify(self.Renderer, "SelectGroup", target)
    return target
end

function Window:Destroy()
    if self.IsDestroyed then
        return
    end

    self.IsDestroyed = true
    notify(self.Renderer, "DestroyWindow", self)
    self.Groups = {}
    self.SelectedGroup = nil
end

function Group:_CreateElement(kind, config)
    assert(not self.Window.IsDestroyed, "Cannot add elements to a destroyed window")
    config = config or {}
    assertNonEmptyString(config.Name, "Element Name")

    local element = setmetatable({
        Type = kind,
        Name = config.Name,
        Group = self,
        Value = config.Default,
        Callback = config.Callback,
        Min = config.Min,
        Max = config.Max,
        Step = config.Step,
        Options = config.Options,
        IsDestroyed = false,
    }, Element)

    assert(config.Callback == nil or type(config.Callback) == "function",
        "Callback must be a function when provided")

    if kind == "Toggle" and element.Value == nil then
        element.Value = false
    elseif kind == "Slider" then
        assert(type(config.Min) == "number" and type(config.Max) == "number" and config.Min <= config.Max,
            "Slider requires numeric Min and Max, with Min <= Max")
        assert(config.Step == nil or (type(config.Step) == "number" and config.Step > 0),
            "Slider Step must be a positive number")
        local initial = math.clamp(tonumber(element.Value) or config.Min, config.Min, config.Max)
        if config.Step then
            initial = config.Min + math.floor(((initial - config.Min) / config.Step) + 0.5) * config.Step
        end
        element.Value = math.clamp(initial, config.Min, config.Max)
    elseif kind == "Dropdown" then
        assert(type(config.Options) == "table" and #config.Options > 0,
            "Dropdown requires a non-empty Options table")
        if element.Value == nil then
            element.Value = config.Options[1]
        end
        local validDefault = false
        for _, option in ipairs(config.Options) do
            if option == element.Value then
                validDefault = true
                break
            end
        end
        assert(validDefault, "Dropdown Default must match an item in Options")
    end

    table.insert(self.Elements, element)
    notify(self.Window.Renderer, "CreateElement", element)
    return element
end

function Group:CreateButton(config)
    return self:_CreateElement("Button", config)
end

function Group:CreateToggle(config)
    return self:_CreateElement("Toggle", config)
end

function Group:CreateSlider(config)
    return self:_CreateElement("Slider", config)
end

function Group:CreateDropdown(config)
    return self:_CreateElement("Dropdown", config)
end

function Element:SetValue(value)
    assert(not self.IsDestroyed, "Cannot update a destroyed element")

    if self.Type == "Toggle" then
        assert(type(value) == "boolean", "Toggle value must be boolean")
    elseif self.Type == "Slider" then
        assert(type(value) == "number", "Slider value must be numeric")
        value = math.clamp(value, self.Min, self.Max)
        if self.Step then
            value = self.Min + math.floor(((value - self.Min) / self.Step) + 0.5) * self.Step
            value = math.clamp(value, self.Min, self.Max)
        end
    elseif self.Type == "Dropdown" then
        local found = false
        for _, option in ipairs(self.Options) do
            if option == value then
                found = true
                break
            end
        end
        assert(found, "Dropdown value must match an item in Options")
    end

    self.Value = value
    notify(self.Group.Window.Renderer, "UpdateElement", self)
    if type(self.Callback) == "function" then
        self.Callback(value)
    end
    return value
end

function Element:Activate()
    assert(not self.IsDestroyed, "Cannot activate a destroyed element")
    assert(self.Type == "Button", "Activate is only valid for buttons")
    if type(self.Callback) == "function" then
        return self.Callback()
    end
end

function Element:Destroy()
    if self.IsDestroyed then
        return
    end
    self.IsDestroyed = true
    notify(self.Group.Window.Renderer, "DestroyElement", self)
    for index, candidate in ipairs(self.Group.Elements) do
        if candidate == self then
            table.remove(self.Group.Elements, index)
            break
        end
    end
end

Fairwell.DefaultTheme = copyTable(DEFAULT_THEME)

return Fairwell
