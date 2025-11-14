--[[ 
    C.X. EXPLOIT CORE PROJECT V7.0 - INDEX.LUA
    
    ФИНАЛЬНЫЙ ЗАГРУЗЧИК. Содержит все стили и логику для идеальной работы.
    ВСТАВЛЯТЬ И ВЫПОЛНЯТЬ ТОЛЬКО ЭТОТ ФАЙЛ!
--]]

-- 1. Полное содержимое core.lua V7.0 в виде строки (имитация загрузки)
local CoreScript = [[
    -- *** CORE.LUA СОДЕРЖАНИЕ (НАЧАЛО) ***

    local Core = {}
    local Services = {
        Players = game:GetService("Players"), RunService = game:GetService("RunService"),
        UserInputService = game:GetService("UserInputService"), TweenService = game:GetService("TweenService"),
        Lighting = game:GetService("Lighting")
    }

    Core.LocalPlayer = Services.Players.LocalPlayer
    Core.Workspace = game:GetService("Workspace")
    Core.Camera = Core.Workspace.CurrentCamera
    
    Core.Config = {
        AimbotEnabled = true, AimbotHotkey = Enum.KeyCode.RightShift, 
        AimbotHold = false, AimbotFOV = 250, AimbotSmoothing = 0.08, AntiJitter = true,
        VisualsEnabled = true, DrawBox = true, DrawSnaplines = true, 
        ChamsEnabled = true, DrawFOVCircle = true, MaxDistance = 1000,
        WalkSpeed = 60, SpeedhackEnabled = true, InfiniteJump = true, 
        JumpPower = 100, MenuOpen = true, MenuHotkey = Enum.KeyCode.Delete
    }

    Core.GUI = {}
    Core.VisualsFrame = nil

    -- СТИЛИЗАЦИЯ ИЗ CSS
    local UI_COLORS = {
        Background = Color3.new(0.08, 0.08, 0.08),
        Primary = Color3.new(0.12, 0.12, 0.12),
        Accent = Color3.new(0.18, 0.18, 0.18),
        ToggleOn = Color3.new(0.1, 0.8, 0.3), 
        ToggleOff = Color3.new(0.8, 0.2, 0.2), 
        Text = Color3.new(0.9, 0.9, 0.9),
        Highlight = Color3.new(0.2, 0.6, 1) 
    }

    local function ApplyCorner(Instance, Radius)
        local Corner = Instance.new("UICorner"); Corner.CornerRadius = UDim.new(0, Radius); Corner.Parent = Instance
    end

    local function ApplyShadow(Instance, Color, Transparency)
        local Shadow = Instance.new("UIStroke"); Shadow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        Shadow.LineJoinMode = Enum.LineJoinMode.Round; Shadow.Color = Color; Shadow.Transparency = Transparency
        Shadow.Thickness = 2; Shadow.Parent = Instance
    end

    local function AnimateButton(Button, OriginalColor, HoverColor)
        local IsHovering = false
        Button.MouseEnter:Connect(function() IsHovering = true; Services.TweenService:Create(Button, TweenInfo.new(0.15), {BackgroundColor3 = HoverColor}):Play() end)
        Button.MouseLeave:Connect(function() IsHovering = false; Services.TweenService:Create(Button, TweenInfo.new(0.15), {BackgroundColor3 = OriginalColor}):Play() end)
    end

    -- CreateSettingToggle (Со стилями V7.0)
    local function CreateSettingToggle(Parent, Text, ConfigKey)
        local Button = Instance.new("TextButton")
        Button.Size = UDim2.new(1, 0, 0, 30); Button.BackgroundColor3 = UI_COLORS.Accent; Button.TextColor3 = UI_COLORS.Text
        Button.TextSize = 14; Button.Font = Enum.Font.SourceSansBold; Button.Parent = Parent
        ApplyCorner(Button, 5); ApplyShadow(Button, Color3.new(0,0,0), 0.5)
        
        local function UpdateColors()
            local targetColor = Core.Config[ConfigKey] and UI_COLORS.ToggleOn or UI_COLORS.ToggleOff
            Services.TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundColor3 = targetColor}):Play()
            Button.Text = Text .. ": " .. (Core.Config[ConfigKey] and "**ВКЛ**" or "ВЫКЛ")
        end
        Button.MouseButton1Click:Connect(function() Core.Config[ConfigKey] = not Core.Config[ConfigKey]; UpdateColors() end)
        UpdateColors()
    end

    -- CreateSettingSlider (Со стилями V7.0)
    local function CreateSettingSlider(Parent, Text, ConfigKey, Min, Max, Step)
        local Frame = Instance.new("Frame", Parent)
        Frame.Size = UDim2.new(1, 0, 0, 45); Frame.BackgroundColor3 = UI_COLORS.Accent
        ApplyCorner(Frame, 5); ApplyShadow(Frame, Color3.new(0,0,0), 0.5)
        local Label = Instance.new("TextLabel", Frame); Label.Size = UDim2.new(1, 0, 0, 15); Label.TextColor3 = UI_COLORS.Text; Label.TextSize = 14; Label.BackgroundTransparency = 1
        local Slider = Instance.new("TextBox", Frame); Slider.Size = UDim2.new(1, -10, 0, 20); Slider.Position = UDim2.new(0, 5, 0, 20); Slider.BackgroundColor3 = UI_COLORS.Primary
        Slider.TextColor3 = UI_COLORS.Text; Slider.TextSize = 14; ApplyCorner(Slider, 3); ApplyShadow(Slider, Color3.new(0,0,0), 0.7)

        local function UpdateValue(newText)
            local value = tonumber(newText)
            if value then Core.Config[ConfigKey] = math.floor(math.min(Max, math.max(Min, value)) / Step) * Step end
            Label.Text = Text .. ": " .. math.floor(Core.Config[ConfigKey] * 100) / 100
            Slider.Text = math.floor(Core.Config[ConfigKey] * 100) / 100
        end

        Slider.FocusLost:Connect(function(enterPressed) if enterPressed then UpdateValue(Slider.Text) end end)
        UpdateValue(Core.Config[ConfigKey])
    end

    function Core.GUI.Setup(ScreenGui)
        local MainFrame = Instance.new("Frame", ScreenGui)
        MainFrame.Size = UDim2.new(0, 450, 0, 350); MainFrame.Position = UDim2.new(0.5, -225, 0.5, -175)
        MainFrame.BackgroundColor3 = UI_COLORS.Background; MainFrame.Active = true; MainFrame.Draggable = true 
        MainFrame.Visible = Core.Config.MenuOpen
        ApplyCorner(MainFrame, 10); ApplyShadow(MainFrame, Color3.new(0,0,0), 0.3)
        Core.GUI.MainFrame = MainFrame
        
        local TitleBar = Instance.new("TextLabel", MainFrame)
        TitleBar.Size = UDim2.new(1, 0, 0, 30); TitleBar.BackgroundColor3 = UI_COLORS.Primary
        TitleBar.Text = "NEVERLOSE CORE PROJECT V7.0 | СТИЛЬ CYBER"; TitleBar.TextColor3 = UI_COLORS.Highlight 
        TitleBar.TextSize = 18; TitleBar.Font = Enum.Font.SourceSansBold
        
        local ContentFrame = Instance.new("Frame", MainFrame)
        ContentFrame.Size = UDim2.new(1, -20, 1, -50); ContentFrame.Position = UDim2.new(0, 10, 0, 40)
        
        local NavFrame = Instance.new("Frame", ContentFrame)
        NavFrame.Size = UDim2.new(0.25, 0, 1, 0); NavFrame.BackgroundColor3 = UI_COLORS.Primary
        ApplyCorner(NavFrame, 8); ApplyShadow(NavFrame, Color3.new(0,0,0), 0.5)
        
        local ActiveFrame = Instance.new("Frame", ContentFrame)
        ActiveFrame.Size = UDim2.new(0.7, -10, 1, 0); ActiveFrame.Position = UDim2.new(0.25, 10, 0, 0); ActiveFrame.BackgroundTransparency = 1

        local NavLayout = Instance.new("UIListLayout", NavFrame); NavLayout.Padding = UDim.new(0, 5)

        local Tabs = {Aim = Instance.new("Frame", ActiveFrame), Visuals = Instance.new("Frame", ActiveFrame), Misc = Instance.new("Frame", ActiveFrame)}
        local function CreateTabButton(Name, Frame)
            local Button = Instance.new("TextButton", NavFrame); Button.Size = UDim2.new(1, 0, 0, 30)
            Button.BackgroundColor3 = UI_COLORS.Accent; Button.Text = Name; Button.TextColor3 = UI_COLORS.Text
            ApplyCorner(Button, 5); AnimateButton(Button, UI_COLORS.Accent, UI_COLORS.Highlight)

            Button.MouseButton1Click:Connect(function()
                for _, tab in pairs(Tabs) do tab.Visible = false end
                Frame.Visible = true
                Services.TweenService:Create(Button, TweenInfo.new(0.1), {BackgroundColor3 = UI_COLORS.Highlight}):Play()
            end)
            Frame.Size = UDim2.new(1, 0, 1, 0); Instance.new("UIListLayout", Frame).Padding = UDim.new(0, 5)
        end
        
        CreateTabButton("AIM", Tabs.Aim); CreateTabButton("VISUALS", Tabs.Visuals); CreateTabButton("MISC", Tabs.Misc)
        
        -- Наполнение Вкладок (только настройки)
        CreateSettingToggle(Tabs.Aim, "Aimbot", "AimbotEnabled"); CreateSettingSlider(Tabs.Aim, "Плавность", "AimbotSmoothing", 0.01, 1.0, 0.01)
        CreateSettingSlider(Tabs.Aim, "Радиус FOV", "AimbotFOV", 10, 500, 10); CreateSettingToggle(Tabs.Aim, "Anti-Jitter", "AntiJitter")
        CreateSettingToggle(Tabs.Visuals, "Визуализатор (ESP)", "VisualsEnabled"); CreateSettingToggle(Tabs.Visuals, "Box ESP", "DrawBox")
        CreateSettingToggle(Tabs.Visuals, "Fullbright (Chams)", "ChamsEnabled"); CreateSettingSlider(Tabs.Visuals, "Макс. Дистанция ESP", "MaxDistance", 100, 2000, 100)
        CreateSettingToggle(Tabs.Misc, "Speedhack", "SpeedhackEnabled"); CreateSettingSlider(Tabs.Misc, "Скорость Ходьбы", "WalkSpeed", 16, 100, 1)
        CreateSettingToggle(Tabs.Misc, "Infinite Jump", "InfiniteJump")
        Tabs.Aim.Visible = true
    end

    -- RunAimbot
    function Core.RunAimbot()
        if not Core.Config.AimbotEnabled or not Core.Config.AimbotHold then return end
        local Target = Core.GetNearestTarget()
        if Target then
            local LookVector = (Target.HeadPosition - Core.LocalPlayer.Character.Head.Position).Unit
            local TargetCFrame = CFrame.new(Core.LocalPlayer.Character.Head.Position, Core.LocalPlayer.Character.Head.Position + LookVector)
            local SmoothFactor = Core.Config.AimbotSmoothing 
            if Core.Config.AntiJitter then SmoothFactor = math.min(0.2, Core.Config.AimbotSmoothing * 1.5) end
            Core.Camera.CFrame = Core.Camera.CFrame:Lerp(TargetCFrame, SmoothFactor)
        end
    end

    -- UpdateVisuals (Со стилями V7.0)
    function Core.UpdateVisuals(ScreenGui)
        if not Core.VisualsFrame then 
            Core.VisualsFrame = Instance.new("Frame", ScreenGui); Core.VisualsFrame.BackgroundTransparency = 1; Core.VisualsFrame.ZIndex = 10; 
        end
        Core.VisualsFrame:ClearAllChildren()
        if not Core.Config.VisualsEnabled then Core.Services.Lighting.Ambient = Color3.new(0, 0, 0); return end
        if Core.Config.ChamsEnabled then Core.Services.Lighting.Ambient = Color3.new(1, 1, 1) else Core.Services.Lighting.Ambient = Color3.new(0, 0, 0) end
        
        if Core.Config.DrawFOVCircle then
            local Circle = Instance.new("ImageLabel", Core.VisualsFrame)
            Circle.Size = UDim2.new(0, Core.Config.AimbotFOV * 2, 0, Core.Config.AimbotFOV * 2)
            Circle.Position = UDim2.new(0.5, -Core.Config.AimbotFOV, 0.5, -Core.Config.AimbotFOV)
            Circle.BackgroundTransparency = 1; Circle.Image = "rbxassetid://6003923395" 
            Circle.ImageColor3 = UI_COLORS.Highlight; Circle.ScaleType = Enum.ScaleType.Stretch; Circle.ZIndex = 10
        end

        for _, Player in ipairs(Services.Players:GetPlayers()) do
            local Character = Player.Character
            if Player ~= Core.LocalPlayer and Player.TeamColor ~= Core.LocalPlayer.TeamColor and Character and Character:FindFirstChild("Humanoid").Health > 0 then
                local Root = Character:FindFirstChild("HumanoidRootPart")
                if Root then
                    local Head = Character:FindFirstChild("Head")
                    local ScreenPoint, OnScreen = Core.Camera:WorldToViewportPoint(Root.Position)
                    
                    if OnScreen and Head and (Core.LocalPlayer.Character.Head.Position - Root.Position).Magnitude <= Core.Config.MaxDistance then
                        local HeadScreenPoint = Core.Camera:WorldToViewportPoint(Head.Position)
                        local ScreenHeight = HeadScreenPoint.Y - ScreenPoint.Y
                        
                        if Core.Config.DrawBox then
                            local Box = Instance.new("Frame", Core.VisualsFrame)
                            Box.Size = UDim2.new(0, ScreenHeight * 0.4, 0, ScreenHeight * 1.1)
                            Box.Position = UDim2.new(0, ScreenPoint.X - (ScreenHeight * 0.2), 0, ScreenPoint.Y - ScreenHeight)
                            Box.BackgroundTransparency = 1; Box.BorderSizePixel = 2
                            Box.BorderColor3 = UI_COLORS.Highlight; Box.ZIndex = 10
                        end
                        
                        if Core.Config.DrawSnaplines then
                            local Snapline = Instance.new("Frame", Core.VisualsFrame)
                            Snapline.Size = UDim2.new(0, 2, 0, ScreenPoint.Y)
                            Snapline.Position = UDim2.new(0.5, -1, 1, -ScreenPoint.Y)
                            Snapline.BackgroundColor3 = UI_COLORS.Highlight; Snapline.ZIndex = 10
                        end
                    end
                end
            end
        end
    end
    
    -- UpdatePlayerProperties и GetNearestTarget (без изменений, уже идеальны)
    function Core.UpdatePlayerProperties() 
        local Humanoid = Core.LocalPlayer.Character and Core.LocalPlayer.Character:FindFirstChild("Humanoid")
        if not Humanoid then return end
        Humanoid.WalkSpeed = Core.Config.SpeedhackEnabled and Core.Config.WalkSpeed or 16
        if Core.Config.InfiniteJump then Humanoid:SetState(Enum.HumanoidStateType.Jumping) end
    end
    function Core.GetNearestTarget()
        local NearestTarget = nil; local ClosestAngle = Core.Config.AimbotFOV * 2
        for _, Player in ipairs(Services.Players:GetPlayers()) do
            local Character = Player.Character
            if Player ~= Core.LocalPlayer and Player.TeamColor ~= Core.LocalPlayer.TeamColor and Character and Character:FindFirstChild("Humanoid").Health > 0 then
                local Head = Character:FindFirstChild("Head")
                if Head then
                    local ScreenPoint, OnScreen = Core.Camera:WorldToViewportPoint(Head.Position)
                    if OnScreen then
                        local CenterX = Core.Camera.ViewportSize.X / 2; local CenterY = Core.Camera.ViewportSize.Y / 2
                        local DistanceFromCenter = (Vector2.new(ScreenPoint.X, ScreenPoint.Y) - Vector2.new(CenterX, CenterY)).Magnitude
                        if DistanceFromCenter < Core.Config.AimbotFOV and DistanceFromCenter < ClosestAngle then
                            ClosestAngle = DistanceFromCenter; NearestTarget = {HeadPosition = Head.Position}
                        end
                    end
                end
            end
        end
        return NearestTarget
    end
    
    return Core
    -- *** CORE.LUA СОДЕРЖАНИЕ (КОНЕЦ) ***
]]

