-- =========================================
-- SCRIPT UNIVERSAL - ROBLOX NORMAL
-- Funciona em QUALQUER jogo do Roblox
-- =========================================

-- =========================================
-- CONFIGURAÇÕES
-- =========================================
local Config = {
    Platform = "PC",
    ScreenGui = nil
}

-- =========================================
-- DETECTAR PLATAFORMA
-- =========================================
local function DetectPlatform()
    local UserInputService = game:GetService("UserInputService")
    if UserInputService.TouchEnabled then
        Config.Platform = "Mobile"
    else
        Config.Platform = "PC"
    end
    print("Plataforma: " .. Config.Platform)
end

-- =========================================
-- CRIAR GUI
-- =========================================
local function CreateGui()
    -- Tenta encontrar uma ScreenGui existente
    local player = game.Players.LocalPlayer
    local gui = player:FindFirstChild("PlayerGui")
    
    if not gui then
        gui = Instance.new("ScreenGui")
        gui.Name = "PlayerGui"
        gui.Parent = player
    end
    
    Config.ScreenGui = gui
    return gui
end

-- =========================================
-- FUNÇÕES DE HACKS (FUNCIONAM EM QUALQUER JOGO)
-- =========================================

-- 1. VELOCIDADE
local SpeedEnabled = false
local OriginalSpeed = 16

function ToggleSpeed()
    local player = game.Players.LocalPlayer
    if not player or not player.Character then 
        warn("Aguarde o personagem carregar!")
        return 
    end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then 
        warn("Humanoid não encontrado!")
        return 
    end
    
    SpeedEnabled = not SpeedEnabled
    
    if SpeedEnabled then
        OriginalSpeed = humanoid.WalkSpeed
        humanoid.WalkSpeed = 80
        ShowNotification("⚡ VELOCIDADE ATIVADA!", Color3.fromRGB(0, 255, 255))
    else
        humanoid.WalkSpeed = OriginalSpeed
        ShowNotification("⚡ VELOCIDADE DESATIVADA!", Color3.fromRGB(255, 100, 100))
    end
end

-- 2. VOO (NÃO FUNCIONA EM TODOS OS JOGOS)
local FlyEnabled = false
local FlyConnection = nil
local FlyBodyVelocity = nil

function ToggleFly()
    local player = game.Players.LocalPlayer
    if not player or not player.Character then return end
    
    local humanoid = player.Character:FindFirstChild("Humanoid")
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    FlyEnabled = not FlyEnabled
    
    if FlyEnabled then
        humanoid.PlatformStand = true
        
        FlyBodyVelocity = Instance.new("BodyVelocity")
        FlyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
        FlyBodyVelocity.MaxForce = Vector3.new(10000, 10000, 10000)
        FlyBodyVelocity.Parent = rootPart
        
        local UserInputService = game:GetService("UserInputService")
        local RunService = game:GetService("RunService")
        
        FlyConnection = RunService.Heartbeat:Connect(function()
            if not rootPart or not FlyBodyVelocity then return end
            
            local moveDirection = Vector3.new(0, 0, 0)
            local speed = 60
            
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDirection = moveDirection + rootPart.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDirection = moveDirection - rootPart.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDirection = moveDirection - rootPart.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDirection = moveDirection + rootPart.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDirection = moveDirection + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                moveDirection = moveDirection - Vector3.new(0, 1, 0)
            end
            
            if moveDirection.Magnitude > 0 then
                FlyBodyVelocity.Velocity = moveDirection.Unit * speed
            else
                FlyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
            end
        end)
        
        ShowNotification("🪽 VOO ATIVADO!", Color3.fromRGB(100, 200, 255))
    else
        if FlyConnection then
            FlyConnection:Disconnect()
            FlyConnection = nil
        end
        if FlyBodyVelocity then
            FlyBodyVelocity:Destroy()
            FlyBodyVelocity = nil
        end
        humanoid.PlatformStand = false
        ShowNotification("🪽 VOO DESATIVADO!", Color3.fromRGB(255, 100, 100))
    end
end

-- 3. ESP (WALLHACK)
local ESPEnabled = false
local ESPObjects = {}

