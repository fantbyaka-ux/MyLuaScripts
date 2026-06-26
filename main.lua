 -- Admin Panel | Mobile + PC
-- Murder Mystery 3 Custom

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Settings = {
    Fly = false,
    Noclip = false,
    ESP = false,
    Freecam = false,
    Aimbot = false,
    FlySpeed = 50,
    FreecamSpeed = 50,
    WalkSpeed = 16,
}

local mobileInput = {
    forward = false, back = false,
    left = false, right = false,
    up = false, down = false,
}

local RoleMemory = {}
local KnownMurderer = nil
local KnownSheriff = nil

-- Метки телепорта
local Waypoints = {}
local WaypointFolder = Instance.new("Folder")
WaypointFolder.Name = "Waypoints"
WaypointFolder.Parent = workspace

-- Таймер раунда
local RoundTimerValue = nil
local TimerVisible = true
local TimerPos = UDim2.new(0.5, -60, 0, 110)

-- GUI
pcall(function()
    if game:GetService("CoreGui"):FindFirstChild("AdminPanel") then
        game:GetService("CoreGui").AdminPanel:Destroy()
    end
end)
if LocalPlayer.PlayerGui:FindFirstChild("AdminPanel") then
    LocalPlayer.PlayerGui.AdminPanel:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AdminPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local ok = pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
end)
if not ok then
    ScreenGui.Parent = LocalPlayer.PlayerGui
end

-- Кнопка открытия
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 120, 0, 40)
ToggleBtn.Position = UDim2.new(0.5, -60, 0, 60)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
ToggleBtn.TextColor3 = Color3.fromRGB(180, 100, 255)
ToggleBtn.Text = "⚡️ ADMIN"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
ToggleBtn.BorderSizePixel = 0
ToggleBtn.ZIndex = 10
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)
local TStroke = Instance.new("UIStroke", ToggleBtn)
TStroke.Color = Color3.fromRGB(140, 60, 255)
TStroke.Thickness = 1.5

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 500)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.ZIndex = 5
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)
local MStroke = Instance.new("UIStroke", MainFrame)
MStroke.Color = Color3.fromRGB(140, 60, 255)
MStroke.Thickness = 2

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 45)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 10, 40)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 6
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0, 10)
TitleFix.Position = UDim2.new(0, 0, 1, -10)
TitleFix.BackgroundColor3 = Color3.fromRGB(20, 10, 40)
TitleFix.BorderSizePixel = 0
TitleFix.ZIndex = 6
TitleFix.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -50, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "⚡️ ADMIN PANEL"
TitleLabel.TextColor3 = Color3.fromRGB(200, 130, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 7
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
 CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.BorderSizePixel = 0
CloseBtn.ZIndex = 7
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Перетаскивание главного окна
local dragging = false
local dragStart = nil
local startPos = nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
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

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement or
        input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Скролл
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, 0, 1, -45)
ScrollFrame.Position = UDim2.new(0, 0, 0, 45)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(140, 60, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.ZIndex = 6
ScrollFrame.Parent = MainFrame

local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(1, -16, 0, 0)
ButtonContainer.Position = UDim2.new(0, 8, 0, 8)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.AutomaticSize = Enum.AutomaticSize.Y
ButtonContainer.ZIndex = 6
ButtonContainer.Parent = ScrollFrame

local UIList = Instance.new("UIListLayout", ButtonContainer)
UIList.Padding = UDim.new(0, 7)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

-- Toggle
local function CreateToggle(name, icon, default, order, callback)
    local state = default
    local Btn = Instance.new("Frame")
    Btn.Size = UDim2.new(1, 0, 0, 50)
    Btn.BackgroundColor3 = Color3.fromRGB(18, 18, 32)
    Btn.BorderSizePixel = 0
    Btn.ZIndex = 6
    Btn.LayoutOrder = order
    Btn.Parent = ButtonContainer
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

    local BtnStroke = Instance.new("UIStroke", Btn)
    BtnStroke.Color = state and Color3.fromRGB(140, 60, 255) or Color3.fromRGB(50, 50, 70)
    BtnStroke.Thickness = 1

    local IconLabel = Instance.new("TextLabel")
    IconLabel.Size = UDim2.new(0, 30, 1, 0)
    IconLabel.Position = UDim2.new(0, 8, 0, 0)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Text = icon
    IconLabel.TextSize = 18
    IconLabel.Font = Enum.Font.GothamBold
    IconLabel.ZIndex = 7
    IconLabel.Parent = Btn

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -95, 1, 0)
    NameLabel.Position = UDim2.new(0, 42, 0, 0)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = name
    NameLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
    NameLabel.Font = Enum.Font.Gotham
    NameLabel.TextSize = 13
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.ZIndex = 7
    NameLabel.Parent = Btn

    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(0, 40, 0, 22)
    Track.Position = UDim2.new(1, -48, 0.5, -11)
    Track.BackgroundColor3 = state and Color3.fromRGB(100, 40, 200) or Color3.fromRGB(40, 40, 60)
    Track.BorderSizePixel = 0
    Track.ZIndex = 7
    Track.Parent = Btn
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)
 local Dot = Instance.new("Frame")
    Dot.Size = UDim2.new(0, 16, 0, 16)
    Dot.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    Dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Dot.BorderSizePixel = 0
    Dot.ZIndex = 8
    Dot.Parent = Track
    Instance.new("UICorner", Dot).CornerRadius = UDim.new(1, 0)

    local ClickArea = Instance.new("TextButton")
    ClickArea.Size = UDim2.new(1, 0, 1, 0)
    ClickArea.BackgroundTransparency = 1
    ClickArea.Text = ""
    ClickArea.ZIndex = 9
    ClickArea.Parent = Btn

    local debounce = false
    local function DoToggle()
        if debounce then return end
        debounce = true
        state = not state
        TweenService:Create(Track, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Color3.fromRGB(100, 40, 200) or Color3.fromRGB(40, 40, 60)
        }):Play()
        TweenService:Create(Dot, TweenInfo.new(0.2), {
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }):Play()
        BtnStroke.Color = state and Color3.fromRGB(140, 60, 255) or Color3.fromRGB(50, 50, 70)
        callback(state)
        task.delay(0.3, function() debounce = false end)
    end

    ClickArea.MouseButton1Click:Connect(DoToggle)
    if IsMobile then ClickArea.TouchTap:Connect(DoToggle) end
