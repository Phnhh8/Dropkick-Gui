if _G.EmoteFling_GlobalCleanup then
    pcall(function() _G.EmoteFling_GlobalCleanup() end)
end

local success, VaporLens = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/Phnhh8/Dropkick-Gui/refs/heads/main/libnoel.lua"))()
end)

if not success or not VaporLens then
    warn("EmoteFling | Failed to load Vapor Library")
    return
end
local PhnhhLib = VaporLens

-- ============================================================================
-- SERVICES & STATE
-- ============================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer

local SCRIPT_VERSION = "3.0"

local ModuleState = _G.ModuleState or { EmoteFlingActive = false, TurboFlingActive = false }
_G.ModuleState = ModuleState

local EmoteFlingConfig = {
    Armed = true,
    AnimId = "133566007754001",
    Speed = 16,
    Active = false,
    Resolving = false,
    UseCustomId = false,
    CustomId = "",
    ToggleKey = Enum.KeyCode.X,
    QuickFireKey = Enum.KeyCode.T,
    NotificationsEnabled = true,
    FloatingButtonsEnabled = true,
    FloatingButtonScale = 0.5,
    antiFallEnabled = true,
    godEnabled = true,
    antiFlingEnabled = true,
    noclipEnabled = true,
    AutoStopOnDeath = true,
    -- v3.0 New Features Config
    SpinFlingEnabled = false,
    SpinSpeed = 50,
    AirWalkEnabled = false,
}

local EmoteFlingTrack = nil
local lastFireTime = 0
local FIRE_COOLDOWN = 1
local UI_Loaded = false
local SavedSafeSpotCFrame = nil
local AirWalkPart = nil

local PresetAnimations = {
    ["Dropkick"] = "133566007754001",
    ["Dropkicking [TRENDY]"] = "90717656419568",
    ["Tenna Kick"] = "118139885865308",
    ["MMA Kick"] = "88347541858075",
    ["Slap"] = "108225134235478",
    ["Slap2"] = "78221709455150",
    ["Push"] = "135890160317037",
    ["Push2"] = "82070755455634",
}

local PresetNames = { "Dropkick", "Dropkicking [TRENDY]", "Tenna Kick", "MMA Kick", "Slap", "Slap2", "Push", "Push2" }
local CONFIG_FILE = "emote_fling_aura.json"

-- Global Connection Tracker to prevent memory leaks
local EventConnections = {}
local function RegisterConnection(name, conn)
    if EventConnections[name] then
        pcall(function() EventConnections[name]:Disconnect() end)
    end
    EventConnections[name] = conn
end

local function DisconnectConnection(name)
    if EventConnections[name] then
        pcall(function() EventConnections[name]:Disconnect() end)
        EventConnections[name] = nil
    end
end

local function Notify(data)
    if not EmoteFlingConfig.NotificationsEnabled then return end
    if VaporLens and VaporLens.Notify then
        VaporLens:Notify(data)
    end
end

local function SaveConfig()
    local config = {
        Armed = EmoteFlingConfig.Armed,
        AnimId = EmoteFlingConfig.AnimId,
        Speed = EmoteFlingConfig.Speed,
        UseCustomId = EmoteFlingConfig.UseCustomId,
        CustomId = EmoteFlingConfig.CustomId,
        NotificationsEnabled = EmoteFlingConfig.NotificationsEnabled,
        FloatingButtonsEnabled = EmoteFlingConfig.FloatingButtonsEnabled,
        FloatingButtonScale = EmoteFlingConfig.FloatingButtonScale,
        antiFallEnabled = EmoteFlingConfig.antiFallEnabled,
        godEnabled = EmoteFlingConfig.godEnabled,
        antiFlingEnabled = EmoteFlingConfig.antiFlingEnabled,
        noclipEnabled = EmoteFlingConfig.noclipEnabled,
        AutoStopOnDeath = EmoteFlingConfig.AutoStopOnDeath,
        SpinFlingEnabled = EmoteFlingConfig.SpinFlingEnabled,
        SpinSpeed = EmoteFlingConfig.SpinSpeed,
        AirWalkEnabled = EmoteFlingConfig.AirWalkEnabled,
        ToggleKey = (EmoteFlingConfig.ToggleKey and typeof(EmoteFlingConfig.ToggleKey) == "EnumItem") and EmoteFlingConfig.ToggleKey.Name or "X",
        QuickFireKey = (EmoteFlingConfig.QuickFireKey and typeof(EmoteFlingConfig.QuickFireKey) == "EnumItem") and EmoteFlingConfig.QuickFireKey.Name or nil,
    }

    local jsonStr = HttpService:JSONEncode(config)
    pcall(function() writefile(CONFIG_FILE, jsonStr) end)
end

