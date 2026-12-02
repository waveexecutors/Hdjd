--// Liquid Glass iOS 26 | Funky Friday Hub
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local VirtualInputManager = nil
local VirtualUser = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)
pcall(function() VirtualUser = game:GetService("VirtualUser") end)

-- Clean up previous instance on re-execute
pcall(function()
	local env = (getgenv and getgenv()) or _G
	if type(env._FFGlassCleanup) == "function" then
		env._FFGlassCleanup()
	end
end)

local State = {
	Running = true,
	ActiveTab = "Autoplay",
	Connections = {},
	Toggles = {},
	Options = {
		Preset = 1,
		HitWindow = 24,
		SideMode = 1, -- 1: Auto, 2: Left, 3: Right
		ReleaseDelay = 1, -- 1: 0ms, 2: 25ms, 3: 50ms
		FOV = 70,
		WalkSpeed = 16,
	},
}

local function addConn(c)
	if c then table.insert(State.Connections, c) end
	return c
end

local function safeDestroy(inst)
	if inst and typeof(inst) == "Instance" then
		pcall(function() inst:Destroy() end)
	end
end

local function getChar()
	local c = LocalPlayer and LocalPlayer.Character
	if not c then return nil, nil, nil end
	return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end

local function tw(obj, props, dur, style, dir)
	local t
	pcall(function()
		t = TweenService:Create(
			obj,
			TweenInfo.new(dur or 0.22, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
			props
		)
		t:Play()
	end)
	return t
end

local function sendKey(keyCode, down)
	if VirtualInputManager then
		pcall(function() VirtualInputManager:SendKeyEvent(down, keyCode, false, game) end)
	elseif keypress and keyrelease then
		pcall(function()
			if down then keypress(keyCode.Value) else keyrelease(keyCode.Value) end
		end)
	end
end

local function mk(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function styleText(lbl, mn, mx, font)
	lbl.TextScaled = true
	lbl.Font = font or Enum.Font.GothamMedium
	mk("UITextSizeConstraint", { MinTextSize = mn or 10, MaxTextSize = mx or 15 }, lbl)
end

local function rnd(obj, r)
	mk("UICorner", { CornerRadius = UDim.new(0, r or 14) }, obj)
end

local function glassRim(obj, thick, aTop, aBot)
	local st = mk("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = thick or 1.2,
		Transparency = 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, obj)
	local grad = mk("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(130, 150, 185)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, aTop or 0.3),
			NumberSequenceKeypoint.new(0.5, 0.78),
			NumberSequenceKeypoint.new(1, aBot or 0.55),
		}),
	}, st)
	return st, grad
end

local function glassFill(obj, c1, c2)
	return mk("UIGradient", {
		Rotation = 125,
		Color = ColorSequence.new(c1 or Color3.fromRGB(32, 36, 48), c2 or Color3.fromRGB(10, 11, 16)),
	}, obj)
end

-- Safe GUI Parent
local function getGuiParent()
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then return hui end
	end
	local ok, cg = pcall(function() return CoreGui.Name and CoreGui end)
	if ok and typeof(cg) == "Instance" then return cg end
	return LocalPlayer:WaitForChild("PlayerGui", 5)
end

