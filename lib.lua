-- VaporLibrary (Standalone Clone tương thích Script #6.lua)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local function GetGuiParent()
    local ok, res = pcall(function()
        if gethui then return gethui() end
        return CoreGui
    end)
    if ok and res then return res end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function MakeDraggable(dragHandle, target, opts)
    opts = opts or {}
    local threshold = opts.DragThreshold or 6
    local dragging = false
    local moved = false
    local dragStart, startPos, activeInput

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            activeInput = input
            dragStart = input.Position
            startPos = target.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging or input ~= activeInput then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            if delta.Magnitude > threshold then
                moved = true
            end
            if moved then
                target.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == activeInput then
            dragging = false
            activeInput = nil
            if not moved and opts.OnClick then
                opts.OnClick()
            end
        end
    end)
end

local VaporLibrary = {}
VaporLibrary.__index = VaporLibrary

local DefaultTheme = {
    Glass = Color3.fromRGB(10, 14, 22),
    GlassTransp = 0.25,
    Border = Color3.fromRGB(35, 55, 85),
    BorderTransp = 0.4,
    Glow = Color3.fromRGB(0, 130, 255),
    Primary = Color3.fromRGB(235, 245, 255),
    Secondary = Color3.fromRGB(150, 170, 190),
    SecTransp = 0,
    ElemBg = Color3.fromRGB(18, 26, 40),
    ElemTransp = 0.4,
    ElemHoverTransp = 0.2,
    ElemBdrTransp = 0.65,
    ToggleOff = Color3.fromRGB(30, 42, 60),
    SliderTrack = Color3.fromRGB(12, 18, 28),
    InputBg = Color3.fromRGB(8, 11, 18),
    SectionTransp = 0.3,
    NotifBg = Color3.fromRGB(6, 9, 15),
}

function VaporLibrary:SetTheme(customTheme)
    for k, v in pairs(customTheme or {}) do
        DefaultTheme[k] = v
    end
end

function VaporLibrary:Notify(data)
    data = data or {}
    local parent = GetGuiParent()
    local gui = parent:FindFirstChild("VaporNotifGui")
    if not gui then
        gui = Instance.new("ScreenGui")
        gui.Name = "VaporNotifGui"
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = parent

        local holder = Instance.new("Frame")
        holder.Name = "Holder"
        holder.AnchorPoint = Vector2.new(1, 1)
        holder.Position = UDim2.new(1, -14, 1, -14)
        holder.Size = UDim2.new(0, 250, 1, -28)
        holder.BackgroundTransparency = 1
        holder.Parent = gui

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.Padding = UDim.new(0, 6)
        layout.Parent = holder
    end

    local holder = gui:FindFirstChild("Holder")
    if not holder then return end

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 54)
    card.BackgroundColor3 = DefaultTheme.NotifBg
    card.BackgroundTransparency = 0.15
    card.BorderSizePixel = 0
    card.Parent = holder

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = DefaultTheme.Glow
    stroke.Thickness = 1
    stroke.Transparency = 0.45
    stroke.Parent = card

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.new(0, 10, 0, 6)
    title.Size = UDim2.new(1, -20, 0, 16)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = DefaultTheme.Primary
    title.Text = tostring(data.Title or "Notification")
    title.Parent = card

    local content = Instance.new("TextLabel")
    content.BackgroundTransparency = 1
    content.Position = UDim2.new(0, 10, 0, 23)
    content.Size = UDim2.new(1, -20, 0, 26)
    content.Font = Enum.Font.Gotham
    content.TextSize = 11
    content.TextWrapped = true
    content.TextXAlignment = Enum.TextXAlignment.Left
    content.TextYAlignment = Enum.TextYAlignment.Top
    content.TextColor3 = DefaultTheme.Secondary
    content.Text = tostring(data.Content or "")
    content.Parent = card

    local duration = tonumber(data.Duration) or 2.5
    task.delay(duration, function()
        if card and card.Parent then
            local tween = TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
            tween:Play()
            tween.Completed:Wait()
            pcall(function() card:Destroy() end)
        end
    end)
end