local function LoadConfig()
    local fileExists = false
    if type(isfile) == "function" then
        pcall(function() fileExists = isfile(CONFIG_FILE) end)
    else
        local ok, _ = pcall(function() return readfile(CONFIG_FILE) end)
        fileExists = ok
    end

    if not fileExists then
        SaveConfig()
        return false
    end

    local ok, content = pcall(function() return readfile(CONFIG_FILE) end)

    if ok and content and content ~= "" then
        local decodeOk, config = pcall(function() return HttpService:JSONDecode(content) end)

        if decodeOk and type(config) == "table" then
            EmoteFlingConfig.Armed = config.Armed ~= false
            EmoteFlingConfig.AnimId = config.AnimId or "133566007754001"
            EmoteFlingConfig.Speed = config.Speed or 16
            EmoteFlingConfig.UseCustomId = config.UseCustomId or false
            EmoteFlingConfig.CustomId = config.CustomId or ""
            EmoteFlingConfig.NotificationsEnabled = config.NotificationsEnabled ~= false
            EmoteFlingConfig.FloatingButtonsEnabled = config.FloatingButtonsEnabled ~= false
            -- Luôn tự động bật Anti-Fall Damage mỗi khi chạy script
            EmoteFlingConfig.antiFallEnabled = true
            EmoteFlingConfig.godEnabled = config.godEnabled ~= false
            EmoteFlingConfig.antiFlingEnabled = config.antiFlingEnabled ~= false
            EmoteFlingConfig.noclipEnabled = config.noclipEnabled ~= false
            EmoteFlingConfig.AutoStopOnDeath = config.AutoStopOnDeath ~= false
            EmoteFlingConfig.SpinFlingEnabled = config.SpinFlingEnabled or false
            EmoteFlingConfig.SpinSpeed = math.clamp(tonumber(config.SpinSpeed) or 50, 10, 150)
            EmoteFlingConfig.AirWalkEnabled = config.AirWalkEnabled or false
            EmoteFlingConfig.FloatingButtonScale = math.clamp(tonumber(config.FloatingButtonScale) or 0.5, 0.4, 2.0)

            if config.ToggleKey then
                pcall(function() EmoteFlingConfig.ToggleKey = Enum.KeyCode[config.ToggleKey] end)
            end
            if config.QuickFireKey then
                pcall(function() EmoteFlingConfig.QuickFireKey = Enum.KeyCode[config.QuickFireKey] end)
            end

            return true
        end
    end

    SaveConfig()
    return false
end

local ConfigLoaded = LoadConfig()

local function GetPresetNameFromId(id)
    for name, presetId in pairs(PresetAnimations) do
        if presetId == id then return name end
    end
    return "Dropkick"
end

-- ============================================================================
-- STRICT ANIMATION ID RESOLUTION & VALIDATION
-- ============================================================================
local function ResolveAnimationId(rawId)
    if not rawId or type(rawId) ~= "string" or rawId == "" or rawId:match("^%s*$") then return nil end
    local numStr = rawId:match("%d+")
    if not numStr then return nil end

    local numId = tonumber(numStr)

    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(numId) end)
    if ok and info then
        if info.AssetTypeId ~= 24 and info.AssetTypeId ~= 61 then
            return nil
        end
    end

    local getOk, objects = pcall(function() return game:GetObjects("rbxassetid://" .. numStr) end)
    if getOk and type(objects) == "table" then
        for _, obj in pairs(objects) do
            if typeof(obj) == "Instance" then
                if obj:IsA("Animation") then return obj.AnimationId end
                local childAnim = obj:FindFirstChildWhichIsA("Animation", true)
                if childAnim then return childAnim.AnimationId end
            end
        end
    end

    return "rbxassetid://" .. numStr
end

-- ============================================================================
-- CLEANUP & UTILITY HELPERS
-- ============================================================================
local function ResetCharacterPhysics()
    local char = LocalPlayer.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.Velocity = Vector3.zero
    hrp.RotVelocity = Vector3.zero
    return true
end

local function SaveSafeSpot()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        Notify({ Title = "Safe Spot", Content = "Không tìm thấy nhân vật.", Duration = 2, Icon = "alert-circle" })
        return
    end
    SavedSafeSpotCFrame = hrp.CFrame
    Notify({ Title = "Safe Spot", Content = "Đã lưu vị trí an toàn.", Duration = 2, Icon = "map-pin" })
end

local function TeleportToSafeSpot()
    if not SavedSafeSpotCFrame then
        Notify({ Title = "Safe Spot", Content = "Chưa lưu vị trí an toàn nào.", Duration = 2, Icon = "alert-circle" })
        return
    end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        Notify({ Title = "Safe Spot", Content = "Không tìm thấy nhân vật.", Duration = 2, Icon = "alert-circle" })
        return
    end

    ResetCharacterPhysics()
    hrp.CFrame = SavedSafeSpotCFrame
    Notify({ Title = "Safe Spot", Content = "Đã quay về vị trí an toàn.", Duration = 2, Icon = "navigation" })
end

local function EmoteFlingCleanup()
    EmoteFlingConfig.Active = false
    ModuleState.EmoteFlingActive = false

    if EmoteFlingTrack then
        pcall(function() EmoteFlingTrack:Stop() end)
        EmoteFlingTrack = nil
    end

    ResetCharacterPhysics()
end