end

-- Ползунок
local function CreateSlider(name, icon, order, minVal, maxVal, default, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 70)
    Container.BackgroundColor3 = Color3.fromRGB(18, 18, 32)
    Container.BorderSizePixel = 0
    Container.ZIndex = 6
    Container.LayoutOrder = order
    Container.Parent = ButtonContainer
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 8)
    local CStroke = Instance.new("UIStroke", Container)
    CStroke.Color = Color3.fromRGB(50, 50, 70)
    CStroke.Thickness = 1

    local IconLabel = Instance.new("TextLabel")
    IconLabel.Size = UDim2.new(0, 30, 0, 28)
    IconLabel.Position = UDim2.new(0, 8, 0, 5)
    IconLabel.BackgroundTransparency = 1
    IconLabel.Text = icon
    IconLabel.TextSize = 18
    IconLabel.Font = Enum.Font.GothamBold
    IconLabel.ZIndex = 7
    IconLabel.Parent = Container

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(0.6, 0, 0, 28)
    NameLabel.Position = UDim2.new(0, 42, 0, 5)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = name
    NameLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
    NameLabel.Font = Enum.Font.Gotham
    NameLabel.TextSize = 13
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.ZIndex = 7
    NameLabel.Parent = Container

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0, 45, 0, 28)
    ValueLabel.Position = UDim2.new(1, -50, 0, 5)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(default)
    ValueLabel.TextColor3 = Color3.fromRGB(180, 100, 255)
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextSize = 13
    ValueLabel.ZIndex = 7
    ValueLabel.Parent = Container

    local SliderTrack = Instance.new("Frame")
    SliderTrack.Size = UDim2.new(1, -20, 0, 6)
    SliderTrack.Position = UDim2.new(0, 10, 0, 46)
    SliderTrack.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    SliderTrack.BorderSizePixel = 0
    SliderTrack.ZIndex = 7
    SliderTrack.Parent = Container
    Instance.new("UICorner", SliderTrack).CornerRadius = UDim.new(1, 0)

    local pct = (default - minVal) / (maxVal - minVal)
    local SliderFill = Instance.new("Frame")
    SliderFill.Size = UDim2.new(pct, 0, 1, 0)
    SliderFill.BackgroundColor3 = Color3.fromRGB(120, 50, 220)
    SliderFill.BorderSizePixel = 0
    SliderFill.ZIndex = 8
    SliderFill.Parent = SliderTrack
    Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)
 local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 18, 0, 18)
    Knob.Position = UDim2.new(pct, -9, 0.5, -9)
    Knob.BackgroundColor3 = Color3.fromRGB(200, 130, 255)
    Knob.BorderSizePixel = 0
    Knob.ZIndex = 9
    Knob.Parent = SliderTrack
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

    local sliding = false
    local function UpdateSlider(inputPos)
        local trackPos = SliderTrack.AbsolutePosition
        local trackSize = SliderTrack.AbsoluteSize
        local relX = math.clamp(inputPos.X - trackPos.X, 0, trackSize.X)
        local fraction = relX / trackSize.X
        local value = math.floor(minVal + (maxVal - minVal) * fraction)
        SliderFill.Size = UDim2.new(fraction, 0, 1, 0)
        Knob.Position = UDim2.new(fraction, -9, 0.5, -9)
        ValueLabel.Text = tostring(value)
        callback(value)
    end

    SliderTrack.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            UpdateSlider(input.Position)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and (
            input.UserInputType == Enum.UserInputType.MouseMovement or
            input.UserInputType == Enum.UserInputType.Touch
        ) then UpdateSlider(input.Position) end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
end

