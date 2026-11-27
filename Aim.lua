-- Delta Script: Распад (Игроки + НПС) Aimbot + ESP
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local Settings = {
    Aimbot = {
        Enabled = true,
        FOV = 350,
        Smoothness = 0.2,
    },
    ESP = {
        Enabled = true,
        Color = Color3.fromRGB(255, 0, 0), -- Красный для врагов
    }
}

-- ================= МЕНЮ =================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DecayMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 200, 0, 150)
MainFrame.Position = UDim2.new(0, 20, 0, 100)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local AimbotBtn = Instance.new("TextButton")
AimbotBtn.Size = UDim2.new(1, -20, 0, 40)
AimbotBtn.Position = UDim2.new(0, 10, 0, 20)
AimbotBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
AimbotBtn.Text = "Аим: ВКЛ"
AimbotBtn.TextColor3 = Color3.new(1, 1, 1)
AimbotBtn.Font = Enum.Font.SourceSansBold
AimbotBtn.TextSize = 16
AimbotBtn.Parent = MainFrame

AimbotBtn.MouseButton1Click:Connect(function()
    Settings.Aimbot.Enabled = not Settings.Aimbot.Enabled
    AimbotBtn.Text = "Аим: " .. (Settings.Aimbot.Enabled and "ВКЛ" or "ВЫКЛ")
    AimbotBtn.BackgroundColor3 = Settings.Aimbot.Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(1, -20, 0, 40)
ESPBtn.Position = UDim2.new(0, 10, 0, 70)
ESPBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
ESPBtn.Text = "ВХ: ВКЛ"
ESPBtn.TextColor3 = Color3.new(1, 1, 1)
ESPBtn.Font = Enum.Font.SourceSansBold
ESPBtn.TextSize = 16
ESPBtn.Parent = MainFrame

ESPBtn.MouseButton1Click:Connect(function()
    Settings.ESP.Enabled = not Settings.ESP.Enabled
    ESPBtn.Text = "ВХ: " .. (Settings.ESP.Enabled and "ВКЛ" or "ВЫКЛ")
    ESPBtn.BackgroundColor3 = Settings.ESP.Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(150, 0, 0)
end)

-- ================= ПОИСК ВСЕХ ЦЕЛЕЙ (ИГРОКИ + НПС) =================
local function getTargets()
    local targets = {}
    
    -- 1. Добавляем всех живых ИГРОКОВ
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                table.insert(targets, player.Character)
            end
        end
    end
    
    -- 2. Добавляем НПС (ученых, охрану и т.д.)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            -- Проверяем, что это не игрок (у моделей игроков есть владелец)
            if Players:GetPlayerFromCharacter(obj) == nil then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                -- Если у модели есть Humanoid и он жив, или если в названии есть NPC/Scientist
                local name = obj.Name:lower()
                local isNPC = string.find(name, "npc") or string.find(name, "scientist") or 
                              string.find(name, "guard") or string.find(name, "bandit") or 
                              string.find(name, "enemy") or string.find(name, "bot") or 
                              string.find(name, "dummy")
                
                if (hum and hum.Health > 0) or isNPC then
                    table.insert(targets, obj)
                end
            end
        end
    end
    
    return targets
end

-- Находим точку для прицела
local function getTargetPart(char)
    return char:FindFirstChild("Head") 
        or char:FindFirstChild("HumanoidRootPart") 
        or char:FindFirstChild("Torso") 
        or char:FindFirstChild("UpperTorso")
        or (char.PrimaryPart)
end

local function getClosestTarget()
    local closest, shortestDist = nil, Settings.Aimbot.FOV
    for _, char in pairs(getTargets()) do
        local part = getTargetPart(char)
        if part then
            local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    closest = char
                end
            end
        end
    end
    return closest
end

-- ================= АИМБОТ =================
local isShooting = false

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.Touch then
        isShooting = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then 
        isShooting = false 
    end
end)

RunService.RenderStepped:Connect(function()
    if isShooting and Settings.Aimbot.Enabled then
        local target = getClosestTarget()
        if target then
            local part = getTargetPart(target)
            if part then
                local newCF = CFrame.new(Camera.CFrame.Position, part.Position)
                Camera.CFrame = Camera.CFrame:Lerp(newCF, Settings.Aimbot.Smoothness)
            end
        end
    end
end)

-- ================= ВХ (ESP) =================
local espObjects = {}

local function createESP(char)
    if char == LocalPlayer.Character then return end
    if espObjects[char] then return end

    local box = Drawing.new("Square")
    box.Thickness = 1.5
    box.Filled = false
    box.Color = Settings.ESP.Color
    box.Visible = false

    local name = Drawing.new("Text")
    name.Size = 14
    name.Center = true
    name.Outline = true
    name.Color = Color3.fromRGB(255, 255, 255)
    name.Visible = false

    espObjects[char] = {box = box, name = name}
end

local function removeESP(char)
    if espObjects[char] then
        espObjects[char].box:Remove()
        espObjects[char].name:Remove()
        espObjects[char] = nil
    end
end

-- Инициализация
for _, child in pairs(workspace:GetDescendants()) do
    if child:IsA("Model") and Players:GetPlayerFromCharacter(child) == nil then
        local hum = child:FindFirstChildOfClass("Humanoid")
        local name = child.Name:lower()
        if (hum and hum.Health > 0) or string.find(name, "npc") or string.find(name, "scientist") then
            createESP(child)
        end
    end
end

-- Следим за появлением новых целей
workspace.DescendantAdded:Connect(function(child)
    if child:IsA("Model") and Players:GetPlayerFromCharacter(child) == nil then
        local hum = child:FindFirstChildOfClass("Humanoid")
        local name = child.Name:lower()
        if (hum and hum.Health > 0) or string.find(name, "npc") or string.find(name, "scientist") then
            task.wait(0.5)
            createESP(child)
        end
    end
end)

workspace.DescendantRemoving:Connect(function(child)
    if espObjects[child] then
        removeESP(child)
    end
end)

-- Отрисовка ВХ
RunService.RenderStepped:Connect(function()
    for char, o in pairs(espObjects) do
        local part = getTargetPart(char)
        
        if not part or not Settings.ESP.Enabled or not char.Parent then
            o.box.Visible = false
            o.name.Visible = false
            continue
        end

        local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
        
        if onScreen then
            -- Рисуем квадрат вокруг цели
            o.box.Size = Vector2.new(50, 50) 
            o.box.Position = Vector2.new(pos.X - 25, pos.Y - 25)
            o.box.Visible = true

            o.name.Text = char.Name
            o.name.Position = Vector2.new(pos.X, pos.Y - 35)
            o.name.Visible = true
        else
            o.box.Visible = false
            o.name.Visible = false
        end
    end
end)