-- ============================================================================
-- FIRE EMOTE FLING
-- ============================================================================
local function FireEmoteFling()
    local now = tick()
    if now - lastFireTime < FIRE_COOLDOWN then return end
    lastFireTime = now

    if EmoteFlingConfig.Resolving then
        Notify({ Title = "Emote Fling", Content = "Please wait, resolving animation...", Duration = 2, Icon = "loader" })
        return
    end

    if EmoteFlingConfig.Active then
        EmoteFlingConfig.Active = false
        return
    end

    if not EmoteFlingConfig.Armed then
        Notify({ Title = "Emote Fling", Content = "Fling is not armed. Enable it first.", Duration = 2, Icon = "alert-circle" })
        return
    end

    local targetId = EmoteFlingConfig.AnimId
    if type(targetId) ~= "string" or targetId == "" or targetId:match("^%s*$") then
        Notify({ Title = "Emote Fling", Content = "No valid Animation ID set.", Duration = 2, Icon = "alert-circle" })
        return
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")

    if not (hrp and hum) then
        Notify({ Title = "Emote Fling", Content = "Character not found.", Duration = 2, Icon = "alert-circle" })
        return
    end

    EmoteFlingConfig.Resolving = true
    Notify({ Title = "Emote Fling", Content = "Resolving animation...", Duration = 1.5, Icon = "loader" })

    task.spawn(function()
        local finalAnimId = ResolveAnimationId(targetId)
        EmoteFlingConfig.Resolving = false

        if not finalAnimId then
            Notify({ Title = "Emote Fling", Content = "Invalid ID! Ensure it's an Animation or Emote.", Duration = 3, Icon = "x-circle" })
            return
        end

        char = LocalPlayer.Character
        hrp = char and char:FindFirstChild("HumanoidRootPart")
        hum = char and char:FindFirstChildWhichIsA("Humanoid")
        if not (hrp and hum) then return end

        local anim = Instance.new("Animation")
        anim.AnimationId = finalAnimId

        local trackOk, track = pcall(function() return hum:LoadAnimation(anim) end)

        if not trackOk or not track then
            Notify({ Title = "Emote Fling", Content = "Failed to load animation track.", Duration = 2, Icon = "x-circle" })
            return
        end

        EmoteFlingConfig.Active = true
        ModuleState.EmoteFlingActive = true
        EmoteFlingTrack = track

        local animStopped = false
        local trackStoppedConn
        trackStoppedConn = track.Stopped:Once(function()
            animStopped = true
            if trackStoppedConn then pcall(function() trackStoppedConn:Disconnect() end) end
        end)

        track.Priority = Enum.AnimationPriority.Action
        track.Looped = false
        track:Play()

        Notify({ Title = "Emote Fling", Content = "Active! Press Fling Keybind or execute again to STOP.", Duration = 2, Icon = "zap" })

        local flip = 1
        local timeout = tick() + 300

        while EmoteFlingConfig.Active and not animStopped do
            if tick() > timeout then break end

            local dt = RunService.Heartbeat:Wait()

            local c = LocalPlayer.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildWhichIsA("Humanoid")

            if r and h then
                if EmoteFlingConfig.AutoStopOnDeath and h.Health <= 0 then
                    break
                end

                local dir = h.MoveDirection
                flip = flip * -1
                r.AssemblyLinearVelocity = Vector3.new(100000 * flip, 0, 100000 * flip)
                r.AssemblyAngularVelocity = Vector3.new(100000 * flip, 100000 * flip, 100000 * flip)

                RunService.RenderStepped:Wait()

                if not EmoteFlingConfig.Active then break end

                -- Tính năng 1 (v3.0): Spin Fling xoay nhân vật tăng diện tích va chạm
                if EmoteFlingConfig.SpinFlingEnabled then
                    r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(EmoteFlingConfig.SpinSpeed * 12 * (dt or 0.016)), 0)
                end

                if dir.Magnitude > 0 then
                    local spd = EmoteFlingConfig.Speed
                    r.AssemblyLinearVelocity = Vector3.new(dir.X * spd, -2, dir.Z * spd)
                    r.Velocity = Vector3.new(dir.X * spd, -2, dir.Z * spd)
                else
                    r.AssemblyLinearVelocity = Vector3.new(0, -2, 0)
                    r.Velocity = Vector3.new(0, -2, 0)
                end
                r.AssemblyAngularVelocity = Vector3.zero
                r.RotVelocity = Vector3.zero
            else
                break
            end
        end

        EmoteFlingCleanup()
        Notify({ Title = "Emote Fling", Content = "Physics restored to normal.", Duration = 2, Icon = "shield-off" })
    end)
end

-- ============================================================================
-- UI (DELTA MOBILE COMPACT)
-- ============================================================================
VaporLens:SetTheme({
    -- Window
    Glass = Color3.fromRGB(8, 12, 20),
    GlassTransp = 0.35,
    Border = Color3.fromRGB(25, 40, 65),
    BorderTransp = 0.45,

    -- Accent
    Glow = Color3.fromRGB(0, 130, 255),

    -- Text
    Primary = Color3.fromRGB(235, 245, 255),
    Secondary = Color3.fromRGB(145, 165, 185),
    SecTransp = 0,

    -- Elements
    ElemBg = Color3.fromRGB(15, 22, 35),
    ElemTransp = 0.50,
    ElemHoverTransp = 0.25,
    ElemBdrTransp = 0.70,

    -- Controls
    ToggleOff = Color3.fromRGB(25, 35, 50),
    SliderTrack = Color3.fromRGB(10, 15, 25),
    InputBg = Color3.fromRGB(6, 8, 14),

    -- Section label
    SectionTransp = 0.35,

    -- Notification
    NotifBg = Color3.fromRGB(4, 6, 10),
})

-- Compact sizing for Delta, especially on smaller mobile screens.
local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(390, 844)
local compactWidth = math.clamp(viewport.X - 24, 240, 285)
local compactHeight = math.clamp(viewport.Y - 120, 320, 410)

local uiWindow = VaporLens:CreateWindow({
    Title = "Emote Fling",
    Subtitle = "Compact Edition v" .. SCRIPT_VERSION,
    Icon = "plane",
    Width = compactWidth,
    Height = compactHeight,
    ToggleKey = EmoteFlingConfig.ToggleKey,
})

local flingTab = uiWindow:CreateTab({ Title = "Emote Fling", Icon = "zap" })