-- HUD ролей
local RoleHUD = Instance.new("Frame")
RoleHUD.Size = UDim2.new(0, 200, 0, 60)
RoleHUD.Position = UDim2.new(0, 10, 1, -70)
RoleHUD.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
RoleHUD.BackgroundTransparency = 0.3
RoleHUD.BorderSizePixel = 0
RoleHUD.ZIndex = 10
RoleHUD.Parent = ScreenGui
Instance.new("UICorner", RoleHUD).CornerRadius = UDim.new(0, 8)
local RHStroke = Instance.new("UIStroke", RoleHUD)
RHStroke.Color = Color3.fromRGB(100, 40, 200)
RHStroke.Thickness = 1

local MurdererLabel = Instance.new("TextLabel")
MurdererLabel.Size = UDim2.new(1, -10, 0.5, 0)
MurdererLabel.Position = UDim2.new(0, 8, 0, 4)
MurdererLabel.BackgroundTransparency = 1
MurdererLabel.Text = "🔴 Мардер: —"
MurdererLabel.TextColor3 = Color3.fromRGB(255, 80, 80)
MurdererLabel.Font = Enum.Font.GothamBold
MurdererLabel.TextSize = 12
MurdererLabel.TextXAlignment = Enum.TextXAlignment.Left
MurdererLabel.ZIndex = 11
MurdererLabel.Parent = RoleHUD

local SheriffLabel = Instance.new("TextLabel")
SheriffLabel.Size = UDim2.new(1, -10, 0.5, 0)
SheriffLabel.Position = UDim2.new(0, 8, 0.5, 0)
SheriffLabel.BackgroundTransparency = 1
SheriffLabel.Text = "🔵 Шериф: —"
SheriffLabel.TextColor3 = Color3.fromRGB(80, 150, 255)
SheriffLabel.Font = Enum.Font.GothamBold
SheriffLabel.TextSize = 12
SheriffLabel.TextXAlignment = Enum.TextXAlignment.Left
SheriffLabel.ZIndex = 11
SheriffLabel.Parent = RoleHUD

local function UpdateRoleLabels()
    MurdererLabel.Text = "🔴 Мардер: " .. (KnownMurderer and KnownMurderer.Name or "—")
    SheriffLabel.Text  = "🔵 Шериф: "  .. (KnownSheriff  and KnownSheriff.Name  or "—")
end

-- Таймер раунда
local TimerFrame = Instance.new("Frame")
TimerFrame.Size = UDim2.new(0, 120, 0, 40)
TimerFrame.Position = TimerPos
TimerFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
TimerFrame.BackgroundTransparency = 0.3
TimerFrame.BorderSizePixel = 0
TimerFrame.ZIndex = 10
TimerFrame.Visible = false
TimerFrame.Parent = ScreenGui
Instance.new("UICorner", TimerFrame).CornerRadius = UDim.new(0, 8)
local TFStroke = Instance.new("UIStroke", TimerFrame)
TFStroke.Color = Color3.fromRGB(100, 40, 200)
TFStroke.Thickness = 1
 local TimerLabel = Instance.new("TextLabel")
TimerLabel.Size = UDim2.new(1, 0, 1, 0)
TimerLabel.BackgroundTransparency = 1
TimerLabel.Text = "⏱ --:--"
TimerLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
TimerLabel.Font = Enum.Font.GothamBold
TimerLabel.TextSize = 15
TimerLabel.ZIndex = 11
TimerLabel.Parent = TimerFrame

-- Перетаскивание таймера
local timerDragging = false
local timerDragStart = nil
local timerStartPos = nil

TimerFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        timerDragging = true
        timerDragStart = input.Position
        timerStartPos = TimerFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                timerDragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if timerDragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement or
        input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - timerDragStart
        local newPos = UDim2.new(
            timerStartPos.X.Scale,
            timerStartPos.X.Offset + delta.X,
            timerStartPos.Y.Scale,
            timerStartPos.Y.Offset + delta.Y
        )
        TimerFrame.Position = newPos
        TimerPos = newPos
    end
end)

-- Поиск таймера в игре
local function FindRoundTimer()
    local possible = {
        "RoundTime", "TimeLeft", "Timer", "Time",
        "RoundTimer", "GameTime", "Countdown"
    }
    for _, name in pairs(possible) do
        local v = workspace:FindFirstChild(name, true)
            or game:GetService("ReplicatedStorage"):FindFirstChild(name, true)
        if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then
            return v
        end
    end
    return nil
end

RunService.Heartbeat:Connect(function()
    if not RoundTimerValue then
        RoundTimerValue = FindRoundTimer()
    end
    if RoundTimerValue and TimerVisible then
        local t = math.max(0, math.floor(RoundTimerValue.Value))
        local mins = math.floor(t / 60)
        local secs = t % 60
        TimerLabel.Text = string.format("⏱ %02d:%02d", mins, secs)
        TimerFrame.Visible = true
    else
        TimerFrame.Visible = false
    end
end)

-- Роли
local RoleColors = {
    murderer = Color3.fromRGB(255, 30, 30),
    sheriff  = Color3.fromRGB(30, 100, 255),
    innocent = Color3.fromRGB(30, 220, 80),
}

