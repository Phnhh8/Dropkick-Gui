-- VaporNoelLib.lua (99% Vapor layout & API + subtle Noel theme)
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

local function GetFont(weight)
	local ok, f = pcall(function()
		if weight == "Bold" then return Font.fromEnum(Enum.Font.GothamBold) end
		if weight == "SemiBold" then return Font.fromEnum(Enum.Font.GothamMedium) end
		return Font.fromEnum(Enum.Font.Gotham)
	end)
	if ok and f then return f end
	return Enum.Font.Gotham
end

local function ApplyTextStyle(obj, size, weight, color, transp)
	obj.TextSize = size
	obj.TextColor3 = color
	obj.TextTransparency = transp or 0
	local fontObj = GetFont(weight)
	if typeof(fontObj) == "Font" then
		pcall(function() obj.FontFace = fontObj end)
	end
end

local function MakeDraggable(handle, target, opts)
	opts = opts or {}
	local threshold = opts.DragThreshold or 4
	local dragging, moved = false, false
	local startInputPos, startTargetPos, activeInput

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			activeInput = input
			startInputPos = input.Position
			startTargetPos = target.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging or input ~= activeInput then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - startInputPos
			if delta.Magnitude > threshold then moved = true end
			if moved then
				target.Position = UDim2.new(
					startTargetPos.X.Scale, startTargetPos.X.Offset + delta.X,
					startTargetPos.Y.Scale, startTargetPos.Y.Offset + delta.Y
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

local NoelAccent = {
	Red = Color3.fromRGB(224, 58, 74),
	Green = Color3.fromRGB(42, 178, 112),
	Snow = Color3.fromRGB(240, 247, 255),
}

local IconGlyphs = {
	["hand-metal"] = "❄",
	["loader"] = "✳",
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
	Glass = Color3.fromRGB(8, 12, 20),
	GlassTransp = 0.32,
	Border = Color3.fromRGB(36, 54, 78),
	BorderTransp = 0.45,
	Glow = NoelAccent.Red,
	Primary = Color3.fromRGB(235, 245, 255),
	Secondary = Color3.fromRGB(152, 172, 192),
	SecTransp = 0,
	ElemBg = Color3.fromRGB(15, 22, 35),
	ElemTransp = 0.48,
	ElemHoverTransp = 0.25,
	ElemBdrTransp = 0.70,
	ToggleOff = Color3.fromRGB(34, 24, 32),
	SliderTrack = Color3.fromRGB(10, 15, 25),
	InputBg = Color3.fromRGB(6, 8, 14),
	SectionTransp = 0.25,
	NotifBg = Color3.fromRGB(4, 6, 10),
	NoelSnow = true,
}

local VaporNoel = {}
local notifSeq = 0

function VaporNoel:SetTheme(custom)
	for k, v in pairs(custom or {}) do
		Theme[k] = v
	end
end

local function AttachSubtleSnow(parentFrame)
	if Theme.NoelSnow == false then return end
	local snowLayer = Instance.new("Frame")
	snowLayer.Name = "NoelSnowLayer"
	snowLayer.Size = UDim2.new(1, 0, 1, 0)
	snowLayer.BackgroundTransparency = 1
	snowLayer.ClipsDescendants = true
	snowLayer.ZIndex = 2
	snowLayer.Parent = parentFrame

	local flakes = {}
	for i = 1, 12 do
		local flake = Instance.new("Frame")
		local sz = (i % 3 == 0) and 3 or 2
		flake.Size = UDim2.new(0, sz, 0, sz)
		flake.Position = UDim2.new(math.random(), 0, math.random(), 0)
		flake.BackgroundColor3 = NoelAccent.Snow
		flake.BackgroundTransparency = 0.55 + (i % 3) * 0.12
		flake.BorderSizePixel = 0
		flake.ZIndex = 2
		flake.Parent = snowLayer
		Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)
		table.insert(flakes, {
			gui = flake,
			speed = 10 + (i % 5) * 4,
			drift = (i % 2 == 0 and 1 or -1) * (4 + (i % 3) * 2),
			phase = i * 0.7,
		})
	end

	local elapsed = 0
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not snowLayer.Parent then
			if conn then conn:Disconnect() end
			return
		end
		elapsed += dt
		local h = math.max(snowLayer.AbsoluteSize.Y, 1)
		local w = math.max(snowLayer.AbsoluteSize.X, 1)
		for _, f in ipairs(flakes) do
			local y = (f.gui.Position.Y.Offset + f.speed * dt) % h
			local x = (f.gui.Position.X.Offset + math.sin(elapsed + f.phase) * f.drift * dt) % w
			f.gui.Position = UDim2.new(0, x, 0, y)
		end
	end)