flingTab:CreateSection("Settings")

flingTab:CreateToggle({
    Name = "Enable Emote Fling",
    CurrentValue = EmoteFlingConfig.Armed,
    Callback = function(state)
        EmoteFlingConfig.Armed = state
        if not state and EmoteFlingConfig.Active then
            EmoteFlingConfig.Active = false
        end
        SaveConfig()
    end,
})

flingTab:CreateDropdown({
    Name = "Preset Animations",
    Options = PresetNames,
    CurrentOption = GetPresetNameFromId(EmoteFlingConfig.AnimId),
    Callback = function(selected)
        if EmoteFlingConfig.UseCustomId then return end
        EmoteFlingConfig.AnimId = PresetAnimations[selected] or "133566007754001"
        SaveConfig()
    end,
})

flingTab:CreateToggle({
    Name = "Use Custom Animation ID",
    CurrentValue = EmoteFlingConfig.UseCustomId,
    Callback = function(state)
        EmoteFlingConfig.UseCustomId = state
        if state then
            EmoteFlingConfig.AnimId = EmoteFlingConfig.CustomId or ""
        else
            EmoteFlingConfig.AnimId = PresetAnimations["Dropkick"] or "133566007754001"
        end
        SaveConfig()
    end,
})

flingTab:CreateInput({
    Name = "Animation ID",
    PlaceholderText = "Enter Asset ID...",
    CurrentValue = EmoteFlingConfig.CustomId,
    Callback = function(text)
        EmoteFlingConfig.CustomId = text
        if EmoteFlingConfig.UseCustomId then
            EmoteFlingConfig.AnimId = text
        end
        SaveConfig()
    end,
})

flingTab:CreateSlider({
    Name = "Walk Speed",
    Range = { 16, 200 },
    CurrentValue = EmoteFlingConfig.Speed,
    Callback = function(val)
        EmoteFlingConfig.Speed = val
        SaveConfig()
    end,
})

-- ============================================================================
-- v3.0 NEW FEATURES: SPIN FLING & WALK ON AIR
-- ============================================================================
flingTab:CreateToggle({
    Name = "Spin Fling (Xoay khi Fling)",
    CurrentValue = EmoteFlingConfig.SpinFlingEnabled,
    Callback = function(state)
        EmoteFlingConfig.SpinFlingEnabled = state
        SaveConfig()
        if UI_Loaded then
            Notify({
                Title = "Spin Fling",
                Content = state and "Đã bật Spin Fling (v3.0)." or "Đã tắt Spin Fling.",
                Duration = 2,
                Icon = "rotate-cw"
            })
        end
    end,
})

flingTab:CreateSlider({
    Name = "Spin Speed",
    Range = { 10, 150 },
    CurrentValue = EmoteFlingConfig.SpinSpeed,
    Callback = function(val)
        EmoteFlingConfig.SpinSpeed = val
        SaveConfig()
    end,
})

flingTab:CreateButton({
    Name = "Execute / Stop Fling",
    Callback = function()
        FireEmoteFling()
    end,
})

flingTab:CreateKeybind({
    Name = "Fling Keybind",
    CurrentKeybind = EmoteFlingConfig.QuickFireKey,
    CallOnChange = false,
    Callback = function(key)
        EmoteFlingConfig.QuickFireKey = key
        SaveConfig()
    end,
})

local flingInputConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Unknown then return end

    if EmoteFlingConfig.QuickFireKey and input.KeyCode == EmoteFlingConfig.QuickFireKey then
        FireEmoteFling()
    end
end)
RegisterConnection("FlingInputConn", flingInputConn)

flingTab:CreateToggle({
    Name = "Enable Notifications",
    CurrentValue = EmoteFlingConfig.NotificationsEnabled,
    Callback = function(state)
        EmoteFlingConfig.NotificationsEnabled = state
        SaveConfig()
    end,
})

uiWindow:CreateToggleKeybind(flingTab, {
    Name = "Toggle UI Visibility",
    CurrentKeybind = EmoteFlingConfig.ToggleKey,
    Callback = function(key)
        EmoteFlingConfig.ToggleKey = key
        SaveConfig()
    end
})

-- ============================================================================
-- SUPPLEMENT: SHOW FLOATING BUTTONS TOGGLE & FLOATING BUTTONS (MOBILE COMPACT)
-- ============================================================================
local floatingButtons = {}

local function fireWithSpecificId(animId)
    if type(animId) ~= "string" or animId == "" or animId:match("^%s*$") then return end

    local savedId = EmoteFlingConfig.AnimId
    EmoteFlingConfig.AnimId = animId
    FireEmoteFling()
    EmoteFlingConfig.AnimId = savedId
end

local function destroyFloatingButtons()
    for _, fab in ipairs(floatingButtons) do
        if fab.Instance and fab.Instance.Parent then
            pcall(function() fab.Instance:Destroy() end)
        end
    end
    floatingButtons = {}
end

