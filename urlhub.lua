--[[
    url hub
    Universal Script Hub - Evade / Funky Friday / Steal an Egg
    Draggable + Minimizable | Mobile Friendly | No Key System
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera

-- Place IDs
local PLACE_IDS = {
    Evade = 9872472334,
    FunkyFriday = 6447798030,
    StealAnEgg = 107778070777162
}

local currentGame = "Universal"
local placeId = game.PlaceId

if placeId == PLACE_IDS.Evade then
    currentGame = "Evade"
elseif placeId == PLACE_IDS.FunkyFriday then
    currentGame = "Funky Friday"
elseif placeId == PLACE_IDS.StealAnEgg then
    currentGame = "Steal an Egg"
end

-- ============================================================
-- SETTINGS / STATE
-- ============================================================
local Settings = {
    -- Universal
    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 50,
    Noclip = false,
    Fly = false,
    InfiniteJump = false,
    Fullbright = false,
    ESP = false,
    
    -- Evade specific
    AutoRevive = false,
    AutoCarry = false,
    AutoFarm = false,
    AvoidNextbots = false,
    Bhop = false,
    SpeedBoost = false,
    NoCameraShake = false,
    RemoveDarkness = false,
    AutoVote = false,
    GodMode = false,
    
    -- Funky Friday
    AutoPlay = false,
    Humanizer = false,
    AutoPlayAccuracy = 100, -- 0-100
    Side = "Left", -- Left / Right
    
    -- Steal an Egg
    AutoSteal = false,
    AutoHatch = false,
    AutoReturn = false,
    InstantSteal = false,
    EggESP = false,
    SpeedFarm = false
}

local Connections = {}
local ESPObjects = {}
local Flying = false
local FlyBodyVelocity, FlyBodyGyro

-- ============================================================
-- UI LIBRARY (Modern Custom)
-- ============================================================
local UI = {}
UI.__index = UI

function UI.new()
    local self = setmetatable({}, UI)
    
    -- Main ScreenGui
    self.ScreenGui = Instance.new("ScreenGui")
    self.ScreenGui.Name = "urlHub"
    self.ScreenGui.ResetOnSpawn = false
    self.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    self.ScreenGui.IgnoreGuiInset = true
    
    pcall(function()
        self.ScreenGui.Parent = CoreGui
    end)
    if not self.ScreenGui.Parent then
        self.ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    
    -- Logo Button (toggle)
    self.Logo = Instance.new("TextButton")
    self.Logo.Name = "Logo"
    self.Logo.Size = UDim2.new(0, 110, 0, 36)
    self.Logo.Position = UDim2.new(0, 20, 0, 20)
    self.Logo.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    self.Logo.BorderSizePixel = 0
    self.Logo.Text = "url hub"
    self.Logo.TextColor3 = Color3.fromRGB(255, 255, 255)
    self.Logo.Font = Enum.Font.GothamBold
    self.Logo.TextSize = 15
    self.Logo.AutoButtonColor = false
    self.Logo.Parent = self.ScreenGui
    
    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(0, 8)
    logoCorner.Parent = self.Logo
    
    local logoStroke = Instance.new("UIStroke")
    logoStroke.Color = Color3.fromRGB(80, 120, 255)
    logoStroke.Thickness = 1.5
    logoStroke.Parent = self.Logo
    
    -- Main Window
    self.Main = Instance.new("Frame")
    self.Main.Name = "Main"
    self.Main.Size = UDim2.new(0, 420, 0, 480)
    self.Main.Position = UDim2.new(0.5, -210, 0.5, -240)
    self.Main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    self.Main.BorderSizePixel = 0
    self.Main.Visible = false
    self.Main.ClipsDescendants = true
    self.Main.Parent = self.ScreenGui
    
    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 12)
    mainCorner.Parent = self.Main
    
    local mainStroke = Instance.new("UIStroke")
    mainStroke.Color = Color3.fromRGB(40, 40, 50)
    mainStroke.Thickness = 1
    mainStroke.Parent = self.Main
    
    -- Title Bar
    self.TitleBar = Instance.new("Frame")
    self.TitleBar.Name = "TitleBar"
    self.TitleBar.Size = UDim2.new(1, 0, 0, 42)
    self.TitleBar.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    self.TitleBar.BorderSizePixel = 0
    self.TitleBar.Parent = self.Main
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = self.TitleBar
    
    local titleFix = Instance.new("Frame")
    titleFix.Size = UDim2.new(1, 0, 0, 14)
    titleFix.Position = UDim2.new(0, 0, 1, -14)
    titleFix.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    titleFix.BorderSizePixel = 0
    titleFix.Parent = self.TitleBar
    
    self.TitleLabel = Instance.new("TextLabel")
    self.TitleLabel.Size = UDim2.new(1, -90, 1, 0)
    self.TitleLabel.Position = UDim2.new(0, 14, 0, 0)
    self.TitleLabel.BackgroundTransparency = 1
    self.TitleLabel.Text = "url hub  |  " .. currentGame
    self.TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    self.TitleLabel.Font = Enum.Font.GothamBold
    self.TitleLabel.TextSize = 15
    self.TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    self.TitleLabel.Parent = self.TitleBar
    
    -- Minimize Button
    self.MinBtn = Instance.new("TextButton")
    self.MinBtn.Size = UDim2.new(0, 28, 0, 28)
    self.MinBtn.Position = UDim2.new(1, -68, 0.5, -14)
    self.MinBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    self.MinBtn.Text = "–"
    self.MinBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    self.MinBtn.Font = Enum.Font.GothamBold
    self.MinBtn.TextSize = 18
    self.MinBtn.AutoButtonColor = false
    self.MinBtn.Parent = self.TitleBar
    
    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(0, 6)
    minCorner.Parent = self.MinBtn
    
    -- Close Button
    self.CloseBtn = Instance.new("TextButton")
    self.CloseBtn.Size = UDim2.new(0, 28, 0, 28)
    self.CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
    self.CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    self.CloseBtn.Text = "×"
    self.CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    self.CloseBtn.Font = Enum.Font.GothamBold
    self.CloseBtn.TextSize = 18
    self.CloseBtn.AutoButtonColor = false
    self.CloseBtn.Parent = self.TitleBar
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = self.CloseBtn
    
    -- Tab Container
    self.TabContainer = Instance.new("Frame")
    self.TabContainer.Size = UDim2.new(1, -20, 0, 36)
    self.TabContainer.Position = UDim2.new(0, 10, 0, 50)
    self.TabContainer.BackgroundTransparency = 1
    self.TabContainer.Parent = self.Main
    
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.Parent = self.TabContainer
    
    -- Content
    self.Content = Instance.new("ScrollingFrame")
    self.Content.Name = "Content"
    self.Content.Size = UDim2.new(1, -20, 1, -100)
    self.Content.Position = UDim2.new(0, 10, 0, 92)
    self.Content.BackgroundTransparency = 1
    self.Content.BorderSizePixel = 0
    self.Content.ScrollBarThickness = 3
    self.Content.ScrollBarImageColor3 = Color3.fromRGB(80, 120, 255)
    self.Content.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.Content.Parent = self.Main
    
    local contentLayout = Instance.new("UIListLayout")
    contentLayout.Padding = UDim.new(0, 8)
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Parent = self.Content
    
    self.Tabs = {}
    self.CurrentTab = nil
    self.Minimized = false
    self.OriginalSize = self.Main.Size
    
    -- Dragging
    self:MakeDraggable(self.TitleBar, self.Main)
    self:MakeDraggable(self.Logo, self.Logo)
    
    -- Toggle Logo
    self.Logo.MouseButton1Click:Connect(function()
        self.Main.Visible = not self.Main.Visible
        if self.Main.Visible then
            self.Main.Size = UDim2.new(0, 420, 0, 0)
            TweenService:Create(self.Main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = self.OriginalSize
            }):Play()
        end
    end)
    
    self.CloseBtn.MouseButton1Click:Connect(function()
        self.Main.Visible = false
    end)
    
    self.MinBtn.MouseButton1Click:Connect(function()
        self.Minimized = not self.Minimized
        if self.Minimized then
            TweenService:Create(self.Main, TweenInfo.new(0.2), {Size = UDim2.new(0, 420, 0, 42)}):Play()
            self.Content.Visible = false
            self.TabContainer.Visible = false
        else
            TweenService:Create(self.Main, TweenInfo.new(0.2), {Size = self.OriginalSize}):Play()
            self.Content.Visible = true
            self.TabContainer.Visible = true
        end
    end)
    
    return self