end

function VaporNoel:Notify(data)
	data = data or {}
	notifSeq += 1
	local idx = notifSeq % 3
	local barColor = (idx == 1 and NoelAccent.Red) or (idx == 2 and NoelAccent.Green) or NoelAccent.Snow

	local parent = GetGuiParent()
	local gui = parent:FindFirstChild("VaporNoelNotif")
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "VaporNoelNotif"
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
		layout.Padding = UDim.new(0, 7)
		layout.Parent = holder
	end

	local holder = gui:FindFirstChild("Holder")
	if not holder then return end

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = Theme.NotifBg
	card.BackgroundTransparency = 0.12
	card.BorderSizePixel = 0
	card.ClipsDescendants = true
	card.Parent = holder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Border
	stroke.Thickness = 1
	stroke.Transparency = 0.55
	stroke.Parent = card

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 3, 0.62, 0)
	accent.Position = UDim2.new(0, 10, 0.19, 0)
	accent.BackgroundColor3 = barColor
	accent.BorderSizePixel = 0
	accent.Parent = card
	Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

	local iconLbl = Instance.new("TextLabel")
	iconLbl.BackgroundTransparency = 1
	iconLbl.Position = UDim2.new(0, 20, 0, 0)
	iconLbl.Size = UDim2.new(0, 24, 1, 0)
	iconLbl.Text = IconGlyphs[tostring(data.Icon or "info")] or "❄"
	ApplyTextStyle(iconLbl, 16, "Bold", barColor, 0)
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
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = tostring(data.Title or "Notification")
	ApplyTextStyle(title, 12.5, "Bold", Theme.Primary, 0)
	title.Parent = card

	local content = Instance.new("TextLabel")
	content.BackgroundTransparency = 1
	content.Position = UDim2.new(0, 50, 0, 28)
	content.Size = UDim2.new(1, -64, 0, 19)
	content.TextXAlignment = Enum.TextXAlignment.Left
	content.Text = tostring(data.Content or "")
	ApplyTextStyle(content, 11.5, "Regular", Theme.Secondary, Theme.SecTransp)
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