local function createFloatingButtons()
    if #floatingButtons > 0 then return end

    local scale = math.clamp(tonumber(EmoteFlingConfig.FloatingButtonScale) or 0.5, 0.4, 2.0)
    local BTN_SZ = math.max(28, math.floor(38 * scale))
    local GAP = math.max(3, math.floor(6 * scale))
    local PAD = math.max(12, math.floor(24 * scale))

    local buttonInfos = {}

    for _, presetName in ipairs(PresetNames) do
        table.insert(buttonInfos, {
            Text = presetName,
            id = PresetAnimations[presetName]
        })
    end
    table.insert(buttonInfos, { Text = "Custom animID", id = nil })

    for i, info in ipairs(buttonInfos) do
        local clickHandler
        if info.id then
            clickHandler = function() fireWithSpecificId(info.id) end
        else
            clickHandler = function()
                local customId = EmoteFlingConfig.CustomId
                if not customId or customId == "" or customId:match("^%s*$") then
                    Notify({ Title = "Floating Fling", Content = "Custom Animation ID is not set.", Duration = 3, Icon = "alert-circle" })
                    return
                end
                fireWithSpecificId(customId)
            end
        end

        local fab = uiWindow:CreateFloatingButton({
            Text = info.Text,
            Icon = "hand-metal",
            Size = BTN_SZ,
            Position = UDim2.new(1, -110, 0, 0),
            ClickCallback = clickHandler,
            DragEnabled = true,
            DragThreshold = 4,
            SnapToEdges = false,
            PulseOnClick = false,
            ZIndex = 100
        })

        task.defer(function()
            local instance = fab.Instance
            if not instance or not instance.Parent then return end

            local uiScale = instance:FindFirstChildOfClass("UIScale")
            if not uiScale then
                uiScale = Instance.new("UIScale")
                uiScale.Parent = instance
            end
            uiScale.Scale = math.clamp(scale * 1.35, 0.55, 1.3)

            local width = instance.AbsoluteSize.X * uiScale.Scale
            local height = instance.AbsoluteSize.Y * uiScale.Scale
            local stepY = math.max(BTN_SZ + GAP, height + GAP)
            local yOffset = PAD + (i - 1) * stepY
            fab:SetPosition(UDim2.new(1, -PAD - width, 0, yOffset))
        end)

        table.insert(floatingButtons, fab)
    end
end

flingTab:CreateSection("Floating Buttons")

flingTab:CreateToggle({
    Name = "Show Floating Buttons",
    CurrentValue = EmoteFlingConfig.FloatingButtonsEnabled,
    Callback = function(state)
        EmoteFlingConfig.FloatingButtonsEnabled = state
        if state then
            createFloatingButtons()
        else
            destroyFloatingButtons()
        end
        SaveConfig()
    end,
})

flingTab:CreateSlider({
    Name = "Floating Button Scale",
    Range = {0.4, 2.0},
    Increment = 0.1,
    CurrentValue = EmoteFlingConfig.FloatingButtonScale,
    Flag = "FloatingButtonScale",
    Callback = function(value)
        EmoteFlingConfig.FloatingButtonScale = math.clamp(value, 0.4, 2.0)
        SaveConfig()
        if EmoteFlingConfig.FloatingButtonsEnabled then
            destroyFloatingButtons()
            createFloatingButtons()
        end
    end,
})

-- ============================================================================
-- SECTION: EXTRA UTILITIES (AIR WALK, SAFE SPOT & PHYSICS)
-- ============================================================================
flingTab:CreateSection("Extra Utilities")

local function DestroyAirWalkPart()
    if AirWalkPart then
        pcall(function() AirWalkPart:Destroy() end)
        AirWalkPart = nil
    end
end

local function OnAirWalkToggle(state, isInitialization)
    EmoteFlingConfig.AirWalkEnabled = state
    if state then
        DisconnectConnection("airWalkConn")
        local conn = RunService.Heartbeat:Connect(function()
            if not EmoteFlingConfig.AirWalkEnabled then
                DestroyAirWalkPart()
                DisconnectConnection("airWalkConn")
                return
            end

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                if not AirWalkPart or not AirWalkPart.Parent then
                    AirWalkPart = Instance.new("Part")
                    AirWalkPart.Name = "EmoteFling_AirPlatform"
                    AirWalkPart.Size = Vector3.new(10, 1, 10)
                    AirWalkPart.Anchored = true
                    AirWalkPart.CanCollide = true
                    AirWalkPart.Transparency = 0.85
                    AirWalkPart.Material = Enum.Material.ForceField
                    AirWalkPart.Color = Color3.fromRGB(0, 130, 255)
                    AirWalkPart.Parent = workspace
                end
                AirWalkPart.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3.5, hrp.Position.Z)
            end
        end)
        RegisterConnection("airWalkConn", conn)
        if not isInitialization then
            Notify({ Title = "Walk on Air", Content = "Đã bật sàn đi trên không (v3.0).", Duration = 2, Icon = "layers" })
        end
    else
        DisconnectConnection("airWalkConn")
        DestroyAirWalkPart()
        if not isInitialization then
            Notify({ Title = "Walk on Air", Content = "Đã tắt sàn đi trên không.", Duration = 2, Icon = "layers" })
        end
    end
    SaveConfig()
end

flingTab:CreateToggle({
    Name = "Walk on Air (Đi trên không)",
    CurrentValue = EmoteFlingConfig.AirWalkEnabled,
    Callback = function(state)
        OnAirWalkToggle(state, not UI_Loaded)
    end,
})

flingTab:CreateToggle({
    Name = "Auto Stop Fling On Death",
    CurrentValue = EmoteFlingConfig.AutoStopOnDeath,
    Callback = function(state)
        EmoteFlingConfig.AutoStopOnDeath = state
        SaveConfig()
    end,
})

flingTab:CreateButton({
    Name = "Save Safe Spot",
    Callback = function()
        SaveSafeSpot()
    end,
})

flingTab:CreateButton({
    Name = "Teleport To Safe Spot",
    Callback = function()
        TeleportToSafeSpot()
    end,
})

