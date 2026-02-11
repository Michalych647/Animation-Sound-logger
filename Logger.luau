-- Animation & Sound Logger GUI (Полная версия с блокировкой и игнорированием)
-- Стиль Simple Spy с логированием анимаций и звуков

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer

-- Создание ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AnimationSoundLogger"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Защита от обнаружения
if gethui then
    ScreenGui.Parent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = CoreGui
else
    ScreenGui.Parent = CoreGui
end

-- Списки блокировки и игнорирования
local blockedList = {} -- ID заблокированных
local ignoredList = {} -- ID игнорируемых
local playCount = {} -- Счетчик воспроизведений для Auto Ignore
local autoIgnoreEnabled = false
local assetNames = {} -- Кэш имен ассетов

-- Главный фрейм
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.25, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 650, 0, 450)
MainFrame.Parent = ScreenGui

-- Скругление углов
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

-- Тень
local Shadow = Instance.new("Frame")
Shadow.Name = "Shadow"
Shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Shadow.BackgroundTransparency = 0.7
Shadow.BorderSizePixel = 0
Shadow.Position = UDim2.new(0, 4, 0, 4)
Shadow.Size = UDim2.new(1, 0, 1, 0)
Shadow.ZIndex = MainFrame.ZIndex - 1
Shadow.Parent = MainFrame

local ShadowCorner = Instance.new("UICorner")
ShadowCorner.CornerRadius = UDim.new(0, 8)
ShadowCorner.Parent = Shadow

-- Топ бар
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TopBar.BorderSizePixel = 0
TopBar.Size = UDim2.new(1, 0, 0, 60)
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

-- Фикс для нижних углов топбара
local TopBarFix = Instance.new("Frame")
TopBarFix.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TopBarFix.BorderSizePixel = 0
TopBarFix.Position = UDim2.new(0, 0, 1, -8)
TopBarFix.Size = UDim2.new(1, 0, 0, 8)
TopBarFix.Parent = TopBar

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 10, 0, 5)
Title.Size = UDim2.new(0, 180, 0, 20)
Title.Font = Enum.Font.GothamBold
Title.Text = "Animation & Sound Logger"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

-- Счетчик логов
local CountLabel = Instance.new("TextLabel")
CountLabel.Name = "CountLabel"
CountLabel.BackgroundTransparency = 1
CountLabel.Position = UDim2.new(0, 10, 0, 28)
CountLabel.Size = UDim2.new(0, 100, 0, 20)
CountLabel.Font = Enum.Font.Gotham
CountLabel.Text = "Logs: 0"
CountLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
CountLabel.TextSize = 11
CountLabel.TextXAlignment = Enum.TextXAlignment.Left
CountLabel.Parent = TopBar

-- Настройки режима
local currentMode = "Local"

-- Кнопка режима
local ModeButton = Instance.new("TextButton")
ModeButton.Name = "ModeButton"
ModeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
ModeButton.BorderSizePixel = 0
ModeButton.Position = UDim2.new(0, 120, 0, 5)
ModeButton.Size = UDim2.new(0, 100, 0, 22)
ModeButton.Font = Enum.Font.GothamBold
ModeButton.Text = "Mode: Local"
ModeButton.TextColor3 = Color3.fromRGB(100, 200, 255)
ModeButton.TextSize = 11
ModeButton.AutoButtonColor = false
ModeButton.Parent = TopBar

local ModeCorner = Instance.new("UICorner")
ModeCorner.CornerRadius = UDim.new(0, 4)
ModeCorner.Parent = ModeButton

-- Distance Label
local DistanceLabel = Instance.new("TextLabel")
DistanceLabel.Name = "DistanceLabel"
DistanceLabel.BackgroundTransparency = 1
DistanceLabel.Position = UDim2.new(0, 230, 0, 5)
DistanceLabel.Size = UDim2.new(0, 60, 0, 22)
DistanceLabel.Font = Enum.Font.GothamBold
DistanceLabel.Text = "Distance:"
DistanceLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
DistanceLabel.TextSize = 11
DistanceLabel.TextXAlignment = Enum.TextXAlignment.Left
DistanceLabel.Parent = TopBar

-- Distance TextBox
local DistanceBox = Instance.new("TextBox")
DistanceBox.Name = "DistanceBox"
DistanceBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
DistanceBox.BorderSizePixel = 0
DistanceBox.Position = UDim2.new(0, 295, 0, 5)
DistanceBox.Size = UDim2.new(0, 60, 0, 22)
DistanceBox.Font = Enum.Font.Gotham
DistanceBox.Text = "NO"
DistanceBox.TextColor3 = Color3.fromRGB(255, 255, 255)
DistanceBox.TextSize = 11
DistanceBox.ClearTextOnFocus = false
DistanceBox.Parent = TopBar

local DistanceCorner = Instance.new("UICorner")
DistanceCorner.CornerRadius = UDim.new(0, 4)
DistanceCorner.Parent = DistanceBox

-- Кнопка закрытия
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
CloseButton.BorderSizePixel = 0
CloseButton.Position = UDim2.new(1, -30, 0, 5)
CloseButton.Size = UDim2.new(0, 25, 0, 25)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 85, 85)
CloseButton.TextSize = 14
CloseButton.AutoButtonColor = false
CloseButton.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 4)
CloseCorner.Parent = CloseButton

