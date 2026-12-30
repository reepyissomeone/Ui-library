--!strict
-- Roblox adapter for Fairwell.UI. Pass the returned adapter to CreateWindow.

local function createRobloxRenderer(parent)
    assert(parent ~= nil, "Roblox renderer requires a parent, usually PlayerGui")

    local renderer = {
        Parent = parent,
        GroupButtons = {},
        ElementViews = {},
    }

    local function make(className, properties, parentObject)
        local object = Instance.new(className)
        for key, value in pairs(properties or {}) do
            object[key] = value
        end
        object.Parent = parentObject
        return object
    end

    local function textLabel(text, parentObject, theme, size, position)
        return make("TextLabel", {
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Color3.fromHex(theme.Text),
            Font = Enum.Font.GothamMedium,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = size,
            Position = position,
        }, parentObject)
    end

    function renderer:CreateWindow(config, window)
        local theme = config.Theme

        -- Remove an older test interface before creating the new one.
        -- Re-running the loader must not leave a stale GUI layered over this build.
        for _, child in ipairs(self.Parent:GetChildren()) do
            if child:IsA("ScreenGui") and child.Name == "FairwellUI" then
                child:Destroy()
            end
        end

        local gui = make("ScreenGui", {
            Name = "FairwellUI",
            ResetOnSpawn = false,
            DisplayOrder = 9999,
            ZIndexBehavior = Enum.ZIndexBehavior.Global,
        }, self.Parent)

        local root = make("Frame", {
            Name = "Window",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.92, 0.82),
            BackgroundColor3 = Color3.fromHex(theme.Background),
            BorderSizePixel = 0,
        }, gui)
        make("UISizeConstraint", {
            MinSize = Vector2.new(320, 280),
            MaxSize = Vector2.new(900, 640),
        }, root)
        make("UIStroke", {
            Color = Color3.fromHex(theme.Accent),
            Thickness = theme.BorderWidth,
        }, root)

        local sidebar = make("Frame", {
            Name = "Sidebar",
            Size = UDim2.new(0.34, 0, 1, 0),
            BackgroundColor3 = Color3.fromHex(theme.Sidebar),
            BorderSizePixel = 0,
        }, root)

        local header = make("Frame", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, 104),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, sidebar)
        textLabel(config.Name, header, theme, UDim2.new(1, -28, 0, 54), UDim2.fromOffset(20, 10)).TextSize = 28
        make("Frame", {
            Name = "HeaderDivider",
            Position = UDim2.new(0, 0, 1, -1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Color3.fromHex(theme.Divider),
            BorderSizePixel = 0,
        }, header)

        local groupList = make("ScrollingFrame", {
            Name = "Groups",
            Position = UDim2.fromOffset(0, 104),
            Size = UDim2.new(1, 0, 1, -104),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Color3.fromHex(theme.Accent),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, sidebar)
        make("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
        }, groupList)
        make("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, groupList)

        make("Frame", {
            Name = "SidebarDivider",
            Position = UDim2.new(0.34, -1, 0, 0),
            Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Color3.fromHex(theme.Divider),
            BorderSizePixel = 0,
        }, root)

        local topbar = make("Frame", {
            Name = "WorkspaceHeader",
            Position = UDim2.new(0.34, 0, 0, 0),
            Size = UDim2.new(0.66, 0, 0, 54),
            BackgroundColor3 = Color3.fromHex(theme.Background),
            BorderSizePixel = 0,
        }, root)

        local groupToggle = make("TextButton", {
            Name = "ToggleGroups",
            Position = UDim2.fromOffset(14, 10),
            Size = UDim2.fromOffset(116, 34),
            BackgroundColor3 = Color3.fromHex(theme.Accent),
            BorderSizePixel = 0,
            Text = "☷  GROUPS  ▾",
            TextColor3 = Color3.fromHex(theme.Background),
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            AutoButtonColor = false,
        }, topbar)
        make("UIStroke", {
            Color = Color3.fromHex(theme.Accent),
            Thickness = 1,
            Transparency = 0.12,
        }, groupToggle)
        make("UIGradient", {
            Color = ColorSequence.new(Color3.fromHex(theme.Accent), Color3.fromHex(theme.Accent)),
            Rotation = 0,
        }, groupToggle)

        local closeButton = make("TextButton", {
            Name = "Close",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -12, 0, 10),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = Color3.fromHex(theme.Accent),
            BorderSizePixel = 0,
            Text = "X",
            TextColor3 = Color3.fromHex(theme.Background),
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            AutoButtonColor = true,
        }, topbar)

        local workspaceTitle = textLabel(config.Name, topbar, theme,
            UDim2.new(1, -190, 0, 22), UDim2.fromOffset(146, 5))
        workspaceTitle.TextSize = 15
        workspaceTitle.Font = Enum.Font.GothamBold
        workspaceTitle.TextColor3 = Color3.fromHex(theme.Accent)

        local workspaceSubtitle = textLabel("SELECT A GROUP", topbar, theme,
            UDim2.new(1, -190, 0, 16), UDim2.fromOffset(146, 28))
        workspaceSubtitle.TextSize = 10
        workspaceSubtitle.TextColor3 = Color3.fromHex(theme.MutedText)

        make("Frame", {
            Name = "TopbarDivider",
            Position = UDim2.new(0, 0, 1, -1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Color3.fromHex(theme.Accent),
            BackgroundTransparency = 0.55,
            BorderSizePixel = 0,
        }, topbar)

        local workspace = make("ScrollingFrame", {
            Name = "Workspace",
            Position = UDim2.new(0.34, 0, 0, 54),
            Size = UDim2.new(0.66, 0, 1, -54),
            BackgroundColor3 = Color3.fromHex(theme.Background),
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Color3.fromHex(theme.Accent),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, root)
        make("UIPadding", {
            PaddingTop = UDim.new(0, 20),
            PaddingBottom = UDim.new(0, 20),
            PaddingLeft = UDim.new(0, 20),
            PaddingRight = UDim.new(0, 20),
        }, workspace)
        make("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, workspace)

        self.Gui = gui
        self.Root = root
        self.Sidebar = sidebar
        self.GroupList = groupList
        self.Topbar = topbar
        self.WorkspaceTitle = workspaceTitle
        self.WorkspaceSubtitle = workspaceSubtitle
        self.Workspace = workspace
        self.Theme = theme
        self.Model = window

        -- Drag from the top bar to reposition the entire interface.
        local UserInputService = game:GetService("UserInputService")
        self.Connections = {}
        local function keep(connection)
            table.insert(self.Connections, connection)
            return connection
        end
        local dragging = false
        local dragInput = nil
        local dragStart = nil
        local startPosition = nil

        keep(topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPosition = root.Position
            end
        end))

        keep(topbar.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end))

        keep(UserInputService.InputChanged:Connect(function(input)
            if dragging and (input == dragInput
                or input.UserInputType == Enum.UserInputType.MouseMovement) then
                local delta = input.Position - dragStart
                root.Position = UDim2.new(
                    startPosition.X.Scale, startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
                )
            end
        end))
        keep(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))

        local groupsVisible = true
        keep(groupToggle.Activated:Connect(function()
            groupsVisible = not groupsVisible
            sidebar.Visible = groupsVisible
            local sidebarScale = groupsVisible and 0.34 or 0
            workspace.Position = UDim2.new(sidebarScale, 0, 0, 54)
            workspace.Size = UDim2.new(1 - sidebarScale, 0, 1, -54)
            topbar.Position = UDim2.new(sidebarScale, 0, 0, 0)
            topbar.Size = UDim2.new(1 - sidebarScale, 0, 0, 54)
            groupToggle.Text = groupsVisible and "☷  GROUPS  ▾" or "☷  GROUPS  ▸"
            groupToggle.BackgroundColor3 = Color3.fromHex(groupsVisible and theme.Accent or theme.Surface)
            groupToggle.TextColor3 = Color3.fromHex(groupsVisible and theme.Background or theme.Accent)
        end))

        keep(closeButton.Activated:Connect(function()
            window:Destroy()
        end))
    end

    function renderer:CreateGroup(group)
        local button = make("TextButton", {
            Name = "Group_" .. group.Name,
            Size = UDim2.new(1, 0, 0, 54),
            BackgroundColor3 = Color3.fromHex(self.Theme.Surface),
            BackgroundTransparency = 0.18,
            BorderSizePixel = 0,
            Text = "   " .. string.upper(group.Name),
            TextColor3 = Color3.fromHex(self.Theme.MutedText),
            TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            AutoButtonColor = false,
        }, self.GroupList)

        make("UIStroke", {
            Color = Color3.fromHex(self.Theme.Accent),
            Thickness = 1,
            Transparency = 0.82,
        }, button)

        make("Frame", {
            Name = "SelectionMark",
            Size = UDim2.fromOffset(3, 26),
            Position = UDim2.fromOffset(0, 14),
            BackgroundColor3 = Color3.fromHex(self.Theme.Accent),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, button)

        make("TextLabel", {
            Name = "Arrow",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(18, 24),
            BackgroundTransparency = 1,
            Text = "›",
            TextColor3 = Color3.fromHex(self.Theme.Accent),
            Font = Enum.Font.GothamBold,
            TextSize = 24,
        }, button)

        local connection = button.Activated:Connect(function()
            self.Model:SelectGroup(group)
        end)
        table.insert(self.Connections, connection)
        self.GroupButtons[group] = button
    end

    function renderer:SelectGroup(group)
        for candidate, button in pairs(self.GroupButtons) do
            local selected = candidate == group
            button.BackgroundTransparency = selected and 0 or 0.18
            button.BackgroundColor3 = Color3.fromHex(selected and self.Theme.Accent or self.Theme.Surface)
            button.TextColor3 = Color3.fromHex(selected and self.Theme.Background or self.Theme.MutedText)
            local mark = button:FindFirstChild("SelectionMark")
            if mark then
                mark.BackgroundTransparency = selected and 0 or 1
            end
            local stroke = button:FindFirstChildOfClass("UIStroke")
            if stroke then
                stroke.Transparency = selected and 0.12 or 0.82
            end
        end

        if self.WorkspaceTitle then
            self.WorkspaceTitle.Text = string.upper(group.Name)
        end
        if self.WorkspaceSubtitle then
            self.WorkspaceSubtitle.Text = tostring(#group.Elements) .. " CONTROLS"
        end

        for element, view in pairs(self.ElementViews) do
            if view.Connection then view.Connection:Disconnect() end
            local control = view.Control
            if type(control) == "table" then
                if control.MoveConnection then control.MoveConnection:Disconnect() end
                if control.EndConnection then control.EndConnection:Disconnect() end
            end
            self.ElementViews[element] = nil
        end

        for _, child in ipairs(self.Workspace:GetChildren()) do
            if child:IsA("GuiObject") and child.Name ~= "UIListLayout" and child.Name ~= "UIPadding" then
                child:Destroy()
            end
        end

        for _, element in ipairs(group.Elements) do
            self:CreateElement(element)
        end
    end

    function renderer:CreateElement(element)
        if self.Model.SelectedGroup ~= element.Group then
            return
        end

        local theme = self.Theme
        local row = make("Frame", {
            Name = "Element_" .. element.Name,
            Size = UDim2.new(1, 0, 0, 58),
            BackgroundColor3 = Color3.fromHex(theme.Surface),
            BorderSizePixel = 0,
        }, self.Workspace)
        make("UIStroke", {
            Color = Color3.fromHex(theme.Accent),
            Thickness = 1,
            Transparency = 0.78,
        }, row)
        make("Frame", {
            Name = "AccentEdge",
            Size = UDim2.fromOffset(3, 34),
            Position = UDim2.fromOffset(0, 12),
            BackgroundColor3 = Color3.fromHex(theme.Accent),
            BorderSizePixel = 0,
        }, row)
        local elementTitle = textLabel(element.Name, row, theme,
            UDim2.new(0.58, -18, 1, 0), UDim2.fromOffset(16, 0))
        elementTitle.TextSize = 14
        elementTitle.Font = Enum.Font.GothamSemibold

        self.ElementViews[element] = { Row = row }

        if element.Type == "Button" then
            local button = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(112, 34),
                BackgroundColor3 = Color3.fromHex(theme.Accent),
                BorderSizePixel = 0,
                Text = "Run",
                TextColor3 = Color3.fromHex(theme.Background),
                Font = Enum.Font.GothamBold,
                TextSize = 14,
            }, row)
            local connection = button.Activated:Connect(function()
                element:Activate()
            end)
            self.ElementViews[element].Connection = connection
            self.ElementViews[element].Control = button
        elseif element.Type == "Toggle" then
            local button = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(58, 30),
                BackgroundColor3 = Color3.fromHex(element.Value and theme.Accent or theme.MutedText),
                BorderSizePixel = 0,
                Text = element.Value and "ON" or "OFF",
                TextColor3 = Color3.fromHex(theme.Background),
                Font = Enum.Font.GothamBold,
                TextSize = 12,
            }, row)
            local connection = button.Activated:Connect(function()
                element:SetValue(not element.Value)
            end)
            self.ElementViews[element].Connection = connection
            self.ElementViews[element].Control = button
        elseif element.Type == "Slider" then
            local valueLabel = textLabel(tostring(element.Value), row, theme,
                UDim2.new(0, 58, 1, 0), UDim2.new(1, -190, 0, 0))
            valueLabel.TextXAlignment = Enum.TextXAlignment.Right

            local track = make("Frame", {
                Name = "Track",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(112, 6),
                BackgroundColor3 = Color3.fromHex(theme.MutedText),
                BorderSizePixel = 0,
            }, row)

            local range = math.max(element.Max - element.Min, 0.000001)
            local initialAlpha = (element.Value - element.Min) / range
            local fill = make("Frame", {
                Name = "Fill",
                Size = UDim2.fromScale(initialAlpha, 1),
                BackgroundColor3 = Color3.fromHex(theme.Accent),
                BorderSizePixel = 0,
            }, track)

            local knob = make("Frame", {
                Name = "Knob",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(initialAlpha, 0.5),
                Size = UDim2.fromOffset(12, 16),
                BackgroundColor3 = Color3.fromHex(theme.Text),
                BorderSizePixel = 0,
            }, track)

            local dragging = false
            local function setFromX(x)
                local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                local nextValue = element.Min + (element.Max - element.Min) * alpha
                element:SetValue(nextValue)
            end

            local beginConnection = track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    setFromX(input.Position.X)
                end
            end)

            local moveConnection = game:GetService("UserInputService").InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                    setFromX(input.Position.X)
                end
            end)

            local endConnection = game:GetService("UserInputService").InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)

            self.ElementViews[element].Connection = beginConnection
            self.ElementViews[element].Control = {
                ValueLabel = valueLabel,
                Fill = fill,
                Knob = knob,
                MoveConnection = moveConnection,
                EndConnection = endConnection,
            }
        elseif element.Type == "Dropdown" then
            local button = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(150, 34),
                BackgroundColor3 = Color3.fromHex(theme.Background),
                BorderSizePixel = 1,
                BorderColor3 = Color3.fromHex(theme.Accent),
                Text = tostring(element.Value or "Select"),
                TextColor3 = Color3.fromHex(theme.Text),
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
                AutoButtonColor = true,
            }, row)

            local optionIndex = 1
            for index, option in ipairs(element.Options) do
                if option == element.Value then
                    optionIndex = index
                    break
                end
            end

            local connection = button.Activated:Connect(function()
                if #element.Options == 0 then
                    return
                end
                optionIndex = optionIndex % #element.Options + 1
                element:SetValue(element.Options[optionIndex])
            end)
            self.ElementViews[element].Connection = connection
            self.ElementViews[element].Control = button
        end
    end

    function renderer:UpdateElement(element)
        local view = self.ElementViews[element]
        local control = view and view.Control
        if control and element.Type == "Toggle" then
            control.Text = element.Value and "ON" or "OFF"
            control.BackgroundColor3 = Color3.fromHex(element.Value and self.Theme.Accent or self.Theme.MutedText)
        elseif control and element.Type == "Dropdown" then
            control.Text = tostring(element.Value or "Select")
        elseif control and element.Type == "Slider" then
            local alpha = (element.Value - element.Min) / (element.Max - element.Min)
            control.ValueLabel.Text = tostring(math.floor(element.Value * 100 + 0.5) / 100)
            control.Fill.Size = UDim2.fromScale(alpha, 1)
            control.Knob.Position = UDim2.fromScale(alpha, 0.5)
        end
    end

    function renderer:DestroyElement(element)
        local view = self.ElementViews[element]
        if view then
            if view.Connection then view.Connection:Disconnect() end
            local control = view.Control
            if type(control) == "table" then
                if control.MoveConnection then control.MoveConnection:Disconnect() end
                if control.EndConnection then control.EndConnection:Disconnect() end
            end
            view.Row:Destroy()
            self.ElementViews[element] = nil
        end
    end

    function renderer:DestroyWindow()
        for _, connection in ipairs(self.Connections or {}) do
            connection:Disconnect()
        end
        table.clear(self.Connections or {})
        for _, view in pairs(self.ElementViews) do
            if view.Connection then view.Connection:Disconnect() end
            local control = view.Control
            if type(control) == "table" then
                if control.MoveConnection then control.MoveConnection:Disconnect() end
                if control.EndConnection then control.EndConnection:Disconnect() end
            end
        end
        table.clear(self.ElementViews)
        table.clear(self.GroupButtons)
        if self.Gui then
            self.Gui:Destroy()
        end
    end

    return renderer
end

return createRobloxRenderer