flingTab:CreateButton({
    Name = "Reset Character Physics",
    Callback = function()
        if ResetCharacterPhysics() then
            Notify({ Title = "Physics", Content = "Đã reset vận tốc nhân vật.", Duration = 2, Icon = "refresh-cw" })
        else
            Notify({ Title = "Physics", Content = "Không tìm thấy HumanoidRootPart.", Duration = 2, Icon = "alert-circle" })
        end
    end,
})

-- ============================================================================
-- SECTION: GODMODE & ANTI-FALL
-- ============================================================================
flingTab:CreateSection("Godmode & Anti-Fall")

local function HookAntiFall(char)
    task.spawn(function()
        local r = char:WaitForChild("HumanoidRootPart", 10)
        if r and EmoteFlingConfig.antiFallEnabled then
            local rs = game:GetService("RunService")
            local hb = rs.Heartbeat
            local rsd = rs.RenderStepped
            local z = Vector3.zero

            DisconnectConnection("antiFallLoopConn")
            local conn = hb:Connect(function()
                if not EmoteFlingConfig.antiFallEnabled or not r.Parent then
                    DisconnectConnection("antiFallLoopConn")
                    return
                end
                local v = r.AssemblyLinearVelocity
                r.AssemblyLinearVelocity = z
                rsd:Wait()
                r.AssemblyLinearVelocity = v
            end)
            RegisterConnection("antiFallLoopConn", conn)
        end
    end)
end

local antiFallToggle
local function OnAntiFallToggle(Value, isInitialization)
    EmoteFlingConfig.antiFallEnabled = Value

    if EmoteFlingConfig.antiFallEnabled then
        if game.PlaceId ~= 189707 then
            if not isInitialization then
                Notify({ Title = "Error", Content = "You are not in Natural Disasters!", Duration = 5, Icon = "circle-x" })
            end
            EmoteFlingConfig.antiFallEnabled = false
            if antiFallToggle then pcall(function() antiFallToggle:Set(false) end) end
            SaveConfig()
            return
        end

        if LocalPlayer.Character then HookAntiFall(LocalPlayer.Character) end

        DisconnectConnection("antiFallRespawnConn")
        local connRespawn = LocalPlayer.CharacterAdded:Connect(function(char)
            if EmoteFlingConfig.antiFallEnabled then HookAntiFall(char) end
        end)
        RegisterConnection("antiFallRespawnConn", connRespawn)

        if not isInitialization then
            Notify({ Title = "Anti-Fall", Content = "Enabled (NDS) - Persistent Protection", Duration = 3, Icon = "shield" })
        end
    else
        DisconnectConnection("antiFallLoopConn")
        DisconnectConnection("antiFallRespawnConn")
        if not isInitialization then
            Notify({ Title = "Anti-Fall", Content = "Disabled and Physics Normalized.", Duration = 3, Icon = "shield-off" })
        end
    end
    SaveConfig()
end

antiFallToggle = flingTab:CreateToggle({
    Name = "Anti-Fall Damage",
    CurrentValue = EmoteFlingConfig.antiFallEnabled,
    Callback = function(Value) OnAntiFallToggle(Value, not UI_Loaded) end,
})

local function RestoreGodProperties(char)
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if hum then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
        end)
    end
end

local function ApplyGodProperties(char)
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if hum and EmoteFlingConfig.godEnabled then
            pcall(function()
                hum.MaxHealth = 100
                hum.Health = 100
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            end)
        end
    end)
end

local godToggle
local function OnGodToggle(Value, isInitialization)
    EmoteFlingConfig.godEnabled = Value

    if EmoteFlingConfig.godEnabled then
        DisconnectConnection("godLoopConn")
        local connLoop = game:GetService("RunService").Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            if char and EmoteFlingConfig.godEnabled then
                local hum = char:FindFirstChildWhichIsA("Humanoid")
                if hum then hum.Health = 100 end
            end
        end)
        RegisterConnection("godLoopConn", connLoop)

        if LocalPlayer.Character then ApplyGodProperties(LocalPlayer.Character) end

        DisconnectConnection("godRespawnConn")
        local connRespawn = LocalPlayer.CharacterAdded:Connect(function(char)
            if EmoteFlingConfig.godEnabled then ApplyGodProperties(char) end
        end)
        RegisterConnection("godRespawnConn", connRespawn)

        if not isInitialization then
            Notify({ Title = "Godmode", Content = "Immortality enabled and persistent!", Duration = 3, Icon = "heart-pulse" })
        end
    else
        DisconnectConnection("godLoopConn")
        DisconnectConnection("godRespawnConn")
        if LocalPlayer.Character then RestoreGodProperties(LocalPlayer.Character) end
        if not isInitialization then
            Notify({ Title = "Godmode", Content = "Physics and Mortality restored.", Duration = 3, Icon = "heart-crack" })
        end
    end
    SaveConfig()
end

godToggle = flingTab:CreateToggle({
    Name = "Godmode (Anti-Instakill)",
    CurrentValue = EmoteFlingConfig.godEnabled,
    Callback = function(Value) OnGodToggle(Value, not UI_Loaded) end,
})

flingTab:CreateSection("Anti-Fling")

local lastSafeCFrameFling = nil
local lastNotifyTimeFling = 0
local isRecoveringFling = false