-- Кнопка очистки
local ClearButton = Instance.new("TextButton")
ClearButton.Name = "ClearButton"
ClearButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
ClearButton.BorderSizePixel = 0
ClearButton.Position = UDim2.new(1, -60, 0, 5)
ClearButton.Size = UDim2.new(0, 25, 0, 25)
ClearButton.Font = Enum.Font.GothamBold
ClearButton.Text = "C"
ClearButton.TextColor3 = Color3.fromRGB(255, 200, 85)
ClearButton.TextSize = 14
ClearButton.AutoButtonColor = false
ClearButton.Parent = TopBar

local ClearCorner = Instance.new("UICorner")
ClearCorner.CornerRadius = UDim.new(0, 4)
ClearCorner.Parent = ClearButton

-- Кнопка минимизации
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Position = UDim2.new(1, -90, 0, 5)
MinimizeButton.Size = UDim2.new(0, 25, 0, 25)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Text = "-"
MinimizeButton.TextColor3 = Color3.fromRGB(85, 200, 255)
MinimizeButton.TextSize = 14
MinimizeButton.AutoButtonColor = false
MinimizeButton.Parent = TopBar

local MinimizeCorner = Instance.new("UICorner")
MinimizeCorner.CornerRadius = UDim.new(0, 4)
MinimizeCorner.Parent = MinimizeButton

-- Скролл фрейм для логов
local LogContainer = Instance.new("ScrollingFrame")
LogContainer.Name = "LogContainer"
LogContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
LogContainer.BorderSizePixel = 0
LogContainer.Position = UDim2.new(0, 5, 0, 65)
LogContainer.Size = UDim2.new(0, 445, 1, -70)
LogContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
LogContainer.ScrollBarThickness = 6
LogContainer.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 60)
LogContainer.Parent = MainFrame

local LogCorner = Instance.new("UICorner")
LogCorner.CornerRadius = UDim.new(0, 6)
LogCorner.Parent = LogContainer

local LogLayout = Instance.new("UIListLayout")
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder
LogLayout.Padding = UDim.new(0, 5)
LogLayout.Parent = LogContainer

-- Правая панель
local RightPanel = Instance.new("Frame")
RightPanel.Name = "RightPanel"
RightPanel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
RightPanel.BorderSizePixel = 0
RightPanel.Position = UDim2.new(0, 455, 0, 65)
RightPanel.Size = UDim2.new(0, 190, 1, -70)
RightPanel.Parent = MainFrame

local RightCorner = Instance.new("UICorner")
RightCorner.CornerRadius = UDim.new(0, 6)
RightCorner.Parent = RightPanel

-- Заголовок правой панели
local RightPanelTitle = Instance.new("TextLabel")
RightPanelTitle.BackgroundTransparency = 1
RightPanelTitle.Position = UDim2.new(0, 10, 0, 5)
RightPanelTitle.Size = UDim2.new(1, -20, 0, 20)
RightPanelTitle.Font = Enum.Font.GothamBold
RightPanelTitle.Text = "Block & Ignore List"
RightPanelTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
RightPanelTitle.TextSize = 12
RightPanelTitle.TextXAlignment = Enum.TextXAlignment.Left
RightPanelTitle.Parent = RightPanel

-- Кнопка Clear Block List
local ClearBlockButton = Instance.new("TextButton")
ClearBlockButton.Name = "ClearBlockButton"
ClearBlockButton.BackgroundColor3 = Color3.fromRGB(200, 80, 80)
ClearBlockButton.BorderSizePixel = 0
ClearBlockButton.Position = UDim2.new(0, 5, 0, 30)
ClearBlockButton.Size = UDim2.new(1, -10, 0, 25)
ClearBlockButton.Font = Enum.Font.GothamBold
ClearBlockButton.Text = "Clear Block List"
ClearBlockButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearBlockButton.TextSize = 11
ClearBlockButton.AutoButtonColor = false
ClearBlockButton.Parent = RightPanel

local ClearBlockCorner = Instance.new("UICorner")
ClearBlockCorner.CornerRadius = UDim.new(0, 4)
ClearBlockCorner.Parent = ClearBlockButton

-- Кнопка Clear Ignore List
local ClearIgnoreButton = Instance.new("TextButton")
ClearIgnoreButton.Name = "ClearIgnoreButton"
ClearIgnoreButton.BackgroundColor3 = Color3.fromRGB(200, 150, 80)
ClearIgnoreButton.BorderSizePixel = 0
ClearIgnoreButton.Position = UDim2.new(0, 5, 0, 60)
ClearIgnoreButton.Size = UDim2.new(1, -10, 0, 25)
ClearIgnoreButton.Font = Enum.Font.GothamBold
ClearIgnoreButton.Text = "Clear Ignore List"
ClearIgnoreButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearIgnoreButton.TextSize = 11
ClearIgnoreButton.AutoButtonColor = false
ClearIgnoreButton.Parent = RightPanel

local ClearIgnoreCorner = Instance.new("UICorner")
ClearIgnoreCorner.CornerRadius = UDim.new(0, 4)
ClearIgnoreCorner.Parent = ClearIgnoreButton

-- Toggle Auto Ignore
local AutoIgnoreButton = Instance.new("TextButton")
AutoIgnoreButton.Name = "AutoIgnoreButton"
AutoIgnoreButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
AutoIgnoreButton.BorderSizePixel = 0
AutoIgnoreButton.Position = UDim2.new(0, 5, 0, 90)
AutoIgnoreButton.Size = UDim2.new(1, -10, 0, 25)
AutoIgnoreButton.Font = Enum.Font.GothamBold
AutoIgnoreButton.Text = "Auto Ignore: OFF"
AutoIgnoreButton.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoIgnoreButton.TextSize = 11
AutoIgnoreButton.AutoButtonColor = false
AutoIgnoreButton.Parent = RightPanel