local SG = mk("ScreenGui", {
	Name = "FFLiquidGlassHub",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, getGuiParent())

--// Toast Notification (Anim #11: Dynamic Island Slide & Pop)
local Toast = mk("Frame", {
	Size = UDim2.fromScale(0.32, 0.055),
	Position = UDim2.fromScale(0.5, -0.08),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Color3.fromRGB(16, 18, 24),
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	ZIndex = 20,
}, SG)
rnd(Toast, 99)
glassRim(Toast, 1.2, 0.25, 0.55)
mk("UISizeConstraint", { MinSize = Vector2.new(170, 28), MaxSize = Vector2.new(280, 38) }, Toast)
local ToastLbl = mk("TextLabel", {
	Size = UDim2.fromScale(0.9, 0.75),
	Position = UDim2.fromScale(0.05, 0.125),
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(245, 248, 255),
	Text = "",
	ZIndex = 21,
}, Toast)
styleText(ToastLbl, 10, 13, Enum.Font.GothamSemibold)

local toastToken = 0
local function showToast(msg)
	toastToken += 1
	local myToken = toastToken
	ToastLbl.Text = msg
	tw(Toast, { Position = UDim2.fromScale(0.5, 0.025) }, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	task.delay(1.8, function()
		if toastToken == myToken and State.Running then
			tw(Toast, { Position = UDim2.fromScale(0.5, -0.08) }, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
	end)
end

--// Main Liquid Glass Window
local Main = mk("Frame", {
	Size = UDim2.fromScale(0.45, 0.68),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(18, 20, 28),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, SG)
rnd(Main, 24)
local mainRim, mainRimGrad = glassRim(Main, 1.6, 0.18, 0.52)
glassFill(Main, Color3.fromRGB(34, 38, 52), Color3.fromRGB(9, 10, 15))
local mainScale = mk("UIScale", { Scale = 0.84 }, Main)
mk("UIAspectRatioConstraint", { AspectRatio = 0.88, AspectType = Enum.AspectType.ScaleWithParentSize }, Main)
mk("UISizeConstraint", { MinSize = Vector2.new(250, 285), MaxSize = Vector2.new(410, 465) }, Main)

-- Anim #1: Intro Entrance Spring
tw(mainScale, { Scale = 1 }, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
tw(Main, { BackgroundTransparency = 0.2 }, 0.3)

-- Floating Glass Header
local Top = mk("Frame", {
	Size = UDim2.fromScale(0.94, 0.125),
	Position = UDim2.fromScale(0.03, 0.025),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.9,
	BorderSizePixel = 0,
}, Main)
rnd(Top, 16)
local topRim, topRimGrad = glassRim(Top, 1, 0.35, 0.72)

local Dot = mk("Frame", {
	Size = UDim2.fromOffset(9, 9),
	Position = UDim2.fromScale(0.045, 0.5),
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Color3.fromRGB(52, 199, 89),
	BorderSizePixel = 0,
}, Top)
rnd(Dot, 99)
local dotScale = mk("UIScale", { Scale = 1 }, Dot)

local Title = mk("TextLabel", {
	Size = UDim2.fromScale(0.68, 0.72),
	Position = UDim2.fromScale(0.1, 0.14),
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(248, 250, 255),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "Funky Friday",
}, Top)
styleText(Title, 11, 15, Enum.Font.GothamBold)

local MinBtn = mk("TextButton", {
	Size = UDim2.fromScale(0.11, 0.66),
	Position = UDim2.fromScale(0.865, 0.17),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.88,
	TextColor3 = Color3.fromRGB(245, 245, 250),
	Text = "–",
	AutoButtonColor = false,
}, Top)
rnd(MinBtn, 11)
glassRim(MinBtn, 0.9, 0.4, 0.75)
styleText(MinBtn, 12, 16, Enum.Font.GothamBold)

-- Segmented Tab Bar (iOS Style)
local TabBar = mk("Frame", {
	Size = UDim2.fromScale(0.94, 0.095),
	Position = UDim2.fromScale(0.03, 0.165),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.93,
	BorderSizePixel = 0,
}, Main)
rnd(TabBar, 14)
glassRim(TabBar, 0.9, 0.45, 0.78)

local TabIndicator = mk("Frame", {
	Size = UDim2.fromScale(0.32, 0.8),
	Position = UDim2.fromScale(0.015, 0.1),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.84,
	BorderSizePixel = 0,
}, TabBar)
rnd(TabIndicator, 11)
glassRim(TabIndicator, 0.8, 0.3, 0.65)

local TABS = { "Autoplay", "Visuals", "Player" }
local TabPages = {}
local TabButtons = {}

-- Scroll Area
local Body = mk("Frame", {
	Size = UDim2.fromScale(0.94, 0.70),
	Position = UDim2.fromScale(0.03, 0.275),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
}, Main)

for i, tabName in ipairs(TABS) do
	local tb = mk("TextButton", {
		Size = UDim2.fromScale(0.32, 0.84),
		Position = UDim2.fromScale(0.015 + (i - 1) * 0.325, 0.08),
		BackgroundTransparency = 1,
		TextColor3 = i == 1 and Color3.new(1, 1, 1) or Color3.fromRGB(170, 180, 200),
		Text = tabName,
		AutoButtonColor = false,
		ZIndex = 2,
	}, TabBar)
	styleText(tb, 9, 13, Enum.Font.GothamSemibold)
	TabButtons[tabName] = tb

	local page = mk("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Color3.fromRGB(160, 175, 205),
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = (i == 1),
	}, Body)
	mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4) }, page)
	TabPages[tabName] = page
end

-- Minimized Dynamic Pill
local Pill = mk("TextButton", {
	Size = UDim2.fromScale(0.22, 0.068),
	Position = UDim2.fromScale(0.03, 0.12),
	BackgroundColor3 = Color3.fromRGB(20, 23, 30),
	BackgroundTransparency = 0.2,
	TextColor3 = Color3.fromRGB(245, 250, 255),
	Text = "FF • HUB",
	Visible = false,
	AutoButtonColor = false,
}, SG)
rnd(Pill, 99)
glassRim(Pill, 1.4, 0.25, 0.55)
glassFill(Pill, Color3.fromRGB(36, 42, 56), Color3.fromRGB(14, 16, 22))
styleText(Pill, 10, 14, Enum.Font.GothamBold)
local pillScale = mk("UIScale", { Scale = 1 }, Pill)
mk("UISizeConstraint", { MinSize = Vector2.new(88, 32), MaxSize = Vector2.new(150, 42) }, Pill)

-- Anim #7 & #8: Status Dot Pulse + Shimmer Sweep
task.spawn(function()
	while State.Running do
		tw(dotScale, { Scale = 1.35 }, 0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		tw(Dot, { BackgroundTransparency = 0.3 }, 0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		task.wait(0.75)
		tw(dotScale, { Scale = 1 }, 0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		tw(Dot, { BackgroundTransparency = 0 }, 0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		task.wait(0.75)
	end
end)

task.spawn(function()
	while State.Running do
		if mainRimGrad and topRimGrad then
			mainRimGrad.Offset = Vector2.new(-1, -1)
			topRimGrad.Offset = Vector2.new(-1, 0)
			tw(mainRimGrad, { Offset = Vector2.new(1, 1) }, 2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			tw(topRimGrad, { Offset = Vector2.new(1, 0) }, 2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
		end
		task.wait(3.2)
	end
end)

-- Anim #9: Dragging with Lift Physics
local function makeDraggable(handle, target, scaleObj, onTap)
	local dragging, dragInput, startPos, startInputPos, moved
	addConn(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, dragInput, startInputPos, startPos = true, false, input, input.Position, target.Position
			if scaleObj then tw(scaleObj, { Scale = 1.025 }, 0.14) end
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - startInputPos
			if delta.Magnitude > 6 then moved = true end
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			if scaleObj then tw(scaleObj, { Scale = 1 }, 0.2, Enum.EasingStyle.Back) end
			if not moved and onTap then onTap() end
		end
	end))
end

makeDraggable(Top, Main, mainScale)
makeDraggable(Pill, Pill, pillScale, function()
	-- Anim #2: Restore Morph
	tw(pillScale, { Scale = 0.7 }, 0.12)
	task.delay(0.1, function()
		Pill.Visible = false
		Main.Visible = true
		mainScale.Scale = 0.85
		Main.BackgroundTransparency = 0.8
		tw(mainScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
		tw(Main, { BackgroundTransparency = 0.2 }, 0.25)
	end)
end)

addConn(MinBtn.MouseButton1Click:Connect(function()
	tw(mainScale, { Scale = 0.84 }, 0.16)
	tw(Main, { BackgroundTransparency = 0.9 }, 0.16)
	task.delay(0.15, function()
		Main.Visible = false
		Pill.Visible = true
		pillScale.Scale = 0.7
		tw(pillScale, { Scale = 1 }, 0.28, Enum.EasingStyle.Back)
	end)
end))

-- Anim #3 & #4: Tab Switch Slide + Row Stagger Cascade
local function switchTab(tabName)
	State.ActiveTab = tabName
	local idx = table.find(TABS, tabName) or 1
	tw(TabIndicator, { Position = UDim2.fromScale(0.015 + (idx - 1) * 0.325, 0.1) }, 0.25, Enum.EasingStyle.Back)
	for _, name in ipairs(TABS) do
		local page = TabPages[name]
		local isTarget = (name == tabName)
		page.Visible = isTarget
		tw(TabButtons[name], { TextColor3 = isTarget and Color3.new(1, 1, 1) or Color3.fromRGB(165, 175, 195) }, 0.2)
		if isTarget then
			local rowIdx = 0
			for _, child in ipairs(page:GetChildren()) do
				if child:IsA("GuiObject") then
					rowIdx += 1
					local sc = child:FindFirstChildOfClass("UIScale")
					if sc then
						sc.Scale = 0.92
						task.delay(rowIdx * 0.03, function()
							tw(sc, { Scale = 1 }, 0.24, Enum.EasingStyle.Back)
						end)
					end
				end
			end
		end
	end
end

for _, name in ipairs(TABS) do
	addConn(TabButtons[name].MouseButton1Click:Connect(function()
		switchTab(name)
	end))
end

--// UI Component Builders (with Anim #5, #6, #10)
local function attachHover(obj)
	addConn(obj.MouseEnter:Connect(function()
		tw(obj, { BackgroundTransparency = 0.86 }, 0.15)
	end))
	addConn(obj.MouseLeave:Connect(function()
		tw(obj, { BackgroundTransparency = 0.92 }, 0.2)
	end))
end

local function addToggle(tabName, id, labelText, callback)
	State.Toggles[id] = false
	local parent = TabPages[tabName]

	local row = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.92,
		Text = "",
		AutoButtonColor = false,
	}, parent)
	rnd(row, 14)
	glassRim(row, 1, 0.42, 0.78)
	local rowScale = mk("UIScale", { Scale = 1 }, row)
	attachHover(row)

	local lbl = mk("TextLabel", {
		Size = UDim2.fromScale(0.7, 0.76),
		Position = UDim2.fromScale(0.05, 0.12),
		BackgroundTransparency = 1,
		TextColor3 = Color3.fromRGB(242, 245, 252),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = labelText,
	}, row)
	styleText(lbl, 10, 14)

	local track = mk("Frame", {
		Size = UDim2.fromOffset(42, 24),
		Position = UDim2.new(0.95, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(58, 58, 62),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, row)
	rnd(track, 99)

	local knob = mk("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(0, 3, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, track)
	rnd(knob, 99)
	local knobScale = mk("UIScale", { Scale = 1 }, knob)

	addConn(row.MouseButton1Click:Connect(function()
		local v = not State.Toggles[id]
		State.Toggles[id] = v
		-- Anim #5 & #6: Row squish + Knob bounce + Track color
		tw(rowScale, { Scale = 0.97 }, 0.08)
		tw(knobScale, { Scale = 1.18 }, 0.1)
		tw(track, { BackgroundColor3 = v and Color3.fromRGB(52, 199, 89) or Color3.fromRGB(58, 58, 62) }, 0.2)
		tw(knob, { Position = v and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, 0.22, Enum.EasingStyle.Back)
		task.delay(0.1, function()
			tw(rowScale, { Scale = 1 }, 0.18, Enum.EasingStyle.Back)
			tw(knobScale, { Scale = 1 }, 0.18, Enum.EasingStyle.Back)
		end)
		pcall(callback, v)
	end))
end

local function addButton(tabName, labelText, callback)
	local parent = TabPages[tabName]
	local b = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 39),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.89,
		TextColor3 = Color3.fromRGB(235, 242, 255),
		Text = labelText,
		AutoButtonColor = false,
	}, parent)
	rnd(b, 14)
	glassRim(b, 1, 0.38, 0.72)
	styleText(b, 10, 14)
	local bScale = mk("UIScale", { Scale = 1 }, b)
	attachHover(b)

	addConn(b.MouseButton1Click:Connect(function()
		tw(bScale, { Scale = 0.96 }, 0.08)
		tw(b, { BackgroundTransparency = 0.74 }, 0.08)
		task.delay(0.1, function()
			tw(bScale, { Scale = 1 }, 0.18, Enum.EasingStyle.Back)
			tw(b, { BackgroundTransparency = 0.89 }, 0.18)
		end)
		pcall(callback, b)
	end))
	return b
end

--// Funky Friday Core Logic (Exact Working Lane/Receptor Detection)
local FF_PRESETS = {
	{ Name = "DFJK", Keys = { Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K } },
	{ Name = "ASWD", Keys = { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.W, Enum.KeyCode.D } },
	{ Name = "Arrows", Keys = { Enum.KeyCode.Left, Enum.KeyCode.Down, Enum.KeyCode.Up, Enum.KeyCode.Right } },
	{ Name = "ZX,.", Keys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.Comma, Enum.KeyCode.Period } },
}
local HIT_WINDOWS = { 14, 24, 34, 44 }
local SIDE_MODES = { "Auto", "Left", "Right" }
local RELEASE_DELAYS = { 0, 0.025, 0.05 }

local function getLanes()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local gf = pg and pg:FindFirstChild("Window") and pg.Window:FindFirstChild("Game")
	local f = gf and gf:FindFirstChild("Fields")
	if not f then return nil, nil end

	local ps = gf:FindFirstChild("PlayerSide")
	local preferred = SIDE_MODES[State.Options.SideMode]

	local function extractSide(sn)
		local sd = f:FindFirstChild(sn)
		local inn = sd and sd:FindFirstChild("Inner")
		if inn and sd.Visible then
			local l = {}
			for i = 1, 4 do
				l[i] = inn:FindFirstChild("Lane" .. i) or inn:FindFirstChild(tostring(i))
			end
			if #l == 4 then return l, sn end
		end
		return nil, nil
	end

	if preferred ~= "Auto" then
		local l, sn = extractSide(preferred)
		if l then return l, sn end
	end

	for _, sn in ipairs({ "Left", "Right" }) do
		local sd = f:FindFirstChild(sn)
		local l = extractSide(sn)
		if l and ((ps and ps.Value == sn) or (sd and sd:GetAttribute("IsLocal")) or sn == "Right") then
			return l, sn
		end
	end

	for _, sn in ipairs({ "Left", "Right" }) do
		local l, used = extractSide(sn)
		if l then return l, used end
	end

	return nil, nil
end

-- Autoplay Loop
local activeKeys = {}
local releaseAt = {}
task.spawn(function()
	while State.Running do
		if State.Toggles.Autoplay then
			pcall(function()
				local lanes = getLanes()
				if not lanes then return end
				local ks = FF_PRESETS[State.Options.Preset].Keys
				local baseTh = State.Options.HitWindow
				local human = State.Toggles.Humanize
				local rDelay = RELEASE_DELAYS[State.Options.ReleaseDelay]
				local now = os.clock()

				for i = 1, 4 do
					local ln = lanes[i]
					local rec = ln:FindFirstChild("Receptor") or ln:FindFirstChild("Outer") or ln
					local ry = rec.AbsolutePosition.Y + (rec.AbsoluteSize.Y * 0.5)
					local nf = ln:FindFirstChild("Notes") or ln
					local th = human and (baseTh + math.random(-5, 5)) or baseTh
					local hit = false

					for _, n in ipairs(nf:GetChildren()) do
						if n:IsA("GuiObject") and n.Visible and n.Name ~= "Receptor" and n.Name ~= "Outer" then
							local ny = n.AbsolutePosition.Y + (n.AbsoluteSize.Y * 0.5)
							if math.abs(ny - ry) <= th then
								hit = true
								break
							end
						end
					end

					if hit then
						releaseAt[i] = now + rDelay
						if not activeKeys[i] then
							activeKeys[i] = true
							sendKey(ks[i], true)
						end
					elseif activeKeys[i] and now >= (releaseAt[i] or 0) then
						activeKeys[i] = false
						sendKey(ks[i], false)
					end
				end
			end)
			RunService.Heartbeat:Wait()
		else
			local ks = FF_PRESETS[State.Options.Preset].Keys
			for i, d in pairs(activeKeys) do
				if d and ks[i] then sendKey(ks[i], false) end
				activeKeys[i] = false
			end
			task.wait(0.2)
		end
	end
	local ks = FF_PRESETS[State.Options.Preset].Keys
	for i, d in pairs(activeKeys) do
		if d and ks[i] then sendKey(ks[i], false) end
	end
end)

--// Tab 1: Autoplay
addToggle("Autoplay", "Autoplay", "Autoplay Notes", function(on)
	showToast(on and "Autoplay Enabled" or "Autoplay Disabled")
end)

addToggle("Autoplay", "Humanize", "Humanize Timing (±5px)", function(on)
	showToast(on and "Humanizer On" or "Humanizer Off")
end)

addButton("Autoplay", "Keybind: " .. FF_PRESETS[State.Options.Preset].Name, function(b)
	local oldKeys = FF_PRESETS[State.Options.Preset].Keys
	for i, d in pairs(activeKeys) do
		if d and oldKeys[i] then sendKey(oldKeys[i], false) end
		activeKeys[i] = false
	end
	State.Options.Preset = (State.Options.Preset % #FF_PRESETS) + 1
	b.Text = "Keybind: " .. FF_PRESETS[State.Options.Preset].Name
	showToast("Keybind: " .. FF_PRESETS[State.Options.Preset].Name)
end)

addButton("Autoplay", "Hit Window: " .. State.Options.HitWindow .. "px", function(b)
	local idx = (table.find(HIT_WINDOWS, State.Options.HitWindow) or 2) % #HIT_WINDOWS + 1
	State.Options.HitWindow = HIT_WINDOWS[idx]
	b.Text = "Hit Window: " .. State.Options.HitWindow .. "px"
	showToast("Hit Window: " .. State.Options.HitWindow .. "px")
end)

addButton("Autoplay", "Side: " .. SIDE_MODES[State.Options.SideMode], function(b)
	State.Options.SideMode = (State.Options.SideMode % #SIDE_MODES) + 1
	b.Text = "Side: " .. SIDE_MODES[State.Options.SideMode]
	showToast("Side: " .. SIDE_MODES[State.Options.SideMode])
end)

addButton("Autoplay", "Release Delay: " .. (RELEASE_DELAYS[State.Options.ReleaseDelay] * 1000) .. "ms", function(b)
	State.Options.ReleaseDelay = (State.Options.ReleaseDelay % #RELEASE_DELAYS) + 1
	b.Text = "Release Delay: " .. (RELEASE_DELAYS[State.Options.ReleaseDelay] * 1000) .. "ms"
end)

--// Tab 2: Visuals
local origLight = {
	Brightness = Lighting.Brightness,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
}

addToggle("Visuals", "HideOpp", "Hide Opponent Arrows", function(on)
	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local fields = pg and pg:FindFirstChild("Window") and pg.Window:FindFirstChild("Game") and pg.Window.Game:FindFirstChild("Fields")
		if not fields then return end
		local _, mySide = getLanes()
		local oppSide = (mySide == "Left") and "Right" or "Left"
		local opp = fields:FindFirstChild(oppSide)
		if opp then opp.Visible = not on end
	end)
end)

addToggle("Visuals", "Fullbright", "Fullbright Stages", function(on)
	pcall(function()
		if on then
			Lighting.Brightness = 2.2
			Lighting.Ambient = Color3.fromRGB(185, 185, 185)
			Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 185)
		else
			Lighting.Brightness = origLight.Brightness
			Lighting.Ambient = origLight.Ambient
			Lighting.OutdoorAmbient = origLight.OutdoorAmbient
		end
	end)
end)

addToggle("Visuals", "FPSBoost", "FPS Boost (Low Shadows)", function(on)
	pcall(function()
		Lighting.GlobalShadows = not on and origLight.GlobalShadows or false
		Lighting.FogEnd = on and 1e6 or origLight.FogEnd
		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
				v.Enabled = not on
			end
		end
	end)
	showToast(on and "FPS Boost Enabled" or "FPS Boost Disabled")
end)

addButton("Visuals", "Camera FOV: " .. State.Options.FOV, function(b)
	local fovs = { 70, 85, 100 }
	State.Options.FOV = fovs[(table.find(fovs, State.Options.FOV) or 1) % #fovs + 1]
	pcall(function()
		local cam = workspace.CurrentCamera
		if cam then tw(cam, { FieldOfView = State.Options.FOV }, 0.25) end
	end)
	b.Text = "Camera FOV: " .. State.Options.FOV
end)

--// Tab 3: Player
local speeds = { 16, 24, 34 }
addButton("Player", "WalkSpeed: " .. State.Options.WalkSpeed, function(b)
	State.Options.WalkSpeed = speeds[(table.find(speeds, State.Options.WalkSpeed) or 1) % #speeds + 1]
	local _, hum = getChar()
	if hum then hum.WalkSpeed = State.Options.WalkSpeed end
	b.Text = "WalkSpeed: " .. State.Options.WalkSpeed
	showToast("WalkSpeed: " .. State.Options.WalkSpeed)
end)

addToggle("Player", "InfJump", "Infinite Jump", function(on)
	showToast(on and "Infinite Jump On" or "Infinite Jump Off")
end)

addConn(UserInputService.JumpRequest:Connect(function()
	if State.Running and State.Toggles.InfJump then
		local _, hum = getChar()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))

addToggle("Player", "AntiAFK", "Anti-AFK (No Idle Kick)", function(on)
	showToast(on and "Anti-AFK Active" or "Anti-AFK Off")
end)

if LocalPlayer then
	addConn(LocalPlayer.Idled:Connect(function()
		if State.Running and State.Toggles.AntiAFK and VirtualUser then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end))
end

addButton("Player", "Rejoin Current Server", function()
	showToast("Rejoining...")
	pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
end)

-- Keep WalkSpeed & Hide Opponent active during rounds
task.spawn(function()
	while State.Running do
		if State.Options.WalkSpeed ~= 16 then
			local _, hum = getChar()
			if hum and hum.WalkSpeed ~= State.Options.WalkSpeed then
				hum.WalkSpeed = State.Options.WalkSpeed
			end
		end
		if State.Toggles.HideOpp then
			pcall(function()
				local pg = LocalPlayer:FindFirstChild("PlayerGui")
				local fields = pg and pg:FindFirstChild("Window") and pg.Window:FindFirstChild("Game") and pg.Window.Game:FindFirstChild("Fields")
				if fields then
					local _, mySide = getLanes()
					local opp = fields:FindFirstChild((mySide == "Left") and "Right" or "Left")
					if opp and opp.Visible then opp.Visible = false end
				end
			end)
		end
		task.wait(0.4)
	end
end)

-- Register Cleanup
pcall(function()
	local env = (getgenv and getgenv()) or _G
	env._FFGlassCleanup = function()
		State.Running = false
		for _, c in ipairs(State.Connections) do
			pcall(function() c:Disconnect() end)
		end
		pcall(function()
			Lighting.Brightness = origLight.Brightness
			Lighting.FogEnd = origLight.FogEnd
			Lighting.GlobalShadows = origLight.GlobalShadows
			Lighting.Ambient = origLight.Ambient
			Lighting.OutdoorAmbient = origLight.OutdoorAmbient
		end)
		safeDestroy(SG)
	end
end)

showToast("Funky Friday Hub Loaded")
