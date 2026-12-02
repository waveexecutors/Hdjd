-- url hub | Keyless Cross-Device Script Hub (Evade / Funky Friday / Steal an Egg)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Clean up previous instance if re-executed
pcall(function()
    if CoreGui:FindFirstChild("UrlHub_Gui") then
        CoreGui:FindFirstChild("UrlHub_Gui"):Destroy()
    elseif LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("UrlHub_Gui") then
        LocalPlayer.PlayerGui:FindFirstChild("UrlHub_Gui"):Destroy()
    end
end)

local function getParentGui()
    if gethui then
        return gethui()
    end
    local ok, res = pcall(function()
        return CoreGui
    end)
    if ok and res then
        return res
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function round(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = inst
    return c
end

local function stroke(inst, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(36, 36, 36)
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

-- Universal Draggable Helper (supports Mouse + Touch on Mobile & PC)
local function makeDraggable(dragHandle, targetFrame)
    local dragging = false
    local dragInput = nil
    local dragStart = Vector2.zero
    local startPos = targetFrame.Position

    local function update(input)
        local delta = input.Position - dragStart
        targetFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            dragInput = input

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            update(input)
        end
    end)
end

-- Shared Character & Movement State
local SharedState = {
    Connections = {},
    CleanupCallbacks = {},
    WalkSpeedEnabled = false,
    WalkSpeedValue = 48,
    CFrameSpeedEnabled = false,
    CFrameSpeedValue = 36,
    AutoBhopEnabled = false,
    JumpPowerEnabled = false,
    JumpPowerValue = 85,
    NoclipEnabled = false,
    AntiAfkEnabled = false,
    FullbrightEnabled = false,
    SavedLighting = {
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness,
        GlobalShadows = Lighting.GlobalShadows,
        FogEnd = Lighting.FogEnd
    }
}

local function trackConn(conn)
    table.insert(SharedState.Connections, conn)
    return conn
end

local function trackCleanup(fn)
    table.insert(SharedState.CleanupCallbacks, fn)
end

local function getCharacter()
    return LocalPlayer.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local char = getCharacter()
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
end

-- Anti-AFK Loop
trackConn(LocalPlayer.Idled:Connect(function()
    if SharedState.AntiAfkEnabled then
        local vu = game:GetService("VirtualUser")
        pcall(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.zero)
        end)
    end
end))

-- Universal Movement & World Loop
trackConn(RunService.RenderStepped:Connect(function()
    local hum = getHumanoid()
    local char = getCharacter()
    if hum then
        if SharedState.WalkSpeedEnabled then
            hum.WalkSpeed = SharedState.WalkSpeedValue
        end
        if SharedState.JumpPowerEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = SharedState.JumpPowerValue
        end
    end
    if SharedState.NoclipEnabled and char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
    if SharedState.FullbrightEnabled then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e6
    end
end))

-- CFrame WalkSpeed Changer & Auto-Bhop Loop
trackConn(RunService.Heartbeat:Connect(function(dt)
    local hum = getHumanoid()
    local root = getRoot()
    if not hum or not root then return end

    local moveDir = hum.MoveDirection
    if moveDir.Magnitude > 0.05 then
        local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if flatDir.Magnitude > 0.001 then
            flatDir = flatDir.Unit
        end

        if SharedState.CFrameSpeedEnabled then
            local extraDist = SharedState.CFrameSpeedValue * dt
            root.CFrame = root.CFrame + (flatDir * extraDist)
        end

        if SharedState.AutoBhopEnabled then
            local state = hum:GetState()
            local grounded = (hum.FloorMaterial ~= Enum.Material.Air)
                or (state == Enum.HumanoidStateType.Running)
                or (state == Enum.HumanoidStateType.RunningNoPhysics)
                or (state == Enum.HumanoidStateType.Landed)
            if grounded then
                hum.Jump = true
            end
        end
    end
end))