local function OnAntiFlingToggle(Value, isInitialization)
    EmoteFlingConfig.antiFlingEnabled = Value

    if EmoteFlingConfig.antiFlingEnabled then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            lastSafeCFrameFling = char.HumanoidRootPart.CFrame
        end

        DisconnectConnection("antiFlingLoopConn")

        local conn = RunService.Stepped:Connect(function(_, dt)
            if not EmoteFlingConfig.antiFlingEnabled then return end

            char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local humanoid = char and char:FindFirstChild("Humanoid")

            if hrp and humanoid and humanoid.Health > 0 then
                local velocity = hrp.AssemblyLinearVelocity
                local rotVelocity = hrp.AssemblyAngularVelocity
                local mag = velocity.Magnitude
                local rotMag = rotVelocity.Magnitude

                if not lastSafeCFrameFling then lastSafeCFrameFling = hrp.CFrame end

                local isControlledMotion = rotMag < 60
                local currentState = humanoid:GetState()
                local isFalling = velocity.Y < -50 and (currentState == Enum.HumanoidStateType.Freefall or currentState == Enum.HumanoidStateType.FallingDown)

                local maxLinear = EmoteFlingConfig.Active and 250 or 150
                local maxVerticalUp = 250
                local maxVerticalDown = -350

                if isControlledMotion then
                    maxLinear = 1000
                    maxVerticalUp = 800
                    if isFalling then
                        maxVerticalDown = -5000
                    else
                        maxVerticalDown = -800
                    end
                end

                local isFlinged = rotMag > 120
                               or velocity.Y > maxVerticalUp
                               or velocity.Y < maxVerticalDown
                               or mag > maxLinear

                if isFlinged then
                    isRecoveringFling = true
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero

                    if lastSafeCFrameFling then
                        hrp.CFrame = lastSafeCFrameFling
                    end

                    if currentState == Enum.HumanoidStateType.Physics or currentState == Enum.HumanoidStateType.Ragdoll or currentState == Enum.HumanoidStateType.FallingDown then
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                        humanoid.PlatformStand = false
                        humanoid.Sit = false
                    end

                    if tick() - lastNotifyTimeFling > 2.0 then
                        Notify({Title = "Anti-Fling", Content = "Anomalia cinética suprimida.", Duration = 1.5, Icon = "shield"})
                        lastNotifyTimeFling = tick()
                    end
                else
                    local distance = (hrp.Position - lastSafeCFrameFling.Position).Magnitude

                    if distance > 50 and mag < 100 and not isRecoveringFling then
                        lastSafeCFrameFling = hrp.CFrame
                    end

                    if isControlledMotion and mag < 900 then
                        lastSafeCFrameFling = hrp.CFrame
                        isRecoveringFling = false
                    end
                end
            end
        end)
        RegisterConnection("antiFlingLoopConn", conn)

        if not isInitialization then
            Notify({Title = "Anti-Fling", Content = "Proteção Absoluta e Fly Bypass sincronizados.", Duration = 2.5, Icon = "check-circle"})
        end
    else
        DisconnectConnection("antiFlingLoopConn")
        lastSafeCFrameFling = nil
        isRecoveringFling = false
        if not isInitialization then
            Notify({Title = "Anti-Fling", Content = "Desativado.", Duration = 2.5, Icon = "x-circle"})
        end
    end
    SaveConfig()
end

antiFlingToggle = flingTab:CreateToggle({
    Name = "Anti-Fling Protection",
    CurrentValue = EmoteFlingConfig.antiFlingEnabled,
    Callback = function(Value) OnAntiFlingToggle(Value, not UI_Loaded) end,
})

local NoClipStates = setmetatable({}, {__mode = "k"})

local function RestoreNoClip(char)
    if not char then return end
    for part, state in pairs(NoClipStates) do
        if part and part.Parent then part.CanCollide = state end
    end
    for k in pairs(NoClipStates) do NoClipStates[k] = nil end
end

local function HookNoClip(char)
    DisconnectConnection("noclipLoopConn")
    DisconnectConnection("noclipAddedConn")
    if not EmoteFlingConfig.noclipEnabled then return end

    local parts = {}
    for k in pairs(NoClipStates) do NoClipStates[k] = nil end

    local function registerPart(part)
        if part:IsA("BasePart") then
            table.insert(parts, part)
            if NoClipStates[part] == nil then
                NoClipStates[part] = part.CanCollide
            end
        end
    end

    for _, part in ipairs(char:GetDescendants()) do
        registerPart(part)
    end

    local addedConn = char.DescendantAdded:Connect(registerPart)
    RegisterConnection("noclipAddedConn", addedConn)

    local conn = RunService.Stepped:Connect(function()
        if not EmoteFlingConfig.noclipEnabled or not char.Parent then
            DisconnectConnection("noclipLoopConn")
            DisconnectConnection("noclipAddedConn")
            return
        end
        for i = 1, #parts do
            local part = parts[i]
            if part.Parent and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
    RegisterConnection("noclipLoopConn", conn)
end

local noclipToggle
local function OnNoClipToggle(Value, isInitialization)
    EmoteFlingConfig.noclipEnabled = Value

    if EmoteFlingConfig.noclipEnabled then
        if LocalPlayer.Character then HookNoClip(LocalPlayer.Character) end

        DisconnectConnection("noclipRespawnConn")
        local connRespawn = LocalPlayer.CharacterAdded:Connect(function(char)
            if EmoteFlingConfig.noclipEnabled then HookNoClip(char) end
        end)
        RegisterConnection("noclipRespawnConn", connRespawn)

        if not isInitialization then
            Notify({ Title = "NoClip", Content = "Enabled.", Duration = 3, Icon = "ghost" })
        end
    else
        DisconnectConnection("noclipLoopConn")
        DisconnectConnection("noclipRespawnConn")
        DisconnectConnection("noclipAddedConn")

        if LocalPlayer.Character then RestoreNoClip(LocalPlayer.Character) end

        if not isInitialization then
            Notify({ Title = "NoClip", Content = "Disabled - Collisions restored.", Duration = 3, Icon = "box" })
        end
    end
    SaveConfig()
end

noclipToggle = flingTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = EmoteFlingConfig.noclipEnabled,
    Callback = function(Value) OnNoClipToggle(Value, not UI_Loaded) end,
})