local function CheckTools(parent, player)
    for _, item in pairs(parent:GetChildren()) do
        if item:IsA("Tool") then
            local n = item.Name:lower()
            if n:find("knife") or n:find("knif") or n:find("kni")
            or n:find("nife") or n:find("blade") or n:find("murder")
            or n:find("sword") or n:find("dagger") or n:find("катана")
            or n:find("нож") or n:find("мафия") then
                if RoleMemory[player] ~= "murderer" then
                    RoleMemory[player] = "murderer"
                    KnownMurderer = player
                    UpdateRoleLabels()
                end
                return true
            end
            if n:find("gun") or n:find("sheriff") or n:find("revolver")
            or n:find("pistol") or n:find("shoot") or n:find("fire")
            or n:find("rifle") or n:find("sniper") or n:find("weapon") then
                if RoleMemory[player] ~= "sheriff" then
                    RoleMemory[player] = "sheriff"
                    KnownSheriff = player
                    UpdateRoleLabels()
                end
                return true
            end
        end
    end
    return false
end

local function ScanPlayerTools(player)
    local char = player.Character
 if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then
        RoleMemory[player] = "innocent"
        if KnownMurderer == player then KnownMurderer = nil end
        if KnownSheriff  == player then KnownSheriff  = nil end
        UpdateRoleLabels()
        return
    end

    local roleAttr = char:GetAttribute("Role") or char:GetAttribute("role")
        or player:GetAttribute("Role") or player:GetAttribute("role")
    if roleAttr then
        local r = tostring(roleAttr):lower()
        if r:find("murder") then
            RoleMemory[player] = "murderer"
                        KnownMurderer = player
            UpdateRoleLabels()
            return
        elseif r:find("sheriff") then
            RoleMemory[player] = "sheriff"
            KnownSheriff = player
            UpdateRoleLabels()
            return
        end
    end

    local ls = player:FindFirstChild("leaderstats")
    if ls then
        local roleVal = ls:FindFirstChild("Role") or ls:FindFirstChild("role")
        if roleVal then
            local r = tostring(roleVal.Value):lower()
            if r:find("murder") then
                RoleMemory[player] = "murderer"
                KnownMurderer = player
                UpdateRoleLabels()
                return
            elseif r:find("sheriff") then
                RoleMemory[player] = "sheriff"
                KnownSheriff = player
                UpdateRoleLabels()
                return
            end
        end
    end

    if not CheckTools(char, player) then
        local backpack = player:FindFirstChild("Backpack")
        if backpack then CheckTools(backpack, player) end
    end
end

local function GetESPColor(player)
    return RoleColors[RoleMemory[player] or "innocent"]
end

local function WatchPlayer(player)
    local function CheckRole()
        local function SearchRole(parent)
            for _, v in pairs(parent:GetChildren()) do
                if v:IsA("StringValue") or v:IsA("IntValue") then
                    local n = v.Name:lower()
                    local val = tostring(v.Value):lower()
                    if n == "role" or n == "team" or n == "murderer" then
                        if val:find("murder") or n == "murderer" then
                            RoleMemory[player] = "murderer"
                            KnownMurderer = player
                            UpdateRoleLabels()
                            return true
                        elseif val:find("sheriff") then
                            RoleMemory[player] = "sheriff"
                            KnownSheriff = player
                            UpdateRoleLabels()
                            return true
                        end
                    end
                    v.Changed:Connect(function() CheckRole() end)
                end
            end
            return false
        end
        if not SearchRole(player) then
            if player.Character then SearchRole(player.Character) end
        end
        ScanPlayerTools(player)
    end

    player.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        RoleMemory[player] = nil
        if KnownMurderer == player then KnownMurderer = nil end
        if KnownSheriff  == player then KnownSheriff  = nil end
        UpdateRoleLabels()
        CheckRole()
        char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                task.wait(0.1)
                ScanPlayerTools(player)
            end
            if child:IsA("StringValue") or child:IsA("IntValue") then
                child.Changed:Connect(CheckRole)
            end
        end)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then
            hum.Died:Connect(function()
                task.wait(0.2)
                ScanPlayerTools(player)
            end)
        end
    end)
 player.ChildAdded:Connect(function(child)
        if child:IsA("StringValue") or child:IsA("IntValue") then
            child.Changed:Connect(CheckRole)
            CheckRole()
        end
    end)

    if player.Character then
        CheckRole()
        local char = player.Character
        char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                task.wait(0.1)
                ScanPlayerTools(player)
            end
        end)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Died:Connect(function()
                task.wait(0.2)
                ScanPlayerTools(player)
            end)
        end
    end

    CheckRole()
end

for _, p in pairs(Players:GetPlayers()) do WatchPlayer(p) end
Players.PlayerAdded:Connect(WatchPlayer)

-- ESP игроков
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP"
ESPFolder.Parent = workspace
local ESPObjects = {}

local function CreateESP(player)
    if player == LocalPlayer then return end
    if ESPObjects[player] then return end
    local hl = Instance.new("Highlight")
    hl.Name = "ESP_" .. player.Name
    hl.FillTransparency = 0.45
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = ESPFolder
    ESPObjects[player] = hl
    local function Update()
        if player.Character then
            hl.Adornee = player.Character
            local c = GetESPColor(player)
            hl.FillColor = c
            hl.OutlineColor = c
        end
    end
    player.CharacterAdded:Connect(function() task.wait(0.5) Update() end)
    Update()
