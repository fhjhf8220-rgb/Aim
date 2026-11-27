-- Delta Script: Aimbot + ESP с меню (Для телефона)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ================= НАСТРОЙКИ =================
local Settings = {
    Aimbot = {
        Enabled = true,
        FOV = 120,
        Smoothness = 0.15,
        TeamCheck = true,
        Part = "Head",
    },
    ESP = {
        Enabled = true,
        TeamCheck = true,
        Color = Color3.fromRGB(255, 0, 0),
    }
}

-- ================= СОЗДАНИЕ МЕНЮ (GUI) =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 260)
MainFrame.Position = UDim2.new(0, 20, 0, 100)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Title.Text = "Delta Aimbot & WH"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Parent = MainFrame

-- Кнопка Аимбота
local AimbotBtn = Instance.new("TextButton")
AimbotBtn.Size = UDim2.new(1, -20, 0, 30)
AimbotBtn.Position = UDim2.new(0, 10, 0, 40)
AimbotBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
AimbotBtn.Text = "Aimbot: ON"
AimbotBtn.TextColor3 = Color3.new(1, 1, 1)
AimbotBtn.Font = Enum.Font.SourceSansBold
AimbotBtn.TextSize = 14
AimbotBtn.Parent = MainFrame

AimbotBtn.MouseButton1Click:Connect(function()
    Settings.Aimbot.Enabled = not Settings.Aimbot.Enabled
    AimbotBtn.Text = "Aimbot: " .. (Settings.Aimbot.Enabled and "ON" or "OFF")
    AimbotBtn.BackgroundColor3 = Settings.Aimbot.Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

-- Кнопка ВХ
local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(1, -20, 0, 30)
ESPBtn.Position = UDim2.new(0, 10, 0, 80)
ESPBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
ESPBtn.Text = "WallHack (ESP): ON"
ESPBtn.TextColor3 = Color3.new(1, 1, 1)
ESPBtn.Font = Enum.Font.SourceSansBold
ESPBtn.TextSize = 14
ESPBtn.Parent = MainFrame

ESPBtn.MouseButton1Click:Connect(function()
    Settings.ESP.Enabled = not Settings.ESP.Enabled
    ESPBtn.Text = "WallHack (ESP): " .. (Settings.ESP.Enabled and "ON" or "OFF")
    ESPBtn.BackgroundColor3 = Settings.ESP.Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

-- Ползунок FOV (Радиус аимбота)
local FOVLabel = Instance.new("TextLabel")
FOVLabel.Size = UDim2.new(1, -20, 0, 20)
FOVLabel.Position = UDim2.new(0, 10, 0, 120)
FOVLabel.BackgroundTransparency = 1
FOVLabel.Text = "FOV (Радиус): 120"
FOVLabel.TextColor3 = Color3.new(1, 1, 1)
FOVLabel.TextXAlignment = Enum.TextXAlignment.Left
FOVLabel.Font = Enum.Font.SourceSans
FOVLabel.TextSize = 14
FOVLabel.Parent = MainFrame

local FOVSlider = Instance.new("TextButton")
FOVSlider.Size = UDim2.new(1, -20, 0, 10)
FOVSlider.Position = UDim2.new(0, 10, 0, 145)
FOVSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
FOVSlider.Text = ""
FOVSlider.AutoButtonColor = false
FOVSlider.Parent = MainFrame

local FOVFill = Instance.new("Frame")
FOVFill.Size = UDim2.new(0.5, 0, 1, 0)
FOVFill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
FOVFill.BorderSizePixel = 0
FOVFill.Parent = FOVSlider

local draggingFOV = false
FOVSlider.MouseButton1Down:Connect(function() draggingFOV = true end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingFOV = false end end)

UserInputService.InputChanged:Connect(function(input)
    if draggingFOV and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local mouseX = input.Position.X
        local sliderAbsPos = FOVSlider.AbsolutePosition.X
        local sliderSize = FOVSlider.AbsoluteSize.X
        local percent = math.clamp((mouseX - sliderAbsPos) / sliderSize, 0, 1)
        FOVFill.Size = UDim2.new(percent, 0, 1, 0)
        Settings.Aimbot.FOV = math.floor(percent * 300) + 10
        FOVLabel.Text = "FOV (Радиус): " .. Settings.Aimbot.FOV
    end
end)

-- Ползунок Smoothness (Плавность)
local SmoothLabel = Instance.new("TextLabel")
SmoothLabel.Size = UDim2.new(1, -20, 0, 20)
SmoothLabel.Position = UDim2.new(0, 10, 0, 170)
SmoothLabel.BackgroundTransparency = 1
SmoothLabel.Text = "Плавность: 0.15"
SmoothLabel.TextColor3 = Color3.new(1, 1, 1)
SmoothLabel.TextXAlignment = Enum.TextXAlignment.Left
SmoothLabel.Font = Enum.Font.SourceSans
SmoothLabel.TextSize = 14
SmoothLabel.Parent = MainFrame

local SmoothSlider = Instance.new("TextButton")
SmoothSlider.Size = UDim2.new(1, -20, 0, 10)
SmoothSlider.Position = UDim2.new(0, 10, 0, 195)
SmoothSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
SmoothSlider.Text = ""
SmoothSlider.AutoButtonColor = false
SmoothSlider.Parent = MainFrame

local SmoothFill = Instance.new("Frame")
SmoothFill.Size = UDim2.new(0.3, 0, 1, 0)
SmoothFill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
SmoothFill.BorderSizePixel = 0
SmoothFill.Parent = SmoothSlider

local draggingSmooth = false
SmoothSlider.MouseButton1Down:Connect(function() draggingSmooth = true end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then draggingSmooth = false end end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSmooth and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local mouseX = input.Position.X
        local sliderAbsPos = SmoothSlider.AbsolutePosition.X
        local sliderSize = SmoothSlider.AbsoluteSize.X
        local percent = math.clamp((mouseX - sliderAbsPos) / sliderSize, 0, 1)
        SmoothFill.Size = UDim2.new(percent, 0, 1, 0)
        Settings.Aimbot.Smoothness = 0.05 + (percent * 0.45)
        SmoothLabel.Text = "Плавность: " .. string.format("%.2f", Settings.Aimbot.Smoothness)
    end
end)

-- ================= ЛОГИКА AIMBOT (ДЛЯ ТЕЛЕФОНА) =================
local aiming = false

local function getClosestPlayer()
    local closest, shortestDist = nil, Settings.Aimbot.FOV
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                if Settings.Aimbot.TeamCheck and player.Team == LocalPlayer.Team then continue end
                local part = player.Character:FindFirstChild(Settings.Aimbot.Part)
                if not part then continue end
                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local mousePos = UserInputService:GetMouseLocation()
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        closest = player
                    end
                end
            end
        end
    end
    return closest
end

-- Включаем аим при касании экрана (пальцем)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Touch and Settings.Aimbot.Enabled then
        aiming = true
    end
end)

-- Выключаем при отрыве пальца
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then 
        aiming = false 
    end
end)