end

function UI:MakeDraggable(handle, target)
    local dragging, dragStart, startPos
    
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

function UI:AddTab(name)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 90, 0, 32)
    tabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    tabBtn.Text = name
    tabBtn.TextColor3 = Color3.fromRGB(180, 180, 190)
    tabBtn.Font = Enum.Font.GothamMedium
    tabBtn.TextSize = 13
    tabBtn.AutoButtonColor = false
    tabBtn.Parent = self.TabContainer
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = tabBtn
    
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 0, 0)
    page.AutomaticSize = Enum.AutomaticSize.Y
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = self.Content
    
    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 8)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page
    
    self.Tabs[name] = {Button = tabBtn, Page = page}
    
    tabBtn.MouseButton1Click:Connect(function()
        self:SwitchTab(name)
    end)
    
    if not self.CurrentTab then
        self:SwitchTab(name)
    end
    
    return page
end

function UI:SwitchTab(name)
    for n, t in pairs(self.Tabs) do
        t.Page.Visible = (n == name)
        t.Button.BackgroundColor3 = (n == name) and Color3.fromRGB(60, 100, 220) or Color3.fromRGB(30, 30, 38)
        t.Button.TextColor3 = (n == name) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 190)
    end
    self.CurrentTab = name
end

function UI:AddSection(parent, title)
    local section = Instance.new("Frame")
    section.Size = UDim2.new(1, 0, 0, 0)
    section.AutomaticSize = Enum.AutomaticSize.Y
    section.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    section.BorderSizePixel = 0
    section.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = section
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 0, 28)
    label.Position = UDim2.new(0, 10, 0, 4)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(140, 160, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = section
    
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -16, 0, 0)
    container.Position = UDim2.new(0, 8, 0, 32)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundTransparency = 1
    container.Parent = section
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = container
    
    local pad = Instance.new("UIPadding")
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = section
    
    return container