-- Game Detection
local function detectGame()
    local placeId = game.PlaceId
    local okName, gameName = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(placeId).Name
    end)
    local nameLower = okName and string.lower(gameName) or string.lower(game.Name or "")

    local evadeIds = { [9872472334] = true, [10660791703] = true, [10324347967] = true }
    if evadeIds[placeId] or string.find(nameLower, "evade", 1, true) then
        return "Evade", gameName or "Evade"
    end

    if placeId == 6447798030 or string.find(nameLower, "funky friday", 1, true) then
        return "Funky Friday", gameName or "Funky Friday"
    end

    if string.find(nameLower, "steal an egg", 1, true) or string.find(nameLower, "steal egg", 1, true) then
        return "Steal an Egg", gameName or "Steal an Egg"
    end

    if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players") then
        return "Evade", "Evade"
    end
    if LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Window") then
        return "Funky Friday", "Funky Friday"
    end

    return "Unknown", gameName or ("Place " .. tostring(placeId))
end

local detectedKey, detectedTitle = detectGame()

-- Build GUI (Logo Button "url hub" + Main Draggable & Minimizable Window)
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UrlHub_Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = getParentGui()

local LogoButton = Instance.new("TextButton")
LogoButton.Name = "UrlHubLogo"
LogoButton.Size = UDim2.new(0, 116, 0, 38)
LogoButton.Position = UDim2.new(0, 18, 0.25, 0)
LogoButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
LogoButton.Text = "url hub"
LogoButton.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoButton.Font = Enum.Font.GothamBold
LogoButton.TextSize = 15
LogoButton.AutoButtonColor = false
LogoButton.Parent = ScreenGui
round(LogoButton, 10)
stroke(LogoButton, Color3.fromRGB(70, 70, 70), 1.5)
makeDraggable(LogoButton, LogoButton)

local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.new(0, 440, 0, 340)
MainWindow.Position = UDim2.new(0.5, -220, 0.5, -170)
MainWindow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MainWindow.BorderSizePixel = 0
MainWindow.Visible = true
MainWindow.Parent = ScreenGui
round(MainWindow, 14)
stroke(MainWindow, Color3.fromRGB(45, 45, 45), 1.5)

local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
if viewport.X < 500 or viewport.Y < 420 then
    local w = math.clamp(viewport.X - 32, 270, 420)
    local h = math.clamp(viewport.Y - 48, 230, 320)
    MainWindow.Size = UDim2.new(0, w, 0, h)
    MainWindow.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
end

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainWindow
round(TopBar, 14)
makeDraggable(TopBar, MainWindow)

local HubTitle = Instance.new("TextLabel")
HubTitle.Size = UDim2.new(1, -110, 1, 0)
HubTitle.Position = UDim2.new(0, 14, 0, 0)
HubTitle.BackgroundTransparency = 1
HubTitle.Text = "url hub  •  " .. detectedKey
HubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HubTitle.Font = Enum.Font.GothamBold
HubTitle.TextSize = 14
HubTitle.TextXAlignment = Enum.TextXAlignment.Left
HubTitle.TextTruncate = Enum.TextTruncate.AtEnd
HubTitle.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Name = "MinimizeBtn"
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -68, 0.5, -14)
MinBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = TopBar
round(MinBtn, 7)
stroke(MinBtn, Color3.fromRGB(48, 48, 48), 1)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
CloseBtn.Text = "x"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = TopBar
round(CloseBtn, 7)
stroke(CloseBtn, Color3.fromRGB(48, 48, 48), 1)

local BodyFrame = Instance.new("Frame")
BodyFrame.Name = "Body"
BodyFrame.Size = UDim2.new(1, -20, 1, -54)
BodyFrame.Position = UDim2.new(0, 10, 0, 48)
BodyFrame.BackgroundTransparency = 1
BodyFrame.Parent = MainWindow

local StatusBar = Instance.new("TextLabel")
StatusBar.Size = UDim2.new(1, 0, 0, 20)
StatusBar.BackgroundTransparency = 1
StatusBar.Text = "Detected: " .. detectedTitle .. " | Tap 'url hub' to toggle"
StatusBar.TextColor3 = Color3.fromRGB(150, 150, 150)
StatusBar.Font = Enum.Font.Gotham
StatusBar.TextSize = 11
StatusBar.TextXAlignment = Enum.TextXAlignment.Left
StatusBar.TextTruncate = Enum.TextTruncate.AtEnd
StatusBar.Parent = BodyFrame