end

local function RemoveESP(player)
    if ESPObjects[player] then ESPObjects[player]:Destroy() ESPObjects[player] = nil end
end

local espAddedConn, espRemovingConn

local function EnableESP()
    for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end
    espAddedConn = Players.PlayerAdded:Connect(function(p)
        if Settings.ESP then CreateESP(p) end
    end)
    espRemovingConn = Players.PlayerRemoving:Connect(RemoveESP)
end

local function DisableESP()
    if espAddedConn then espAddedConn:Disconnect() end
    if espRemovingConn then espRemovingConn:Disconnect() end
    for p in pairs(ESPObjects) do RemoveESP(p) end
    ESPFolder:ClearAllChildren()
end

local espTimer = 0
RunService.Heartbeat:Connect(function(dt)
    if not Settings.ESP then return end
    espTimer += dt
    if espTimer < 0.3 then return end
    espTimer = 0
    for player, hl in pairs(ESPObjects) do
        if player and player.Character then
            hl.Adornee = player.Character
            local c = GetESPColor(player)
            hl.FillColor = c
            hl.OutlineColor = c
        end
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then ScanPlayerTools(p) end
    end
end)

-- ESP оружия на земле
local GunESPFolder = Instance.new("Folder")
GunESPFolder.Name = "GunESP"
GunESPFolder.Parent = workspace

local function IsWeapon(obj)
    local n = obj.Name:lower()
    return n:find("gun") or n:find("revolver") or n:find("pistol")
        or n:find("sheriff") or n:find("rifle") or n:find("shoot")
        or n:find("knife") or n:find("knif") or n:find("blade")
        or n:find("murder") or n:find("sword") or n:find("dagger")
end

local function CheckForWeapon(obj)
    if not (obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("Part")) then return end
    if not IsWeapon(obj) then return end
    if obj.Parent ~= workspace then return end
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character == obj then return end
    end
    if obj:FindFirstChildOfClass("Humanoid") then return end

    local isGun = obj.Name:lower():find("gun") or obj.Name:lower():find("revolver")
        or obj.Name:lower():find("pistol") or obj.Name:lower():find("sheriff")
        or obj.Name:lower():find("rifle")
    local color = isGun and Color3.fromRGB(30, 220, 80) or Color3.fromRGB(255, 150, 0)
 local hl = Instance.new("Highlight")
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.4
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = obj
    hl.Parent = GunESPFolder

    obj.AncestryChanged:Connect(function()
        if not obj:IsDescendantOf(workspace) then
            hl:Destroy()
        end
    end)
end

for _, obj in pairs(workspace:GetChildren()) do
    CheckForWeapon(obj)
end
workspace.ChildAdded:Connect(CheckForWeapon)

-- Aimbot
local aimbotActive = false
local AIMBOT_RADIUS = 500

local function GetMurderer()
    for player, role in pairs(RoleMemory) do
        if role == "murderer" then
            local char = player.Character
            if not char then continue end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then continue end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then continue end
            return player
        end
    end
    return nil
end

RunService.Heartbeat:Connect(function()
    if not aimbotActive then return end
    local target = GetMurderer()
    if not target then return end
    local char = target.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local screenPos, onScreen = Camera:WorldToScreenPoint(hrp.Position)
    if not onScreen then return end
    local mousePos = UserInputService:GetMouseLocation()
    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
    if dist > AIMBOT_RADIUS then return end
    pcall(function()
        mousemoverel(
            screenPos.X - mousePos.X,
            screenPos.Y - mousePos.Y
        )
    end)
end)

-- Fly
local flyActive = false
local flyBV, flyBG, flyConn

local function EnableFly()
    local character = LocalPlayer.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if flyBV then flyBV:Destroy() end
    if flyBG then flyBG:Destroy() end
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyBG.P = 9e4
    flyBG.CFrame = hrp.CFrame
    flyBG.Parent = hrp
    flyBV = Instance.new("BodyVelocity")
    flyBV.Velocity = Vector3.zero
    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyBV.Parent = hrp
    flyActive = true
    if flyConn then flyConn:Disconnect() end
    flyConn = RunService.Heartbeat:Connect(function()
        if not flyActive or not hrp or not hrp.Parent then return end
        local moveDir = Vector3.zero
        local cf = Camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0,1,0) end
        if mobileInput.forward then moveDir += cf.LookVector end
        if mobileInput.back    then moveDir -= cf.LookVector end
        if mobileInput.left    then moveDir -= cf.RightVector end
        if mobileInput.right   then moveDir += cf.RightVector end
        if mobileInput.up      then moveDir += Vector3.new(0,1,0) end
        if mobileInput.down    then moveDir -= Vector3.new(0,1,0) end
        flyBV.Velocity = moveDir.Magnitude > 0 and moveDir.Unit * Settings.FlySpeed or Vector3.zero
        flyBG.CFrame = cf
    end)
end