local AutoIgnoreCorner = Instance.new("UICorner")
AutoIgnoreCorner.CornerRadius = UDim.new(0, 4)
AutoIgnoreCorner.Parent = AutoIgnoreButton

-- Скролл для списков блокировки
local ListContainer = Instance.new("ScrollingFrame")
ListContainer.Name = "ListContainer"
ListContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ListContainer.BorderSizePixel = 0
ListContainer.Position = UDim2.new(0, 5, 0, 120)
ListContainer.Size = UDim2.new(1, -10, 1, -125)
ListContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
ListContainer.ScrollBarThickness = 4
ListContainer.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 60)
ListContainer.Parent = RightPanel

local ListCorner = Instance.new("UICorner")
ListCorner.CornerRadius = UDim.new(0, 4)
ListCorner.Parent = ListContainer

local ListLayout = Instance.new("UIListLayout")
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 3)
ListLayout.Parent = ListContainer

-- Драг функционал
local dragging = false
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Функция получения имени ассета
local function getAssetName(assetId)
    if assetNames[assetId] then
        return assetNames[assetId]
    end
    
    local success, result = pcall(function()
        return MarketplaceService:GetProductInfo(tonumber(assetId))
    end)
    
    if success and result then
        assetNames[assetId] = result.Name
        return result.Name
    end
    
    return "Unknown Asset"
end

-- Функция обновления списков в правой панели
local function updateListPanel()
    for _, child in ipairs(ListContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    
    local yOffset = 0
    
    -- Заблокированные
    for id, data in pairs(blockedList) do
        local ListEntry = Instance.new("Frame")
        ListEntry.BackgroundColor3 = Color3.fromRGB(45, 35, 35)
        ListEntry.BorderSizePixel = 0
        ListEntry.Size = UDim2.new(1, -5, 0, 60)
        ListEntry.Position = UDim2.new(0, 0, 0, yOffset)
        ListEntry.Parent = ListContainer
        
        local EntryCorner = Instance.new("UICorner")
        EntryCorner.CornerRadius = UDim.new(0, 4)
        EntryCorner.Parent = ListEntry
        
        local TypeLabel = Instance.new("TextLabel")
        TypeLabel.BackgroundTransparency = 1
        TypeLabel.Position = UDim2.new(0, 5, 0, 2)
        TypeLabel.Size = UDim2.new(1, -10, 0, 12)
        TypeLabel.Font = Enum.Font.GothamBold
        TypeLabel.Text = "[BLOCKED] " .. data.type
        TypeLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        TypeLabel.TextSize = 9
        TypeLabel.TextXAlignment = Enum.TextXAlignment.Left
        TypeLabel.Parent = ListEntry
        
        local NameLabel = Instance.new("TextLabel")
        NameLabel.BackgroundTransparency = 1
        NameLabel.Position = UDim2.new(0, 5, 0, 14)
        NameLabel.Size = UDim2.new(1, -10, 0, 20)
        NameLabel.Font = Enum.Font.Gotham
        NameLabel.Text = data.name
        NameLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        NameLabel.TextSize = 8
        NameLabel.TextXAlignment = Enum.TextXAlignment.Left
        NameLabel.TextWrapped = true
        NameLabel.Parent = ListEntry
        
        local UnblockBtn = Instance.new("TextButton")
        UnblockBtn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
        UnblockBtn.BorderSizePixel = 0
        UnblockBtn.Position = UDim2.new(0, 5, 1, -22)
        UnblockBtn.Size = UDim2.new(1, -10, 0, 18)
        UnblockBtn.Font = Enum.Font.GothamBold
        UnblockBtn.Text = "UnBlock"
        UnblockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        UnblockBtn.TextSize = 9
        UnblockBtn.AutoButtonColor = false
        UnblockBtn.Parent = ListEntry
        
        local UnblockCorner = Instance.new("UICorner")
        UnblockCorner.CornerRadius = UDim.new(0, 3)
        UnblockCorner.Parent = UnblockBtn
        
        UnblockBtn.MouseButton1Click:Connect(function()
            blockedList[id] = nil
            updateListPanel()
        end)
        
        yOffset = yOffset + 63
    end
    
    -- Игнорируемые
    for id, data in pairs(ignoredList) do
        local ListEntry = Instance.new("Frame")
        ListEntry.BackgroundColor3 = Color3.fromRGB(45, 40, 30)
        ListEntry.BorderSizePixel = 0
        ListEntry.Size = UDim2.new(1, -5, 0, 60)
        ListEntry.Position = UDim2.new(0, 0, 0, yOffset)
        ListEntry.Parent = ListContainer
        
        local EntryCorner = Instance.new("UICorner")
        EntryCorner.CornerRadius = UDim.new(0, 4)
        EntryCorner.Parent = ListEntry
        
        local TypeLabel = Instance.new("TextLabel")
        TypeLabel.BackgroundTransparency = 1
        TypeLabel.Position = UDim2.new(0, 5, 0, 2)
        TypeLabel.Size = UDim2.new(1, -10, 0, 12)
        TypeLabel.Font = Enum.Font.GothamBold
        TypeLabel.Text = "[IGNORED] " .. data.type
        TypeLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
        TypeLabel.TextSize = 9
        TypeLabel.TextXAlignment = Enum.TextXAlignment.Left
        TypeLabel.Parent = ListEntry
        
        local NameLabel = Instance.new("TextLabel")
        NameLabel.BackgroundTransparency = 1
        NameLabel.Position = UDim2.new(0, 5, 0, 14)
        NameLabel.Size = UDim2.new(1, -10, 0, 20)
        NameLabel.Font = Enum.Font.Gotham
        NameLabel.Text = data.name
        NameLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        NameLabel.TextSize = 8
        NameLabel.TextXAlignment = Enum.TextXAlignment.Left
        NameLabel.TextWrapped = true
        NameLabel.Parent = ListEntry
        
        local UnignoreBtn = Instance.new("TextButton")
        UnignoreBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 100)
        UnignoreBtn.BorderSizePixel = 0
        UnignoreBtn.Position = UDim2.new(0, 5, 1, -22)
        UnignoreBtn.Size = UDim2.new(1, -10, 0, 18)
        UnignoreBtn.Font = Enum.Font.GothamBold
        UnignoreBtn.Text = "UnIgnore"
        UnignoreBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        UnignoreBtn.TextSize = 9
        UnignoreBtn.AutoButtonColor = false
        UnignoreBtn.Parent = ListEntry
        
        local UnignoreCorner = Instance.new("UICorner")
        UnignoreCorner.CornerRadius = UDim.new(0, 3)
        UnignoreCorner.Parent = UnignoreBtn
        
        UnignoreBtn.MouseButton1Click:Connect(function()
            ignoredList[id] = nil
            updateListPanel()
        end)
        
        yOffset = yOffset + 63
    end
    
    ListContainer.CanvasSize = UDim2.new(0, 0, 0, yOffset)