-- ============================================================================
-- UI UPDATE LOG 3.0 TAB
-- ============================================================================
local updateLogTab = uiWindow:CreateTab({ Title = "Update Log 3.0", Icon = "file-text" })

updateLogTab:CreateSection("Version 3.0 Highlights")

updateLogTab:CreateButton({
    Name = "v3.0: Auto-Enable Anti-Fall Damage",
    Callback = function()
        Notify({
            Title = "Update Log 3.0",
            Content = "Tự động kích hoạt Anti-Fall Damage ngay khi chạy script.",
            Duration = 3,
            Icon = "shield"
        })
    end,
})

updateLogTab:CreateButton({
    Name = "v3.0: Added Spin Fling & Speed",
    Callback = function()
        Notify({
            Title = "Update Log 3.0",
            Content = "Xoay tròn nhân vật khi Fling kèm thanh chỉnh tốc độ xoay (10-150).",
            Duration = 3,
            Icon = "rotate-cw"
        })
    end,
})

updateLogTab:CreateButton({
    Name = "v3.0: Added Walk on Air Platform",
    Callback = function()
        Notify({
            Title = "Update Log 3.0",
            Content = "Tạo bệ đỡ vô hình dưới chân để đi trên không trung và tránh rơi vực.",
            Duration = 3,
            Icon = "layers"
        })
    end,
})

updateLogTab:CreateSection("Previous Changelog (v2.0 & v1.x)")

updateLogTab:CreateButton({
    Name = "v2.0: Safe Spot, Reset Physics & Auto-Stop",
    Callback = function()
        Notify({
            Title = "Changelog v2.0",
            Content = "Thêm Save/Teleport Safe Spot, Reset Physics và tự dừng fling khi chết.",
            Duration = 3,
            Icon = "map-pin"
        })
    end,
})

updateLogTab:CreateButton({
    Name = "v1.x: Presets, Floating Buttons & Guards",
    Callback = function()
        Notify({
            Title = "Changelog v1.x",
            Content = "Preset animations, Floating Buttons, Anti-Fall, Godmode, Anti-Fling, NoClip.",
            Duration = 3,
            Icon = "info"
        })
    end,
})

-- ============================================================================
-- CHARACTER RESPAWN SAFETY & GLOBAL CLEANUP
-- ============================================================================
DisconnectConnection("charAddedConn")
local connCharAdded = LocalPlayer.CharacterAdded:Connect(function(newChar)
    if EmoteFlingConfig.Active then
        EmoteFlingConfig.Active = false
        Notify({ Title = "Emote Fling", Content = "Interrupted (respawn).", Duration = 2, Icon = "shield-off" })
    end
end)
RegisterConnection("charAddedConn", connCharAdded)

local isCleaningUp = false
_G.EmoteFling_GlobalCleanup = function()
    if isCleaningUp then return end
    isCleaningUp = true

    for name, _ in pairs(EventConnections) do
        DisconnectConnection(name)
    end

    pcall(function() destroyFloatingButtons() end)
    pcall(function() DestroyAirWalkPart() end)

    if EmoteFlingConfig.Active then
        EmoteFlingConfig.Active = false
    end

    if uiWindow and type(uiWindow.Destroy) == "function" then
        pcall(function() uiWindow:Destroy() end)
    end
end

if uiWindow and typeof(uiWindow) == "table" and type(uiWindow.Destroy) == "function" then
    local originalDestroy = uiWindow.Destroy
    uiWindow.Destroy = function(self, ...)
        if not isCleaningUp then
            _G.EmoteFling_GlobalCleanup()
        end
        return originalDestroy(self, ...)
    end
end

UI_Loaded = true

-- Tự động kích hoạt Anti-Fall Damage ngay khi load
OnAntiFallToggle(true, true)

if EmoteFlingConfig.godEnabled and not EventConnections["godRespawnConn"] then
    OnGodToggle(true, true)
end

if EmoteFlingConfig.antiFlingEnabled and not EventConnections["antiFlingLoopConn"] then
    OnAntiFlingToggle(true, true)
end

if EmoteFlingConfig.noclipEnabled and not EventConnections["noclipLoopConn"] then
    OnNoClipToggle(true, true)
end

if EmoteFlingConfig.AirWalkEnabled and not EventConnections["airWalkConn"] then
    OnAirWalkToggle(true, true)
end

if EmoteFlingConfig.FloatingButtonsEnabled and #floatingButtons == 0 then
    createFloatingButtons()
end

if ConfigLoaded then
    Notify({ Title = "Emote Fling", Content = "Config loaded & Anti-Fall active (v" .. SCRIPT_VERSION .. ").", Duration = 2, Icon = "check-circle" })
else
    Notify({ Title = "Emote Fling", Content = "Module loaded - v" .. SCRIPT_VERSION .. " (Anti-Fall Auto).", Duration = 3, Icon = "check-circle" })
end