local function DisableFly()
    flyActive = false
    if flyConn then flyConn:Disconnect() end
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
end

-- Freecam
local freecamActive = false
local freecamConn
local fcCamera = nil
 local function EnableFreecam()
    freecamActive = true
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 0 hum.JumpPower = 0 end
        if hrp then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FC_BV"
            bv.Velocity = Vector3.zero
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Parent = hrp
        end
    end
    fcCamera = Instance.new("Camera")
    fcCamera.CameraType = Enum.CameraType.Scriptable
    fcCamera.CFrame = Camera.CFrame
    workspace.CurrentCamera = fcCamera
    local fcPos = fcCamera.CFrame.Position
    local fcPitch, fcYaw = 0, 0
    freecamConn = RunService.RenderStepped:Connect(function(dt)
        if not freecamActive then return end
        local speed = Settings.FreecamSpeed * dt
        local moveDir = Vector3.zero
        local cf = fcCamera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.new(0,1,0) end
        if mobileInput.forward then moveDir += cf.LookVector end
        if mobileInput.back    then moveDir -= cf.LookVector end
        if mobileInput.left    then moveDir -= cf.RightVector end
        if mobileInput.right   then moveDir += cf.RightVector end
        if mobileInput.up      then moveDir += Vector3.new(0,1,0) end
        if mobileInput.down    then moveDir -= Vector3.new(0,1,0) end
        if moveDir.Magnitude > 0 then fcPos = fcPos + moveDir.Unit * speed end
        local delta = UserInputService:GetMouseDelta()
        fcYaw   = fcYaw   - delta.X * 0.3
        fcPitch = math.clamp(fcPitch - delta.Y * 0.3, -89, 89)
        fcCamera.CFrame = CFrame.new(fcPos)
            * CFrame.Angles(0, math.rad(fcYaw), 0)
            * CFrame.Angles(math.rad(fcPitch), 0, 0)
    end)
end

local function DisableFreecam()
    freecamActive = false
    if freecamConn then freecamConn:Disconnect() end
    if fcCamera then fcCamera:Destroy() fcCamera = nil end
    workspace.CurrentCamera = Camera
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
        if hrp then
            local bv = hrp:FindFirstChild("FC_BV")
            if bv then bv:Destroy() end
        end
    end
end

-- Noclip
local noclipActive = false
RunService.Stepped:Connect(function()
    if not noclipActive then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in pairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- Мобильные кнопки
local MobileControls = Instance.new("Frame")
MobileControls.Size = UDim2.new(0, 215, 0, 215)
MobileControls.Position = UDim2.new(0, 10, 1, -230)
MobileControls.BackgroundTransparency = 1
MobileControls.Visible = false
MobileControls.ZIndex = 10
MobileControls.Parent = ScreenGui

local HeightControls = Instance.new("Frame")
HeightControls.Size = UDim2.new(0, 68, 0, 148)
HeightControls.Position = UDim2.new(0.63, 0, 1, -165)
HeightControls.BackgroundTransparency = 1
HeightControls.Visible = false
HeightControls.ZIndex = 10
HeightControls.Parent = ScreenGui
 local function MakeMobileBtn(parent, text, pos, size, key)
    local b = Instance.new("TextButton")
    b.Size = size or UDim2.new(0, 65, 0, 65)
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(15, 10, 35)
    b.BackgroundTransparency = 0.15
    b.TextColor3 = Color3.fromRGB(200, 130, 255)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 22
    b.BorderSizePixel = 0
    b.ZIndex = 11
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local s = Instance.new("UIStroke", b)
    s.Color = Color3.fromRGB(140, 60, 255)
    s.Thickness = 1.5
    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            mobileInput[key] = true
            TweenService:Create(b, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(80, 30, 160)}):Play()
        end
    end)
    b.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            mobileInput[key] = false
            TweenService:Create(b, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(15, 10, 35)}):Play()
        end
    end)
end

MakeMobileBtn(MobileControls, "▲", UDim2.new(0, 75, 0, 5),   nil, "forward")
MakeMobileBtn(MobileControls, "▼", UDim2.new(0, 75, 0, 145), nil, "back")
MakeMobileBtn(MobileControls, "◀", UDim2.new(0, 5,  0, 75),  nil, "left")
MakeMobileBtn(MobileControls, "▶", UDim2.new(0, 145, 0, 75), nil, "right")
MakeMobileBtn(HeightControls, "⬆", UDim2.new(0, 2, 0, 3),   UDim2.new(0, 64, 0, 64), "up")
MakeMobileBtn(HeightControls, "⬇", UDim2.new(0, 2, 0, 78),  UDim2.new(0, 64, 0, 64), "down")

local function ShowMobileControls(show)
    MobileControls.Visible = show
    HeightControls.Visible = show
end

-- Метки телепорта (UI)
local WaypointFrame = Instance.new("Frame")
WaypointFrame.Size = UDim2.new(1, 0, 0, 110)
WaypointFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 32)
WaypointFrame.BorderSizePixel = 0
WaypointFrame.ZIndex = 6
WaypointFrame.LayoutOrder = 10
WaypointFrame.Parent = ButtonContainer
Instance.new("UICorner", WaypointFrame).CornerRadius = UDim.new(0, 8)
local WStroke = Instance.new("UIStroke", WaypointFrame)
WStroke.Color = Color3.fromRGB(50, 50, 70)
WStroke.Thickness = 1