RunService.RenderStepped:Connect(function()
    if aiming and Settings.Aimbot.Enabled then
        local target = getClosestPlayer()
        if target and target.Character then
            local part = target.Character:FindFirstChild(Settings.Aimbot.Part)
            if part then
                local newCF = CFrame.new(Camera.CFrame.Position, part.Position)
                Camera.CFrame = Camera.CFrame:Lerp(newCF, Settings.Aimbot.Smoothness)
            end
        end
    end
end)

-- ================= ЛОГИКА ESP (ВХ) =================
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end
    espObjects[player] = {
        box = Drawing.new("Square"),
        name = Drawing.new("Text"),
        dist = Drawing.new("Text"),
        hp = Drawing.new("Square"),
        tracer = Drawing.new("Line"),
    }
    local o = espObjects[player]
    o.box.Thickness = 1; o.box.Filled = false; o.box.Color = Settings.ESP.Color
    o.name.Size = 14; o.name.Center = true; o.name.Outline = true; o.name.Color = Color3.new(1,1,1)
    o.dist.Size = 12; o.dist.Center = true; o.dist.Outline = true; o.dist.Color = Color3.fromRGB(200,200,200)
    o.hp.Thickness = 1; o.hp.Filled = true
    o.tracer.Thickness = 1; o.tracer.Color = Settings.ESP.Color
end

local function removeESP(player)
    if espObjects[player] then
        for _, obj in pairs(espObjects[player]) do obj:Remove() end
        espObjects[player] = nil
    end
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)
for _, p in pairs(Players:GetPlayers()) do createESP(p) end

RunService.RenderStepped:Connect(function()
    for player, o in pairs(espObjects) do
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local head = char and char:FindFirstChild("Head")

        local show = Settings.ESP.Enabled and hrp and hum and hum.Health > 0
        if show and Settings.ESP.TeamCheck and player.Team == LocalPlayer.Team then show = false end

        if not show or not head then
            for _, obj in pairs(o) do obj.Visible = false end
            continue
        end

        local headPos, onScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.5,0))
        local hrpPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
        if not onScreen then
            for _, obj in pairs(o) do obj.Visible = false end
            continue
        end

        local top = Vector2.new(headPos.X, headPos.Y)
        local bottom = Vector2.new(hrpPos.X, hrpPos.Y)
        local height = math.abs(bottom.Y - top.Y)
        local width = height / 2
        local dist = (Camera.CFrame.Position - hrp.Position).Magnitude

        o.box.Size = Vector2.new(width, height)
        o.box.Position = Vector2.new(top.X - width/2, top.Y)
        o.box.Visible = true

        o.name.Text = player.Name
        o.name.Position = Vector2.new(top.X, top.Y - 18)
        o.name.Visible = true

        o.dist.Text = math.floor(dist) .. "m"
        o.dist.Position = Vector2.new(top.X, bottom.Y + 4)
        o.dist.Visible = true

        local hpRatio = hum.Health / hum.MaxHealth
        local barH = height * hpRatio
        o.hp.Size = Vector2.new(3, barH)
        o.hp.Position = Vector2.new(top.X - width/2 - 6, bottom.Y - barH)
        o.hp.Color = Color3.fromRGB(255*(1-hpRatio), 255*hpRatio, 0)
        o.hp.Visible = true

        o.tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
        o.tracer.To = Vector2.new(top.X, bottom.Y)
        o.tracer.Visible = true
    end
end)