end

function UI:AddToggle(parent, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 32)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -55, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 44, 0, 24)
    toggle.Position = UDim2.new(1, -48, 0.5, -12)
    toggle.BackgroundColor3 = default and Color3.fromRGB(60, 130, 255) or Color3.fromRGB(45, 45, 55)
    toggle.Text = ""
    toggle.AutoButtonColor = false
    toggle.Parent = frame
    
    local tCorner = Instance.new("UICorner")
    tCorner.CornerRadius = UDim.new(1, 0)
    tCorner.Parent = toggle
    
    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 18, 0, 18)
    circle.Position = default and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.Parent = toggle
    
    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(1, 0)
    cCorner.Parent = circle
    
    local state = default
    toggle.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(toggle, TweenInfo.new(0.15), {
            BackgroundColor3 = state and Color3.fromRGB(60, 130, 255) or Color3.fromRGB(45, 45, 55)
        }):Play()
        TweenService:Create(circle, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        }):Play()
        if callback then callback(state) end
    end)
    
    return function(v)
        state = v
        toggle.BackgroundColor3 = v and Color3.fromRGB(60, 130, 255) or Color3.fromRGB(45, 45, 55)
        circle.Position = v and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    end
end

function UI:AddSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 48)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 45, 0, 20)
    valueLabel.Position = UDim2.new(1, -45, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Color3.fromRGB(140, 160, 255)
    valueLabel.Font = Enum.Font.GothamMedium
    valueLabel.TextSize = 13
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = frame
    
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, 0, 0, 8)
    barBg.Position = UDim2.new(0, 0, 0, 28)
    barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    barBg.BorderSizePixel = 0
    barBg.Parent = frame
    
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = barBg
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(60, 130, 255)
    fill.BorderSizePixel = 0
    fill.Parent = barBg
    
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill
    
    local sliding = false
    barBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((input.Position.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * rel)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            valueLabel.Text = tostring(val)
            if callback then callback(val) end
        end
    end)
