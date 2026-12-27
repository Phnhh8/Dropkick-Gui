-- PhnhhLibrary (Noel Edition: Đỏ - Trắng - Xanh lá, tương thích Script #6.lua)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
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
	local threshold = opts.DragThreshold or 4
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

local IconGlyphs = {
	["hand-metal"] = "❄",
	["loader"] = "✳",
	["zap"] = "✦",
	["shield"] = "🎄",
	["shield-off"] = "◌",
	["check-circle"] = "✓",
	["alert-circle"] = "!",
	["x-circle"] = "×",
	["rotate-cw"] = "↻",
	["layers"] = "❖",
	["map-pin"] = "⌖",
	["navigation"] = "➤",
	["refresh-cw"] = "↺",
	["heart-pulse"] = "♥",
	["heart-crack"] = "♡",
	["ghost"] = "◔",
	["box"] = "🎁",
	["file-text"] = "☰",
	["info"] = "❄",
	["plane"] = "★",
}

local NoelPalette = {
	Red = Color3.fromRGB(215, 38, 56),
	Green = Color3.fromRGB(26, 155, 88),
	Snow = Color3.fromRGB(248, 250, 252),
	PineDark = Color3.fromRGB(16, 36, 28),
	CrimsonDark = Color3.fromRGB(46, 16, 22),
}

local VaporLibrary = {}
VaporLibrary.__index = VaporLibrary

local Theme = {
	Glass = Color3.fromRGB(18, 12, 16),
	GlassTransp = 0.25,
	Border = NoelPalette.Red,
	BorderTransp = 0.35,
	Glow = NoelPalette.Red,
	Primary = NoelPalette.Snow,
	Secondary = Color3.fromRGB(215, 228, 222),
	SecTransp = 0,
	ElemBg = Color3.fromRGB(24, 34, 30),
	ElemTransp = 0.38,
	ElemHoverTransp = 0.18,
	ElemBdrTransp = 0.55,
	ToggleOff = Color3.fromRGB(58, 24, 30),
	SliderTrack = Color3.fromRGB(14, 24, 20),
	InputBg = Color3.fromRGB(14, 10, 13),
	SectionTransp = 0.15,
	NotifBg = Color3.fromRGB(15, 14, 18),
}

function VaporLibrary:SetTheme(custom)
	for k, v in pairs(custom or {}) do
		Theme[k] = v
	end
	-- Giữ tông Noel cho các khóa accent mặc định nếu Script #6 truyền màu xanh vào
	Theme.Glow = NoelPalette.Red
	Theme.Border = NoelPalette.Green
	Theme.Primary = NoelPalette.Snow
end

local notifCounter = 0

function VaporLibrary:Notify(data)
	data = data or {}
	notifCounter += 1
	local cycle = notifCounter % 3
	local accentColor = (cycle == 1 and NoelPalette.Red) or (cycle == 2 and NoelPalette.Green) or NoelPalette.Snow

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
		holder.AnchorPoint = Vector2.new(0.5, 1)
		holder.Position = UDim2.new(0.5, 0, 1, -12)
		holder.Size = UDim2.new(1, -24, 0, 220)
		holder.BackgroundTransparency = 1
		holder.Parent = gui

		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		layout.Padding = UDim.new(0, 8)
		layout.Parent = holder
	end

	local holder = gui:FindFirstChild("Holder")
	if not holder then return end

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = Theme.NotifBg
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local stroke = Instance.new("UIStroke")
	stroke.Color = (cycle == 1 and NoelPalette.Green) or NoelPalette.Red
	stroke.Thickness = 1.2
	stroke.Transparency = 0.25
	stroke.Parent = card

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 4, 0.68, 0)
	accent.Position = UDim2.new(0, 10, 0.16, 0)
	accent.BackgroundColor3 = accentColor
	accent.BorderSizePixel = 0
	accent.Parent = card
	Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

	local iconLbl = Instance.new("TextLabel")
	iconLbl.BackgroundTransparency = 1
	iconLbl.Position = UDim2.new(0, 20, 0, 0)
	iconLbl.Size = UDim2.new(0, 24, 1, 0)
	iconLbl.Font = Enum.Font.GothamBold
	iconLbl.TextSize = 18
	iconLbl.TextColor3 = accentColor
	iconLbl.Text = IconGlyphs[tostring(data.Icon or "info")] or "❄"
	iconLbl.Parent = card

	local spinConn
	if data.Icon == "loader" then
		spinConn = RunService.RenderStepped:Connect(function(dt)
			if iconLbl and iconLbl.Parent then
				iconLbl.Rotation = (iconLbl.Rotation + dt * 360) % 360
			end
		end)
	end

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.new(0, 50, 0, 9)
	title.Size = UDim2.new(1, -64, 0, 18)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = NoelPalette.Snow
	title.Text = tostring(data.Title or "Notification")
	title.Parent = card

	local content = Instance.new("TextLabel")
	content.BackgroundTransparency = 1
	content.Position = UDim2.new(0, 50, 0, 28)
	content.Size = UDim2.new(1, -64, 0, 20)
	content.Font = Enum.Font.Gotham
	content.TextSize = 12
	content.TextXAlignment = Enum.TextXAlignment.Left
	content.TextColor3 = Theme.Secondary
	content.Text = tostring(data.Content or "")
	content.Parent = card

	task.delay(tonumber(data.Duration) or 2.5, function()
		if spinConn then pcall(function() spinConn:Disconnect() end) end
		if card and card.Parent then
			local tw = TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
			tw:Play()
			tw.Completed:Wait()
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

	local width = opts.Width or 280
	local height = opts.Height or 390
	local toggleKey = opts.ToggleKey or Enum.KeyCode.X
	local visible = true

	local main = Instance.new("Frame")
	main.Name = "MainWindow"
	main.Size = UDim2.new(0, width, 0, height)
	main.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
	main.BackgroundColor3 = Theme.Glass
	main.BackgroundTransparency = Theme.GlassTransp
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Parent = gui
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

	local stroke = Instance.new("UIStroke")
	stroke.Color = NoelPalette.Red
	stroke.Thickness = 1.4
	stroke.Transparency = 0.25
	stroke.Parent = main

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 42)
	header.BackgroundColor3 = NoelPalette.PineDark
	header.BackgroundTransparency = 0.25
	header.BorderSizePixel = 0
	header.Parent = main

	local candyBar = Instance.new("Frame")
	candyBar.Size = UDim2.new(1, 0, 0, 3)
	candyBar.Position = UDim2.new(0, 0, 1, -3)
	candyBar.BackgroundColor3 = NoelPalette.Red
	candyBar.BorderSizePixel = 0
	candyBar.Parent = header

	local titleLbl = Instance.new("TextLabel")
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 4)
	titleLbl.Size = UDim2.new(1, -60, 0, 18)
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 13
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = NoelPalette.Snow
	titleLbl.Text = tostring(opts.Title or "Noel Vapor")
	titleLbl.Parent = header

	local subLbl = Instance.new("TextLabel")
	subLbl.BackgroundTransparency = 1
	subLbl.Position = UDim2.new(0, 12, 0, 21)
	subLbl.Size = UDim2.new(1, -60, 0, 14)
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextSize = 10
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.TextColor3 = Color3.fromRGB(165, 235, 195)
	subLbl.Text = tostring(opts.Subtitle or "")
	subLbl.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 26, 0, 26)
	closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
	closeBtn.BackgroundColor3 = NoelPalette.Red
	closeBtn.Text = "×"
	closeBtn.TextColor3 = NoelPalette.Snow
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 16
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	local tabBar = Instance.new("ScrollingFrame")
	tabBar.Size = UDim2.new(1, -12, 0, 28)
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

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -12, 1, -84)
	body.Position = UDim2.new(0, 6, 0, 80)
	body.BackgroundTransparency = 1
	body.Parent = main

	MakeDraggable(header, main)

	local win = { Gui = gui, Tabs = {} }
	local function setVisible(v)
		visible = v
		main.Visible = visible
	end
	closeBtn.MouseButton1Click:Connect(function() setVisible(false) end)

	local keyConn = UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if toggleKey and input.KeyCode == toggleKey then
			setVisible(not visible)
		end
	end)

	function win:Destroy()
		pcall(function() keyConn:Disconnect() end)
		pcall(function() gui:Destroy() end)
	end

	function win:CreateTab(tabOpts)
		tabOpts = tabOpts or {}
		local tabBtn = Instance.new("TextButton")
		tabBtn.Size = UDim2.new(0, 92, 1, 0)
		tabBtn.BackgroundColor3 = NoelPalette.PineDark
		tabBtn.BackgroundTransparency = 0.25
		tabBtn.Text = tostring(tabOpts.Title or "Tab")
		tabBtn.TextColor3 = NoelPalette.Snow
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

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		local function selectTab()
			for _, t in ipairs(win.Tabs) do
				t.Page.Visible = false
				t.Button.BackgroundColor3 = NoelPalette.PineDark
				t.Button.TextColor3 = Theme.Secondary
			end
			page.Visible = true
			tabBtn.BackgroundColor3 = NoelPalette.Red
			tabBtn.TextColor3 = NoelPalette.Snow
		end
		tabBtn.MouseButton1Click:Connect(selectTab)
		table.insert(win.Tabs, { Button = tabBtn, Page = page })
		if #win.Tabs == 1 then selectTab() end

		local api = {}
		function api:CreateSection(text)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -4, 0, 18)
			lbl.BackgroundTransparency = 1
			lbl.Text = "❄ " .. string.upper(tostring(text or ""))
			lbl.TextColor3 = Color3.fromRGB(120, 230, 165)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 10
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = page
		end

		function api:CreateButton(o)
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -4, 0, 32)
			btn.BackgroundColor3 = NoelPalette.CrimsonDark
			btn.BackgroundTransparency = 0.22
			btn.Text = tostring(o.Name or "Button")
			btn.TextColor3 = NoelPalette.Snow
			btn.Font = Enum.Font.GothamMedium
			btn.TextSize = 11
			btn.Parent = page
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
			local s = Instance.new("UIStroke", btn)
			s.Color = NoelPalette.Red
			s.Transparency = 0.55
			btn.MouseButton1Click:Connect(function() if o.Callback then pcall(o.Callback) end end)
		end

		function api:CreateToggle(o)
			local state = o.CurrentValue == true
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -4, 0, 34)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 10, 0, 0)
			lbl.Size = UDim2.new(1, -60, 1, 0)
			lbl.Text = tostring(o.Name or "Toggle")
			lbl.TextColor3 = NoelPalette.Snow
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = frame

			local pill = Instance.new("TextButton")
			pill.Size = UDim2.new(0, 40, 0, 20)
			pill.Position = UDim2.new(1, -48, 0.5, -10)
			pill.Text = ""
			pill.Parent = frame
			Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 16, 0, 16)
			knob.BackgroundColor3 = NoelPalette.Snow
			knob.Parent = pill
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

			local function refresh(fire)
				pill.BackgroundColor3 = state and NoelPalette.Green or NoelPalette.Red
				knob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
				if fire and o.Callback then pcall(o.Callback, state) end
			end
			refresh(false)
			pill.MouseButton1Click:Connect(function() state = not state; refresh(true) end)
			return { Set = function(_, v) state = v == true; refresh(false) end }
		end

		function api:CreateInput(o)
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -4, 0, 48)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 8, 0, 3)
			lbl.Size = UDim2.new(1, -16, 0, 14)
			lbl.Text = tostring(o.Name or "Input")
			lbl.TextColor3 = Theme.Secondary
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 10
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = frame

			local box = Instance.new("TextBox")
			box.Position = UDim2.new(0, 8, 0, 20)
			box.Size = UDim2.new(1, -16, 0, 22)
			box.BackgroundColor3 = Theme.InputBg
			box.Text = tostring(o.CurrentValue or "")
			box.PlaceholderText = tostring(o.PlaceholderText or "")
			box.TextColor3 = NoelPalette.Snow
			box.Font = Enum.Font.Gotham
			box.TextSize = 11
			box.ClearTextOnFocus = false
			box.Parent = frame
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
			box.FocusLost:Connect(function() if o.Callback then pcall(o.Callback, box.Text) end end)
		end

		function api:CreateSlider(o)
			local minV, maxV = (o.Range or {0, 100})[1], (o.Range or {0, 100})[2]
			local inc = o.Increment or 1
			local val = math.clamp(tonumber(o.CurrentValue) or minV, minV, maxV)

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -4, 0, 42)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 8, 0, 4)
			lbl.Size = UDim2.new(1, -16, 0, 15)
			lbl.Text = string.format("%s: %s", tostring(o.Name or "Slider"), tostring(val))
			lbl.TextColor3 = NoelPalette.Snow
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = frame

			local track = Instance.new("Frame")
			track.Position = UDim2.new(0, 8, 0, 26)
			track.Size = UDim2.new(1, -16, 0, 7)
			track.BackgroundColor3 = Theme.SliderTrack
			track.Parent = frame
			Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 1e-6), 0, 1, 0)
			fill.BackgroundColor3 = NoelPalette.Green
			fill.Parent = track
			Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

			local dragging = false
			local function updateX(x)
				local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				local raw = minV + alpha * (maxV - minV)
				val = math.clamp(tonumber(string.format("%.2f", math.floor((raw / inc) + 0.5) * inc)) or minV, minV, maxV)
				fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 1e-6), 0, 1, 0)
				lbl.Text = string.format("%s: %s", tostring(o.Name or "Slider"), tostring(val))
				if o.Callback then pcall(o.Callback, val) end
			end
			track.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true; updateX(input.Position.X)
				end
			end)
			UserInputService.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					updateX(input.Position.X)
				end
			end)
			UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
		end

		function api:CreateDropdown(o)
			local options = o.Options or {}
			local current = o.CurrentOption or options[1] or ""
			local expanded = false

			local container = Instance.new("Frame")
			container.Size = UDim2.new(1, -4, 0, 32)
			container.BackgroundTransparency = 1
			container.ClipsDescendants = true
			container.Parent = page

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, 0, 0, 32)
			btn.BackgroundColor3 = NoelPalette.PineDark
			btn.BackgroundTransparency = 0.25
			btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
			btn.TextColor3 = NoelPalette.Snow
			btn.Font = Enum.Font.GothamMedium
			btn.TextSize = 11
			btn.Parent = container
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

			local list = Instance.new("Frame")
			list.Position = UDim2.new(0, 0, 0, 36)
			list.Size = UDim2.new(1, 0, 0, #options * 26)
			list.BackgroundTransparency = 1
			list.Parent = container
			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 2)
			layout.Parent = list

			for _, opt in ipairs(options) do
				local item = Instance.new("TextButton")
				item.Size = UDim2.new(1, 0, 0, 24)
				item.BackgroundColor3 = Theme.InputBg
				item.Text = tostring(opt)
				item.TextColor3 = Theme.Secondary
				item.Font = Enum.Font.Gotham
				item.TextSize = 11
				item.Parent = list
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 5)
				item.MouseButton1Click:Connect(function()
					current = opt
					btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
					expanded = false
					container.Size = UDim2.new(1, -4, 0, 32)
					if o.Callback then pcall(o.Callback, current) end
				end)
			end
			btn.MouseButton1Click:Connect(function()
				expanded = not expanded
				container.Size = UDim2.new(1, -4, 0, expanded and (40 + #options * 26) or 32)
			end)
		end

		function api:CreateKeybind(o)
			local key = o.CurrentKeybind
			local listening = false
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -4, 0, 32)
			btn.BackgroundColor3 = Theme.ElemBg
			btn.BackgroundTransparency = Theme.ElemTransp
			btn.TextColor3 = NoelPalette.Snow
			btn.Font = Enum.Font.GothamMedium
			btn.TextSize = 11
			btn.Parent = page
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

			local function refresh()
				local name = (typeof(key) == "EnumItem") and key.Name or "None"
				btn.Text = string.format("%s: [%s]", tostring(o.Name or "Keybind"), listening and "..." or name)
			end
			refresh()
			btn.MouseButton1Click:Connect(function() listening = true; refresh() end)
			UserInputService.InputBegan:Connect(function(input, gp)
				if not listening or gp then return end
				if input.UserInputType == Enum.UserInputType.Keyboard then
					key = input.KeyCode; listening = false; refresh()
					if o.Callback then pcall(o.Callback, key) end
				end
			end)
		end

		return api
	end

	function win:CreateToggleKeybind(tabApi, o)
		return tabApi:CreateKeybind({
			Name = o.Name or "Toggle UI",
			CurrentKeybind = o.CurrentKeybind or toggleKey,
			Callback = function(k) toggleKey = k; if o.Callback then pcall(o.Callback, k) end end,
		})
	end

	local fabIndex = 0

	function win:CreateFloatingButton(o)
		o = o or {}
		fabIndex += 1
		local isRed = (fabIndex % 2 == 1)
		local sz = o.Size or 34
		local text = tostring(o.Text or "FAB")
		local pillWidth = math.clamp(78 + #text * 7, 94, 240)

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, pillWidth, 0, sz)
		pill.Position = o.Position or UDim2.new(1, -140, 0, 20)
		pill.BackgroundColor3 = isRed and NoelPalette.CrimsonDark or NoelPalette.PineDark
		pill.BackgroundTransparency = 0.14
		pill.Text = ""
		pill.AutoButtonColor = false
		pill.ZIndex = o.ZIndex or 100
		pill.Parent = gui
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local pStroke = Instance.new("UIStroke")
		pStroke.Color = isRed and NoelPalette.Red or NoelPalette.Green
		pStroke.Thickness = 1.5
		pStroke.Transparency = 0.18
		pStroke.Parent = pill

		local iconLbl = Instance.new("TextLabel")
		iconLbl.BackgroundTransparency = 1
		iconLbl.Position = UDim2.new(0, 12, 0, 0)
		iconLbl.Size = UDim2.new(0, 24, 1, 0)
		iconLbl.Font = Enum.Font.GothamBold
		iconLbl.TextSize = 15
		iconLbl.TextColor3 = isRed and NoelPalette.Snow or Color3.fromRGB(130, 240, 175)
		iconLbl.Text = IconGlyphs[tostring(o.Icon or "hand-metal")] or "❄"
		iconLbl.ZIndex = (o.ZIndex or 100) + 1
		iconLbl.Parent = pill

		local txtLbl = Instance.new("TextLabel")
		txtLbl.BackgroundTransparency = 1
		txtLbl.Position = UDim2.new(0, 38, 0, 0)
		txtLbl.Size = UDim2.new(1, -48, 1, 0)
		txtLbl.Font = Enum.Font.GothamBold
		txtLbl.TextSize = 12
		txtLbl.TextXAlignment = Enum.TextXAlignment.Center
		txtLbl.TextColor3 = NoelPalette.Snow
		txtLbl.Text = text
		txtLbl.ZIndex = (o.ZIndex or 100) + 1
		txtLbl.Parent = pill

		MakeDraggable(pill, pill, {
			DragThreshold = o.DragThreshold or 4,
			OnClick = o.ClickCallback,
		})

		return {
			Instance = pill,
			SetPosition = function(_, pos)
				pill.Position = pos
			end,
		}
	end

	return win
end

return PhnhhLibrary
