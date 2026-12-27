-- VaporLens UI Library (Phần 1/2)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local VaporLens = {}
VaporLens.__index = VaporLens

local Theme = {
	Background = Color3.fromRGB(13, 18, 28),
	Header = Color3.fromRGB(18, 25, 38),
	ElementBg = Color3.fromRGB(20, 29, 44),
	Accent = Color3.fromRGB(36, 134, 255),
	AccentDark = Color3.fromRGB(24, 52, 92),
	TextPrimary = Color3.fromRGB(240, 244, 250),
	TextSecondary = Color3.fromRGB(140, 155, 180),
	Stroke = Color3.fromRGB(35, 50, 75),
	ToggleOff = Color3.fromRGB(45, 55, 72)
}

local function Create(className, properties, children)
	local inst = Instance.new(className)
	for k, v in pairs(properties or {}) do
		inst[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	return inst
end

local function Tween(obj, props, time)
	local info = TweenInfo.new(time or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

function VaporLens:CreateWindow(config)
	config = config or {}
	local TitleText = config.Title or "EMOTE FLING"
	local SubTitleText = config.Subtitle or "Have flings"
	local ToggleKey = config.ToggleKey or Enum.KeyCode.K
	local ShowOnPC = config.ShowOnPC ~= nil and config.ShowOnPC or false

	local ParentGui = (gethui and gethui()) or CoreGui
	if ParentGui:FindFirstChild("VaporLensUI") then
		ParentGui.VaporLensUI:Destroy()
	end

	local ScreenGui = Create("ScreenGui", {
		Name = "VaporLensUI",
		Parent = ParentGui,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false
	})

	local MainFrame = Create("Frame", {
		Name = "MainFrame",
		Parent = ScreenGui,
		BackgroundColor3 = Theme.Background,
		Position = UDim2.new(0, 20, 0.5, -210),
		Size = UDim2.new(0, 275, 0, 420),
		Visible = IsMobile and true or ShowOnPC,
		ClipsDescendants = true
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 14) }),
		Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 })
	})

	local Header = Create("Frame", {
		Name = "Header",
		Parent = MainFrame,
		BackgroundColor3 = Theme.Header,
		BackgroundTransparency = 0.4,
		Size = UDim2.new(1, 0, 0, 58)
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 14) })
	})

	Create("Frame", {
		Parent = Header,
		BackgroundColor3 = Theme.AccentDark,
		Position = UDim2.new(0, 14, 0.5, -17),
		Size = UDim2.new(0, 34, 0, 34)
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Create("UIStroke", { Color = Theme.Accent, Thickness = 1 }),
		Create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, 0),
			Font = Enum.Font.GothamBold,
			Text = "V",
			TextColor3 = Theme.Accent,
			TextSize = 16
		})
	})

	Create("TextLabel", {
		Parent = Header,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 58, 0, 12),
		Size = UDim2.new(1, -95, 0, 18),
		Font = Enum.Font.GothamBold,
		Text = TitleText,
		TextColor3 = Theme.TextPrimary,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left
	})

	Create("TextLabel", {
		Parent = Header,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 58, 0, 30),
		Size = UDim2.new(1, -95, 0, 14),
		Font = Enum.Font.Gotham,
		Text = SubTitleText,
		TextColor3 = Theme.TextSecondary,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left
	})

	local MinimizeBtn = Create("TextButton", {
		Parent = Header,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -36, 0.5, -12),
		Size = UDim2.new(0, 24, 0, 24),
		Font = Enum.Font.GothamBold,
		Text = "↓",
		TextColor3 = Theme.TextSecondary,
		TextSize = 14
	})

	local Minimized = false
	MinimizeBtn.MouseButton1Click:Connect(function()
		Minimized = not Minimized
		MinimizeBtn.Text = Minimized and "↑" or "↓"
		Tween(MainFrame, { Size = Minimized and UDim2.new(0, 275, 0, 58) or UDim2.new(0, 275, 0, 420) }, 0.25)
	end)

	local dragging, dragInput, dragStart, startPos
	Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
		end
	end)
	Header.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	local Container = Create("ScrollingFrame", {
		Name = "Container",
		Parent = MainFrame,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, 62),
		Size = UDim2.new(1, 0, 1, -68),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.Accent,
		AutomaticCanvasSize = Enum.AutomaticSize.Y
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10) })
	})

	local FloatingHolder = Create("Frame", {
		Name = "FloatingButtons",
		Parent = ScreenGui,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -185, 0, 15),
		Size = UDim2.new(0, 170, 0.75, 0),
		Visible = IsMobile
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIScale", { Name = "ScaleObj", Scale = 0.85 })
	})

	local NotifHolder = Create("Frame", {
		Name = "Notifications",
		Parent = ScreenGui,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -240, 1, -120),
		Size = UDim2.new(0, 225, 0, 105)
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom })
	})

	UserInputService.InputBegan:Connect(function(input, gpe)
		if not gpe and input.KeyCode == ToggleKey then
			MainFrame.Visible = not MainFrame.Visible
		end
	end)

	local Window = { NotificationsEnabled = true, CurrentToggleKey = ToggleKey }

	function Window:Notify(title, desc, duration)
		if not self.NotificationsEnabled then return end
		duration = duration or 3
		local Notif = Create("Frame", {
			Parent = NotifHolder,
			BackgroundColor3 = Theme.Background,
			Size = UDim2.new(1, 0, 0, 46),
			ClipsDescendants = true
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 }),
			Create("Frame", {
				BackgroundColor3 = Theme.Accent,
				Position = UDim2.new(0, 8, 0, 8),
				Size = UDim2.new(0, 3, 1, -16)
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) }),
			Create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 18, 0, 6),
				Size = UDim2.new(1, -24, 0, 16),
				Font = Enum.Font.GothamBold,
				Text = title,
				TextColor3 = Theme.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			Create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 18, 0, 22),
				Size = UDim2.new(1, -24, 0, 16),
				Font = Enum.Font.Gotham,
				Text = desc,
				TextColor3 = Theme.TextSecondary,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left
			})
		})
		task.delay(duration, function()
			if Notif and Notif.Parent then
				Tween(Notif, { BackgroundTransparency = 1 }, 0.3)
				task.wait(0.3)
				Notif:Destroy()
			end
		end)
	end

	function Window:AddSection(text)
		Create("TextLabel", {
			Parent = Container,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 245, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = string.upper(text),
			TextColor3 = Theme.TextSecondary,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left
		})
	end

	function Window:AddToggle(text, default, callback)
		local state = default or false
		callback = callback or function() end
		local Card = Create("Frame", {
			Parent = Container,
			BackgroundColor3 = Theme.ElementBg,
			Size = UDim2.new(0, 248, 0, 42)
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
			Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 })
		})
		Create("TextLabel", {
			Parent = Card,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -60, 1, 0),
			Font = Enum.Font.GothamMedium,
			Text = text,
			TextColor3 = Theme.TextPrimary,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left
		})
		local SwitchBg = Create("TextButton", {
			Parent = Card,
			BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff,
			Position = UDim2.new(1, -46, 0.5, -10),
			Size = UDim2.new(0, 36, 0, 20),
			Text = ""
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		local Knob = Create("Frame", {
			Parent = SwitchBg,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
			Size = UDim2.new(0, 16, 0, 16)
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		local function SetState(val)
			state = val
			Tween(SwitchBg, { BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff }, 0.18)
			Tween(Knob, { Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8) }, 0.18)
			callback(state)
		end
		SwitchBg.MouseButton1Click:Connect(function() SetState(not state) end)
		return { Set = SetState }
	end
	function Window:AddKeybind(text, defaultKey, callback)
		local currentKey = defaultKey or Enum.KeyCode.T
		local binding = false
		callback = callback or function() end

		local Card = Create("Frame", {
			Parent = Container,
			BackgroundColor3 = Theme.ElementBg,
			Size = UDim2.new(0, 248, 0, 42)
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
			Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 })
		})

		Create("TextLabel", {
			Parent = Card,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -90, 1, 0),
			Font = Enum.Font.GothamMedium,
			Text = text,
			TextColor3 = Theme.TextPrimary,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left
		})

		local KeyBtn = Create("TextButton", {
			Parent = Card,
			BackgroundColor3 = Theme.AccentDark,
			Position = UDim2.new(1, -76, 0.5, -12),
			Size = UDim2.new(0, 66, 0, 24),
			Font = Enum.Font.GothamBold,
			Text = currentKey.Name,
			TextColor3 = Theme.Accent,
			TextSize = 11
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
			Create("UIStroke", { Color = Theme.Accent, Thickness = 1 })
		})

		KeyBtn.MouseButton1Click:Connect(function()
			binding = true
			KeyBtn.Text = "..."
		end)

		UserInputService.InputBegan:Connect(function(input, gpe)
			if binding and input.UserInputType == Enum.UserInputType.Keyboard then
				currentKey = input.KeyCode
				KeyBtn.Text = currentKey.Name
				binding = false
				if text == "Toggle UI Visibility" then
					ToggleKey = currentKey
				end
			elseif not gpe and not binding and input.KeyCode == currentKey then
				callback(currentKey)
			end
		end)
	end

	function Window:AddSlider(text, min, max, default, callback)
		local value = math.clamp(default or min, min, max)
		callback = callback or function() end

		local Card = Create("Frame", {
			Parent = Container,
			BackgroundColor3 = Theme.ElementBg,
			Size = UDim2.new(0, 248, 0, 54)
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
			Create("UIStroke", { Color = Theme.Stroke, Thickness = 1 })
		})

		Create("TextLabel", {
			Parent = Card,
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 12, 0, 6),
			Size = UDim2.new(1, -60, 0, 18),
			Font = Enum.Font.GothamMedium,
			Text = text,
			TextColor3 = Theme.TextPrimary,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left
		})

		local ValLabel = Create("TextLabel", {
			Parent = Card,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -52, 0, 6),
			Size = UDim2.new(0, 40, 0, 18),
			Font = Enum.Font.GothamBold,
			Text = tostring(value),
			TextColor3 = Theme.Accent,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right
		})

		local Track = Create("TextButton", {
			Parent = Card,
			BackgroundColor3 = Theme.ToggleOff,
			Position = UDim2.new(0, 12, 0, 34),
			Size = UDim2.new(1, -24, 0, 5),
			Text = ""
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		local Fill = Create("Frame", {
			Parent = Track,
			BackgroundColor3 = Theme.Accent,
			Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		Create("Frame", {
			Parent = Fill,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Position = UDim2.new(1, -6, 0.5, -6),
			Size = UDim2.new(0, 12, 0, 12)
		}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

		local sliding = false
		local function UpdateSlider(input)
			local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
			local rawVal = min + (max - min) * pos
			value = math.floor(rawVal * 10 + 0.5) / 10
			Fill.Size = UDim2.new(pos, 0, 1, 0)
			ValLabel.Text = tostring(value)
			callback(value)
		end

		Track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				UpdateSlider(input)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				UpdateSlider(input)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = false
			end
		end)
	end

	function Window:AddFloatingButton(text, callback)
		callback = callback or function() end
		local Pill = Create("TextButton", {
			Parent = FloatingHolder,
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = 0.1,
			Size = UDim2.new(0, 155, 0, 34),
			Text = ""
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIStroke", { Color = Theme.Accent, Thickness = 1.2 }),
			Create("Frame", {
				BackgroundColor3 = Theme.AccentDark,
				Position = UDim2.new(0, 4, 0.5, -13),
				Size = UDim2.new(0, 26, 0, 26)
			}, {
				Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				Create("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = "⚡",
					TextColor3 = Theme.Accent,
					TextSize = 12
				})
			}),
			Create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 36, 0, 0),
				Size = UDim2.new(1, -44, 1, 0),
				Font = Enum.Font.GothamBold,
				Text = text,
				TextColor3 = Theme.TextPrimary,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd
			})
		})

		Pill.MouseButton1Click:Connect(function()
			Tween(Pill, { BackgroundColor3 = Theme.AccentDark }, 0.1)
			task.delay(0.1, function()
				Tween(Pill, { BackgroundColor3 = Theme.Background }, 0.15)
			end)
			callback()
		end)
	end

	function Window:SetFloatingVisible(visible)
		FloatingHolder.Visible = visible
	end

	function Window:SetFloatingScale(scale)
		FloatingHolder.ScaleObj.Scale = scale
	end

	return Window
end

return VaporLens