local WaypointTitle = Instance.new("TextLabel")
WaypointTitle.Size = UDim2.new(1, 0, 0, 28)
WaypointTitle.Position = UDim2.new(0, 8, 0, 4)
WaypointTitle.BackgroundTransparency = 1
WaypointTitle.Text = "📍 МЕТКИ ТЕЛЕПОРТА"
WaypointTitle.TextColor3 = Color3.fromRGB(180, 100, 255)
WaypointTitle.Font = Enum.Font.GothamBold
WaypointTitle.TextSize = 12
WaypointTitle.TextXAlignment = Enum.TextXAlignment.Left
WaypointTitle.ZIndex = 7
WaypointTitle.Parent = WaypointFrame

local SetWaypointBtn = Instance.new("TextButton")
SetWaypointBtn.Size = UDim2.new(0, 120, 0, 30)
SetWaypointBtn.Position = UDim2.new(0, 8, 0, 36)
SetWaypointBtn.BackgroundColor3 = Color3.fromRGB(30, 100, 60)
SetWaypointBtn.Text = "📍 Поставить"
SetWaypointBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SetWaypointBtn.Font = Enum.Font.GothamBold
SetWaypointBtn.TextSize = 12
SetWaypointBtn.BorderSizePixel = 0
SetWaypointBtn.ZIndex = 7
SetWaypointBtn.Parent = WaypointFrame
Instance.new("UICorner", SetWaypointBtn).CornerRadius = UDim.new(0, 6)

local TeleportBtn = Instance.new("TextButton")
TeleportBtn.Size = UDim2.new(0, 120, 0, 30)
TeleportBtn.Position = UDim2.new(0, 8, 0, 72)
TeleportBtn.BackgroundColor3 = Color3.fromRGB(30, 60, 150)
TeleportBtn.Text = "🚀 Телепорт"
TeleportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportBtn.Font = Enum.Font.GothamBold
TeleportBtn.TextSize = 12
TeleportBtn.BorderSizePixel = 0
TeleportBtn.ZIndex = 7
TeleportBtn.Parent = WaypointFrame
Instance.new("UICorner", TeleportBtn).CornerRadius = UDim.new(0, 6)
 local ClearWaypointBtn = Instance.new("TextButton")
ClearWaypointBtn.Size = UDim2.new(0, 120, 0, 30)
ClearWaypointBtn.Position = UDim2.new(1, -132, 0, 36)
ClearWaypointBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
ClearWaypointBtn.Text = "🗑 Очистить"
ClearWaypointBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearWaypointBtn.Font = Enum.Font.GothamBold
ClearWaypointBtn.TextSize = 12
ClearWaypointBtn.BorderSizePixel = 0
ClearWaypointBtn.ZIndex = 7
ClearWaypointBtn.Parent = WaypointFrame
Instance.new("UICorner", ClearWaypointBtn).CornerRadius = UDim.new(0, 6)

local WaypointStatus = Instance.new("TextLabel")
WaypointStatus.Size = UDim2.new(1, -140, 0, 30)
WaypointStatus.Position = UDim2.new(1, -132, 0, 72)
WaypointStatus.BackgroundTransparency = 1
WaypointStatus.Text = "Метка не задана"
WaypointStatus.TextColor3 = Color3.fromRGB(150, 150, 170)
WaypointStatus.Font = Enum.Font.Gotham
WaypointStatus.TextSize = 1WaypointStatus.TextXAlignment = Enum.TextXAlignment.Center
WaypointStatus.ZIndex = 7
WaypointStatus.Parent = WaypointFrame

local CurrentWaypoint = nil

-- Маркер метки в мире
local WaypointPart = Instance.new("Part")
WaypointPart.Size = Vector3.new(1, 3, 1)
WaypointPart.Anchored = true
WaypointPart.CanCollide = false
WaypointPart.Material = Enum.Material.Neon
WaypointPart.BrickColor = BrickColor.new("Bright yellow")
WaypointPart.Transparency = 0.3
WaypointPart.Shape = Enum.PartType.Cylinder
WaypointPart.Parent = WaypointFolder
WaypointPart.Enabled = false
pcall(function() WaypointPart.Enabled = true end)

local WaypointHL = Instance.new("Highlight")
WaypointHL.FillColor = Color3.fromRGB(255, 220, 0)
WaypointHL.OutlineColor = Color3.fromRGB(255, 220, 0)
WaypointHL.FillTransparency = 0.5
WaypointHL.OutlineTransparency = 0
WaypointHL.Adornee = WaypointPart
WaypointHL.Parent = WaypointFolder

local function SetWaypoint()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    CurrentWaypoint = hrp.Position
    WaypointPart.CFrame = CFrame.new(CurrentWaypoint)
    WaypointPart.Visible = true
    WaypointStatus.Text = string.format("X:%.0f Y:%.0f Z:%.0f", CurrentWaypoint.X, CurrentWaypoint.Y, CurrentWaypoint.Z)
    WaypointStatus.TextColor3 = Color3.fromRGB(100, 220, 100)
