-- VaporNoelLib.lua (Polished Noel UI: BuilderSans + Glass Gradient + Crisp Pills)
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

local function ResolveFont(weight)
	-- Ưu tiên họ BuilderSans hiện đại của Roblox; fallback về Gotham nếu executor cũ
	local ok, font = pcall(function()
		if weight == "Bold" then
			return Font.fromEnum(Enum.Font.BuilderSansBold)
		elseif weight == "Medium" then
			return Font.fromEnum(Enum.Font.BuilderSansMedium)
		end
		return Font.fromEnum(Enum.Font.BuilderSans)
	end)
	if ok and font then return font end
	if weight == "Bold" then return Enum.Font.GothamBold end
	if weight == "Medium" then return Enum.Font.GothamMedium end
	return Enum.Font.Gotham
end

local FONT_REGULAR = ResolveFont("Regular")
local FONT_MEDIUM = ResolveFont("Medium")
local FONT_BOLD = ResolveFont("Bold")

local function ApplyFont(inst, weight)
	local target = (weight == "Bold" and FONT_BOLD) or (weight == "Medium" and FONT_MEDIUM) or FONT_REGULAR
	if typeof(target) == "Font" then
		pcall(function() inst.FontFace = target end)
	else
		pcall(function() inst.Font = target end)
	end
end

local function MakeDraggable(dragHandle, target, opts)
	opts = opts or {}
	local threshold = opts.DragThreshold or 4
	local dragging, moved = false, false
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
			if delta.Magnitude > threshold then moved = true end
			if moved then
				target.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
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

local Palette = {
	Red = Color3.fromRGB(220, 48, 66),
	Green = Color3.fromRGB(34, 172, 102),
	Snow = Color3.fromRGB(246, 250, 255),
	Muted = Color3.fromRGB(178, 194, 190),
	PineDark = Color3.fromRGB(17, 34, 29),
	CrimsonDark = Color3.fromRGB(44, 17, 24),
	Panel = Color3.fromRGB(20, 25, 30),
}

local IconGlyphs = {
	["hand-metal"] = "✦",
	["loader"] = "◐",
	["zap"] = "⚡",
	["shield"] = "◈",
	["shield-off"] = "◇",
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
	["box"] = "▣",
	["file-text"] = "☰",
	["info"] = "i",
	["plane"] = "✈",
}

local Theme = {
	Glass = Color3.fromRGB(13, 17, 23),
	GlassTransp = 0.16,
	Border = Palette.Red,
	BorderTransp = 0.35,
	Glow = Palette.Red,
	Primary = Palette.Snow,
	Secondary = Palette.Muted,
	SecTransp = 0,
	ElemBg = Palette.Panel,
	ElemTransp = 0.26,
	ToggleOff = Color3.fromRGB(54, 26, 33),
	SliderTrack = Color3.fromRGB(11, 16, 21),
	InputBg = Color3.fromRGB(10, 12, 16),
	SectionTransp = 0.08,
	NotifBg = Color3.fromRGB(11, 14, 19),
}

local VaporNoelLib = {}
local notifCounter = 0

function VaporNoelLib:SetTheme(custom)
	for k, v in pairs(custom or {}) do
		Theme[k] = v
	end
	Theme.Glow = Palette.Red
	Theme.Border = Palette.Green
	Theme.Primary = Palette.Snow
end

function VaporNoelLib:Notify(data)
	data = data or {}
	notifCounter += 1
	local cycle = notifCounter % 3
	local accentColor = (cycle == 1 and Palette.Red) or (cycle == 2 and Palette.Green) or Palette.Snow

	local parent = GetGuiParent()
	local gui = parent:FindFirstChild("VaporNoelNotifGui")
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "VaporNoelNotifGui"
		gui.ResetOnSpawn = false
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Parent = parent

		local holder = Instance.new("Frame")
		holder.Name = "Holder"
		holder.AnchorPoint = Vector2.new(0.5, 1)
		holder.Position = UDim2.new(0.5, 0, 1, -14)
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
	card.BackgroundTransparency = 0.1
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor
	stroke.Thickness = 1
	stroke.Transparency = 0.45
	stroke.Parent = card

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 4, 0.66, 0)
	bar.Position = UDim2.new(0, 11, 0.17, 0)
	bar.BackgroundColor3 = accentColor
	bar.BorderSizePixel = 0
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local iconLbl = Instance.new("TextLabel")
	iconLbl.BackgroundTransparency = 1
	iconLbl.Position = UDim2.new(0, 22, 0, 0)
	iconLbl.Size = UDim2.new(0, 22, 1, 0)
	iconLbl.TextSize = 16
	iconLbl.TextColor3 = accentColor
	iconLbl.Text = IconGlyphs[tostring(data.Icon or "info")] or "✦"
	ApplyFont(iconLbl, "Bold")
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
	title.Size = UDim2.new(1, -64, 0, 17)
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Palette.Snow
	title.Text = tostring(data.Title or "Notification")
	ApplyFont(title, "Bold")
	title.Parent = card

	local content = Instance.new("TextLabel")
	content.BackgroundTransparency = 1
	content.Position = UDim2.new(0, 50, 0, 27)
	content.Size = UDim2.new(1, -64, 0, 20)
	content.TextSize = 11.5
	content.TextXAlignment = Enum.TextXAlignment.Left
	content.TextColor3 = Theme.Secondary
	content.Text = tostring(data.Content or "")
	ApplyFont(content, "Regular")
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