end

function UI:AddButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(40, 50, 90)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(230, 230, 255)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.AutoButtonColor = false
    btn.Parent = parent
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 7)
    corner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(55, 75, 140)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(40, 50, 90)}):Play()
    end)
end

function UI:Notify(title, text, duration)
    duration = duration or 3
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 260, 0, 60)
    notif.Position = UDim2.new(1, -280, 0, 20)
    notif.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    notif.BorderSizePixel = 0
    notif.Parent = self.ScreenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = notif
    
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(60, 120, 255)
    stroke.Thickness = 1
    stroke.Parent = notif
    
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -16, 0, 22)
    t.Position = UDim2.new(0, 10, 0, 6)
    t.BackgroundTransparency = 1
    t.Text = title
    t.TextColor3 = Color3.fromRGB(100, 150, 255)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 13
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = notif
    
    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -16, 0, 24)
    d.Position = UDim2.new(0, 10, 0, 28)
    d.BackgroundTransparency = 1
    d.Text = text
    d.TextColor3 = Color3.fromRGB(200, 200, 210)
    d.Font = Enum.Font.Gotham
    d.TextSize = 12
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.Parent = notif
    
    TweenService:Create(notif, TweenInfo.new(0.3), {Position = UDim2.new(1, -280, 0, 20)}):Play()
    task.delay(duration, function()
        TweenService:Create(notif, TweenInfo.new(0.3), {Position = UDim2.new(1, 20, 0, 20)}):Play()
        task.wait(0.35)
        notif:Destroy()
    end)
end

-- ============================================================
-- CORE FEATURES
-- ============================================================
local function getChar()
    return LocalPlayer.Character
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- Speed / Jump
local function applyMovement()
    local hum = getHum()
    if hum then
        hum.WalkSpeed = Settings.WalkSpeed
        hum.JumpPower = Settings.JumpPower
        if hum.UseJumpPower == false then
            hum.JumpHeight = Settings.JumpPower / 3.5
        end
    end
end