local ListScroll = Instance.new("ScrollingFrame")
ListScroll.Size = UDim2.new(1, 0, 1, -26)
ListScroll.Position = UDim2.new(0, 0, 0, 24)
ListScroll.BackgroundTransparency = 1
ListScroll.ScrollBarThickness = 4
ListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ListScroll.Parent = BodyFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 7)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = ListScroll

Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ListScroll.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 10)
end)

local isMinimized = false
local fullSize = MainWindow.Size

MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        BodyFrame.Visible = false
        MinBtn.Text = "+"
        TweenService:Create(MainWindow, TweenInfo.new(0.16), { Size = UDim2.new(fullSize.X.Scale, fullSize.X.Offset, 0, 44) }):Play()
    else
        MinBtn.Text = "-"
        TweenService:Create(MainWindow, TweenInfo.new(0.16), { Size = fullSize }):Play()
        task.delay(0.12, function()
            if not isMinimized then
                BodyFrame.Visible = true
            end
        end)
    end
end)

local logoMoved = false
LogoButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
        logoMoved = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch) and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        logoMoved = true
    end
end)
LogoButton.MouseButton1Click:Connect(function()
    if logoMoved then return end
    MainWindow.Visible = not MainWindow.Visible
end)

CloseBtn.MouseButton1Click:Connect(function()
    SharedState.WalkSpeedEnabled = false
    SharedState.CFrameSpeedEnabled = false
    SharedState.AutoBhopEnabled = false
    SharedState.JumpPowerEnabled = false
    SharedState.NoclipEnabled = false
    SharedState.AntiAfkEnabled = false
    SharedState.FullbrightEnabled = false
    for _, c in ipairs(SharedState.Connections) do
        pcall(function() c:Disconnect() end)
    end
    for _, fn in ipairs(SharedState.CleanupCallbacks) do
        pcall(fn)
    end
    ScreenGui:Destroy()
end)

local orderCounter = 0
local function nextOrder()
    orderCounter += 1
    return orderCounter
end

local function addSection(text)
    local lbl = Instance.new("TextLabel")
    lbl.LayoutOrder = nextOrder()
    lbl.Size = UDim2.new(1, -6, 0, 22)
    lbl.BackgroundTransparency = 1
    lbl.Text = string.upper(text)
    lbl.TextColor3 = Color3.fromRGB(130, 130, 130)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = ListScroll
end

local function addToggle(labelText, defaultState, callback)
    local state = defaultState or false
    local row = Instance.new("TextButton")
    row.LayoutOrder = nextOrder()
    row.Size = UDim2.new(1, -6, 0, 36)
    row.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = ListScroll
    round(row, 8)
    stroke(row, Color3.fromRGB(34, 34, 34), 1)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -76, 1, 0)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = labelText
    title.TextColor3 = Color3.fromRGB(240, 240, 240)
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Parent = row

    local badge = Instance.new("TextLabel")
    badge.Size = UDim2.new(0, 52, 0, 22)
    badge.Position = UDim2.new(1, -62, 0.5, -11)
    badge.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(28, 28, 28)
    badge.Text = state and "ON" or "OFF"
    badge.TextColor3 = state and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(170, 170, 170)
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 11
    badge.Parent = row
    round(badge, 6)

    local function refresh()
        badge.Text = state and "ON" or "OFF"
        badge.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(28, 28, 28)
        badge.TextColor3 = state and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(170, 170, 170)
    end

    if defaultState then
        pcall(callback, true)
    end

    row.MouseButton1Click:Connect(function()
        state = not state
        refresh()
        pcall(callback, state)
    end)
end

local function addAction(labelText, btnText, callback)
    local row = Instance.new("Frame")
    row.LayoutOrder = nextOrder()
    row.Size = UDim2.new(1, -6, 0, 36)
    row.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    row.BorderSizePixel = 0
    row.Parent = ListScroll
    round(row, 8)
    stroke(row, Color3.fromRGB(34, 34, 34), 1)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -104, 1, 0)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = labelText
    title.TextColor3 = Color3.fromRGB(240, 240, 240)
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 84, 0, 24)
    btn.Position = UDim2.new(1, -94, 0.5, -12)
    btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = btnText or "RUN"
    btn.TextColor3 = Color3.fromRGB(0, 0, 0)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = row
    round(btn, 6)

    btn.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
end