function VaporNoelLib:CreateWindow(opts)
	opts = opts or {}
	local parent = GetGuiParent()
	local old = parent:FindFirstChild("VaporNoelUI")
	if old then pcall(function() old:Destroy() end) end

	local gui = Instance.new("ScreenGui")
	gui.Name = "VaporNoelUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent

	local width = opts.Width or 290
	local height = opts.Height or 410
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
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 20, 28)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(16, 22, 28)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 34, 28)),
	})
	grad.Rotation = 135
	grad.Parent = main

	local stroke = Instance.new("UIStroke")
	stroke.Color = Palette.Red
	stroke.Thickness = 1.2
	stroke.Transparency = 0.35
	stroke.Parent = main

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 46)
	header.BackgroundColor3 = Palette.PineDark
	header.BackgroundTransparency = 0.35
	header.BorderSizePixel = 0
	header.Parent = main

	local stripe = Instance.new("Frame")
	stripe.Size = UDim2.new(1, 0, 0, 2)
	stripe.Position = UDim2.new(0, 0, 1, -2)
	stripe.BackgroundColor3 = Palette.Red
	stripe.BorderSizePixel = 0
	stripe.Parent = header

	local titleLbl = Instance.new("TextLabel")
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 14, 0, 6)
	titleLbl.Size = UDim2.new(1, -60, 0, 18)
	titleLbl.TextSize = 14
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = Palette.Snow
	titleLbl.Text = tostring(opts.Title or "Vapor Noel")
	ApplyFont(titleLbl, "Bold")
	titleLbl.Parent = header

	local subLbl = Instance.new("TextLabel")
	subLbl.BackgroundTransparency = 1
	subLbl.Position = UDim2.new(0, 14, 0, 24)
	subLbl.Size = UDim2.new(1, -60, 0, 14)
	subLbl.TextSize = 10.5
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.TextColor3 = Color3.fromRGB(165, 232, 196)
	subLbl.Text = tostring(opts.Subtitle or "")
	ApplyFont(subLbl, "Regular")
	subLbl.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 26, 0, 26)
	closeBtn.Position = UDim2.new(1, -36, 0.5, -13)
	closeBtn.BackgroundColor3 = Palette.Red
	closeBtn.Text = "×"
	closeBtn.TextColor3 = Palette.Snow
	closeBtn.TextSize = 16
	ApplyFont(closeBtn, "Bold")
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 7)

	local tabBar = Instance.new("ScrollingFrame")
	tabBar.Size = UDim2.new(1, -16, 0, 30)
	tabBar.Position = UDim2.new(0, 8, 0, 54)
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
	body.Size = UDim2.new(1, -16, 1, -94)
	body.Position = UDim2.new(0, 8, 0, 90)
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
		tabBtn.Size = UDim2.new(0, 102, 1, 0)
		tabBtn.BackgroundColor3 = Palette.PineDark
		tabBtn.BackgroundTransparency = 0.22
		tabBtn.Text = tostring(tabOpts.Title or "Tab")
		tabBtn.TextColor3 = Palette.Snow
		tabBtn.TextSize = 11.5
		ApplyFont(tabBtn, "Medium")
		tabBtn.Parent = tabBar
		Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 7)

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.ScrollBarThickness = 2
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = body

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 7)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		local function selectTab()
			for _, t in ipairs(win.Tabs) do
				t.Page.Visible = false
				t.Button.BackgroundColor3 = Palette.PineDark
				t.Button.TextColor3 = Theme.Secondary
			end
			page.Visible = true
			tabBtn.BackgroundColor3 = Palette.Red
			tabBtn.TextColor3 = Palette.Snow
		end
		tabBtn.MouseButton1Click:Connect(selectTab)
		table.insert(win.Tabs, { Button = tabBtn, Page = page })
		if #win.Tabs == 1 then selectTab() end

		local api = {}

		function api:CreateSection(text)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -2, 0, 20)
			lbl.BackgroundTransparency = 1
			lbl.Text = "◈ " .. string.upper(tostring(text or ""))
			lbl.TextColor3 = Color3.fromRGB(130, 232, 174)
			lbl.TextSize = 10.5
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			ApplyFont(lbl, "Bold")
			lbl.Parent = page
		end

		function api:CreateButton(o)
			o = o or {}
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -2, 0, 34)
			btn.BackgroundColor3 = Palette.CrimsonDark
			btn.BackgroundTransparency = 0.2
			btn.Text = tostring(o.Name or "Button")
			btn.TextColor3 = Palette.Snow
			btn.TextSize = 12
			ApplyFont(btn, "Medium")
			btn.Parent = page
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
			local s = Instance.new("UIStroke", btn)
			s.Color = Palette.Red
			s.Transparency = 0.45
			btn.MouseButton1Click:Connect(function() if o.Callback then pcall(o.Callback) end end)
			return btn
		end

		function api:CreateToggle(o)
			o = o or {}
			local state = o.CurrentValue == true
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -2, 0, 36)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.Size = UDim2.new(1, -64, 1, 0)
			lbl.Text = tostring(o.Name or "Toggle")
			lbl.TextColor3 = Palette.Snow
			lbl.TextSize = 12
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			ApplyFont(lbl, "Medium")
			lbl.Parent = frame

			local pill = Instance.new("TextButton")
			pill.Size = UDim2.new(0, 42, 0, 21)
			pill.Position = UDim2.new(1, -50, 0.5, -10.5)
			pill.Text = ""
			pill.Parent = frame
			Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 17, 0, 17)
			knob.BackgroundColor3 = Palette.Snow
			knob.Parent = pill
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

			local function refresh(fire)
				pill.BackgroundColor3 = state and Palette.Green or Palette.Red
				knob.Position = state and UDim2.new(1, -19, 0.5, -8.5) or UDim2.new(0, 2, 0.5, -8.5)
				if fire and o.Callback then pcall(o.Callback, state) end
			end
			refresh(false)
			pill.MouseButton1Click:Connect(function() state = not state; refresh(true) end)
			return {
				Set = function(_, v) state = v == true; refresh(false) end,
				Get = function() return state end,
			}
		end

		function api:CreateInput(o)
			o = o or {}
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -2, 0, 52)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 10, 0, 5)
			lbl.Size = UDim2.new(1, -20, 0, 14)
			lbl.Text = tostring(o.Name or "Input")
			lbl.TextColor3 = Theme.Secondary
			lbl.TextSize = 10.5
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			ApplyFont(lbl, "Medium")
			lbl.Parent = frame

			local box = Instance.new("TextBox")
			box.Position = UDim2.new(0, 10, 0, 22)
			box.Size = UDim2.new(1, -20, 0, 24)
			box.BackgroundColor3 = Theme.InputBg
			box.Text = tostring(o.CurrentValue or "")
			box.PlaceholderText = tostring(o.PlaceholderText or "")
			box.TextColor3 = Palette.Snow
			box.TextSize = 11.5
			box.ClearTextOnFocus = false
			ApplyFont(box, "Regular")
			box.Parent = frame
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
			box.FocusLost:Connect(function() if o.Callback then pcall(o.Callback, box.Text) end end)
			return box
		end

		function api:CreateSlider(o)
			o = o or {}
			local minV, maxV = (o.Range or {0, 100})[1], (o.Range or {0, 100})[2]
			local inc = o.Increment or 1
			local val = math.clamp(tonumber(o.CurrentValue) or minV, minV, maxV)

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -2, 0, 44)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 10, 0, 5)
			lbl.Size = UDim2.new(1, -20, 0, 15)
			lbl.Text = string.format("%s: %s", tostring(o.Name or "Slider"), tostring(val))
			lbl.TextColor3 = Palette.Snow
			lbl.TextSize = 11.5
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			ApplyFont(lbl, "Medium")
			lbl.Parent = frame

			local track = Instance.new("Frame")
			track.Position = UDim2.new(0, 10, 0, 27)
			track.Size = UDim2.new(1, -20, 0, 7)
			track.BackgroundColor3 = Theme.SliderTrack
			track.Parent = frame
			Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 1e-6), 0, 1, 0)
			fill.BackgroundColor3 = Palette.Green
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
			o = o or {}
			local options = o.Options or {}
			local current = o.CurrentOption or options[1] or ""
			local expanded = false

			local container = Instance.new("Frame")
			container.Size = UDim2.new(1, -2, 0, 34)
			container.BackgroundTransparency = 1
			container.ClipsDescendants = true
			container.Parent = page

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, 0, 0, 34)
			btn.BackgroundColor3 = Palette.PineDark
			btn.BackgroundTransparency = 0.22
			btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
			btn.TextColor3 = Palette.Snow
			btn.TextSize = 11.5
			ApplyFont(btn, "Medium")
			btn.Parent = container
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

			local list = Instance.new("Frame")
			list.Position = UDim2.new(0, 0, 0, 38)
			list.Size = UDim2.new(1, 0, 0, #options * 26)
			list.BackgroundTransparency = 1
			list.Parent = container
			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 3)
			layout.Parent = list

			for _, opt in ipairs(options) do
				local item = Instance.new("TextButton")
				item.Size = UDim2.new(1, 0, 0, 24)
				item.BackgroundColor3 = Theme.InputBg
				item.Text = tostring(opt)
				item.TextColor3 = Theme.Secondary
				item.TextSize = 11
				ApplyFont(item, "Regular")
				item.Parent = list
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)
				item.MouseButton1Click:Connect(function()
					current = opt
					btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
					expanded = false
					container.Size = UDim2.new(1, -2, 0, 34)
					if o.Callback then pcall(o.Callback, current) end
				end)
			end
			btn.MouseButton1Click:Connect(function()
				expanded = not expanded
				container.Size = UDim2.new(1, -2, 0, expanded and (42 + #options * 27) or 34)
			end)
		end

		function api:CreateKeybind(o)
			o = o or {}
			local key = o.CurrentKeybind
			local listening = false
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -2, 0, 34)
			btn.BackgroundColor3 = Theme.ElemBg
			btn.BackgroundTransparency = Theme.ElemTransp
			btn.TextColor3 = Palette.Snow
			btn.TextSize = 11.5
			ApplyFont(btn, "Medium")
			btn.Parent = page
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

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
		o = o or {}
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
		local pillWidth = math.clamp(74 + #text * 6.5, 96, 230)

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, pillWidth, 0, sz)
		pill.Position = o.Position or UDim2.new(1, -140, 0, 20)
		pill.BackgroundColor3 = isRed and Palette.CrimsonDark or Palette.PineDark
		pill.BackgroundTransparency = 0.14
		pill.Text = ""
		pill.AutoButtonColor = false
		pill.ZIndex = o.ZIndex or 100
		pill.Parent = gui
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local pStroke = Instance.new("UIStroke")
		pStroke.Color = isRed and Palette.Red or Palette.Green
		pStroke.Thickness = 1.25
		pStroke.Transparency = 0.25
		pStroke.Parent = pill

		local iconLbl = Instance.new("TextLabel")
		iconLbl.BackgroundTransparency = 1
		iconLbl.Position = UDim2.new(0, 12, 0, 0)
		iconLbl.Size = UDim2.new(0, 22, 1, 0)
		iconLbl.TextSize = 13
		iconLbl.TextColor3 = isRed and Color3.fromRGB(255, 170, 180) or Color3.fromRGB(145, 244, 190)
		iconLbl.Text = IconGlyphs[tostring(o.Icon or "hand-metal")] or "✦"
		iconLbl.ZIndex = (o.ZIndex or 100) + 1
		ApplyFont(iconLbl, "Bold")
		iconLbl.Parent = pill

		local txtLbl = Instance.new("TextLabel")
		txtLbl.BackgroundTransparency = 1
		txtLbl.Position = UDim2.new(0, 36, 0, 0)
		txtLbl.Size = UDim2.new(1, -46, 1, 0)
		txtLbl.TextSize = 11.5
		txtLbl.TextXAlignment = Enum.TextXAlignment.Center
		txtLbl.TextColor3 = Palette.Snow
		txtLbl.Text = text
		txtLbl.ZIndex = (o.ZIndex or 100) + 1
		ApplyFont(txtLbl, "Bold")
		txtLbl.Parent = pill

		MakeDraggable(pill, pill, {
			DragThreshold = o.DragThreshold or 4,
			OnClick = o.ClickCallback,
		})

		return {
			Instance = pill,
			SetPosition = function(_, pos) pill.Position = pos end,
		}
	end

	return win
end

return VaporNoelLib
