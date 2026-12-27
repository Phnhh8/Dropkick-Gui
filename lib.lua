local TS, UIS, CG = game:GetService("TweenService"), game:GetService("UserInputService"), game:GetService("CoreGui")
local IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
local VaporLens = {}; VaporLens.__index = VaporLens
local Theme = { Background = Color3.fromRGB(13,18,28), Header = Color3.fromRGB(18,25,38), ElementBg = Color3.fromRGB(20,29,44), Accent = Color3.fromRGB(36,134,255), AccentDark = Color3.fromRGB(24,52,92), TextPrimary = Color3.fromRGB(240,244,250), TextSecondary = Color3.fromRGB(140,155,180), Stroke = Color3.fromRGB(35,50,75), ToggleOff = Color3.fromRGB(45,55,72) }

function VaporLens:SetTheme(t) if type(t)=="table" then for k,v in pairs(t) do if Theme[k]~=nil then Theme[k]=v end end end end
local function Create(c, p, k) local i=Instance.new(c); for a,b in pairs(p or {}) do i[a]=b end; for _,x in ipairs(k or {}) do x.Parent=i end; return i end
local function Tween(o, p, t) local tw=TS:Create(o, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p); tw:Play(); return tw end

function VaporLens:CreateWindow(cfg)
	cfg = cfg or {}
	local TitleText, SubTitleText, ToggleKey = cfg.Title or cfg.Name or "EMOTE FLING", cfg.Subtitle or cfg.SubTitle or "Have flings", cfg.ToggleKey or Enum.KeyCode.K
	local ShowOnPC = cfg.ShowOnPC ~= nil and cfg.ShowOnPC or false
	local PGui = (gethui and gethui()) or CG
	if PGui:FindFirstChild("VaporLensUI") then PGui.VaporLensUI:Destroy() end

	local SGui = Create("ScreenGui", { Name = "VaporLensUI", Parent = PGui, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ResetOnSpawn = false })
	local Main = Create("Frame", { Name = "MainFrame", Parent = SGui, BackgroundColor3 = Theme.Background, Position = UDim2.new(0,20,0.5,-210), Size = UDim2.new(0,275,0,420), Visible = IsMobile and true or ShowOnPC, ClipsDescendants = true }, { Create("UICorner", { CornerRadius = UDim.new(0,14) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
	local Header = Create("Frame", { Name = "Header", Parent = Main, BackgroundColor3 = Theme.Header, BackgroundTransparency = 0.4, Size = UDim2.new(1,0,0,58) }, { Create("UICorner", { CornerRadius = UDim.new(0,14) }) })
	Create("Frame", { Parent = Header, BackgroundColor3 = Theme.AccentDark, Position = UDim2.new(0,14,0.5,-17), Size = UDim2.new(0,34,0,34) }, { Create("UICorner", { CornerRadius = UDim.new(0,8) }), Create("UIStroke", { Color = Theme.Accent, Thickness = 1 }), Create("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Font = Enum.Font.GothamBold, Text = "V", TextColor3 = Theme.Accent, TextSize = 16 }) })
	Create("TextLabel", { Parent = Header, BackgroundTransparency = 1, Position = UDim2.new(0,58,0,12), Size = UDim2.new(1,-95,0,18), Font = Enum.Font.GothamBold, Text = TitleText, TextColor3 = Theme.TextPrimary, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left })
	Create("TextLabel", { Parent = Header, BackgroundTransparency = 1, Position = UDim2.new(0,58,0,30), Size = UDim2.new(1,-95,0,14), Font = Enum.Font.Gotham, Text = SubTitleText, TextColor3 = Theme.TextSecondary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left })
	local MinBtn = Create("TextButton", { Parent = Header, BackgroundTransparency = 1, Position = UDim2.new(1,-36,0.5,-12), Size = UDim2.new(0,24,0,24), Font = Enum.Font.GothamBold, Text = "↓", TextColor3 = Theme.TextSecondary, TextSize = 14 })
	local Min = false
	MinBtn.MouseButton1Click:Connect(function() Min = not Min; MinBtn.Text = Min and "↑" or "↓"; Tween(Main, { Size = Min and UDim2.new(0,275,0,58) or UDim2.new(0,275,0,420) }, 0.25) end)

	local drag, dIn, dSt, sPos
	Header.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true; dSt = i.Position; sPos = Main.Position end end)
	Header.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end end)
	UIS.InputChanged:Connect(function(i) if i == dIn and drag then local d = i.Position - dSt; Main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end end)

	local Cont = Create("ScrollingFrame", { Name = "Container", Parent = Main, BackgroundTransparency = 1, Position = UDim2.new(0,0,0,62), Size = UDim2.new(1,0,1,-68), CanvasSize = UDim2.new(0,0,0,0), ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y }, { Create("UIListLayout", { Padding = UDim.new(0,8), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }), Create("UIPadding", { PaddingTop = UDim.new(0,4), PaddingBottom = UDim.new(0,10) }) })
	local FloatHolder = Create("Frame", { Name = "FloatingButtons", Parent = SGui, BackgroundTransparency = 1, Position = UDim2.new(1,-185,0,15), Size = UDim2.new(0,170,0.75,0), Visible = IsMobile }, { Create("UIListLayout", { Padding = UDim.new(0,8), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }), Create("UIScale", { Name = "ScaleObj", Scale = 0.85 }) })
	local NotifHolder = Create("Frame", { Name = "Notifications", Parent = SGui, BackgroundTransparency = 1, Position = UDim2.new(1,-240,1,-120), Size = UDim2.new(0,225,0,105) }, { Create("UIListLayout", { Padding = UDim.new(0,6), VerticalAlignment = Enum.VerticalAlignment.Bottom }) })

	UIS.InputBegan:Connect(function(i, gpe) if not gpe and i.KeyCode == ToggleKey then Main.Visible = not Main.Visible end end)

	local Win = { NotificationsEnabled = true, CurrentToggleKey = ToggleKey }
	function Win:SetTheme(t) VaporLens:SetTheme(t) end
	function Win:Notify(title, desc, dur)
		if not self.NotificationsEnabled then return end
		dur = dur or 3
		local N = Create("Frame", { Parent = NotifHolder, BackgroundColor3 = Theme.Background, Size = UDim2.new(1,0,0,46), ClipsDescendants = true }, {
			Create("UICorner", { CornerRadius = UDim.new(0,8) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }),
			Create("Frame", { BackgroundColor3 = Theme.Accent, Position = UDim2.new(0,8,0,8), Size = UDim2.new(0,3,1,-16) }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }) }),
			Create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0,18,0,6), Size = UDim2.new(1,-24,0,16), Font = Enum.Font.GothamBold, Text = title, TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }),
			Create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0,18,0,22), Size = UDim2.new(1,-24,0,16), Font = Enum.Font.Gotham, Text = desc, TextColor3 = Theme.TextSecondary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left })
		})
		task.delay(dur, function() if N and N.Parent then Tween(N, { BackgroundTransparency = 1 }, 0.3); task.wait(0.3); N:Destroy() end end)
	end
	function Win:AddSection(t) Create("TextLabel", { Parent = Cont, BackgroundTransparency = 1, Size = UDim2.new(0,245,0,18), Font = Enum.Font.GothamBold, Text = string.upper(tostring(t)), TextColor3 = Theme.TextSecondary, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }) end
	function Win:AddButton(t, cb)
		cb = cb or function() end
		local B = Create("TextButton", { Parent = Cont, BackgroundColor3 = Theme.ElementBg, Size = UDim2.new(0,248,0,38), Font = Enum.Font.GothamMedium, Text = t, TextColor3 = Theme.TextPrimary, TextSize = 12 }, { Create("UICorner", { CornerRadius = UDim.new(0,10) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
		B.MouseButton1Click:Connect(function() Tween(B, { BackgroundColor3 = Theme.AccentDark }, 0.1); task.delay(0.1, function() Tween(B, { BackgroundColor3 = Theme.ElementBg }, 0.15) end); cb() end)
	end
	function Win:AddToggle(t, def, cb)
		local st = def or false; cb = cb or function() end
		local Card = Create("Frame", { Parent = Cont, BackgroundColor3 = Theme.ElementBg, Size = UDim2.new(0,248,0,42) }, { Create("UICorner", { CornerRadius = UDim.new(0,10) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
		Create("TextLabel", { Parent = Card, BackgroundTransparency = 1, Position = UDim2.new(0,12,0,0), Size = UDim2.new(1,-60,1,0), Font = Enum.Font.GothamMedium, Text = t, TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left })
		local Sw = Create("TextButton", { Parent = Card, BackgroundColor3 = st and Theme.Accent or Theme.ToggleOff, Position = UDim2.new(1,-46,0.5,-10), Size = UDim2.new(0,36,0,20), Text = "" }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }) })
		local Knob = Create("Frame", { Parent = Sw, BackgroundColor3 = Color3.new(1,1,1), Position = st and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8), Size = UDim2.new(0,16,0,16) }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }) })
		local function Set(v) st = v; Tween(Sw, { BackgroundColor3 = st and Theme.Accent or Theme.ToggleOff }, 0.18); Tween(Knob, { Position = st and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8) }, 0.18); cb(st) end
		Sw.MouseButton1Click:Connect(function() Set(not st) end)
		return { Set = Set }
	end
	function Win:AddKeybind(t, defK, cb)
		local curK = defK or Enum.KeyCode.T; local bind = false; cb = cb or function() end
		local Card = Create("Frame", { Parent = Cont, BackgroundColor3 = Theme.ElementBg, Size = UDim2.new(0,248,0,42) }, { Create("UICorner", { CornerRadius = UDim.new(0,10) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
		Create("TextLabel", { Parent = Card, BackgroundTransparency = 1, Position = UDim2.new(0,12,0,0), Size = UDim2.new(1,-90,1,0), Font = Enum.Font.GothamMedium, Text = t, TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left })
		local KBtn = Create("TextButton", { Parent = Card, BackgroundColor3 = Theme.AccentDark, Position = UDim2.new(1,-76,0.5,-12), Size = UDim2.new(0,66,0,24), Font = Enum.Font.GothamBold, Text = curK.Name, TextColor3 = Theme.Accent, TextSize = 11 }, { Create("UICorner", { CornerRadius = UDim.new(0,6) }), Create("UIStroke", { Color = Theme.Accent, Thickness = 1 }) })
		KBtn.MouseButton1Click:Connect(function() bind = true; KBtn.Text = "..." end)
		UIS.InputBegan:Connect(function(i, gpe)
			if bind and i.UserInputType == Enum.UserInputType.Keyboard then curK = i.KeyCode; KBtn.Text = curK.Name; bind = false; if t == "Toggle UI Visibility" then ToggleKey = curK end
			elseif not gpe and not bind and i.KeyCode == curK then cb(curK) end
		end)
	end
	function Win:AddSlider(t, min, max, def, cb)
		local val = math.clamp(def or min, min, max); cb = cb or function() end
		local Card = Create("Frame", { Parent = Cont, BackgroundColor3 = Theme.ElementBg, Size = UDim2.new(0,248,0,54) }, { Create("UICorner", { CornerRadius = UDim.new(0,10) }), Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }) })
		Create("TextLabel", { Parent = Card, BackgroundTransparency = 1, Position = UDim2.new(0,12,0,6), Size = UDim2.new(1,-60,0,18), Font = Enum.Font.GothamMedium, Text = t, TextColor3 = Theme.TextPrimary, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left })
		local VLabel = Create("TextLabel", { Parent = Card, BackgroundTransparency = 1, Position = UDim2.new(1,-52,0,6), Size = UDim2.new(0,40,0,18), Font = Enum.Font.GothamBold, Text = tostring(val), TextColor3 = Theme.Accent, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right })
		local Track = Create("TextButton", { Parent = Card, BackgroundColor3 = Theme.ToggleOff, Position = UDim2.new(0,12,0,34), Size = UDim2.new(1,-24,0,5), Text = "" }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }) })
		local Fill = Create("Frame", { Parent = Track, BackgroundColor3 = Theme.Accent, Size = UDim2.new((val-min)/(max-min),0,1,0) }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }) })
		Create("Frame", { Parent = Fill, BackgroundColor3 = Color3.new(1,1,1), Position = UDim2.new(1,-6,0.5,-6), Size = UDim2.new(0,12,0,12) }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }) })
		local slide = false
		local function Upd(i) local pos = math.clamp((i.Position.X - Track.AbsolutePosition.X)/Track.AbsoluteSize.X,0,1); val = math.floor((min+(max-min)*pos)*10+0.5)/10; Fill.Size = UDim2.new(pos,0,1,0); VLabel.Text = tostring(val); cb(val) end
		Track.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then slide = true; Upd(i) end end)
		UIS.InputChanged:Connect(function(i) if slide and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then Upd(i) end end)
		UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then slide = false end end)
	end
	function Win:AddFloatingButton(t, cb)
		cb = cb or function() end
		local Pill = Create("TextButton", { Parent = FloatHolder, BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.1, Size = UDim2.new(0,155,0,34), Text = "" }, {
			Create("UICorner", { CornerRadius = UDim.new(1,0) }), Create("UIStroke", { Color = Theme.Accent, Thickness = 1.2 }),
			Create("Frame", { BackgroundColor3 = Theme.AccentDark, Position = UDim2.new(0,4,0.5,-13), Size = UDim2.new(0,26,0,26) }, { Create("UICorner", { CornerRadius = UDim.new(1,0) }), Create("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1,0,1,0), Font = Enum.Font.GothamBold, Text = "⚡", TextColor3 = Theme.Accent, TextSize = 12 }) }),
			Create("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0,36,0,0), Size = UDim2.new(1,-44,1,0), Font = Enum.Font.GothamBold, Text = t, TextColor3 = Theme.TextPrimary, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
		})
		Pill.MouseButton1Click:Connect(function() Tween(Pill, { BackgroundColor3 = Theme.AccentDark }, 0.1); task.delay(0.1, function() Tween(Pill, { BackgroundColor3 = Theme.Background }, 0.15) end); cb() end)
	end
	function Win:SetFloatingVisible(v) FloatHolder.Visible = v end
	function Win:SetFloatingScale(s) FloatHolder.ScaleObj.Scale = s end
	function Win:CreateTab(tabCfg)
		local Tab = {}
		function Tab:AddSection(t) return Win:AddSection(t) end; function Tab:Section(t) return Win:AddSection(t) end
		function Tab:AddButton(t, cb) return Win:AddButton(t, cb) end; function Tab:Button(t, cb) return Win:AddButton(t, cb) end
		function Tab:AddToggle(t, def, cb) return Win:AddToggle(t, def, cb) end; function Tab:Toggle(t, def, cb) return Win:AddToggle(t, def, cb) end
		function Tab:AddKeybind(t, k, cb) return Win:AddKeybind(t, k, cb) end; function Tab:Keybind(t, k, cb) return Win:AddKeybind(t, k, cb) end
		function Tab:AddSlider(t, min, max, def, cb) return Win:AddSlider(t, min, max, def, cb) end; function Tab:Slider(t, min, max, def, cb) return Win:AddSlider(t, min, max, def, cb) end
		function Tab:AddFloatingButton(t, cb) return Win:AddFloatingButton(t, cb) end; function Tab:FloatingButton(t, cb) return Win:AddFloatingButton(t, cb) end
		return Tab
	end
	return Win
end

return VaporLens