function ToggleESP()
    ESPEnabled = not ESPEnabled
    
    if ESPEnabled then
        ShowNotification("👁 ESP ATIVADO!", Color3.fromRGB(0, 255, 0))
        UpdateESP()
    else
        ShowNotification("👁 ESP DESATIVADO!", Color3.fromRGB(255, 100, 100))
        ClearESP()
    end
end

function UpdateESP()
    ClearESP()
    
    for _, player in pairs(game.Players:GetPlayers()) do
        if player ~= game.Players.LocalPlayer then
            local character = player.Character
            if character then
                local highlight = Instance.new("Highlight")
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.FillTransparency = 0.3
                highlight.OutlineTransparency = 0
                highlight.Parent = character
                table.insert(ESPObjects, highlight)
            end
        end
    end
end

function ClearESP()
    for _, obj in pairs(ESPObjects) do
        if obj and obj.Parent then
            obj:Destroy()
        end
    end
    ESPObjects = {}
end

-- 4. INVISIBILIDADE
local InvisibleEnabled = false

function ToggleInvisible()
    local player = game.Players.LocalPlayer
    if not player or not player.Character then return end
    
    InvisibleEnabled = not InvisibleEnabled
    
    for _, part in pairs(player.Character:GetDescendants()) do
        if part:IsA("BasePart") then
            if InvisibleEnabled then
                part.Transparency = 1
            else
                part.Transparency = 0
            end
        end
    end
    
    if InvisibleEnabled then
        ShowNotification("👻 INVISÍVEL!", Color3.fromRGB(150, 150, 255))
    else
        ShowNotification("👻 VISÍVEL!", Color3.fromRGB(255, 100, 100))
    end
end

-- 5. TELEPORTAR PARA SPAWN
function TeleportToSpawn()
    local player = game.Players.LocalPlayer
    if not player or not player.Character then return end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        rootPart.CFrame = CFrame.new(0, 10, 0)
        ShowNotification("📍 TELEPORTADO!", Color3.fromRGB(0, 255, 255))
    end
end