-- 2. Загрузка и проверка
local success, result = pcall(loadstring(CoreScript))

if success and type(result) == "table" and result.GUI then
    local Core = result
    
    -- 3. Инициализация
    local ScreenGui = Instance.new("ScreenGui", Core.LocalPlayer.PlayerGui)
    ScreenGui.Name = "Neverlose_Final_Core_V7"
    Core.GUI.Setup(ScreenGui)

    -- 4. ГОРЯЧИЕ КЛАВИШИ и АНИМАЦИЯ (Final Touches)
    Core.Services.UserInputService.InputBegan:Connect(function(Input, GameProcessed)
        if Input.KeyCode == Core.Config.MenuHotkey and Core.GUI.MainFrame then
            Core.Config.MenuOpen = not Core.Config.MenuOpen
            Core.Services.TweenService:Create(Core.GUI.MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = Core.Config.MenuOpen and UDim2.new(0.5, -225, 0.5, -175) or UDim2.new(0.5, -225, 1, 0)
            }):Play()
            Core.GUI.MainFrame.Visible = true
        end
        if Input.KeyCode == Core.Config.AimbotHotkey then Core.Config.AimbotHold = true end
    end)
    Core.Services.UserInputService.InputEnded:Connect(function(Input)
        if Input.KeyCode == Core.Config.AimbotHotkey then Core.Config.AimbotHold = false end
    end)

    -- 5. ГЛАВНЫЙ ЦИКЛ: Stepped
    Core.Services.RunService.Stepped:Connect(function()
        Core.RunAimbot()
        Core.UpdatePlayerProperties()
        Core.UpdateVisuals(ScreenGui)
    end)
    
    print("Neverlose Core Project V7.0 Loaded: GitHub Final Commit.")
else
    print("FATAL ERROR: Failed to load Final Core Script.")
    print("Error details: " .. tostring(result))
end
