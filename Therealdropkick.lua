
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local ENGRENAGEM_IMAGE_ID = ""
local TEXTO_BANNER = "Phnhh8"
local TEXTO_TOPO = "Did you know that this script was uploaded to Scriptblox by..."

local function executarScriptPosAnimacao()
	task.spawn(function()
		local ok, err = pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/stormzdev/universal/refs/heads/main/dropkick.lua"))()
		end)
		if not ok then
			warn("Erro ao executar dropkick.lua:", err)
		end
	end)
end

local function tocarAnimacao()
	local antiga = playerGui:FindFirstChild("CesusbanTumoreUI")
	if antiga then
		antiga:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CesusbanTumoreUI"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 999
	screenGui.Parent = playerGui

	-- Fundo roxo
	local overlay = Instance.new("Frame")
	overlay.Name = "PurpleTint"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.fromRGB(45, 15, 65)
	overlay.BackgroundTransparency = 1
	overlay.BorderSizePixel = 0
	overlay.ZIndex = 1
	overlay.Parent = screenGui

	-- Texto no topo (Luckiest Guy)
	local topLabel = Instance.new("TextLabel")
	topLabel.Name = "TopText"
	topLabel.AnchorPoint = Vector2.new(0.5, 0)
	topLabel.Position = UDim2.fromScale(0.5, 0.08)
	topLabel.Size = UDim2.fromScale(0.9, 0.09)
	topLabel.BackgroundTransparency = 1
	topLabel.Text = TEXTO_TOPO
	topLabel.Font = Enum.Font.LuckiestGuy
	topLabel.TextScaled = true
	topLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	topLabel.TextStrokeColor3 = Color3.fromRGB(15, 5, 25)
	topLabel.TextStrokeTransparency = 0
	topLabel.TextTransparency = 1
	topLabel.ZIndex = 10
	topLabel.Parent = screenGui

	-- Contentor central
	local centerHolder = Instance.new("Frame")
	centerHolder.Name = "CenterHolder"
	centerHolder.AnchorPoint = Vector2.new(0.5, 0.5)
	centerHolder.Position = UDim2.fromScale(0.5, 0.52)
	centerHolder.Size = UDim2.fromOffset(720, 300)
	centerHolder.BackgroundTransparency = 1
	centerHolder.ZIndex = 2
	centerHolder.Parent = screenGui

	-- Barra horizontal com CESUSBAN
	local bannerBar = Instance.new("Frame")
	bannerBar.Name = "BannerBar"
	bannerBar.AnchorPoint = Vector2.new(0.5, 0.5)
	bannerBar.Position = UDim2.fromScale(0.5, 0.68)
	bannerBar.Size = UDim2.fromOffset(0, 80)
	bannerBar.BackgroundColor3 = Color3.fromRGB(165, 165, 175)
	bannerBar.ClipsDescendants = true
	bannerBar.ZIndex = 4
	bannerBar.Parent = centerHolder

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 20)
	barCorner.Parent = bannerBar

	local barStroke = Instance.new("UIStroke")
	barStroke.Color = Color3.fromRGB(20, 20, 25)
	barStroke.Thickness = 4
	barStroke.Parent = bannerBar

	local cesusbanLabel = Instance.new("TextLabel")
	cesusbanLabel.Name = "CesusbanLabel"
	cesusbanLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	cesusbanLabel.Position = UDim2.fromScale(0.5, 0.5)
	cesusbanLabel.Size = UDim2.fromScale(0.92, 0.82)
	cesusbanLabel.BackgroundTransparency = 1
	cesusbanLabel.Text = TEXTO_BANNER
	cesusbanLabel.Font = Enum.Font.GothamBlack
	cesusbanLabel.TextScaled = true
	cesusbanLabel.TextColor3 = Color3.fromRGB(210, 105, 255)
	cesusbanLabel.TextStrokeColor3 = Color3.fromRGB(10, 3, 15)
	cesusbanLabel.TextStrokeTransparency = 0
	cesusbanLabel.ZIndex = 6
	cesusbanLabel.Parent = bannerBar

	-- Engrenagem roxa e preta[span_2](start_span)[span_2](end_span)
	local gearRoot = Instance.new("Frame")
	gearRoot.Name = "GearRoot"
	gearRoot.AnchorPoint = Vector2.new(0.5, 0.5)
	gearRoot.Position = UDim2.fromScale(0.5, 0.34)
	gearRoot.Size = UDim2.fromOffset(170, 170)
	gearRoot.BackgroundTransparency = 1
	gearRoot.ZIndex = 8
	gearRoot.Parent = centerHolder

	local gearScale = Instance.new("UIScale")
	gearScale.Scale = 0
	gearScale.Parent = gearRoot

	if ENGRENAGEM_IMAGE_ID ~= "" then
		local img = Instance.new("ImageLabel")
		img.Size = UDim2.fromScale(1, 1)
		img.BackgroundTransparency = 1
		img.Image = ENGRENAGEM_IMAGE_ID
		img.ZIndex = 8
		img.Parent = gearRoot
	else
		for i = 1, 8 do
			local dente = Instance.new("Frame")
			dente.AnchorPoint = Vector2.new(0.5, 0.5)
			dente.Position = UDim2.fromScale(0.5, 0.5)
			dente.Size = UDim2.fromScale(0.24, 1.05)
			dente.Rotation = 45 * i
			dente.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
			dente.ZIndex = 8
			dente.Parent = gearRoot

			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 8)
			c.Parent = dente

			local s = Instance.new("UIStroke")
			s.Color = Color3.fromRGB(155, 50, 230)
			s.Thickness = 3
			s.Parent = dente
		end

		local outerCircle = Instance.new("Frame")
		outerCircle.AnchorPoint = Vector2.new(0.5, 0.5)
		outerCircle.Position = UDim2.fromScale(0.5, 0.5)
		outerCircle.Size = UDim2.fromScale(0.82, 0.82)
		outerCircle.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
		outerCircle.ZIndex = 9
		outerCircle.Parent = gearRoot

		local outerCorner = Instance.new("UICorner")
		outerCorner.CornerRadius = UDim.new(1, 0)
		outerCorner.Parent = outerCircle

		local outerStroke = Instance.new("UIStroke")
		outerStroke.Color = Color3.fromRGB(165, 55, 240)
		outerStroke.Thickness = 4
		outerStroke.Parent = outerCircle

		local innerCore = Instance.new("Frame")
		innerCore.AnchorPoint = Vector2.new(0.5, 0.5)
		innerCore.Position = UDim2.fromScale(0.5, 0.5)
		innerCore.Size = UDim2.fromScale(0.42, 0.42)
		innerCore.BackgroundColor3 = Color3.fromRGB(185, 85, 255)
		innerCore.ZIndex = 10
		innerCore.Parent = gearRoot

		local innerCorner = Instance.new("UICorner")
		innerCorner.CornerRadius = UDim.new(1, 0)
		innerCorner.Parent = innerCore

		local innerStroke = Instance.new("UIStroke")
		innerStroke.Color = Color3.fromRGB(120, 30, 190)
		innerStroke.Thickness = 5
		innerStroke.Parent = innerCore
	end

	local spinConn
	spinConn = RunService.RenderStepped:Connect(function(dt)
		if not gearRoot or not gearRoot.Parent then
			if spinConn then
				spinConn:Disconnect()
			end
			return
		end
		gearRoot.Rotation = (gearRoot.Rotation + 95 * dt) % 360
	end)

	screenGui.Destroying:Connect(function()
		if spinConn then
			spinConn:Disconnect()
		end
	end)

	-- Animação de entrada
	TweenService:Create(overlay, TweenInfo.new(0.35), { BackgroundTransparency = 0.72 }):Play()
	TweenService:Create(topLabel, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()

	local popIn = TweenService:Create(gearScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1
	})
	popIn:Play()

	task.wait(0.35)

	local openBar = TweenService:Create(bannerBar, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(600, 80)
	})
	openBar:Play()

	task.wait(4)

	-- Animação de saída
	local closeBar = TweenService:Create(bannerBar, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(0, 80)
	})
	closeBar:Play()

	task.wait(0.25)

	local popOut = TweenService:Create(gearScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Scale = 0
	})
	TweenService:Create(overlay, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(topLabel, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	popOut:Play()

	popOut.Completed:Wait()
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end

	executarScriptPosAnimacao()
end

task.spawn(tocarAnimacao)