local function addCycle(labelText, options, defaultIdx, callback)
    local idx = defaultIdx or 1
    local row = Instance.new("TextButton")
    row.LayoutOrder = nextOrder()
    row.Size = UDim2.new(1, -6, 0, 36)
    row.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = ListScroll
    round(row, 8)
    stroke(row, Color3.fromRGB(34, 34, 34), 1)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.58, -12, 1, 0)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = labelText
    title.TextColor3 = Color3.fromRGB(240, 240, 240)
    title.Font = Enum.Font.GothamSemibold
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.4, -10, 0, 22)
    valLbl.Position = UDim2.new(0.6, 0, 0.5, -11)
    valLbl.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    valLbl.Text = tostring(options[idx])
    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 11
    valLbl.Parent = row
    round(valLbl, 6)

    pcall(callback, options[idx], idx)

    row.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        valLbl.Text = tostring(options[idx])
        pcall(callback, options[idx], idx)
    end)
end

local function loadUniversalCore()
    addSection("Universal Movement & System")
    addToggle("CFrame Speed", false, function(v)
        SharedState.CFrameSpeedEnabled = v
    end)
    addCycle("CFrame Speed Val", { 18, 36, 60, 95 }, 2, function(val)
        SharedState.CFrameSpeedValue = val
    end)
    addToggle("Auto-Bhop", false, function(v)
        SharedState.AutoBhopEnabled = v
    end)
    addToggle("Speed Boost", false, function(v)
        SharedState.WalkSpeedEnabled = v
        if not v then
            local h = getHumanoid()
            if h then h.WalkSpeed = 16 end
        end
    end)
    addCycle("Speed Value", { 28, 48, 72, 110 }, 2, function(val)
        SharedState.WalkSpeedValue = val
    end)
    addToggle("High Jump", false, function(v)
        SharedState.JumpPowerEnabled = v
        if not v then
            local h = getHumanoid()
            if h then h.JumpPower = 50 end
        end
    end)
    addCycle("Jump Value", { 70, 85, 120, 160 }, 2, function(val)
        SharedState.JumpPowerValue = val
    end)
    addToggle("Noclip", false, function(v)
        SharedState.NoclipEnabled = v
    end)
    addToggle("Fullbright + No Fog", false, function(v)
        SharedState.FullbrightEnabled = v
        if not v then
            Lighting.Ambient = SharedState.SavedLighting.Ambient
            Lighting.OutdoorAmbient = SharedState.SavedLighting.OutdoorAmbient
            Lighting.Brightness = SharedState.SavedLighting.Brightness
            Lighting.GlobalShadows = SharedState.SavedLighting.GlobalShadows
            Lighting.FogEnd = SharedState.SavedLighting.FogEnd
        end
    end)
    addToggle("Anti-AFK", true, function(v)
        SharedState.AntiAfkEnabled = v
    end)
end

