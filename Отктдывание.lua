-- Настройки силы и радиуса активации
local PUSH_FORCE = 500000 -- Сила импульса (чтобы улетали на километры)
local ACTIVATION_RADIUS = 10 -- Расстояние в studs, на котором срабатывает эффект
local toggled = false -- Изначально функция выключена

-- Создание графического интерфейса (GUI)
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local ToggleButton = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")
local TitleLabel = Instance.new("TextLabel")

-- Настройка контейнера GUI (совместимо с Delta)
ScreenGui.Name = "LakiMenu"
ScreenGui.Parent = game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

-- Главное окно меню
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
MainFrame.Size = UDim2.new(0, 220, 0, 140)
MainFrame.Active = true
MainFrame.Draggable = true -- Меню можно перетаскивать по экрану пальцем/мышкой

-- Заголовок меню
TitleLabel.Name = "TitleLabel"
TitleLabel.Parent = MainFrame
TitleLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
TitleLabel.Size = UDim2.new(1, 0, 0, 30)
TitleLabel.Font = Enum.Font.SourceSansBold
TitleLabel.Text = "LAKI MENU"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 16

-- Кнопка включения/выключения
ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = MainFrame
ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
ToggleButton.Position = UDim2.new(0.05, 0, 0.3, 0)
ToggleButton.Size = UDim2.new(0.9, 0, 0, 40)
ToggleButton.Font = Enum.Font.SourceSans
ToggleButton.Text = "Прямое попадание"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 18

-- Статус (Вкл/Выкл)
StatusLabel.Name = "StatusLabel"
StatusLabel.Parent = MainFrame
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0.05, 0, 0.65, 0)
StatusLabel.Size = UDim2.new(0.9, 0, 0, 30)
StatusLabel.Font = Enum.Font.SourceSansItalic
StatusLabel.Text = "Статус: ВЫКЛ"
StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
StatusLabel.TextSize = 16

-- Логика переключения кнопки
ToggleButton.MouseButton1Click:Connect(function()
    toggled = not toggled
    if toggled then
        StatusLabel.Text = "Статус: ВКЛ"
        StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
        ToggleButton.BackgroundColor3 = Color3.fromRGB(70, 120, 70)
    else
        StatusLabel.Text = "Статус: ВЫКЛ"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    end
end)

-- Основной цикл проверки расстояния до других игроков
game:GetService("RunService").Heartbeat:Connect(function()
    if not toggled then return end
    
    local player = game:GetService("Players").LocalPlayer
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local myRoot = character.HumanoidRootPart
    
    -- Проверяем всех игроков в сервере
    for _, otherPlayer in pairs(game:GetService("Players"):GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local otherRoot = otherPlayer.Character.HumanoidRootPart
            
            -- Считаем дистанцию
            local distance = (myRoot.Position - otherRoot.Position).Magnitude
            
            if distance <= ACTIVATION_RADIUS then
                -- Направление отталкивания (в бок/сторону от твоего персонажа)
                local pushDirection = (otherRoot.Position - myRoot.Position).Unit
                -- Добавляем немного высоты, чтобы цель оторвалась от земли
                pushDirection = Vector3.new(pushDirection.X, 0.2, pushDirection.Z).Unit
                
                -- Прикладываем силу к HumanoidRootPart цели
                if otherRoot:FindFirstChild("VelocityVelocity") == nil then
                    local velocity = Instance.new("LinearVelocity")
                    local attachment = Instance.new("Attachment")
                    
                    attachment.Parent = otherRoot
                    velocity.Attachment0 = attachment
                    velocity.MaxForce = math.huge
                    velocity.VectorVelocity = pushDirection * PUSH_FORCE
                    velocity.Parent = otherRoot
                    
                    -- Удаляем силу через долю секунды, чтобы игрок продолжал лететь по инерции
                    task.wait(0.1)
                    if velocity then velocity:Destroy() end
                    if attachment then attachment:Destroy() end
                end
            end
        end
    end
end)
