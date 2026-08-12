--[[
    MatzzHub - Deobfuscate Yeah
    Aimbot + ESP
    UI: Rayfield
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "MatzzHub - Deobfuscate Yeah",
    LoadingTitle = "MatzzHub",
    LoadingSubtitle = "Deobfuscate Yeah",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MatzzHub",
        FileName = "Config"
    },
    Discord = { Enabled = false },
    KeySystem = false
})

-- Servicios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ====================== SETTINGS ======================
local Settings = {
    AimbotEnabled = false,
    TargetPart = "Head",
    WallCheck = true,
    ShowFOV = false,
    FOVRadius = 150,
    FOVColor = Color3.fromRGB(255, 0, 0),
    EspOutline = false,
    OutlineColor = Color3.fromRGB(255, 0, 0)
}

-- ====================== FOV CIRCLE ======================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CabraFOV"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local FOVFrame = Instance.new("Frame")
FOVFrame.Name = "FOVCircle"
FOVFrame.AnchorPoint = Vector2.new(0.5, 0.5)
FOVFrame.Position = UDim2.fromScale(0.5, 0.5)
FOVFrame.BackgroundTransparency = 1
FOVFrame.Visible = false
FOVFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(1, 0)
UICorner.Parent = FOVFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 1.5
UIStroke.Color = Settings.FOVColor
UIStroke.Transparency = 0
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.Parent = FOVFrame

RunService.RenderStepped:Connect(function()
    if Settings.ShowFOV then
        local size = Settings.FOVRadius * 2
        FOVFrame.Size = UDim2.fromOffset(size, size)
        UIStroke.Color = Settings.FOVColor
        FOVFrame.Visible = true
    else
        FOVFrame.Visible = false
    end
end)

-- ====================== ESP OUTLINE ======================
local function updateESP(character)
    if not character or not character.Parent then return end
    if LocalPlayer.Character and character == LocalPlayer.Character then return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        local existing = character:FindFirstChild("CabraHighlight")
        if existing then
            existing:Destroy()
        end
        return
    end

    local highlight = character:FindFirstChild("CabraHighlight")

    if Settings.EspOutline then
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name = "CabraHighlight"
            highlight.Adornee = character
            highlight.FillTransparency = 1
            highlight.OutlineColor = Settings.OutlineColor
            highlight.OutlineTransparency = 0
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = character
        else
            highlight.OutlineColor = Settings.OutlineColor
        end
    else
        if highlight then
            highlight:Destroy()
        end
    end
end

local function refreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            updateESP(player.Character)
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and obj ~= LocalPlayer.Character then
            updateESP(obj)
        end
    end
end

task.spawn(function()
    while true do
        if Settings.EspOutline then
            refreshESP()
        end
        task.wait(0.5)
    end
end)

-- ====================== AIMBOT ======================
local function isValidTarget(model)
    if not model or not model:IsA("Model") then return false end
    if LocalPlayer.Character and model == LocalPlayer.Character then return false end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end

    local part = model:FindFirstChild("Head") 
        or model:FindFirstChild("HumanoidRootPart") 
        or model:FindFirstChild("UpperTorso")

    return part ~= nil
end

local function isVisible(part, character)
    if not Settings.WallCheck then
        return true
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude

    local filter = {Camera}
    if LocalPlayer.Character then
        table.insert(filter, LocalPlayer.Character)
    end
    if character then
        table.insert(filter, character)
    end
    params.FilterDescendantsInstances = filter

    local origin = Camera.CFrame.Position
    local direction = part.Position - origin
    local result = workspace:Raycast(origin, direction, params)

    return result == nil
end

local function getTargetPart(character)
    if Settings.TargetPart == "Head" then
        return character:FindFirstChild("Head")
            or character:FindFirstChild("HumanoidRootPart")
            or character:FindFirstChild("UpperTorso")
    else
        return character:FindFirstChild("HumanoidRootPart")
            or character:FindFirstChild("UpperTorso")
            or character:FindFirstChild("Head")
    end
end

local function getClosestTarget()
    local closest = nil
    local shortest = Settings.FOVRadius
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and isValidTarget(player.Character) then
            local part = getTargetPart(player.Character)
            if part then
                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen and isVisible(part, player.Character) then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if distance < shortest then
                        shortest = distance
                        closest = part
                    end
                end
            end
        end
    end

    if not closest then
        for _, obj in ipairs(workspace:GetChildren()) do
            if isValidTarget(obj) then
                local part = getTargetPart(obj)
                if part then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen and isVisible(part, obj) then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if distance < shortest then
                            shortest = distance
                            closest = part
                        end
                    end
                end
            end
        end
    end

    return closest
end

RunService:BindToRenderStep("CabraAimbot", Enum.RenderPriority.Camera.Value + 100, function()
    if Settings.AimbotEnabled then
        local target = getClosestTarget()
        if target then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- ====================== TABS ======================
local AimTab = Window:CreateTab("Aimbot", 4483362458)

AimTab:CreateToggle({
    Name = "Activar Aimbot",
    CurrentValue = false,
    Flag = "Aimbot",
    Callback = function(Value)
        Settings.AimbotEnabled = Value
    end
})

AimTab:CreateToggle({
    Name = "Mostrar Círculo FOV",
    CurrentValue = false,
    Flag = "ShowFOV",
    Callback = function(Value)
        Settings.ShowFOV = Value
    end
})

AimTab:CreateSlider({
    Name = "Radio FOV",
    Range = {30, 600},
    Increment = 5,
    CurrentValue = 150,
    Flag = "FOVRadius",
    Callback = function(Value)
        Settings.FOVRadius = Value
    end
})

AimTab:CreateColorPicker({
    Name = "Color del FOV",
    Color = Color3.fromRGB(255, 0, 0),
    Flag = "FOVColor",
    Callback = function(Value)
        Settings.FOVColor = Value
    end
})

AimTab:CreateToggle({
    Name = "Wall Check",
    CurrentValue = true,
    Flag = "WallCheck",
    Callback = function(Value)
        Settings.WallCheck = Value
    end
})

AimTab:CreateDropdown({
    Name = "Parte del cuerpo",
    Options = {"Head", "Torso"},
    CurrentOption = "Head",
    Flag = "TargetPart",
    Callback = function(Value)
        Settings.TargetPart = Value
    end
})

local ESPTab = Window:CreateTab("ESP", 4483362458)

ESPTab:CreateToggle({
    Name = "ESP Outline",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(Value)
        Settings.EspOutline = Value
        refreshESP()
    end
})

ESPTab:CreateColorPicker({
    Name = "Color del Outline",
    Color = Color3.fromRGB(255, 0, 0),
    Flag = "OutlineColor",
    Callback = function(Value)
        Settings.OutlineColor = Value
        if Settings.EspOutline then
            refreshESP()
        end
    end
})

local InfoTab = Window:CreateTab("Info", 4483362458)

InfoTab:CreateParagraph({
    Title = "Matzz Hub",
    Content = "El deobfuscador más chinga madre del Yisus Hub junto al Jos1k alv"
})

Rayfield:LoadConfiguration()
print("✅ MatzzHub - Deobfuscate Yeah cargado")