function VaporLibrary:CreateWindow(opts)
    opts = opts or {}
    local parent = GetGuiParent()
    local old = parent:FindFirstChild("VaporLensUI")
    if old then pcall(function() old:Destroy() end) end

    local gui = Instance.new("ScreenGui")
    gui.Name = "VaporLensUI"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent

    local width = opts.Width or 320
    local height = opts.Height or 420
    local visible = true
    local toggleKey = opts.ToggleKey or Enum.KeyCode.RightShift

    local main = Instance.new("Frame")
    main.Name = "MainWindow"
    main.Size = UDim2.new(0, width, 0, height)
    main.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
    main.BackgroundColor3 = DefaultTheme.Glass
    main.BackgroundTransparency = DefaultTheme.GlassTransp
    main.BorderSizePixel = 0
    main.ClipsDescendants = true
    main.Parent = gui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 10)
    mainCorner.Parent = main

    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = DefaultTheme.Border
    mainStroke.Thickness = 1
    mainStroke.Transparency = DefaultTheme.BorderTransp
    mainStroke.Parent = main

    -- Header
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 42)
    header.BackgroundColor3 = DefaultTheme.ElemBg
    header.BackgroundTransparency = 0.35
    header.BorderSizePixel = 0
    header.Parent = main

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency = 1
    titleLbl.Position = UDim2.new(0, 12, 0, 4)
    titleLbl.Size = UDim2.new(1, -80, 0, 18)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = DefaultTheme.Primary
    titleLbl.Text = tostring(opts.Title or "Vapor Window")
    titleLbl.Parent = header

    local subLbl = Instance.new("TextLabel")
    subLbl.BackgroundTransparency = 1
    subLbl.Position = UDim2.new(0, 12, 0, 21)
    subLbl.Size = UDim2.new(1, -80, 0, 15)
    subLbl.Font = Enum.Font.Gotham
    subLbl.TextSize = 10
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.TextColor3 = DefaultTheme.Secondary
    subLbl.TextTransparency = DefaultTheme.SecTransp
    subLbl.Text = tostring(opts.Subtitle or "")
    subLbl.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 26, 0, 26)
    closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
    closeBtn.BackgroundColor3 = DefaultTheme.ToggleOff
    closeBtn.Text = "×"
    closeBtn.TextColor3 = DefaultTheme.Primary
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.Parent = header
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 26, 0, 26)
    minBtn.Position = UDim2.new(1, -64, 0.5, -13)
    minBtn.BackgroundColor3 = DefaultTheme.ToggleOff
    minBtn.Text = "–"
    minBtn.TextColor3 = DefaultTheme.Primary
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 15
    minBtn.Parent = header
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        main.Size = UDim2.new(0, width, 0, minimized and 42 or height)
    end)

    -- Tab bar
    local tabBar = Instance.new("ScrollingFrame")
    tabBar.Size = UDim2.new(1, -12, 0, 30)
    tabBar.Position = UDim2.new(0, 6, 0, 48)
    tabBar.BackgroundTransparency = 1
    tabBar.ScrollBarThickness = 2
    tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    tabBar.Parent = main

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.Parent = tabBar

    -- Content container
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -12, 1, -86)
    body.Position = UDim2.new(0, 6, 0, 82)
    body.BackgroundTransparency = 1
    body.Parent = main

    MakeDraggable(header, main)

    local windowObj = {
        Gui = gui,
        Main = main,
        Tabs = {},
        ActiveTab = nil,
    }

    local function setVisible(state)
        visible = state
        main.Visible = visible
    end

    closeBtn.MouseButton1Click:Connect(function()
        setVisible(false)
    end)

    local keyConn = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if toggleKey and input.KeyCode == toggleKey then
            setVisible(not visible)
        end
    end)

    function windowObj:Destroy()
        pcall(function() keyConn:Disconnect() end)
        pcall(function() gui:Destroy() end)
    end

    function windowObj:CreateTab(tabOpts)
        tabOpts = tabOpts or {}
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(0, 96, 1, 0)
        tabBtn.BackgroundColor3 = DefaultTheme.ElemBg
        tabBtn.BackgroundTransparency = DefaultTheme.ElemTransp
        tabBtn.Text = tostring(tabOpts.Title or "Tab")
        tabBtn.TextColor3 = DefaultTheme.Secondary
        tabBtn.Font = Enum.Font.GothamSemibold
        tabBtn.TextSize = 11
        tabBtn.Parent = tabBar
        Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.ScrollBarThickness = 3
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = body

        local pageLayout = Instance.new("UIListLayout")
        pageLayout.Padding = UDim.new(0, 6)
        pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pageLayout.Parent = page

        local pagePad = Instance.new("UIPadding")
        pagePad.PaddingBottom = UDim.new(0, 10)
        pagePad.Parent = page

        local function selectTab()
            for _, t in ipairs(windowObj.Tabs) do
                t.Page.Visible = false
                t.Button.TextColor3 = DefaultTheme.Secondary
                t.Button.BackgroundColor3 = DefaultTheme.ElemBg
            end
            page.Visible = true
            tabBtn.TextColor3 = DefaultTheme.Primary
            tabBtn.BackgroundColor3 = DefaultTheme.Glow
            windowObj.ActiveTab = page
        end

        tabBtn.MouseButton1Click:Connect(selectTab)

        local tabObj = { Button = tabBtn, Page = page }
        table.insert(windowObj.Tabs, tabObj)
        if #windowObj.Tabs == 1 then
            selectTab()
        end

        local api = {}

        function api:CreateSection(text)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -4, 0, 20)
            lbl.BackgroundTransparency = 1
            lbl.Text = string.upper(tostring(text or ""))
            lbl.TextColor3 = DefaultTheme.Glow
            lbl.TextTransparency = DefaultTheme.SectionTransp
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 10
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = page
        end

        function api:CreateButton(o)
            o = o or {}
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 32)
            btn.BackgroundColor3 = DefaultTheme.ElemBg
            btn.BackgroundTransparency = DefaultTheme.ElemTransp
            btn.Text = tostring(o.Name or "Button")
            btn.TextColor3 = DefaultTheme.Primary
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 12
            btn.Parent = page
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

            btn.MouseButton1Click:Connect(function()
                if o.Callback then pcall(o.Callback) end
            end)
            return btn
        end

        function api:CreateToggle(o)
            o = o or {}
            local state = o.CurrentValue == true

            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -4, 0, 34)
            frame.BackgroundColor3 = DefaultTheme.ElemBg
            frame.BackgroundTransparency = DefaultTheme.ElemTransp
            frame.Parent = page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Position = UDim2.new(0, 10, 0, 0)
            lbl.Size = UDim2.new(1, -64, 1, 0)
            lbl.Text = tostring(o.Name or "Toggle")
            lbl.TextColor3 = DefaultTheme.Primary
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = frame

            local pill = Instance.new("TextButton")
            pill.Size = UDim2.new(0, 42, 0, 20)
            pill.Position = UDim2.new(1, -50, 0.5, -10)
            pill.Text = ""
            pill.Parent = frame
            Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 16, 0, 16)
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            knob.Parent = pill
            Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

            local function refresh(fire)
                pill.BackgroundColor3 = state and DefaultTheme.Glow or DefaultTheme.ToggleOff
                knob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
                if fire and o.Callback then
                    pcall(o.Callback, state)
                end
            end

            refresh(false)

            pill.MouseButton1Click:Connect(function()
                state = not state
                refresh(true)
            end)

            return {
                Set = function(_, v)
                    state = v == true
                    refresh(false)
                end,
                Get = function() return state end,
            }
        end

        function api:CreateInput(o)
            o = o or {}
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -4, 0, 50)
            frame.BackgroundColor3 = DefaultTheme.ElemBg
            frame.BackgroundTransparency = DefaultTheme.ElemTransp
            frame.Parent = page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Position = UDim2.new(0, 10, 0, 4)
            lbl.Size = UDim2.new(1, -20, 0, 16)
            lbl.Text = tostring(o.Name or "Input")
            lbl.TextColor3 = DefaultTheme.Secondary
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 10
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = frame

            local box = Instance.new("TextBox")
            box.Position = UDim2.new(0, 10, 0, 22)
            box.Size = UDim2.new(1, -20, 0, 22)
            box.BackgroundColor3 = DefaultTheme.InputBg
            box.Text = tostring(o.CurrentValue or "")
            box.PlaceholderText = tostring(o.PlaceholderText or "")
            box.TextColor3 = DefaultTheme.Primary
            box.PlaceholderColor3 = DefaultTheme.Secondary
            box.Font = Enum.Font.Gotham
            box.TextSize = 11
            box.ClearTextOnFocus = false
            box.Parent = frame
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

            box.FocusLost:Connect(function()
                if o.Callback then pcall(o.Callback, box.Text) end
            end)
            return box
        end

        function api:CreateSlider(o)
            o = o or {}
            local range = o.Range or { 0, 100 }
            local minV, maxV = range[1], range[2]
            local inc = o.Increment or 1
            local val = math.clamp(tonumber(o.CurrentValue) or minV, minV, maxV)

            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(1, -4, 0, 44)
            frame.BackgroundColor3 = DefaultTheme.ElemBg
            frame.BackgroundTransparency = DefaultTheme.ElemTransp
            frame.Parent = page
            Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Position = UDim2.new(0, 10, 0, 4)
            lbl.Size = UDim2.new(1, -20, 0, 16)
            lbl.Text = string.format("%s: %s", tostring(o.Name or "Slider"), tostring(val))
            lbl.TextColor3 = DefaultTheme.Primary
            lbl.Font = Enum.Font.GothamMedium
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = frame

            local track = Instance.new("Frame")
            track.Position = UDim2.new(0, 10, 0, 27)
            track.Size = UDim2.new(1, -20, 0, 8)
            track.BackgroundColor3 = DefaultTheme.SliderTrack
            track.Parent = frame
            Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 1e-6), 0, 1, 0)
            fill.BackgroundColor3 = DefaultTheme.Glow
            fill.Parent = track
            Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

            local dragging = false
            local function updateFromX(x)
                local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                local raw = minV + alpha * (maxV - minV)
                local snapped = math.floor((raw / inc) + 0.5) * inc
                val = math.clamp(tonumber(string.format("%.2f", snapped)) or minV, minV, maxV)
                fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 1e-6), 0, 1, 0)
                lbl.Text = string.format("%s: %s", tostring(o.Name or "Slider"), tostring(val))
                if o.Callback then pcall(o.Callback, val) end
            end

            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    updateFromX(input.Position.X)
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    updateFromX(input.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
        end

        function api:CreateDropdown(o)
            o = o or {}
            local options = o.Options or {}
            local current = o.CurrentOption or options[1] or ""
            local expanded = false

            local container = Instance.new("Frame")
            container.Size = UDim2.new(1, -4, 0, 34)
            container.BackgroundTransparency = 1
            container.ClipsDescendants = true
            container.Parent = page

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 34)
            btn.BackgroundColor3 = DefaultTheme.ElemBg
            btn.BackgroundTransparency = DefaultTheme.ElemTransp
            btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
            btn.TextColor3 = DefaultTheme.Primary
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 11
            btn.Parent = container
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

            local list = Instance.new("Frame")
            list.Position = UDim2.new(0, 0, 0, 38)
            list.Size = UDim2.new(1, 0, 0, #options * 26)
            list.BackgroundTransparency = 1
            list.Parent = container

            local layout = Instance.new("UIListLayout")
            layout.Padding = UDim.new(0, 2)
            layout.Parent = list

            for _, opt in ipairs(options) do
                local item = Instance.new("TextButton")
                item.Size = UDim2.new(1, 0, 0, 24)
                item.BackgroundColor3 = DefaultTheme.InputBg
                item.Text = tostring(opt)
                item.TextColor3 = DefaultTheme.Secondary
                item.Font = Enum.Font.Gotham
                item.TextSize = 11
                item.Parent = list
                Instance.new("UICorner", item).CornerRadius = UDim.new(0, 5)

                item.MouseButton1Click:Connect(function()
                    current = opt
                    btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
                    expanded = false
                    container.Size = UDim2.new(1, -4, 0, 34)
                    if o.Callback then pcall(o.Callback, current) end
                end)
            end

            btn.MouseButton1Click:Connect(function()
                expanded = not expanded
                container.Size = UDim2.new(1, -4, 0, expanded and (42 + #options * 26) or 34)
            end)
        end

        function api:CreateKeybind(o)
            o = o or {}
            local key = o.CurrentKeybind
            local listening = false

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -4, 0, 32)
            btn.BackgroundColor3 = DefaultTheme.ElemBg
            btn.BackgroundTransparency = DefaultTheme.ElemTransp
            btn.TextColor3 = DefaultTheme.Primary
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 11
            btn.Parent = page
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

            local function refreshText()
                local kName = (typeof(key) == "EnumItem") and key.Name or "None"
                btn.Text = string.format("%s: [%s]", tostring(o.Name or "Keybind"), listening and "..." or kName)
            end
            refreshText()

            btn.MouseButton1Click:Connect(function()
                listening = true
                refreshText()
            end)

            UserInputService.InputBegan:Connect(function(input, gp)
                if not listening or gp then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    key = input.KeyCode
                    listening = false
                    refreshText()
                    if o.Callback then pcall(o.Callback, key) end
                end
            end)
        end

        return api
    end

    function windowObj:CreateToggleKeybind(tabApi, o)
        o = o or {}
        return tabApi:CreateKeybind({
            Name = o.Name or "Toggle UI",
            CurrentKeybind = o.CurrentKeybind or toggleKey,
            Callback = function(newKey)
                toggleKey = newKey
                if o.Callback then pcall(o.Callback, newKey) end
            end,
        })
    end

    function windowObj:CreateFloatingButton(o)
        o = o or {}
        local sz = o.Size or 36
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, math.max(sz * 2.4, 88), 0, sz)
        btn.Position = o.Position or UDim2.new(1, -110, 0, 40)
        btn.BackgroundColor3 = DefaultTheme.Glass
        btn.BackgroundTransparency = 0.2
        btn.Text = tostring(o.Text or "FAB")
        btn.TextColor3 = DefaultTheme.Primary
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 10
        btn.ZIndex = o.ZIndex or 100
        btn.Parent = gui
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

        local stroke = Instance.new("UIStroke")
        stroke.Color = DefaultTheme.Glow
        stroke.Thickness = 1
        stroke.Transparency = 0.4
        stroke.Parent = btn

        MakeDraggable(btn, btn, {
            DragThreshold = o.DragThreshold or 4,
            OnClick = o.ClickCallback,
        })

        return {
            Instance = btn,
            SetPosition = function(_, pos)
                btn.Position = pos
            end,
        }
    end

    return windowObj
end

return VaporLibrary