end

local function TeleportToWaypoint()
    if not CurrentWaypoint then
        WaypointStatus.Text = "Сначала поставь метку!"
        WaypointStatus.TextColor3 = Color3.fromRGB(255, 100, 100)
        return
    end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    hrp.CFrame = CFrame.new(CurrentWaypoint + Vector3.new(0, 3, 0))
end

local function ClearWaypoint()
    CurrentWaypoint = nil
    WaypointPart.Visible = false
    WaypointStatus.Text = "Метка не задана"
    WaypointStatus.TextColor3 = Color3.fromRGB(150, 150, 170)
end

SetWaypointBtn.MouseButton1Click:Connect(SetWaypoint)
TeleportBtn.MouseButton1Click:Connect(TeleportToWaypoint)
ClearWaypointBtn.MouseButton1Click:Connect(ClearWaypoint)
if IsMobile then
    SetWaypointBtn.TouchTap:Connect(SetWaypoint)
    TeleportBtn.TouchTap:Connect(TeleportToWaypoint)
    ClearWaypointBtn.TouchTap:Connect(ClearWaypoint)
end

-- Кнопки в меню
CreateToggle("Fly", "🚀", Settings.Fly, 1, function(state)
    Settings.Fly = state
    if state then
        if LocalPlayer.Character then EnableFly() end
        if IsMobile then ShowMobileControls(true) end
    else
        DisableFly()
        if not Settings.Freecam then ShowMobileControls(false) end
    end
end)

CreateToggle("Noclip", "👻", Settings.Noclip, 2, function(state)
    Settings.Noclip = state
    noclipActive = state
end)

CreateToggle("ESP", "👁", Settings.ESP, 3, function(state)
    Settings.ESP = state
    if state then EnableESP() else DisableESP() end
end)
 CreateToggle("Freecam", "🎥", Settings.Freecam, 4, function(state)
    Settings.Freecam = state
    if state then
        EnableFreecam()
        if IsMobile then ShowMobileControls(true) end
    else
        DisableFreecam()
        if not Settings.Fly then ShowMobileControls(false) end
    end
end)

CreateToggle("Aimbot", "🎯", Settings.Aimbot, 5, function(state)
    Settings.Aimbot = state
    aimbotActive = state
end)

CreateToggle("Role HUD", "🎮", true, 6, function(state)
    RoleHUD.Visible = state
end)

CreateToggle("Таймер", "⏱", true, 7, function(state)
    TimerVisible = state
    TimerFrame.Visible = state and RoundTimerValue ~= nil
end)

CreateSlider("Скорость ходьбы", "🏃", 8, 16, 200, 16, function(val)
    Settings.WalkSpeed = val
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = val end
    end
end)

CreateSlider("Скорость полёта", "🚀", 9, 10, 300, 50, function(val)
    Settings.FlySpeed = val
end)

CreateSlider("Скорость камеры", "🎥", 10, 10, 300, 50, function(val)
    Settings.FreecamSpeed = val
end)

-- Открытие меню
local menuOpen = false
local menuDebounce = false

local function OpenMenu()
    if menuDebounce then return end
    menuDebounce = true
    menuOpen = not menuOpen
    if menuOpen then
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 0, 0, 0)
        MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 300, 0, 500),
            Position = UDim2.new(0.5, -150, 0.5, -250)
        }):Play()
    else
        TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0)
        }):Play()
        task.delay(0.2, function() MainFrame.Visible = false end)
    end
    task.delay(0.35, function() menuDebounce = false end)
end

-- Перетаскивание кнопки ADMIN
local btnDragging = false
local btnDragStart = nil
local btnStartPos = nil
local btnMoved = false

ToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        btnDragging = true
        btnMoved = false
        btnDragStart = input.Position
        btnStartPos = ToggleBtn.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if btnDragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement or
        input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - btnDragStart
        if delta.Magnitude > 5 then btnMoved = true end
        ToggleBtn.Position = UDim2.new(
            btnStartPos.X.Scale,
            btnStartPos.X.Offset + delta.X,
            btnStartPos.Y.Scale,
            btnStartPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        if btnDragging and not btnMoved then
            OpenMenu()
        end
        btnDragging = false
    end
end)

CloseBtn.MouseButton1Click:Connect(OpenMenu)
CloseBtn.TouchTap:Connect(OpenMenu)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then OpenMenu() end
end)

-- Инициализация
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    if Settings.Fly then EnableFly() end
    local hum = char:WaitForChild("Humanoid")
    if hum then hum.WalkSpeed = Settings.WalkSpeed end
end)

if LocalPlayer.Character then
    if Settings.Fly then EnableFly() end
    local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = Settings.WalkSpeed end
    if IsMobile and Settings.Fly then ShowMobileControls(true) end
end
 if Settings.ESP then EnableESP() end

print("✅ Admin Panel | " .. (IsMobile and "📱 Mobile" or "💻 PC"))