function VaporNoel:CreateWindow(opts)
	opts = opts or {}
	local parent = GetGuiParent()
	local old = parent:FindFirstChild("VaporNoelUI")
	if old then pcall(function() old:Destroy() end) end

	local gui = Instance.new("ScreenGui")
	gui.Name = "VaporNoelUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = parent

	local width = opts.Width or 285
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
	Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 16, 22)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(10, 15, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 32, 26)),
	})
	grad.Rotation = 135
	grad.Parent = main

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Border
	stroke.Thickness = 1
	stroke.Transparency = Theme.BorderTransp
	stroke.Parent = main

	AttachSubtleSnow(main)

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundColor3 = Theme.ElemBg
	header.BackgroundTransparency = 0.35
	header.BorderSizePixel = 0
	header.ZIndex = 4
	header.Parent = main

	local noelTrim = Instance.new("Frame")
	noelTrim.Size = UDim2.new(1, 0, 0, 2)
	noelTrim.Position = UDim2.new(0, 0, 1, -2)
	noelTrim.BackgroundColor3 = NoelAccent.Red
	noelTrim.BorderSizePixel = 0
	noelTrim.ZIndex = 5
	noelTrim.Parent = header

	local titleLbl = Instance.new("TextLabel")
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 12, 0, 5)
	titleLbl.Size = UDim2.new(1, -60, 0, 18)
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 5
	titleLbl.Text = tostring(opts.Title or "Emote Fling")
	ApplyTextStyle(titleLbl, 13, "Bold", Theme.Primary, 0)
	titleLbl.Parent = header

	local subLbl = Instance.new("TextLabel")
	subLbl.BackgroundTransparency = 1
	subLbl.Position = UDim2.new(0, 12, 0, 23)
	subLbl.Size = UDim2.new(1, -60, 0, 14)
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 5
	subLbl.Text = tostring(opts.Subtitle or "Noel Edition")
	ApplyTextStyle(subLbl, 10, "Regular", Theme.Secondary, Theme.SecTransp)
	subLbl.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 26, 0, 26)
	closeBtn.Position = UDim2.new(1, -35, 0.5, -13)
	closeBtn.BackgroundColor3 = NoelAccent.Red
	closeBtn.BackgroundTransparency = 0.2
	closeBtn.ZIndex = 5
	closeBtn.Text = "×"
	ApplyTextStyle(closeBtn, 15, "Bold", NoelAccent.Snow, 0)
	closeBtn.Parent = header
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	local tabBar = Instance.new("ScrollingFrame")
	tabBar.Size = UDim2.new(1, -14, 0, 28)
	tabBar.Position = UDim2.new(0, 7, 0, 50)
	tabBar.BackgroundTransparency = 1
	tabBar.ScrollBarThickness = 2
	tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
	tabBar.ZIndex = 4
	tabBar.Parent = main
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.Parent = tabBar

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -14, 1, -86)
	body.Position = UDim2.new(0, 7, 0, 82)
	body.BackgroundTransparency = 1
	body.ZIndex = 4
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
		tabBtn.Size = UDim2.new(0, 98, 1, 0)
		tabBtn.BackgroundColor3 = Theme.ElemBg
		tabBtn.BackgroundTransparency = Theme.ElemTransp
		tabBtn.ZIndex = 5
		tabBtn.Text = tostring(tabOpts.Title or "Tab")
		ApplyTextStyle(tabBtn, 11, "SemiBold", Theme.Secondary, 0)
		tabBtn.Parent = tabBar
		Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.ScrollBarThickness = 2
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.ZIndex = 4
		page.Parent = body

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		local function selectTab()
			for _, t in ipairs(win.Tabs) do
				t.Page.Visible = false
				t.Button.BackgroundColor3 = Theme.ElemBg
				t.Button.TextColor3 = Theme.Secondary
			end
			page.Visible = true
			tabBtn.BackgroundColor3 = NoelAccent.Red
			tabBtn.TextColor3 = NoelAccent.Snow
		end
		tabBtn.MouseButton1Click:Connect(selectTab)
		table.insert(win.Tabs, { Button = tabBtn, Page = page })
		if #win.Tabs == 1 then selectTab() end

		local api = {}

		function api:CreateSection(text)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -2, 0, 18)
			lbl.BackgroundTransparency = 1
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 5
			lbl.Text = string.upper(tostring(text or ""))
			ApplyTextStyle(lbl, 10, "Bold", NoelAccent.Green, Theme.SectionTransp)
			lbl.Parent = page
		end

		function api:CreateButton(o)
			o = o or {}
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -2, 0, 32)
			btn.BackgroundColor3 = Theme.ElemBg
			btn.BackgroundTransparency = Theme.ElemTransp
			btn.ZIndex = 5
			btn.Text = tostring(o.Name or "Button")
			ApplyTextStyle(btn, 11.5, "SemiBold", Theme.Primary, 0)
			btn.Parent = page
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
			local s = Instance.new("UIStroke", btn)
			s.Color = NoelAccent.Red
			s.Transparency = Theme.ElemBdrTransp
			btn.MouseButton1Click:Connect(function() if o.Callback then pcall(o.Callback) end end)
			return btn
		end

		function api:CreateToggle(o)
			o = o or {}
			local state = o.CurrentValue == true
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -2, 0, 34)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.ZIndex = 5
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 10, 0, 0)
			lbl.Size = UDim2.new(1, -60, 1, 0)
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 6
			lbl.Text = tostring(o.Name or "Toggle")
			ApplyTextStyle(lbl, 11.5, "SemiBold", Theme.Primary, 0)
			lbl.Parent = frame

			local pill = Instance.new("TextButton")
			pill.Size = UDim2.new(0, 40, 0, 20)
			pill.Position = UDim2.new(1, -48, 0.5, -10)
			pill.ZIndex = 6
			pill.Text = ""
			pill.Parent = frame
			Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 16, 0, 16)
			knob.BackgroundColor3 = NoelAccent.Snow
			knob.ZIndex = 7
			knob.Parent = pill
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

			local function refresh(fire)
				pill.BackgroundColor3 = state and NoelAccent.Green or Theme.ToggleOff
				knob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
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
			frame.Size = UDim2.new(1, -2, 0, 48)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.ZIndex = 5
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 9, 0, 4)
			lbl.Size = UDim2.new(1, -18, 0, 14)
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 6
			lbl.Text = tostring(o.Name or "Input")
			ApplyTextStyle(lbl, 10, "SemiBold", Theme.Secondary, Theme.SecTransp)
			lbl.Parent = frame

			local box = Instance.new("TextBox")
			box.Position = UDim2.new(0, 9, 0, 20)
			box.Size = UDim2.new(1, -18, 0, 22)
			box.BackgroundColor3 = Theme.InputBg
			box.PlaceholderText = tostring(o.PlaceholderText or "")
			box.ClearTextOnFocus = false
			box.ZIndex = 6
			box.Text = tostring(o.CurrentValue or "")
			ApplyTextStyle(box, 11, "Regular", Theme.Primary, 0)
			box.Parent = frame
			Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
			box.FocusLost:Connect(function() if o.Callback then pcall(o.Callback, box.Text) end end)
			return box
		end

		function api:CreateSlider(o)
			o = o or {}
			local minV, maxV = (o.Range or {0, 100})[1], (o.Range or {0, 100})[2]
			local inc = o.Increment or 1
			local val = math.clamp(tonumber(o.CurrentValue) or minV, minV, maxV)

			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, -2, 0, 42)
			frame.BackgroundColor3 = Theme.ElemBg
			frame.BackgroundTransparency = Theme.ElemTransp
			frame.ZIndex = 5
			frame.Parent = page
			Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.new(0, 9, 0, 4)
			lbl.Size = UDim2.new(1, -18, 0, 15)
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 6
			lbl.Text = string.format("%s: %s", tostring(o.Name or "Slider"), tostring(val))
			ApplyTextStyle(lbl, 11, "SemiBold", Theme.Primary, 0)
			lbl.Parent = frame

			local track = Instance.new("Frame")
			track.Position = UDim2.new(0, 9, 0, 26)
			track.Size = UDim2.new(1, -18, 0, 7)
			track.BackgroundColor3 = Theme.SliderTrack
			track.ZIndex = 6
			track.Parent = frame
			Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.new((val - minV) / math.max(maxV - minV, 1e-6), 0, 1, 0)
			fill.BackgroundColor3 = NoelAccent.Red
			fill.ZIndex = 7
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
			container.Size = UDim2.new(1, -2, 0, 32)
			container.BackgroundTransparency = 1
			container.ClipsDescendants = true
			container.ZIndex = 5
			container.Parent = page

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, 0, 0, 32)
			btn.BackgroundColor3 = Theme.ElemBg
			btn.BackgroundTransparency = Theme.ElemTransp
			btn.ZIndex = 6
			btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
			ApplyTextStyle(btn, 11, "SemiBold", Theme.Primary, 0)
			btn.Parent = container
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

			local list = Instance.new("Frame")
			list.Position = UDim2.new(0, 0, 0, 36)
			list.Size = UDim2.new(1, 0, 0, #options * 26)
			list.BackgroundTransparency = 1
			list.ZIndex = 6
			list.Parent = container
			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, 2)
			layout.Parent = list

			for _, opt in ipairs(options) do
				local item = Instance.new("TextButton")
				item.Size = UDim2.new(1, 0, 0, 24)
				item.BackgroundColor3 = Theme.InputBg
				item.ZIndex = 7
				item.Text = tostring(opt)
				ApplyTextStyle(item, 11, "Regular", Theme.Secondary, 0)
				item.Parent = list
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 5)
				item.MouseButton1Click:Connect(function()
					current = opt
					btn.Text = string.format("%s: %s", tostring(o.Name or "Dropdown"), tostring(current))
					expanded = false
					container.Size = UDim2.new(1, -2, 0, 32)
					if o.Callback then pcall(o.Callback, current) end
				end)
			end
			btn.MouseButton1Click:Connect(function()
				expanded = not expanded
				container.Size = UDim2.new(1, -2, 0, expanded and (40 + #options * 26) or 32)
			end)
		end

		function api:CreateKeybind(o)
			o = o or {}
			local key = o.CurrentKeybind
			local listening = false
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -2, 0, 32)
			btn.BackgroundColor3 = Theme.ElemBg
			btn.BackgroundTransparency = Theme.ElemTransp
			btn.ZIndex = 5
			ApplyTextStyle(btn, 11, "SemiBold", Theme.Primary, 0)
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
		o = o or {}
		return tabApi:CreateKeybind({
			Name = o.Name or "Toggle UI",
			CurrentKeybind = o.CurrentKeybind or toggleKey,
			Callback = function(k) toggleKey = k; if o.Callback then pcall(o.Callback, k) end end,
		})
	end

	local fabSeq = 0
	function win:CreateFloatingButton(o)
		o = o or {}
		fabSeq += 1
		local mode = fabSeq % 3
		local accent = (mode == 1 and NoelAccent.Red) or (mode == 2 and NoelAccent.Green) or NoelAccent.Snow
		local sz = o.Size or 34
		local text = tostring(o.Text or "FAB")
		local pillWidth = math.clamp(74 + #text * 6.5, 96, 230)

		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, pillWidth, 0, sz)
		pill.Position = o.Position or UDim2.new(1, -140, 0, 20)
		pill.BackgroundColor3 = Theme.Glass
		pill.BackgroundTransparency = 0.22
		pill.Text = ""
		pill.AutoButtonColor = false
		pill.ZIndex = o.ZIndex or 100
		pill.Parent = gui
		Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

		local pStroke = Instance.new("UIStroke")
		pStroke.Color = accent
		pStroke.Thickness = 1.2
		pStroke.Transparency = 0.32
		pStroke.Parent = pill

		local iconLbl = Instance.new("TextLabel")
		iconLbl.BackgroundTransparency = 1
		iconLbl.Position = UDim2.new(0, 12, 0, 0)
		iconLbl.Size = UDim2.new(0, 22, 1, 0)
		iconLbl.ZIndex = (o.ZIndex or 100) + 1
		iconLbl.Text = IconGlyphs[tostring(o.Icon or "hand-metal")] or "❄"
		ApplyTextStyle(iconLbl, 13, "Bold", accent, 0)
		iconLbl.Parent = pill

		local txtLbl = Instance.new("TextLabel")
		txtLbl.BackgroundTransparency = 1
		txtLbl.Position = UDim2.new(0, 36, 0, 0)
		txtLbl.Size = UDim2.new(1, -46, 1, 0)
		txtLbl.TextXAlignment = Enum.TextXAlignment.Center
		txtLbl.ZIndex = (o.ZIndex or 100) + 1
		txtLbl.Text = text
		ApplyTextStyle(txtLbl, 11.5, "Bold", Theme.Primary, 0)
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

return VaporNoel