-- 6. ATAQUE
function KillNearby()
    local player = game.Players.LocalPlayer
    if not player or not player.Character then return end
    
    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local count = 0
    local radius = 30
    
    -- Tenta matar NPCs
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") then
            local humanoid = obj:FindFirstChild("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            
            if humanoid and hrp and obj ~= player.Character then
                local distance = (rootPart.Position - hrp.Position).Magnitude
                if distance <= radius and humanoid.Health > 0 then
                    humanoid.Health = 0
                    count = count + 1
                end
            end
        end
    end
    
    ShowNotification("⚔️ " .. count .. " INIMIGOS MORRERAM!", Color3.fromRGB(255, 50, 50))
end

-- 7. NOTIFICAÇÃO
function ShowNotification(text, color)
    local gui = Config.ScreenGui
    if not gui then return end
    
    local notification = Instance.new("TextLabel")
    notification.Size = UDim2.new(0, 300, 0, 40)
    notification.Position = UDim2.new(0.5, -150, 0, 20)
    notification.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notification.BackgroundTransparency = 0.3
    notification.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    notification.Text = text
    notification.TextSize = 18
    notification.Font = Enum.Font.GothamBold
    notification.BorderSizePixel = 0
    notification.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = notification
    
    -- Animação
    notification.TextTransparency = 1
    notification.BackgroundTransparency = 1
    
    game:GetService("TweenService"):Create(notification, TweenInfo.new(0.3), {
        TextTransparency = 0,
        BackgroundTransparency = 0.3
    }):Play()
    
    task.wait(2)
    
    game:GetService("TweenService"):Create(notification, TweenInfo.new(0.3), {
        TextTransparency = 1,
        BackgroundTransparency = 1
    }):Play()
    
    task.wait(0.3)
    notification:Destroy()
end

-- =========================================
-- CRIAR INTERFACE
-- =========================================
local function CreateInterface()
    local gui = CreateGui()
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 350, 0, 480)
    mainFrame.Position = UDim2.new(0.5, -175, 0.5, -240)
    mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainFrame
    
    -- Título
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundTransparency = 1
    title.Text = "🔥 UNIVERSAL HUB"
    title.TextColor3 = Color3.fromRGB(0, 200, 255)
    title.TextSize = 24
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Status
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 25)
    status.Position = UDim2.new(0, 10, 0, 45)
    status.BackgroundTransparency = 1
    status.Text = "Plataforma: " .. Config.Platform
    status.TextColor3 = Color3.fromRGB(150, 150, 150)
    status.TextSize = 13
    status.Font = Enum.Font.Gotham
    status.Parent = mainFrame
    
    -- Container de botões
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(1, -20, 1, -90)
    container.Position = UDim2.new(0, 10, 0, 80)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ScrollBarThickness = 5
    container.CanvasSize = UDim2.new(0, 0, 0, 500)
    container.Parent = mainFrame
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = container
    
    -- Função para criar botões
    local function AddButton(text, color, callback)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(0, 300, 0, 45)
        button.BackgroundColor3 = color or Color3.fromRGB(40, 40, 50)
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Text = text
        button.TextSize = 16
        button.Font = Enum.Font.GothamSemibold
        button.BorderSizePixel = 0
        button.Parent = container
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = button
        
        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
        end)
        
        button.MouseLeave:Connect(function()
            button.BackgroundColor3 = color or Color3.fromRGB(40, 40, 50)
        end)
        
        if callback then
            button.MouseButton1Click:Connect(callback)
        end
        
        return button
    end
    
    -- Criar botões
    AddButton("⚡ VELOCIDADE", Color3.fromRGB(0, 150, 255), ToggleSpeed)
    AddButton("🪽 VOO", Color3.fromRGB(100, 200, 255), ToggleFly)
    AddButton("👁 ESP", Color3.fromRGB(0, 255, 0), ToggleESP)
    AddButton("👻 INVISIBILIDADE", Color3.fromRGB(150, 100, 255), ToggleInvisible)
    AddButton("📍 TELEPORTAR SPAWN", Color3.fromRGB(255, 200, 0), TeleportToSpawn)
    AddButton("⚔️ MATAR NPCs", Color3.fromRGB(255, 0, 0), KillNearby)
    AddButton("❌ FECHAR", Color3.fromRGB(100, 0, 0), function()
        mainFrame.Visible = false
        openButton.Visible = true
    end)
    
    -- Botão flutuante para reabrir
    local openButton = Instance.new("TextButton")
    openButton.Size = UDim2.new(0, 60, 0, 60)
    openButton.Position = UDim2.new(0, 20, 0, 100)
    openButton.Text = "⚡"
    openButton.TextSize = 30
    openButton.Font = Enum.Font.GothamBold
    openButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    openButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    openButton.Visible = false
    openButton.Parent = gui
    
    local openCorner = Instance.new("UICorner")
    openCorner.CornerRadius = UDim.new(1, 0)
    openCorner.Parent = openButton
    
    openButton.MouseButton1Click:Connect(function()
        mainFrame.Visible = true
        openButton.Visible = false
    end)
    
    -- Atalhos do teclado
    local UserInputService = game:GetService("UserInputService")
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.RightControl then
            mainFrame.Visible = not mainFrame.Visible
            if mainFrame.Visible then
                openButton.Visible = false
            else
                openButton.Visible = true
            end
        end
    end)
    
    ShowNotification("🎮 SCRIPT CARREGADO!", Color3.fromRGB(0, 255, 0))
end

-- =========================================
-- INICIALIZAR
-- =========================================
DetectPlatform()
CreateInterface()

-- Atualiza ESP quando novos jogadores entram
game.Players.PlayerAdded:Connect(function()
    if ESPEnabled then
        task.wait(1)
        UpdateESP()
    end
end)

-- Atualiza ESP quando personagem carrega
game.Players.LocalPlayer.CharacterAdded:Connect(function()
    if ESPEnabled then
        task.wait(1)
        UpdateESP()
    end
end)

print("✅ SCRIPT UNIVERSAL INICIADO!")
print("📌 Pressione CTRL DIREITO para abrir/fechar")