-- ============================================================================
-- 1. EVADE (OP SUITE)
-- ============================================================================
local function loadEvadeHub()
    addSection("Evade — OP Movement & Tech")

    local autoEDash = false
    local infSlide = false
    local autoRevive = false
    local nextbotEsp = false
    local playerEsp = false
    local autoSafeSpot = false

    addToggle("OP Auto-Bhop + CFrame Rush", false, function(v)
        SharedState.AutoBhopEnabled = v
        SharedState.CFrameSpeedEnabled = v
    end)

    local espFolder = Instance.new("Folder")
    espFolder.Name = "UrlHub_EvadeESP"
    espFolder.Parent = ScreenGui
    trackCleanup(function() espFolder:Destroy() end)

    local function clearEsp()
        for _, child in ipairs(espFolder:GetChildren()) do
            child:Destroy()
        end
    end

    local function createTag(adornee, labelText, color)
        if not adornee or not adornee:IsA("BasePart") then return end
        local hl = Instance.new("Highlight")
        hl.Adornee = adornee.Parent
        hl.FillColor = color
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.45
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = espFolder

        local bg = Instance.new("BillboardGui")
        bg.Adornee = adornee
        bg.Size = UDim2.new(0, 110, 0, 22)
        bg.StudsOffset = Vector3.new(0, 3, 0)
        bg.AlwaysOnTop = true
        bg.Parent = espFolder

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Text = labelText
        txt.TextColor3 = color
        txt.TextStrokeTransparency = 0.2
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 11
        txt.Parent = bg
    end

    local function getNextbots()
        local list = {}
        local gameFolder = workspace:FindFirstChild("Game")
        local enemies = gameFolder and (gameFolder:FindFirstChild("Enemies") or gameFolder:FindFirstChild("AI") or gameFolder:FindFirstChild("Bots"))
        if enemies then
            for _, obj in ipairs(enemies:GetChildren()) do
                local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                if part then table.insert(list, { model = obj, part = part }) end
            end
        end
        if #list == 0 then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and (string.find(string.lower(obj.Name), "nextbot") or obj:GetAttribute("Nextbot")) then
                    local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
                    if part then table.insert(list, { model = obj, part = part }) end
                end
            end
        end
        return list
    end

    addToggle("OP Auto E-Dash / Momentum Boost", false, function(v)
        autoEDash = v
    end)

    addToggle("Infinite Slide / Slope Carry", false, function(v)
        infSlide = v
    end)

    addToggle("Auto Evade Nearby Nextbot", false, function(v)
        autoSafeSpot = v
    end)

    addAction("Emergency TP to Safe High Ground", "TP SAFE", function()
        local root = getRoot()
        if not root then return end
        local bestPos = root.Position + Vector3.new(0, 65, 0)
        local gameFolder = workspace:FindFirstChild("Game")
        local map = gameFolder and gameFolder:FindFirstChild("Map")
        if map then
            local highestY = -math.huge
            for _, p in ipairs(map:GetDescendants()) do
                if p:IsA("BasePart") and p.Size.X > 12 and p.Size.Z > 12 and p.Position.Y > highestY and p.Position.Y < 500 then
                    highestY = p.Position.Y
                    bestPos = p.Position + Vector3.new(0, p.Size.Y * 0.5 + 4, 0)
                end
            end
        end
        root.CFrame = CFrame.new(bestPos)
    end)

    addAction("TP to Nearest Downed Teammate", "REVIVE TP", function()
        local root = getRoot()
        if not root then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = plr.Character:FindFirstChild("HumanoidRootPart")
                local down = plr:GetAttribute("Downed") or plr.Character:GetAttribute("Downed")
                if r and down then
                    root.CFrame = r.CFrame + Vector3.new(0, 2, 0)
                    break
                end
            end
        end
    end)

    addToggle("Auto Revive (Proximity Prompt)", false, function(v)
        autoRevive = v
    end)

    addSection("Evade — ESP & Awareness")

    addToggle("Nextbot ESP", false, function(v)
        nextbotEsp = v
        if not v then clearEsp() end
    end)

    addToggle("Player ESP", false, function(v)
        playerEsp = v
        if not v then clearEsp() end
    end)

    addAction("Boost Character Air / Strafe Control", "BOOST", function()
        local hum = getHumanoid()
        local root = getRoot()
        if hum and root then
            root.AssemblyLinearVelocity = root.AssemblyLinearVelocity + (root.CFrame.LookVector * 36)
        end
    end)

    trackConn(RunService.Heartbeat:Connect(function(dt)
        local root = getRoot()
        local hum = getHumanoid()
        if not root or not hum then return end

        if infSlide and hum:GetState() == Enum.HumanoidStateType.Freefall then
            local vel = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(vel.X * 1.015, vel.Y, vel.Z * 1.015)
        end

        local bots = getNextbots()
        for _, bot in ipairs(bots) do
            local dist = (bot.part.Position - root.Position).Magnitude
            if autoEDash and dist < 24 then
                pcall(function()
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                    task.delay(0.05, function()
                        pcall(function()
                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                        end)
                    end)
                end)
                local away = (root.Position - bot.part.Position)
                away = Vector3.new(away.X, 0, away.Z)
                if away.Magnitude > 0.1 then
                    root.AssemblyLinearVelocity = away.Unit * math.max(root.AssemblyLinearVelocity.Magnitude, 58) + Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
                end
            end

            if autoSafeSpot and dist < 18 then
                root.CFrame = root.CFrame + Vector3.new(0, 28, 0)
            end
        end

        if autoRevive then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    local parentPos = obj.Parent and obj.Parent:IsA("BasePart") and obj.Parent.Position
                    if parentPos and (parentPos - root.Position).Magnitude <= (obj.MaxActivationDistance + 4) then
                        pcall(function()
                            fireproximityprompt(obj)
                        end)
                    end
                end
            end
        end

        if nextbotEsp or playerEsp then
            clearEsp()
            if nextbotEsp then
                for _, bot in ipairs(bots) do
                    local d = math.floor((bot.part.Position - root.Position).Magnitude)
                    createTag(bot.part, string.format("%s [%dm]", bot.model.Name, d), Color3.fromRGB(255, 65, 65))
                end
            end
            if playerEsp then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local r = plr.Character:FindFirstChild("HumanoidRootPart")
                        if r then
                            local d = math.floor((r.Position - root.Position).Magnitude)
                            createTag(r, string.format("%s [%dm]", plr.DisplayName, d), Color3.fromRGB(255, 255, 255))
                        end
                    end
                end
            end
        end
    end))

    loadUniversalCore()