-- Noclip
local noclipConn
local function setNoclip(state)
    Settings.Noclip = state
    if noclipConn then noclipConn:Disconnect() end
    if state then
        noclipConn = RunService.Stepped:Connect(function()
            local char = getChar()
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end

-- Fly
local function setFly(state)
    Settings.Fly = state
    local root = getRoot()
    local hum = getHum()
    if not root or not hum then return end
    
    if state then
        Flying = true
        FlyBodyVelocity = Instance.new("BodyVelocity")
        FlyBodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        FlyBodyVelocity.Velocity = Vector3.zero
        FlyBodyVelocity.Parent = root
        
        FlyBodyGyro = Instance.new("BodyGyro")
        FlyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        FlyBodyGyro.P = 9e4
        FlyBodyGyro.Parent = root
        
        hum.PlatformStand = true
        
        Connections.Fly = RunService.RenderStepped:Connect(function()
            if not Flying or not root or not root.Parent then return end
            local camCF = Camera.CFrame
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + camCF.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - camCF.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - camCF.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + camCF.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
            
            if dir.Magnitude > 0 then
                FlyBodyVelocity.Velocity = dir.Unit * Settings.FlySpeed
            else
                FlyBodyVelocity.Velocity = Vector3.zero
            end
            FlyBodyGyro.CFrame = camCF
        end)
    else
        Flying = false
        if Connections.Fly then Connections.Fly:Disconnect() end
        if FlyBodyVelocity then FlyBodyVelocity:Destroy() end
        if FlyBodyGyro then FlyBodyGyro:Destroy() end
        if hum then hum.PlatformStand = false end
    end
end

-- Infinite Jump
local function setInfJump(state)
    Settings.InfiniteJump = state
    if Connections.InfJump then Connections.InfJump:Disconnect() end
    if state then
        Connections.InfJump = UserInputService.JumpRequest:Connect(function()
            local hum = getHum()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

-- Fullbright
local function setFullbright(state)
    Settings.Fullbright = state
    if state then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    else
        Lighting.Brightness = 1
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1000
        Lighting.GlobalShadows = true
    end
end

-- ESP
local function clearESP()
    for _, v in pairs(ESPObjects) do
        if typeof(v) == "Instance" then
            v:Destroy()
        end
    end
    ESPObjects = {}
end

local function createESP(obj, color, text)
    if not obj or not obj:IsA("Model") and not obj:IsA("BasePart") then return end
    local part = obj:IsA("Model") and (obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head") or obj.PrimaryPart) or obj
    if not part then return end
    
    local bill = Instance.new("BillboardGui")
    bill.Name = "urlESP"
    bill.AlwaysOnTop = true
    bill.Size = UDim2.new(0, 100, 0, 40)
    bill.StudsOffset = Vector3.new(0, 3, 0)
    bill.Adornee = part
    bill.Parent = part
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text or obj.Name
    label.TextColor3 = color or Color3.fromRGB(255, 80, 80)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 12
    label.TextStrokeTransparency = 0.5
    label.Parent = bill
    
    local hl = Instance.new("Highlight")
    hl.FillColor = color or Color3.fromRGB(255, 50, 50)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.6
    hl.OutlineTransparency = 0.3
    hl.Adornee = obj:IsA("Model") and obj or part
    hl.Parent = obj:IsA("Model") and obj or part
    
    table.insert(ESPObjects, bill)
    table.insert(ESPObjects, hl)
end

-- ============================================================
-- EVADE FEATURES
-- ============================================================
local function evade_AutoRevive(state)
    Settings.AutoRevive = state
    if Connections.AutoRevive then Connections.AutoRevive:Disconnect() end
    if state then
        Connections.AutoRevive = RunService.Heartbeat:Connect(function()
            local char = getChar()
            local hum = getHum()
            if not char or not hum then return end
            
            -- Common downed check patterns in Evade
            if hum.Health <= 0 or char:FindFirstChild("Downed") or char:GetAttribute("Downed") or (hum:GetState() == Enum.HumanoidStateType.Dead) then
                -- Try common revive remotes / methods
                pcall(function()
                    local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage
                    for _, r in ipairs(remotes:GetDescendants()) do
                        if r:IsA("RemoteEvent") and (string.find(string.lower(r.Name), "revive") or string.find(string.lower(r.Name), "respawn")) then
                            r:FireServer()
                        end
                    end
                end)
                -- Fallback: force respawn
                pcall(function()
                    LocalPlayer:LoadCharacter()
                end)
            end
        end)
    end
end

local function evade_AutoCarry(state)
    Settings.AutoCarry = state
    if Connections.AutoCarry then Connections.AutoCarry:Disconnect() end
    if state then
        Connections.AutoCarry = RunService.Heartbeat:Connect(function()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                    if hum and (hum.Health <= 0 or plr.Character:FindFirstChild("Downed") or plr.Character:GetAttribute("Downed")) then
                        pcall(function()
                            local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage
                            for _, r in ipairs(remotes:GetDescendants()) do
                                if r:IsA("RemoteEvent") and string.find(string.lower(r.Name), "carry") then
                                    r:FireServer(plr)
                                end
                            end
                        end)
                    end
                end
            end
        end)
    end
end

local function evade_AvoidNextbots(state)
    Settings.AvoidNextbots = state
    if Connections.Avoid then Connections.Avoid:Disconnect() end
    if state then
        Connections.Avoid = RunService.Heartbeat:Connect(function()
            local root = getRoot()
            if not root then return end
            
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and (string.find(string.lower(obj.Name), "nextbot") or obj:FindFirstChild("Nextbot") or obj:GetAttribute("IsNextbot")) then
                    local nRoot = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
                    if nRoot then
                        local dist = (root.Position - nRoot.Position).Magnitude
                        if dist < 25 then
                            local dir = (root.Position - nRoot.Position).Unit
                            root.CFrame = root.CFrame + dir * 15
                        end
                    end
                end
            end
        end)
    end
end

local function evade_Bhop(state)
    Settings.Bhop = state
    if Connections.Bhop then Connections.Bhop:Disconnect() end
    if state then
        Connections.Bhop = RunService.Heartbeat:Connect(function()
            local hum = getHum()
            local root = getRoot()
            if hum and root and hum.FloorMaterial ~= Enum.Material.Air then
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    hum.Jump = true
                    local vel = root.AssemblyLinearVelocity
                    root.AssemblyLinearVelocity = Vector3.new(vel.X * 1.05, vel.Y, vel.Z * 1.05)
                end
            end
        end)
    end
end

local function evade_ESP(state)
    Settings.ESP = state
    clearESP()
    if Connections.ESP then Connections.ESP:Disconnect() end
    if state then
        local function update()
            clearESP()
            -- Players
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local color = Color3.fromRGB(80, 200, 255)
                    if plr.Character:FindFirstChild("Downed") or plr.Character:GetAttribute("Downed") then
                        color = Color3.fromRGB(255, 80, 80)
                    end
                    createESP(plr.Character, color, plr.Name)
                end
            end
            -- Nextbots / monsters
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") then
                    local name = string.lower(obj.Name)
                    if string.find(name, "nextbot") or string.find(name, "monster") or string.find(name, "bot") or obj:GetAttribute("IsNextbot") then
                        createESP(obj, Color3.fromRGB(255, 50, 50), obj.Name)
                    end
                end
            end
        end
        update()
        Connections.ESP = RunService.Heartbeat:Connect(function()
            if tick() % 1 < 0.03 then update() end
        end)
    end
end

local function evade_NoCamShake(state)
    Settings.NoCameraShake = state
    if state then
        pcall(function()
            local cam = Workspace.CurrentCamera
            -- Disable common shake scripts
            for _, v in ipairs(LocalPlayer.PlayerScripts:GetDescendants()) do
                if string.find(string.lower(v.Name), "shake") or string.find(string.lower(v.Name), "camera") then
                    if v:IsA("LocalScript") then
                        v.Disabled = true
                    end
                end
            end
        end)
    end
end

local function evade_RemoveDarkness(state)
    Settings.RemoveDarkness = state
    if state then
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(150, 150, 150)
        Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
        Lighting.FogEnd = 99999
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") then
                v.Enabled = false
            end
        end
    end
end

-- ============================================================
-- FUNKY FRIDAY AUTO PLAY
-- ============================================================
local function funky_AutoPlay(state)
    Settings.AutoPlay = state
    if Connections.AutoPlay then Connections.AutoPlay:Disconnect() end
    if not state then return end
    
    Connections.AutoPlay = RunService.RenderStepped:Connect(function()
        -- Common Funky Friday note detection patterns
        pcall(function()
            local stages = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Stages")
            local notesFolder = Workspace:FindFirstChild("Notes") 
                or (stages and stages:FindFirstChild("Notes"))
                or ReplicatedStorage:FindFirstChild("Notes")
            
            -- Fallback: scan for note-like objects near receptors
            local receptorY = 0
            local arrows = {"Left", "Down", "Up", "Right"}
            local keys = {
                Left = Enum.KeyCode.A,
                Down = Enum.KeyCode.S,
                Up = Enum.KeyCode.W,
                Right = Enum.KeyCode.D
            }
            
            -- Try to find player side receptors / notes
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Frame") or obj:IsA("ImageLabel") or obj:IsA("Part") then
                    local n = string.lower(obj.Name)
                    if string.find(n, "note") or string.find(n, "arrow") then
                        -- Simplified hit simulation when near hit zone
                        local absY = obj.AbsolutePosition and obj.AbsolutePosition.Y or (obj.Position and obj.Position.Y)
                        if absY and absY > 200 and absY < 400 then -- rough hit zone
                            local dir = "Left"
                            if string.find(n, "down") then dir = "Down"
                            elseif string.find(n, "up") then dir = "Up"
                            elseif string.find(n, "right") then dir = "Right" end
                            
                            if Settings.Humanizer and math.random(1, 100) > Settings.AutoPlayAccuracy then
                                -- miss intentionally
                            else
                                pcall(function()
                                    VirtualInputManager:SendKeyEvent(true, keys[dir], false, game)
                                    task.wait(0.02)
                                    VirtualInputManager:SendKeyEvent(false, keys[dir], false, game)
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end)
end

-- ============================================================
-- STEAL AN EGG FEATURES
-- ============================================================
local function sae_AutoSteal(state)
    Settings.AutoSteal = state
    if Connections.AutoSteal then Connections.AutoSteal:Disconnect() end
    if state then
        Connections.AutoSteal = RunService.Heartbeat:Connect(function()
            local root = getRoot()
            if not root then return end
            
            -- Find eggs
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    local n = string.lower(obj.Name)
                    if string.find(n, "egg") and not string.find(n, "hatched") then
                        local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or obj
                        if part then
                            local dist = (root.Position - part.Position).Magnitude
                            if dist < 20 then
                                -- Try interact / steal
                                pcall(function()
                                    local prompt = part:FindFirstChildOfClass("ProximityPrompt") or obj:FindFirstChildOfClass("ProximityPrompt")
                                    if prompt then
                                        fireproximityprompt(prompt)
                                    end
                                end)
                                pcall(function()
                                    local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage
                                    for _, r in ipairs(remotes:GetDescendants()) do
                                        if r:IsA("RemoteEvent") and (string.find(string.lower(r.Name), "steal") or string.find(string.lower(r.Name), "pickup") or string.find(string.lower(r.Name), "egg")) then
                                            r:FireServer(obj)
                                        end
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end

local function sae_EggESP(state)
    Settings.EggESP = state
    clearESP()
    if Connections.EggESP then Connections.EggESP:Disconnect() end
    if state then
        local function update()
            clearESP()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    local n = string.lower(obj.Name)
                    if string.find(n, "egg") then
                        createESP(obj, Color3.fromRGB(255, 200, 50), "EGG")
                    end
                end
            end
        end
        update()
        Connections.EggESP = RunService.Heartbeat:Connect(function()
            if tick() % 1.5 < 0.03 then update() end
        end)
    end
end

local function sae_AutoHatch(state)
    Settings.AutoHatch = state
    if Connections.AutoHatch then Connections.AutoHatch:Disconnect() end
    if state then
        Connections.AutoHatch = RunService.Heartbeat:Connect(function()
            pcall(function()
                local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage
                for _, r in ipairs(remotes:GetDescendants()) do
                    if r:IsA("RemoteEvent") and string.find(string.lower(r.Name), "hatch") then
                        r:FireServer()
                    end
                end
            end)
        end)
    end
end

-- ============================================================
-- BUILD UI
-- ============================================================
local hub = UI.new()
hub:Notify("url hub", "Loaded for " .. currentGame, 4)

-- Universal Tab always present
local universalPage = hub:AddTab("Player")
local moveSec = hub:AddSection(universalPage, "Movement")
hub:AddSlider(moveSec, "WalkSpeed", 16, 200, 16, function(v)
    Settings.WalkSpeed = v
    applyMovement()
end)
hub:AddSlider(moveSec, "JumpPower", 50, 200, 50, function(v)
    Settings.JumpPower = v
    applyMovement()
end)
hub:AddSlider(moveSec, "Fly Speed", 20, 150, 50, function(v)
    Settings.FlySpeed = v
end)
hub:AddToggle(moveSec, "Fly", false, setFly)
hub:AddToggle(moveSec, "Noclip", false, setNoclip)
hub:AddToggle(moveSec, "Infinite Jump", false, setInfJump)

local visSec = hub:AddSection(universalPage, "Visuals")
hub:AddToggle(visSec, "Fullbright", false, setFullbright)
hub:AddToggle(visSec, "ESP (Players)", false, function(s)
    Settings.ESP = s
    if currentGame == "Evade" then
        evade_ESP(s)
    else
        clearESP()
        if s then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    createESP(plr.Character, Color3.fromRGB(80, 200, 255), plr.Name)
                end
            end
        end
    end
end)

local utilSec = hub:AddSection(universalPage, "Utility")
hub:AddButton(utilSec, "Rejoin", function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
hub:AddButton(utilSec, "Server Hop", function()
    pcall(function()
        local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        for _, s in ipairs(servers.data) do
            if s.playing < s.maxPlayers and s.id ~= game.JobId then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id)
                break
            end
        end
    end)
end)

-- Game specific tabs
if currentGame == "Evade" then
    local evadePage = hub:AddTab("Evade")
    
    local farmSec = hub:AddSection(evadePage, "Auto Farm / Survival")
    hub:AddToggle(farmSec, "Auto Revive", false, evade_AutoRevive)
    hub:AddToggle(farmSec, "Auto Carry Downed", false, evade_AutoCarry)
    hub:AddToggle(farmSec, "Avoid Nextbots", false, evade_AvoidNextbots)
    hub:AddToggle(farmSec, "Auto Farm (Stay Alive)", false, function(s)
        Settings.AutoFarm = s
        if s then
            evade_AutoRevive(true)
            evade_AvoidNextbots(true)
        end
    end)
    
    local moveSec2 = hub:AddSection(evadePage, "Movement OP")
    hub:AddToggle(moveSec2, "Bunny Hop", false, evade_Bhop)
    hub:AddToggle(moveSec2, "Speed Boost (x2)", false, function(s)
        Settings.SpeedBoost = s
        Settings.WalkSpeed = s and 80 or 16
        applyMovement()
    end)
    
    local espSec = hub:AddSection(evadePage, "ESP & Visuals")
    hub:AddToggle(espSec, "Nextbot + Player ESP", false, evade_ESP)
    hub:AddToggle(espSec, "No Camera Shake", false, evade_NoCamShake)
    hub:AddToggle(espSec, "Remove Darkness", false, evade_RemoveDarkness)
    
    local miscSec = hub:AddSection(evadePage, "Misc")
    hub:AddButton(miscSec, "Force Respawn", function()
        pcall(function() LocalPlayer:LoadCharacter() end)
    end)
    hub:AddButton(miscSec, "Unlock Camera Zoom", function()
        LocalPlayer.CameraMaxZoomDistance = 999
        LocalPlayer.CameraMinZoomDistance = 0.5
    end)

elseif currentGame == "Funky Friday" then
    local ffPage = hub:AddTab("Funky Friday")
    
    local apSec = hub:AddSection(ffPage, "Auto Play")
    hub:AddToggle(apSec, "Auto Play", false, funky_AutoPlay)
    hub:AddToggle(apSec, "Humanizer (Miss sometimes)", false, function(s)
        Settings.Humanizer = s
    end)
    hub:AddSlider(apSec, "Accuracy %", 50, 100, 100, function(v)
        Settings.AutoPlayAccuracy = v
    end)
    
    hub:AddButton(apSec, "Set Side: Left", function()
        Settings.Side = "Left"
        hub:Notify("Funky Friday", "Side set to Left")
    end)
    hub:AddButton(apSec, "Set Side: Right", function()
        Settings.Side = "Right"
        hub:Notify("Funky Friday", "Side set to Right")
    end)

elseif currentGame == "Steal an Egg" then
    local saePage = hub:AddTab("Steal Egg")
    
    local stealSec = hub:AddSection(saePage, "Stealing")
    hub:AddToggle(stealSec, "Auto Steal", false, sae_AutoSteal)
    hub:AddToggle(stealSec, "Instant / Fast Steal", false, function(s)
        Settings.InstantSteal = s
        if s then
            Settings.WalkSpeed = 120
            applyMovement()
        end
    end)
    hub:AddToggle(stealSec, "Auto Return to Base", false, function(s)
        Settings.AutoReturn = s
    end)
    
    local hatchSec = hub:AddSection(saePage, "Hatching & Farm")
    hub:AddToggle(hatchSec, "Auto Hatch", false, sae_AutoHatch)
    hub:AddToggle(hatchSec, "Egg ESP", false, sae_EggESP)
    hub:AddToggle(hatchSec, "Speed Farm (Treadmill)", false, function(s)
        Settings.SpeedFarm = s
        Settings.WalkSpeed = s and 100 or 16
        applyMovement()
    end)
end

-- Character added handler
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    applyMovement()
    if Settings.Fly then setFly(true) end
    if Settings.Noclip then setNoclip(true) end
    if Settings.InfiniteJump then setInfJump(true) end
end)

-- Anti AFK
pcall(function()
    local vu = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

print("[url hub] Loaded successfully | Game: " .. currentGame)
hub:Notify("url hub", "Ready. Click the logo to open menu.", 5)