end

-- Функция создания кнопки
local function createButton(name, text, color, position, size, parent)
    local button = Instance.new("TextButton")
    button.Name = name
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.Position = position
    button.Size = size
    button.Font = Enum.Font.Gotham
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 10
    button.AutoButtonColor = false
    button.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 4)
    corner.Parent = button
    
    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(
            math.min(color.R * 255 + 20, 255),
            math.min(color.G * 255 + 20, 255),
            math.min(color.B * 255 + 20, 255)
        )
    end)
    
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = color
    end)
    
    return button
end

-- Переменные для отслеживания
local logCount = 0
local loggedItems = {}
local maxLogs = 100

-- Функция обновления счетчика
local function updateCount()
    CountLabel.Text = "Logs: " .. logCount
end

-- Функция создания лог элемента для анимаций
local function createAnimationLogEntry(animationData)
    local animKey = "anim_" .. animationData.animationId .. "_" .. animationData.speed
    if loggedItems[animKey] and (tick() - loggedItems[animKey]) < 0.5 then
        return
    end
    loggedItems[animKey] = tick()
    
    if logCount >= maxLogs then
        local oldestLog = LogContainer:FindFirstChild("LogEntry_1")
        if oldestLog then
            oldestLog:Destroy()
        end
    else
        logCount = logCount + 1
    end
    
    updateCount()
    
    local LogEntry = Instance.new("Frame")
    LogEntry.Name = "LogEntry_" .. logCount
    LogEntry.BackgroundColor3 = Color3.fromRGB(45, 40, 30)
    LogEntry.BorderSizePixel = 0
    LogEntry.Size = UDim2.new(1, -10, 0, 135)
    LogEntry.LayoutOrder = -logCount
    LogEntry.Parent = LogContainer
    
    local EntryCorner = Instance.new("UICorner")
    EntryCorner.CornerRadius = UDim.new(0, 5)
    EntryCorner.Parent = LogEntry
    
    -- Имя анимации
    local NameLabel = Instance.new("TextLabel")
    NameLabel.BackgroundTransparency = 1
    NameLabel.Position = UDim2.new(0, 8, 0, 3)
    NameLabel.Size = UDim2.new(1, -16, 0, 13)
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.Text = animationData.assetName
    NameLabel.TextColor3 = Color3.fromRGB(255, 220, 150)
    NameLabel.TextSize = 10
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = LogEntry
    
    local InfoLabel = Instance.new("TextLabel")
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.Position = UDim2.new(0, 8, 0, 18)
    InfoLabel.Size = UDim2.new(1, -16, 0, 13)
    InfoLabel.Font = Enum.Font.GothamBold
    InfoLabel.Text = string.format("[%s] [ANIM] ID: %s | Player: %s", os.date("%H:%M:%S"), animationData.animationId, animationData.playerName)
    InfoLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
    InfoLabel.TextSize = 10
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    InfoLabel.Parent = LogEntry
    
    local CodeLabel = Instance.new("TextLabel")
    CodeLabel.BackgroundTransparency = 1
    CodeLabel.Position = UDim2.new(0, 8, 0, 33)
    CodeLabel.Size = UDim2.new(1, -16, 0, 60)
    CodeLabel.Font = Enum.Font.Code
    CodeLabel.Text = "rbxassetid://" .. animationData.animationId
    CodeLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    CodeLabel.TextSize = 10
    CodeLabel.TextXAlignment = Enum.TextXAlignment.Left
    CodeLabel.TextYAlignment = Enum.TextYAlignment.Top
    CodeLabel.TextWrapped = true
    CodeLabel.RichText = false
    CodeLabel.Parent = LogEntry
    
    local buttonY = 95
    local buttonWidth = 65
    local buttonSpacing = 3
    
    local CopyBtn = createButton("Copy", "Copy", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local CopyCodeBtn = createButton("CopyCode", "Copy Code", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + buttonWidth + buttonSpacing, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local RunBtn = createButton("Run", "Run", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 2, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local CopyIDBtn = createButton("CopyID", "Copy ID", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 3, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local CopyLinkBtn = createButton("CopyLink", "Copy Link", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 4, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local IgnoreBtn = createButton("Ignore", "Ignore", Color3.fromRGB(200, 150, 80), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 5, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local BlockBtn = createButton("Block", "Block", Color3.fromRGB(200, 80, 80), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 6, 0, buttonY), UDim2.new(0, buttonWidth - 5, 0, 22), LogEntry)
    
    local function buttonFeedback(button, originalText, feedbackText)
        button.Text = feedbackText
        task.delay(1, function()
            if button and button.Parent then
                button.Text = originalText
            end
        end)
    end
    
    CopyBtn.MouseButton1Click:Connect(function()
        setclipboard("rbxassetid://" .. animationData.animationId)
        buttonFeedback(CopyBtn, "Copy", "Copied!")
    end)
    
    CopyCodeBtn.MouseButton1Click:Connect(function()
        setclipboard(animationData.code)
        buttonFeedback(CopyCodeBtn, "Copy Code", "Copied!")
    end)
    
    RunBtn.MouseButton1Click:Connect(function()
        local success, err = pcall(function()
            loadstring(animationData.code)()
        end)
        if success then
            buttonFeedback(RunBtn, "Run", "Played!")
        else
            buttonFeedback(RunBtn, "Run", "Error!")
            warn("Animation run error:", err)
        end
    end)
    
    CopyIDBtn.MouseButton1Click:Connect(function()
        setclipboard(animationData.animationId)
        buttonFeedback(CopyIDBtn, "Copy ID", "Copied!")
    end)
    
    CopyLinkBtn.MouseButton1Click:Connect(function()
        setclipboard(animationData.link)
        buttonFeedback(CopyLinkBtn, "Copy Link", "Copied!")
    end)
    
    IgnoreBtn.MouseButton1Click:Connect(function()
        ignoredList[animationData.animationId] = {
            type = "Animation",
            name = animationData.assetName
        }
        buttonFeedback(IgnoreBtn, "Ignore", "Ignored!")
        updateListPanel()
    end)
    
    BlockBtn.MouseButton1Click:Connect(function()
        blockedList[animationData.animationId] = {
            type = "Animation",
            name = animationData.assetName
        }
        buttonFeedback(BlockBtn, "Block", "Blocked!")
        updateListPanel()
    end)
    
    task.defer(function()
        LogContainer.CanvasSize = UDim2.new(0, 0, 0, LogLayout.AbsoluteContentSize.Y + 5)
    end)
end

-- Функция создания лог элемента для звуков
local function createSoundLogEntry(soundData)
    local soundKey = "sound_" .. soundData.soundId .. "_" .. soundData.volume
    if loggedItems[soundKey] and (tick() - loggedItems[soundKey]) < 0.5 then
        return
    end
    loggedItems[soundKey] = tick()
    
    if logCount >= maxLogs then
        local oldestLog = LogContainer:FindFirstChild("LogEntry_1")
        if oldestLog then
            oldestLog:Destroy()
        end
    else
        logCount = logCount + 1
    end
    
    updateCount()
    
    local LogEntry = Instance.new("Frame")
    LogEntry.Name = "LogEntry_" .. logCount
    LogEntry.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
    LogEntry.BorderSizePixel = 0
    LogEntry.Size = UDim2.new(1, -10, 0, 135)
    LogEntry.LayoutOrder = -logCount
    LogEntry.Parent = LogContainer
    
    local EntryCorner = Instance.new("UICorner")
    EntryCorner.CornerRadius = UDim.new(0, 5)
    EntryCorner.Parent = LogEntry
    
    -- Имя звука
    local NameLabel = Instance.new("TextLabel")
    NameLabel.BackgroundTransparency = 1
    NameLabel.Position = UDim2.new(0, 8, 0, 3)
    NameLabel.Size = UDim2.new(1, -16, 0, 13)
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.Text = soundData.assetName
    NameLabel.TextColor3 = Color3.fromRGB(150, 200, 255)
    NameLabel.TextSize = 10
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = LogEntry
    
    local InfoLabel = Instance.new("TextLabel")
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.Position = UDim2.new(0, 8, 0, 18)
    InfoLabel.Size = UDim2.new(1, -16, 0, 13)
    InfoLabel.Font = Enum.Font.GothamBold
    InfoLabel.Text = string.format("[%s] [SOUND] ID: %s | Distance: %s", os.date("%H:%M:%S"), soundData.soundId, soundData.distance)
    InfoLabel.TextColor3 = Color3.fromRGB(100, 150, 255)
    InfoLabel.TextSize = 10
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    InfoLabel.Parent = LogEntry
    
    local CodeLabel = Instance.new("TextLabel")
    CodeLabel.BackgroundTransparency = 1
    CodeLabel.Position = UDim2.new(0, 8, 0, 33)
    CodeLabel.Size = UDim2.new(1, -16, 0, 60)
    CodeLabel.Font = Enum.Font.Code
    CodeLabel.Text = "rbxassetid://" .. soundData.soundId
    CodeLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    CodeLabel.TextSize = 10
    CodeLabel.TextXAlignment = Enum.TextXAlignment.Left
    CodeLabel.TextYAlignment = Enum.TextYAlignment.Top
    CodeLabel.TextWrapped = true
    CodeLabel.RichText = false
    CodeLabel.Parent = LogEntry
    
    local buttonY = 95
    local buttonWidth = 65
    local buttonSpacing = 3
    
    local CopyBtn = createButton("Copy", "Copy", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local CopyCodeBtn = createButton("CopyCode", "Copy Code", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + buttonWidth + buttonSpacing, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local PlayBtn = createButton("Play", "Play", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 2, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local CopyIDBtn = createButton("CopyID", "Copy ID", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 3, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local CopyLinkBtn = createButton("CopyLink", "Copy Link", Color3.fromRGB(35, 35, 35), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 4, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local IgnoreBtn = createButton("Ignore", "Ignore", Color3.fromRGB(200, 150, 80), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 5, 0, buttonY), UDim2.new(0, buttonWidth, 0, 22), LogEntry)
    
    local BlockBtn = createButton("Block", "Block", Color3.fromRGB(200, 80, 80), 
        UDim2.new(0, 3 + (buttonWidth + buttonSpacing) * 6, 0, buttonY), UDim2.new(0, buttonWidth - 5, 0, 22), LogEntry)
    
    local function buttonFeedback(button, originalText, feedbackText)
        button.Text = feedbackText
        task.delay(1, function()
            if button and button.Parent then
                button.Text = originalText
            end
        end)
    end
    
    CopyBtn.MouseButton1Click:Connect(function()
        setclipboard("rbxassetid://" .. soundData.soundId)
        buttonFeedback(CopyBtn, "Copy", "Copied!")
    end)
    
    CopyCodeBtn.MouseButton1Click:Connect(function()
        setclipboard(soundData.code)
        buttonFeedback(CopyCodeBtn, "Copy Code", "Copied!")
    end)
    
    PlayBtn.MouseButton1Click:Connect(function()
        local success, err = pcall(function()
            loadstring(soundData.code)()
        end)
        if success then
            buttonFeedback(PlayBtn, "Play", "Playing!")
        else
            buttonFeedback(PlayBtn, "Play", "Error!")
            warn("Sound play error:", err)
        end
    end)
    
    CopyIDBtn.MouseButton1Click:Connect(function()
        setclipboard(soundData.soundId)
        buttonFeedback(CopyIDBtn, "Copy ID", "Copied!")
    end)
    
    CopyLinkBtn.MouseButton1Click:Connect(function()
        setclipboard(soundData.link)
        buttonFeedback(CopyLinkBtn, "Copy Link", "Copied!")
    end)
    
    IgnoreBtn.MouseButton1Click:Connect(function()
        ignoredList[soundData.soundId] = {
            type = "Sound",
            name = soundData.assetName
        }
        buttonFeedback(IgnoreBtn, "Ignore", "Ignored!")
        updateListPanel()
    end)
    
    BlockBtn.MouseButton1Click:Connect(function()
        blockedList[soundData.soundId] = {
            type = "Sound",
            name = soundData.assetName
        }
        buttonFeedback(BlockBtn, "Block", "Blocked!")
        updateListPanel()
    end)
    
    task.defer(function()
        LogContainer.CanvasSize = UDim2.new(0, 0, 0, LogLayout.AbsoluteContentSize.Y + 5)
    end)
end

-- Функция логирования анимации
local function logAnimation(animTrack, playerName)
    if not animTrack or not animTrack.Animation then return end
    
    local animId = animTrack.Animation.AnimationId
    local cleanId = animId:match("%d+") or animId
    
    -- Проверка на блокировку
    if blockedList[cleanId] then
        animTrack:Stop()
        return
    end
    
    -- Проверка на игнорирование
    if ignoredList[cleanId] then
        return
    end
    
    -- Auto Ignore
    if autoIgnoreEnabled then
        playCount[cleanId] = (playCount[cleanId] or 0) + 1
        if playCount[cleanId] >= 3 then
            task.spawn(function()
                local assetName = getAssetName(cleanId)
                ignoredList[cleanId] = {
                    type = "Animation",
                    name = assetName
                }
                updateListPanel()
            end)
            return
        end
    end
    
    local speed = math.floor(animTrack.Speed * 100) / 100 or 1
    local looped = animTrack.Looped
    local priority = animTrack.Priority.Name
    
    local code = string.format([[local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:FindFirstChildOfClass("Animator")
if not animator then
    animator = Instance.new("Animator")
    animator.Parent = humanoid
end

local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://%s"

local animTrack = animator:LoadAnimation(animation)
animTrack.Speed = %s
animTrack.Looped = %s
animTrack.Priority = Enum.AnimationPriority.%s
animTrack:Play()]], cleanId, tostring(speed), tostring(looped), priority)
    
    local link = "https://www.roblox.com/library/" .. cleanId
    
    task.spawn(function()
        local assetName = getAssetName(cleanId)
        
        local animationData = {
            animationId = cleanId,
            code = code,
            link = link,
            speed = speed,
            looped = looped,
            priority = priority,
            playerName = playerName,
            assetName = assetName
        }
        
        createAnimationLogEntry(animationData)
    end)
end

-- Функция логирования звука
local function logSound(sound, distance)
    if not sound or not sound.SoundId or sound.SoundId == "" then return end
    
    local soundId = sound.SoundId
    local cleanId = soundId:match("%d+") or soundId
    
    -- Проверка на блокировку
    if blockedList[cleanId] then
        sound:Stop()
        return
    end
    
    -- Проверка на игнорирование
    if ignoredList[cleanId] then
        return
    end
    
    -- Auto Ignore
    if autoIgnoreEnabled then
        playCount[cleanId] = (playCount[cleanId] or 0) + 1
        if playCount[cleanId] >= 3 then
            task.spawn(function()
                local assetName = getAssetName(cleanId)
                ignoredList[cleanId] = {
                    type = "Sound",
                    name = assetName
                }
                updateListPanel()
            end)
            return
        end
    end
    
    local volume = math.floor(sound.Volume * 100) / 100 or 0.5
    local playbackSpeed = math.floor(sound.PlaybackSpeed * 100) / 100 or 1
    local looped = sound.Looped
    
    local code = string.format([[local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://%s"
sound.Volume = %s
sound.PlaybackSpeed = %s
sound.Looped = %s
sound.Parent = workspace
sound:Play()

game:GetService("Debris"):AddItem(sound, sound.TimeLength / sound.PlaybackSpeed + 1)]], cleanId, tostring(volume), tostring(playbackSpeed), tostring(looped))
    
    local link = "https://www.roblox.com/library/" .. cleanId
    
    task.spawn(function()
        local assetName = getAssetName(cleanId)
        
        local soundData = {
            soundId = cleanId,
            code = code,
            link = link,
            volume = volume,
            playbackSpeed = playbackSpeed,
            looped = looped,
            distance = distance,
            assetName = assetName
        }
        
        createSoundLogEntry(soundData)
    end)
end

-- Функция проверки режима
local function shouldLog(player)
    if currentMode == "Local" then
        return player == LocalPlayer
    elseif currentMode == "Others" then
        return player ~= LocalPlayer
    else
        return true
    end
end

-- Функция получения расстояния до звука
local function getDistanceToSound(soundObject)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        return math.huge
    end
    
    local rootPart = LocalPlayer.Character.HumanoidRootPart
    local soundParent = soundObject.Parent
    
    if soundParent:IsA("BasePart") then
        return (rootPart.Position - soundParent.Position).Magnitude
    elseif soundParent:IsA("Model") and soundParent:FindFirstChild("HumanoidRootPart") then
        return (rootPart.Position - soundParent.HumanoidRootPart.Position).Magnitude
    end
    
    return math.huge
end

-- Подключение к персонажу
local connections = {}

local function connectToCharacter(character, player)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = humanoid:WaitForChild("Animator", 5)
    end
    
    if animator then
        local conn = animator.AnimationPlayed:Connect(function(animTrack)
            if shouldLog(player) then
                task.defer(logAnimation, animTrack, player.Name)
            end
        end)
        
        table.insert(connections, conn)
    end
    
    -- Подключение к звукам в персонаже
    local function connectToSound(sound)
        if not sound:IsA("Sound") then return end
        
        local playConn = sound.Played:Connect(function()
            local distanceText = DistanceBox.Text
            local maxDistance = math.huge
            
            if distanceText ~= "NO" then
                local distNum = tonumber(distanceText)
                if distNum then
                    maxDistance = distNum
                end
            end
            
            local distance = getDistanceToSound(sound)
            
            if distance <= maxDistance then
                local distanceDisplay = distance == math.huge and "Unknown" or string.format("%.1f", distance)
                task.defer(logSound, sound, distanceDisplay)
            end
        end)
        
        table.insert(connections, playConn)
    end
    
    for _, descendant in ipairs(character:GetDescendants()) do
        connectToSound(descendant)
    end
    
    local descConn = character.DescendantAdded:Connect(function(descendant)
        connectToSound(descendant)
    end)
    
    table.insert(connections, descConn)
end

local function connectToPlayer(player)
    if player.Character then
        task.spawn(connectToCharacter, player.Character, player)
    end
    
    local conn = player.CharacterAdded:Connect(function(character)
        task.spawn(connectToCharacter, character, player)
    end)
    
    table.insert(connections, conn)
end

-- Подключение ко всем игрокам
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(connectToPlayer, player)
end

local playerAddedConn = Players.PlayerAdded:Connect(function(player)
    task.spawn(connectToPlayer, player)
end)

table.insert(connections, playerAddedConn)

-- Подключение к звукам в workspace
local function connectToWorkspaceSound(sound)
    if not sound:IsA("Sound") then return end
    
    local playConn = sound.Played:Connect(function()
        local distanceText = DistanceBox.Text
        local maxDistance = math.huge
        
        if distanceText ~= "NO" then
            local distNum = tonumber(distanceText)
            if distNum then
                maxDistance = distNum
            end
        end
        
        local distance = getDistanceToSound(sound)
        
        if distance <= maxDistance then
            local distanceDisplay = distance == math.huge and "Unknown" or string.format("%.1f", distance)
            task.defer(logSound, sound, distanceDisplay)
        end
    end)
    
    table.insert(connections, playConn)
end

for _, descendant in ipairs(workspace:GetDescendants()) do
    connectToWorkspaceSound(descendant)
end

local workspaceConn = workspace.DescendantAdded:Connect(function(descendant)
    connectToWorkspaceSound(descendant)
end)

table.insert(connections, workspaceConn)

-- Функционал кнопки режима
ModeButton.MouseButton1Click:Connect(function()
    if currentMode == "Local" then
        currentMode = "Others"
        ModeButton.Text = "Mode: Others"
        ModeButton.TextColor3 = Color3.fromRGB(255, 150, 100)
    elseif currentMode == "Others" then
        currentMode = "All"
        ModeButton.Text = "Mode: All"
        ModeButton.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        currentMode = "Local"
        ModeButton.Text = "Mode: Local"
        ModeButton.TextColor3 = Color3.fromRGB(100, 200, 255)
    end
end)

-- Валидация Distance Box
DistanceBox.FocusLost:Connect(function()
    local text = DistanceBox.Text
    
    if text == "" or text == "NO" then
        DistanceBox.Text = "NO"
        return
    end
    
    local num = tonumber(text)
    if not num then
        DistanceBox.Text = "NO"
    elseif num < 0 then
        DistanceBox.Text = "0"
    else
        DistanceBox.Text = tostring(math.floor(num))
    end
end)

-- Функционал правой панели
ClearBlockButton.MouseButton1Click:Connect(function()
    blockedList = {}
    updateListPanel()
    ClearBlockButton.Text = "Cleared!"
    task.delay(1, function()
        ClearBlockButton.Text = "Clear Block List"
    end)
end)

ClearIgnoreButton.MouseButton1Click:Connect(function()
    ignoredList = {}
    playCount = {}
    updateListPanel()
    ClearIgnoreButton.Text = "Cleared!"
    task.delay(1, function()
        ClearIgnoreButton.Text = "Clear Ignore List"
    end)
end)

AutoIgnoreButton.MouseButton1Click:Connect(function()
    autoIgnoreEnabled = not autoIgnoreEnabled
    
    if autoIgnoreEnabled then
        AutoIgnoreButton.Text = "Auto Ignore: ON"
        AutoIgnoreButton.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
    else
        AutoIgnoreButton.Text = "Auto Ignore: OFF"
        AutoIgnoreButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        playCount = {}
    end
end)

-- Функционал кнопок GUI
CloseButton.MouseButton1Click:Connect(function()
    for _, conn in ipairs(connections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    ScreenGui:Destroy()
end)

local function clearLogs()
    for _, child in ipairs(LogContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    logCount = 0
    loggedItems = {}
    updateCount()
    LogContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
end

ClearButton.MouseButton1Click:Connect(clearLogs)

-- Минимизация
local isMinimized = false
local originalSize = MainFrame.Size
local minimizedSize = UDim2.new(0, 650, 0, 60)

MinimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    
    local tweenInfo = TweenInfo.new(
        0.25,
        Enum.EasingStyle.Quint,
        Enum.EasingDirection.Out
    )
    
    if isMinimized then
        LogContainer.Visible = false
        RightPanel.Visible = false
        TweenService:Create(MainFrame, tweenInfo, {
            Size = minimizedSize
        }):Play()
        MinimizeButton.Text = "+"
    else
        TweenService:Create(MainFrame, tweenInfo, {
            Size = originalSize
        }):Play()
        task.delay(0.1, function()
            LogContainer.Visible = true
            RightPanel.Visible = true
        end)
        MinimizeButton.Text = "-"
    end
end)

-- Уведомление о загрузке
local NotificationFrame = Instance.new("Frame")
NotificationFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
NotificationFrame.BorderSizePixel = 0
NotificationFrame.Position = UDim2.new(0.5, -175, 0, -70)
NotificationFrame.Size = UDim2.new(0, 350, 0, 60)
NotificationFrame.Parent = ScreenGui

local NotifCorner = Instance.new("UICorner")
NotifCorner.CornerRadius = UDim.new(0, 8)
NotifCorner.Parent = NotificationFrame

local NotifTitle = Instance.new("TextLabel")
NotifTitle.BackgroundTransparency = 1
NotifTitle.Position = UDim2.new(0, 0, 0, 5)
NotifTitle.Size = UDim2.new(1, 0, 0, 25)
NotifTitle.Font = Enum.Font.GothamBold
NotifTitle.Text = "Animation & Sound Logger Loaded!"
NotifTitle.TextColor3 = Color3.fromRGB(100, 200, 255)
NotifTitle.TextSize = 14
NotifTitle.Parent = NotificationFrame

local NotifSubtext = Instance.new("TextLabel")
NotifSubtext.BackgroundTransparency = 1
NotifSubtext.Position = UDim2.new(0, 0, 0, 30)
NotifSubtext.Size = UDim2.new(1, 0, 0, 20)
NotifSubtext.Font = Enum.Font.Gotham
NotifSubtext.Text = "Full version • Block & Ignore • Auto Ignore"
NotifSubtext.TextColor3 = Color3.fromRGB(150, 150, 150)
NotifSubtext.TextSize = 11
NotifSubtext.Parent = NotificationFrame

local slideInTween = TweenService:Create(NotificationFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Position = UDim2.new(0.5, -175, 0, 15)
})

slideInTween:Play()

task.delay(3, function()
    local slideOutTween = TweenService:Create(NotificationFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
        Position = UDim2.new(0.5, -175, 0, -70)
    })
    
    slideOutTween:Play()
    
    task.delay(0.5, function()
        NotificationFrame:Destroy()
    end)
end)

print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("✅ Animation & Sound Logger загружен!")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("📊 Новые функции:")
print("  • Ignore - игнорировать логирование")
print("  • Block - блокировать воспроизведение")
print("  • Auto Ignore - автоматически после 3 раз")
print("  • Отображение имен ассетов")
print("  • Правая панель управления списками")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