end

-- ============================================================================
-- 2. FUNKY FRIDAY (AUTO PLAY)
-- ============================================================================
local function loadFunkyFridayHub()
    addSection("Funky Friday — Auto Play")

    local autoPlayEnabled = false
    local hitWindowPx = 28
    local holdDelaySec = 0.03
    local activeKeys = {}

    local defaultKeyMap = {
        [1] = Enum.KeyCode.A,
        [2] = Enum.KeyCode.S,
        [3] = Enum.KeyCode.W,
        [4] = Enum.KeyCode.D
    }

    local function pressLane(keyCode, down)
        pcall(function()
            VirtualInputManager:SendKeyEvent(down, keyCode, false, game)
        end)
    end

    local function getReceptorAndNotes()
        local pGui = LocalPlayer:FindFirstChild("PlayerGui")
        if not pGui then return nil, {} end
        local notes = {}
        local targets = {}

        for _, guiObj in ipairs(pGui:GetDescendants()) do
            if guiObj:IsA("GuiObject") and guiObj.Visible then
                local nLower = string.lower(guiObj.Name)
                if string.find(nLower, "receptor") or string.find(nLower, "arrowreceptor") or string.find(nLower, "strum") then
                    table.insert(targets, guiObj)
                elseif string.find(nLower, "note") or string.find(nLower, "arrow") then
                    if guiObj.AbsolutePosition.Y > 0 then
                        table.insert(notes, guiObj)
                    end
                end
            end
        end
        return targets, notes
    end

    addToggle("Auto Play", false, function(v)
        autoPlayEnabled = v
        if not v then
            for k, _ in pairs(activeKeys) do
                pressLane(k, false)
                activeKeys[k] = nil
            end
        end
    end)

    addCycle("Hit Timing Window", { 18, 28, 40, 55 }, 2, function(val)
        hitWindowPx = val
    end)

    addCycle("Release Hold Delay", { 0.01, 0.03, 0.06, 0.10 }, 2, function(val)
        holdDelaySec = val
    end)

    trackConn(RunService.RenderStepped:Connect(function()
        if not autoPlayEnabled then return end
        local targets, notes = getReceptorAndNotes()
        if not targets or #targets == 0 or #notes == 0 then return end

        for _, note in ipairs(notes) do
            local noteCenter = note.AbsolutePosition + (note.AbsoluteSize * 0.5)
            for idx, rec in ipairs(targets) do
                local recCenter = rec.AbsolutePosition + (rec.AbsoluteSize * 0.5)
                local dist = (noteCenter - recCenter).Magnitude
                if dist <= hitWindowPx then
                    local laneIdx = ((idx - 1) % 4) + 1
                    local kc = defaultKeyMap[laneIdx]
                    if kc and not activeKeys[kc] then
                        activeKeys[kc] = true
                        pressLane(kc, true)
                        task.delay(holdDelaySec, function()
                            pressLane(kc, false)
                            activeKeys[kc] = nil
                        end)
                    end
                end
            end
        end
    end))

    loadUniversalCore()
end

