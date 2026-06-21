-- Настройки флинга
local FLING_POWER = 500000 -- Сила вращения (чем выше, тем сильнее улетит цель)
local TOGGLE_KEY = Enum.KeyCode.X -- Клавиша для включения/выключения (по умолчанию X)

-- Сервисы игры
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local FlingEnabled = false
local Connection

-- Функция для переключения режима
local function ToggleFling()
    FlingEnabled = not FlingEnabled
    
    -- Визуальное уведомление в консоль экзекьютора
    if FlingEnabled then
        print("[Fling]: АКТИВИРОВАН. Подойдите вплотную к игроку.")
    else
        print("[Fling]: ДЕАКТИВИРОВАН.")
        if Connection then Connection:Disconnect() end
    end
end

-- Отслеживание нажатия клавиши активации
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == TOGGLE_KEY then
        ToggleFling()
    end
end)

-- Основной цикл флинга, работающий каждый кадр физики
Connection = RunService.Heartbeat:Connect(function()
    if not FlingEnabled then return end
    
    local Character = LocalPlayer.Character
    local RootPart = Character and Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    
    -- Проверка, жив ли ваш персонаж
    if RootPart and Humanoid and Humanoid.Health > 0 then
        -- Отключаем падение и анимацию спотыкания
        Humanoid.PlatformStand = true
        
        -- Генерируем безумную угловую скорость для создания физического импульса
        RootPart.AngularVelocity = Vector3.new(0, FLING_POWER, 0)
        
        -- Небольшое микро-движение по осям для стабильного пробития чужой коллизии
        RootPart.Velocity = Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
        
        -- Делаем хитбокс ног неосязаемым для других, чтобы не спотыкаться самому
        for _, part in pairs(Character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        -- Если вы умерли, выключаем функцию, чтобы избежать багов при возрождении
        FlingEnabled = false
        if Connection then Connection:Disconnect() end
    end
end)

-- Сброс состояния при спавне нового персонажа
LocalPlayer.CharacterAdded:Connect(function()
    FlingEnabled = false
end)
