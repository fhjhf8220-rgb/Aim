-- Delta Script: Распад (Финальная версия)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    Aimbot = { Enabled = true, FOV = 150, Smoothness = 0.15 },
    ESP = { Enabled = true, ColorPlayer = Color3.fromRGB(255, 0, 0), ColorNPC = Color3.fromRGB(255, 255, 0) },
    Movement = { Speed = false, Fly = false },
    FastTool = false,
    FastAnim = false
}

-- ================= МЕНЮ =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DecayMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 380)
MainFrame.Position = UDim2.new(0, 20, 0, 100)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local function createBtn(text, y, isOn)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 35)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.BackgroundColor3 = isOn and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    btn.Text = text .. (isOn and ": ВКЛ" or ": ВЫКЛ")
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansBold
    btn.Parent = MainFrame
    return btn
end

local AimbotBtn = createBtn("Аим", 10, Settings.Aimbot.Enabled)
AimbotBtn.MouseButton1Click:Connect(function()
    Settings.Aimbot.Enabled = not Settings.Aimbot.Enabled
    AimbotBtn.Text = "Аим: " .. (Settings.Aimbot.Enabled and "ВКЛ" or "ВЫКЛ")
    AimbotBtn.BackgroundColor3 = Settings.Aimbot.Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

local ESPBtn = createBtn("ВХ", 55, Settings.ESP.Enabled)
ESPBtn.MouseButton1Click:Connect(function()
    Settings.ESP.Enabled = not Settings.ESP.Enabled
    ESPBtn.Text = "ВХ: " .. (Settings.ESP.Enabled and "ВКЛ" or "ВЫКЛ")
    ESPBtn.BackgroundColor3 = Settings.ESP.Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

local SpeedBtn = createBtn("Скорость", 100, Settings.Movement.Speed)
SpeedBtn.MouseButton1Click:Connect(function()
    Settings.Movement.Speed = not Settings.Movement.Speed
    SpeedBtn.Text = "Скорость: " .. (Settings.Movement.Speed and "ВКЛ" or "ВЫКЛ")
    SpeedBtn.BackgroundColor3 = Settings.Movement.Speed and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = Settings.Movement.Speed and 60 or 16
    end
end)

local FlyBtn = createBtn("Полёт", 145, Settings.Movement.Fly)
FlyBtn.MouseButton1Click:Connect(function()
    Settings.Movement.Fly = not Settings.Movement.Fly
    FlyBtn.Text = "Полёт: " .. (Settings.Movement.Fly and "ВКЛ" or "ВЫКЛ")
    FlyBtn.BackgroundColor3 = Settings.Movement.Fly and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
    if LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            if Settings.Movement.Fly then
                local bv = Instance.new("BodyVelocity")
                bv.Name = "FlyVelocity"; bv.MaxForce = Vector3.new(100000, 100000, 100000); bv.Velocity = Vector3.new(0,0,0); bv.Parent = hrp
            else
                local bv = hrp:FindFirstChild("FlyVelocity"); if bv then bv:Destroy() end
            end
        end
    end
end)

local FastToolBtn = createBtn("Fast Tool", 190, Settings.FastTool)
FastToolBtn.MouseButton1Click:Connect(function()
    Settings.FastTool = not Settings.FastTool
    FastToolBtn.Text = "Fast Tool: " .. (Settings.FastTool and "ВКЛ" or "ВЫКЛ")
    FastToolBtn.BackgroundColor3 = Settings.FastTool and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

local FastAnimBtn = createBtn("Ускор. анимации", 235, Settings.FastAnim)
FastAnimBtn.MouseButton1Click:Connect(function()
    Settings.FastAnim = not Settings.FastAnim
    FastAnimBtn.Text = "Ускор. анимации: " .. (Settings.FastAnim and "ВКЛ" or "ВЫКЛ")
    FastAnimBtn.BackgroundColor3 = Settings.FastAnim and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

-- ================= КРУГ FOV (ПО ЦЕНТРУ) =================
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1.5
fovCircle.Color = Color3.fromRGB(255, 255, 255)
fovCircle.Filled = false
fovCircle.Visible = false
fovCircle.NumSides = 64

-- ================= БЫСТРАЯ АНИМАЦИЯ =================
task.spawn(function()
    while task.wait(0.5) do
        if Settings.FastAnim and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            local animator = hum and hum:FindFirstChildOfClass("Animator")
            if animator then
                for _, track in pairs(animator:GetPlayingAnimationTracks()) do
                    track:AdjustSpeed(1.5)
                end
            end
        end
    end
end)

-- ================= FAST TOOL =================
task.spawn(function()
    while task.wait(0.05) do
        if Settings.FastTool and LocalPlayer.Character then
            local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if tool then pcall(function() tool:Activate() end) end
        end
    end
end)

-- ================= ОПТИМИЗИРОВАННЫЙ ПОИСК =================
local cachedTargets = {}
local closestTargetPart = nil

task.spawn(function()
    while task.wait(0.5) do
        local newTargets = {}
        -- Игроки
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then table.insert(newTargets, player.Character) end
            end
        end
        -- НПС
        local count = 0
        for _, obj in pairs(workspace:GetChildren()) do
            if count > 100 then break end
            if obj:IsA("Model") and obj ~= LocalPlayer.Character and Players:GetPlayerFromCharacter(obj) == nil then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then table.insert(newTargets, obj) count = count + 1 end
            end
        end
        cachedTargets = newTargets
    end
end)

local function updateClosestTarget()
    if not Settings.Aimbot.Enabled then closestTargetPart = nil; return end
    local closest, shortestDist = nil, Settings.Aimbot.FOV
    -- Берем центр экрана как точку прицела
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, char in pairs(cachedTargets) do
        local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        if part and part.Parent then
            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                if dist < shortestDist then shortestDist = dist closest = part end
            end
        end
    end
    closestTargetPart = closest
end

-- ================= ЦИКЛ ОБНОВЛЕНИЯ =================
RunService.RenderStepped:Connect(function()
    -- Круг по центру экрана
    if Settings.Aimbot.Enabled then
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        fovCircle.Radius = Settings.Aimbot.FOV
        fovCircle.Visible = true
    else
        fovCircle.Visible = false
    end
    
    updateClosestTarget()
    
    if closestTargetPart then
        local newCF = CFrame.new(Camera.CFrame.Position, closestTargetPart.Position)
        Camera.CFrame = Camera.CFrame:Lerp(newCF, Settings.Aimbot.Smoothness)
    end
    
    -- Полёт
    if Settings.Movement.Fly and LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local bv = hrp and hrp:FindFirstChild("FlyVelocity")
        if bv then bv.Velocity = Vector3.new(0, 0, 0) end
    end
end)

-- ================= ВХ (ESP) =================
local espObjects = {}

local function createESP(char, isPlayer)
    if char == LocalPlayer.Character or espObjects[char] then return end
    local box = Drawing.new("Square")
    box.Thickness = 1; box.Filled = false
    box.Color = isPlayer and Settings.ESP.ColorPlayer or Settings.ESP.ColorNPC
    box.Visible = false
    local name = Drawing.new("Text")
    name.Size = 12; name.Center = true; name.Outline = true; name.Color = Color3.fromRGB(255, 255, 255); name.Visible = false
    espObjects[char] = {box = box, name = name}
end

for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer and player.Character then createESP(player.Character, true) end
end
for _, child in pairs(workspace:GetChildren()) do
    if child:IsA("Model") and child:FindFirstChild("Humanoid") then createESP(child, false) end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(char) task.wait(1) createESP(char, true) end)
end)
workspace.ChildAdded:Connect(function(child)
    if child:IsA("Model") and child:FindFirstChild("Humanoid") then
        task.wait(0.5)
        createESP(child, false)
    end
end)

RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then
        for _, o in pairs(espObjects) do o.box.Visible = false; o.name.Visible = false end
        return
    end
    
    for char, o in pairs(espObjects) do
        local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        
        if not head or not char.Parent or (hum and hum.Health <= 0) then
            o.box.Visible = false; o.name.Visible = false
            continue
        end
        
        local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
        if onScreen then
            o.box.Size = Vector2.new(40, 40)
            o.box.Position = Vector2.new(pos.X - 20, pos.Y - 20)
            o.box.Visible = true
            o.name.Text = char.Name
            o.name.Position = Vector2.new(pos.X, pos.Y - 25)
            o.name.Visible = true
        else
            o.box.Visible = false; o.name.Visible = false
        end
    end
end)