-- ============================================================================
-- 3. STEAL AN EGG
-- ============================================================================
local function loadStealAnEggHub()
    addSection("Steal an Egg — Steal & Grind")

    local autoPrompt = false
    local eggEsp = false
    local autoTreadmill = false

    local espFolder = Instance.new("Folder")
    espFolder.Name = "UrlHub_EggESP"
    espFolder.Parent = ScreenGui
    trackCleanup(function() espFolder:Destroy() end)

    local function clearEggEsp()
        for _, c in ipairs(espFolder:GetChildren()) do
            c:Destroy()
        end
    end

    local function findEggs()
        local found = {}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local nLower = string.lower(obj.Name)
                if string.find(nLower, "egg") and not string.find(nLower, "legg") then
                    table.insert(found, obj)
                end
            end
        end
        return found
    end

    local function findBasePart()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local nLower = string.lower(obj.Name)
                if string.find(nLower, "base") or string.find(nLower, "home") or string.find(nLower, "deliver") or string.find(nLower, "nest") then
                    if string.find(nLower, string.lower(LocalPlayer.Name)) or string.find(nLower, "plot") or string.find(nLower, "base") then
                        return obj
                    end
                end
            end
        end
        return nil
    end

    addToggle("Auto Grab / Interact (Prompts)", false, function(v)
        autoPrompt = v
    end)

    addAction("TP to Nearest Egg", "TP EGG", function()
        local root = getRoot()
        if not root then return end
        local closestPart = nil
        local bestDist = math.huge
        for _, eggPart in ipairs(findEggs()) do
            local d = (eggPart.Position - root.Position).Magnitude
            if d < bestDist and d > 2 then
                bestDist = d
                closestPart = eggPart
            end
        end
        if closestPart then
            root.CFrame = closestPart.CFrame + Vector3.new(0, 3, 0)
        end
    end)

    addAction("TP to Base / Drop-Off", "TP BASE", function()
        local root = getRoot()
        local basePart = findBasePart()
        if root and basePart then
            root.CFrame = basePart.CFrame + Vector3.new(0, 4, 0)
        end
    end)

    addAction("TP to Treadmill (Speed Grind)", "TREADMILL", function()
        local root = getRoot()
        if not root then return end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "treadmill") then
                root.CFrame = obj.CFrame + Vector3.new(0, 3, 0)
                break
            end
        end
    end)

    addToggle("Auto Treadmill Strafe", false, function(v)
        autoTreadmill = v
    end)

    addToggle("Egg ESP", false, function(v)
        eggEsp = v
        if not v then clearEggEsp() end
    end)

    trackConn(RunService.Heartbeat:Connect(function()
        local root = getRoot()
        if not root then return end

        if autoPrompt then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    local p = obj.Parent and obj.Parent:IsA("BasePart") and obj.Parent.Position
                    if p and (p - root.Position).Magnitude <= (obj.MaxActivationDistance + 5) then
                        pcall(function()
                            fireproximityprompt(obj)
                        end)
                    end
                end
            end
        end

        if autoTreadmill then
            local hum = getHumanoid()
            if hum then
                hum:Move(Vector3.new(0, 0, -1), true)
            end
        end

        if eggEsp then
            clearEggEsp()
            for _, eggPart in ipairs(findEggs()) do
                local d = math.floor((eggPart.Position - root.Position).Magnitude)
                local bg = Instance.new("BillboardGui")
                bg.Adornee = eggPart
                bg.Size = UDim2.new(0, 110, 0, 20)
                bg.StudsOffset = Vector3.new(0, 2.5, 0)
                bg.AlwaysOnTop = true
                bg.Parent = espFolder

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = string.format("%s [%dm]", eggPart.Name, d)
                lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                lbl.TextStrokeTransparency = 0.2
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 11
                lbl.Parent = bg
            end
        end
    end))

    loadUniversalCore()
end

-- Route to Detected Game
if detectedKey == "Evade" then
    loadEvadeHub()
elseif detectedKey == "Funky Friday" then
    loadFunkyFridayHub()
elseif detectedKey == "Steal an Egg" then
    loadStealAnEggHub()
else
    addSection("Unsupported Place")
    addAction("Load Evade Module Anyway", "EVADE", loadEvadeHub)
    addAction("Load Funky Friday Module Anyway", "FF", loadFunkyFridayHub)
    addAction("Load Steal an Egg Module Anyway", "EGG", loadStealAnEggHub)
    loadUniversalCore()
end
