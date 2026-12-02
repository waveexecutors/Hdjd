--// Liquid Glass iOS 26 Mobile Script Hub
--// Supported: Funky Friday | Monday Morning Misery | 99 Nights in the Forest | Murder Mystery 2

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local VirtualInputManager = nil
pcall(function()
	VirtualInputManager = game:GetService("VirtualInputManager")
end)

-- Clean up any previous hub instance on re-execution
pcall(function()
	local env = (getgenv and getgenv()) or _G
	if type(env._LiquidGlassHubCleanup) == "function" then
		env._LiquidGlassHubCleanup()
	end
end)

local State = {
	Running = true,
	ActiveGame = "Forest99",
	Connections = {},
	Cleanups = {},
	Toggles = {},
	Options = {
		FF_Preset = 1,
		FF_Threshold = 24,
		MMM_Mode = 1,
		MMM_Side = 1,
		MMM_Threshold = 32,
	},
}

local function addConnection(conn)
	if conn then
		table.insert(State.Connections, conn)
	end
	return conn
end

local function safeDestroy(inst)
	if inst and typeof(inst) == "Instance" then
		pcall(function()
			inst:Destroy()
		end)
	end
end

local function getCharacter()
	local char = LocalPlayer and LocalPlayer.Character
	if not char then
		return nil, nil, nil
	end
	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function tween(obj, props, duration)
	pcall(function()
		TweenService:Create(
			obj,
			TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			props
		):Play()
	end)
end

local function sendKey(keyCode, isDown)
	if VirtualInputManager then
		pcall(function()
			VirtualInputManager:SendKeyEvent(isDown, keyCode, false, game)
		end)
	elseif keypress and keyrelease then
		pcall(function()
			if isDown then
				keypress(keyCode.Value)
			else
				keyrelease(keyCode.Value)
			end
		end)
	end
end

local function create(className, props, parent)
	local inst = Instance.new(className)
	for prop, val in pairs(props) do
		inst[prop] = val
	end
	inst.Parent = parent
	return inst
end

local function styleText(label, minSize, maxSize, font)
	label.TextScaled = true
	label.Font = font or Enum.Font.GothamMedium
	create("UITextSizeConstraint", {
		MinTextSize = minSize or 10,
		MaxTextSize = maxSize or 15,
	}, label)
end

local function addCorner(obj, radius)
	create("UICorner", {
		CornerRadius = UDim.new(0, radius or 14),
	}, obj)
end

local function addGlassRim(obj, thickness, topAlpha, bottomAlpha)
	local stroke = create("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = thickness or 1.2,
		Transparency = 0.25,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, obj)

	create("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(130, 145, 175)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, topAlpha or 0.35),
			NumberSequenceKeypoint.new(0.5, 0.78),
			NumberSequenceKeypoint.new(1, bottomAlpha or 0.55),
		}),
	}, stroke)
end

local function addGlassFill(obj, colorTop, colorBottom)
	create("UIGradient", {
		Rotation = 125,
		Color = ColorSequence.new(
			colorTop or Color3.fromRGB(32, 36, 48),
			colorBottom or Color3.fromRGB(10, 11, 16)
		),
	}, obj)
end

--// Game Detection
local GAMES = {
	{ Id = "FunkyFriday", Name = "Funky Friday", PlaceIds = { [6447798030] = true }, GameIds = { [2404080894] = true } },
	{ Id = "MMM", Name = "MMM", PlaceIds = { [7205641391] = true }, GameIds = { [2802559498] = true } },
	{ Id = "Forest99", Name = "99 Nights", PlaceIds = { [79546208627805] = true }, GameIds = { [7326934954] = true } },
	{ Id = "MM2", Name = "MM2", PlaceIds = { [142823291] = true }, GameIds = { [66654135] = true } },
}

local function detectGame()
	local pid = game.PlaceId
	local gid = game.GameId
	for _, entry in ipairs(GAMES) do
		if entry.PlaceIds[pid] or entry.GameIds[gid] then
			return entry.Id
		end
	end

	local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		local win = pg:FindFirstChild("Window")
		if win and win:FindFirstChild("Game") then
			return "FunkyFriday"
		end
		if pg:FindFirstChild("ArrowGui") then
			return "MMM"
		end
	end

	if workspace:FindFirstChild("Lobby") and workspace:FindFirstChild("Map") then
		return "MM2"
	end

	return "Forest99"
end

--// Safe GUI Parenting (never returns error string)
local function getGuiParent()
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			return hui
		end
	end

	local ok, cg = pcall(function()
		return CoreGui.Name and CoreGui
	end)
	if ok and typeof(cg) == "Instance" then
		return cg
	end

	return LocalPlayer:WaitForChild("PlayerGui", 5)
end

--// Build Liquid Glass UI
local ScreenGui = create("ScreenGui", {
	Name = "LiquidGlassHub",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, getGuiParent())

local Main = create("Frame", {
	Name = "Main",
	Size = UDim2.fromScale(0.42, 0.64),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(18, 20, 26),
	BackgroundTransparency = 0.22,
	BorderSizePixel = 0,
}, ScreenGui)
addCorner(Main, 22)
addGlassRim(Main, 1.5, 0.2, 0.5)
addGlassFill(Main, Color3.fromRGB(32, 36, 48), Color3.fromRGB(10, 11, 16))

create("UIAspectRatioConstraint", {
	AspectRatio = 0.86,
	AspectType = Enum.AspectType.ScaleWithParentSize,
}, Main)

create("UISizeConstraint", {
	MinSize = Vector2.new(240, 278),
	MaxSize = Vector2.new(390, 450),
}, Main)

-- Floating Glass Header
local TopBar = create("Frame", {
	Size = UDim2.fromScale(0.94, 0.13),
	Position = UDim2.fromScale(0.03, 0.025),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.91,
	BorderSizePixel = 0,
}, Main)
addCorner(TopBar, 16)
addGlassRim(TopBar, 1, 0.4, 0.7)

local StatusDot = create("Frame", {
	Size = UDim2.fromOffset(8, 8),
	Position = UDim2.fromScale(0.045, 0.5),
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = Color3.fromRGB(52, 199, 89),
	BorderSizePixel = 0,
}, TopBar)
addCorner(StatusDot, 99)

local TitleLabel = create("TextLabel", {
	Size = UDim2.fromScale(0.58, 0.72),
	Position = UDim2.fromScale(0.1, 0.14),
	BackgroundTransparency = 1,
	TextColor3 = Color3.fromRGB(248, 250, 255),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "HUB",
}, TopBar)
styleText(TitleLabel, 10, 14, Enum.Font.GothamBold)

local SwitchButton = create("TextButton", {
	Size = UDim2.fromScale(0.17, 0.66),
	Position = UDim2.fromScale(0.7, 0.17),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.88,
	TextColor3 = Color3.fromRGB(220, 230, 255),
	Text = "Game",
	AutoButtonColor = false,
}, TopBar)
addCorner(SwitchButton, 10)
addGlassRim(SwitchButton, 0.9, 0.45, 0.75)
styleText(SwitchButton, 9, 12)

local MinimizeButton = create("TextButton", {
	Size = UDim2.fromScale(0.095, 0.66),
	Position = UDim2.fromScale(0.885, 0.17),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.88,
	TextColor3 = Color3.fromRGB(245, 245, 250),
	Text = "–",
	AutoButtonColor = false,
}, TopBar)
addCorner(MinimizeButton, 10)
addGlassRim(MinimizeButton, 0.9, 0.45, 0.75)
styleText(MinimizeButton, 11, 16, Enum.Font.GothamBold)

-- Scrollable Feature Container
local Scroll = create("ScrollingFrame", {
	Size = UDim2.fromScale(0.94, 0.8),
	Position = UDim2.fromScale(0.03, 0.175),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = Color3.fromRGB(160, 175, 205),
	ScrollBarImageTransparency = 0.45,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Main)

create("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)

create("UIPadding", {
	PaddingTop = UDim.new(0, 4),
	PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 2),
	PaddingRight = UDim.new(0, 4),
}, Scroll)

-- Minimized iOS 26 Dynamic Pill
local Pill = create("TextButton", {
	Name = "RestorePill",
	Size = UDim2.fromScale(0.2, 0.068),
	Position = UDim2.fromScale(0.03, 0.12),
	BackgroundColor3 = Color3.fromRGB(20, 23, 30),
	BackgroundTransparency = 0.2,
	TextColor3 = Color3.fromRGB(245, 250, 255),
	Text = "HUB",
	Visible = false,
	AutoButtonColor = false,
}, ScreenGui)
addCorner(Pill, 99)
addGlassRim(Pill, 1.4, 0.25, 0.55)
addGlassFill(Pill, Color3.fromRGB(36, 42, 56), Color3.fromRGB(14, 16, 22))
styleText(Pill, 10, 14, Enum.Font.GothamBold)

create("UISizeConstraint", {
	MinSize = Vector2.new(82, 32),
	MaxSize = Vector2.new(148, 42),
}, Pill)

-- Touch + Mouse Dragging
local function makeDraggable(handle, target, onTap)
	local dragging, dragInput, startPos, startInputPos, moved
	addConnection(handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragInput = input
			startInputPos = input.Position
			startPos = target.Position
		end
	end))
	addConnection(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - startInputPos
			if delta.Magnitude > 6 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))
	addConnection(UserInputService.InputEnded:Connect(function(input)
		if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			if not moved and onTap then
				onTap()
			end
		end
	end))
end

makeDraggable(TopBar, Main)
makeDraggable(Pill, Pill, function()
	Pill.Visible = false
	Main.Visible = true
end)

addConnection(MinimizeButton.MouseButton1Click:Connect(function()
	Main.Visible = false
	Pill.Visible = true
end))

--// UI Builders
local function clearContent()
	for _, fn in ipairs(State.Cleanups) do
		pcall(fn)
	end
	table.clear(State.Cleanups)
	table.clear(State.Toggles)
	for _, child in ipairs(Scroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function addToggle(id, labelText, callback)
	State.Toggles[id] = false

	local row = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.92,
		Text = "",
		AutoButtonColor = false,
	}, Scroll)
	addCorner(row, 14)
	addGlassRim(row, 1, 0.45, 0.78)

	local lbl = create("TextLabel", {
		Size = UDim2.fromScale(0.7, 0.76),
		Position = UDim2.fromScale(0.05, 0.12),
		BackgroundTransparency = 1,
		TextColor3 = Color3.fromRGB(242, 245, 252),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = labelText,
	}, row)
	styleText(lbl, 10, 14)

	local track = create("Frame", {
		Size = UDim2.fromOffset(40, 22),
		Position = UDim2.new(0.95, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(58, 58, 62),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, row)
	addCorner(track, 99)

	local knob = create("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(0, 2, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, track)
	addCorner(knob, 99)

	addConnection(row.MouseButton1Click:Connect(function()
		local val = not State.Toggles[id]
		State.Toggles[id] = val
		tween(track, { BackgroundColor3 = val and Color3.fromRGB(52, 199, 89) or Color3.fromRGB(58, 58, 62) })
		tween(knob, { Position = val and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
		pcall(callback, val)
	end))
end

local function addButton(labelText, callback)
	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.89,
		TextColor3 = Color3.fromRGB(235, 242, 255),
		Text = labelText,
		AutoButtonColor = false,
	}, Scroll)
	addCorner(button, 14)
	addGlassRim(button, 1, 0.4, 0.72)
	styleText(button, 10, 14)

	addConnection(button.MouseButton1Click:Connect(function()
		tween(button, { BackgroundTransparency = 0.78 }, 0.08)
		task.delay(0.1, function()
			tween(button, { BackgroundTransparency = 0.89 }, 0.15)
		end)
		pcall(callback, button)
	end))

	return button
end

--// Shared ESP Helper
local function applyESP(target, text, color)
	if not target or not target:IsA("Instance") then
		return
	end

	local hl = target:FindFirstChild("_HubHL") or create("Highlight", {
		Name = "_HubHL",
		FillTransparency = 0.65,
		OutlineTransparency = 0.1,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
	}, target)
	hl.FillColor = color
	hl.OutlineColor = color

	local adornee = target:IsA("Model") and (target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")) or target
	if adornee and adornee:IsA("BasePart") then
		local bb = target:FindFirstChild("_HubTag") or create("BillboardGui", {
			Name = "_HubTag",
			Size = UDim2.fromOffset(105, 22),
			StudsOffset = Vector3.new(0, 2.5, 0),
			AlwaysOnTop = true,
			Adornee = adornee,
		}, target)

		local lbl = bb:FindFirstChild("Label") or create("TextLabel", {
			Name = "Label",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			TextStrokeTransparency = 0.2,
		}, bb)
		styleText(lbl, 9, 13)
		lbl.TextColor3 = color
		lbl.Text = text
	end
end

local function clearAllESP()
	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc.Name == "_HubHL" or desc.Name == "_HubTag" then
			safeDestroy(desc)
		end
	end
end

--// 1. Funky Friday
local FF_PRESETS = {
	{ Name = "DFJK", Keys = { Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K } },
	{ Name = "ASWD", Keys = { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.W, Enum.KeyCode.D } },
	{ Name = "Arrows", Keys = { Enum.KeyCode.Left, Enum.KeyCode.Down, Enum.KeyCode.Up, Enum.KeyCode.Right } },
}

local function loadFunkyFriday()
	local running = true
	local activeKeys = {}
	table.insert(State.Cleanups, function()
		running = false
	end)

	local function getActiveLanes()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local gf = pg and pg:FindFirstChild("Window") and pg.Window:FindFirstChild("Game")
		local fields = gf and gf:FindFirstChild("Fields")
		if not fields then
			return nil
		end

		local playerSide = gf:FindFirstChild("PlayerSide")
		for _, sideName in ipairs({ "Left", "Right" }) do
			local side = fields:FindFirstChild(sideName)
			local inner = side and side:FindFirstChild("Inner")
			if inner and side.Visible then
				local lanes = {}
				for i = 1, 4 do
					lanes[i] = inner:FindFirstChild("Lane" .. i) or inner:FindFirstChild(tostring(i))
				end
				if #lanes == 4 and ((playerSide and playerSide.Value == sideName) or side:GetAttribute("IsLocal") or sideName == "Right") then
					return lanes
				end
			end
		end

		for _, sideName in ipairs({ "Left", "Right" }) do
			local side = fields:FindFirstChild(sideName)
			local inner = side and side:FindFirstChild("Inner")
			if inner and side.Visible then
				local lanes = {}
				for i = 1, 4 do
					lanes[i] = inner:FindFirstChild("Lane" .. i) or inner:FindFirstChild(tostring(i))
				end
				if #lanes == 4 then
					return lanes
				end
			end
		end
		return nil
	end

	task.spawn(function()
		while running and State.Running do
			if State.Toggles.FF_Auto then
				pcall(function()
					local lanes = getActiveLanes()
					if not lanes then
						return
					end
					local keys = FF_PRESETS[State.Options.FF_Preset].Keys
					local thresh = State.Options.FF_Threshold
					for i = 1, 4 do
						local lane = lanes[i]
						local rec = lane:FindFirstChild("Receptor") or lane:FindFirstChild("Outer") or lane
						local recY = rec.AbsolutePosition.Y + (rec.AbsoluteSize.Y * 0.5)
						local notesFolder = lane:FindFirstChild("Notes") or lane
						local hit = false
						for _, note in ipairs(notesFolder:GetChildren()) do
							if note:IsA("GuiObject") and note.Visible and note.Name ~= "Receptor" and note.Name ~= "Outer" then
								local noteY = note.AbsolutePosition.Y + (note.AbsoluteSize.Y * 0.5)
								if math.abs(noteY - recY) <= thresh then
									hit = true
									break
								end
							end
						end
						if hit ~= (activeKeys[i] == true) then
							activeKeys[i] = hit
							sendKey(keys[i], hit)
						end
					end
				end)
				RunService.Heartbeat:Wait()
			else
				local keys = FF_PRESETS[State.Options.FF_Preset].Keys
				for i, isDown in pairs(activeKeys) do
					if isDown and keys[i] then
						sendKey(keys[i], false)
					end
					activeKeys[i] = false
				end
				task.wait(0.2)
			end
		end
		local keys = FF_PRESETS[State.Options.FF_Preset].Keys
		for i, isDown in pairs(activeKeys) do
			if isDown and keys[i] then
				sendKey(keys[i], false)
			end
		end
	end)

	addToggle("FF_Auto", "Autoplay Notes", function() end)
	addButton("Keybind: " .. FF_PRESETS[State.Options.FF_Preset].Name, function(btn)
		State.Options.FF_Preset = (State.Options.FF_Preset % #FF_PRESETS) + 1
		btn.Text = "Keybind: " .. FF_PRESETS[State.Options.FF_Preset].Name
	end)
	addButton("Hit Window: " .. State.Options.FF_Threshold .. "px", function(btn)
		local steps = { 16, 24, 34 }
		local idx = (table.find(steps, State.Options.FF_Threshold) or 2) % #steps + 1
		State.Options.FF_Threshold = steps[idx]
		btn.Text = "Hit Window: " .. State.Options.FF_Threshold .. "px"
	end)
end

--// 2. Monday Morning Misery (ArrowGui -> [Left/Right].Main.Arrows / Notes / LongNotes)
local MMM_MODES = {
	{ Name = "4K (ASWD)", Keys = { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.W, Enum.KeyCode.D } },
	{ Name = "6K", Keys = { Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L } },
	{ Name = "9K", Keys = { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.Space, Enum.KeyCode.H, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L } },
}
local MMM_SIDES = { "Auto", "Left", "Right" }

local function sortByX(container)
	local items = {}
	if not container then
		return items
	end
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			table.insert(items, child)
		end
	end
	table.sort(items, function(a, b)
		return a.AbsolutePosition.X < b.AbsolutePosition.X
	end)
	return items
end

local function loadMMM()
	local running = true
	local activeKeys = {}
	table.insert(State.Cleanups, function()
		running = false
	end)

	local function resolveSide()
		if State.Options.MMM_Side ~= 1 then
			return MMM_SIDES[State.Options.MMM_Side]
		end
		local side = "Right"
		if getgc then
			pcall(function()
				for _, v in ipairs(getgc(true)) do
					if type(v) == "table" and rawget(v, "ArrowGui") and rawget(v, "PlayerType") then
						side = (rawget(v, "PlayerType") == 1) and "Left" or "Right"
						break
					end
				end
			end)
		end
		return side
	end

	local function getBoard()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local arrowGui = pg and pg:FindFirstChild("ArrowGui")
		if not arrowGui then
			return nil, nil, nil
		end
		local sideFrame = arrowGui:FindFirstChild(resolveSide())
		local main = sideFrame and sideFrame:FindFirstChild("Main")
		if not main then
			return nil, nil, nil
		end
		return sortByX(main:FindFirstChild("Arrows")), sortByX(main:FindFirstChild("Notes")), sortByX(main:FindFirstChild("LongNotes"))
	end

	
	task.spawn(function()
		while running and State.Running do
			if State.Toggles.FF_Auto then
				pcall(function()
					local lanes = getActiveLanes()
					if not lanes then
						return
					end
					local keys = FF_PRESETS[State.Options.FF_Preset].Keys
					local thresh = State.Options.FF_Threshold
					for i = 1, 4 do
						local lane = lanes[i]
						local rec = lane:FindFirstChild("Receptor") or lane:FindFirstChild("Outer") or lane
						local recY = rec.AbsolutePosition.Y + (rec.AbsoluteSize.Y * 0.5)
						local notesFolder = lane:FindFirstChild("Notes") or lane
						local hit = false
						for _, note in ipairs(notesFolder:GetChildren()) do
							if note:IsA("GuiObject") and note.Visible and note.Name ~= "Receptor" and note.Name ~= "Outer" then
								local noteY = note.AbsolutePosition.Y + (note.AbsoluteSize.Y * 0.5)
								if math.abs(noteY - recY) <= thresh then
									hit = true
									break
								end
							end
						end
						if hit ~= (activeKeys[i] == true) then
							activeKeys[i] = hit
							sendKey(keys[i], hit)
						end
					end
				end)
				RunService.Heartbeat:Wait()
			else
				local keys = FF_PRESETS[State.Options.FF_Preset].Keys
				for i, isDown in pairs(activeKeys) do
					if isDown and keys[i] then
						sendKey(keys[i], false)
					end
					activeKeys[i] = false
				end
				task.wait(0.2)
			end
		end
		local keys = FF_PRESETS[State.Options.FF_Preset].Keys
		for i, isDown in pairs(activeKeys) do
			if isDown and keys[i] then
				sendKey(keys[i], false)
			end
		end
	end)

	addToggle("FF_Auto", "Autoplay Notes", function() end)
	addButton("Keybind: " .. FF_PRESETS[State.Options.FF_Preset].Name, function(btn)
		State.Options.FF_Preset = (State.Options.FF_Preset % #FF_PRESETS) + 1
		btn.Text = "Keybind: " .. FF_PRESETS[State.Options.FF_Preset].Name
	end)
	addButton("Hit Window: " .. State.Options.FF_Threshold .. "px", function(btn)
		local steps = { 16, 24, 34 }
		local idx = (table.find(steps, State.Options.FF_Threshold) or 2) % #steps + 1
		State.Options.FF_Threshold = steps[idx]
		btn.Text = "Hit Window: " .. State.Options.FF_Threshold .. "px"
	end)
end

--// 2. Monday Morning Misery (ArrowGui -> [Left/Right].Main.Arrows / Notes / LongNotes)
local MMM_MODES = {
	{ Name = "4K (ASWD)", Keys = { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.W, Enum.KeyCode.D } },
	{ Name = "6K", Keys = { Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L } },
	{ Name = "9K", Keys = { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.Space, Enum.KeyCode.H, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L } },
}
local MMM_SIDES = { "Auto", "Left", "Right" }

local function sortByX(container)
	local items = {}
	if not container then
		return items
	end
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			table.insert(items, child)
		end
	end
	table.sort(items, function(a, b)
		return a.AbsolutePosition.X < b.AbsolutePosition.X
	end)
	return items
end

local function loadMMM()
	local running = true
	local activeKeys = {}
	table.insert(State.Cleanups, function()
		running = false
	end)

	local function resolveSide()
		if State.Options.MMM_Side ~= 1 then
			return MMM_SIDES[State.Options.MMM_Side]
		end
		local side = "Right"
		if getgc then
			pcall(function()
				for _, v in ipairs(getgc(true)) do
					if type(v) == "table" and rawget(v, "ArrowGui") and rawget(v, "PlayerType") then
						side = (rawget(v, "PlayerType") == 1) and "Left" or "Right"
						break
					end
				end
			end)
		end
		return side
	end

	local function getBoard()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local arrowGui = pg and pg:FindFirstChild("ArrowGui")
		if not arrowGui then
			return nil, nil, nil
		end
		local sideFrame = arrowGui:FindFirstChild(resolveSide())
		local main = sideFrame and sideFrame:FindFirstChild("Main")
		if not main then
			return nil, nil, nil
		end
		return sortByX(main:FindFirstChild("Arrows")), sortByX(main:FindFirstChild("Notes")), sortByX(main:FindFirstChild("LongNotes"))
	end

	task.spawn(function()
		while running and State.Running do
			if State.Toggles.MMM_Auto then
				pcall(function()
					local recs, notes, longs = getBoard()
					if not (recs and notes) or #recs == 0 then
						return
					end

					local keys = MMM_MODES[State.Options.MMM_Mode].Keys
					if #recs == 4 then
						pcall(function()
							local opt = getrenv and getrenv()._G and getrenv()._G.PlayerData and getrenv()._G.PlayerData.Options
							if opt and opt.LeftKey and opt.DownKey and opt.UpKey and opt.RightKey then
								keys = { opt.LeftKey, opt.DownKey, opt.UpKey, opt.RightKey }
							end
						end)
					end

					local thresh = State.Options.MMM_Threshold
					for i = 1, math.min(#recs, #notes, #keys) do
						local rec = recs[i]
						local recPos = rec.AbsolutePosition
						local hit = false

						for _, note in ipairs(notes[i]:GetChildren()) do
							if note:IsA("GuiObject") and note.Visible and (note.AbsolutePosition - recPos).Magnitude <= thresh then
								hit = true
								break
							end
						end

						if not hit and longs[i] then
							for _, longNote in ipairs(longs[i]:GetChildren()) do
								if longNote:IsA("GuiObject") and longNote.Visible and (longNote.AbsolutePosition - recPos).Magnitude <= thresh then
									hit = true
									break
								end
							end
						end

						if hit ~= (activeKeys[i] == true) then
							activeKeys[i] = hit
							sendKey(keys[i], hit)
						end
					end
				end)
				RunService.Heartbeat:Wait()
			else
				local keys = MMM_MODES[State.Options.MMM_Mode].Keys
				for i, isDown in pairs(activeKeys) do
					if isDown and keys[i] then
						sendKey(keys[i], false)
					end
					activeKeys[i] = false
				end
				task.wait(0.2)
			end
		end
		local keys = MMM_MODES[State.Options.MMM_Mode].Keys
		for i, isDown in pairs(activeKeys) do
			if isDown and keys[i] then
				sendKey(keys[i], false)
			end
		end
	end)

	addToggle("MMM_Auto", "Autoplay Notes", function() end)
	addButton("Side: " .. MMM_SIDES[State.Options.MMM_Side], function(btn)
		State.Options.MMM_Side = (State.Options.MMM_Side % #MMM_SIDES) + 1
		btn.Text = "Side: " .. MMM_SIDES[State.Options.MMM_Side]
	end)
	addButton("Key Mode: " .. MMM_MODES[State.Options.MMM_Mode].Name, function(btn)
		State.Options.MMM_Mode = (State.Options.MMM_Mode % #MMM_MODES) + 1
		btn.Text = "Key Mode: " .. MMM_MODES[State.Options.MMM_Mode].Name
	end)
	addButton("Hit Window: " .. State.Options.MMM_Threshold .. "px", function(btn)
		local steps = { 22, 32, 44 }
		local idx = (table.find(steps, State.Options.MMM_Threshold) or 2) % #steps + 1
		State.Options.MMM_Threshold = steps[idx]
		btn.Text = "Hit Window: " .. State.Options.MMM_Threshold .. "px"
	end)
end

--// 3. 99 Nights in the Forest
local function loadForest99()
	local running = true
	local origLight = {
		Brightness = Lighting.Brightness,
		FogEnd = Lighting.FogEnd,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
	}

	table.insert(State.Cleanups, function()
		running = false
		clearAllESP()
		pcall(function()
			Lighting.Brightness = origLight.Brightness
			Lighting.FogEnd = origLight.FogEnd
			Lighting.Ambient = origLight.Ambient
			Lighting.OutdoorAmbient = origLight.OutdoorAmbient
		end)
		local _, hum = getCharacter()
		if hum then
			hum.WalkSpeed = 16
		end
	end)

	addToggle("F99_Bright", "Fullbright / No Fog", function(on)
		pcall(function()
			if on then
				Lighting.Brightness = 2.2
				Lighting.FogEnd = 1e6
				Lighting.Ambient = Color3.fromRGB(185, 185, 185)
				Lighting.OutdoorAmbient = Color3.fromRGB(185, 185, 185)
			else
				Lighting.Brightness = origLight.Brightness
				Lighting.FogEnd = origLight.FogEnd
				Lighting.Ambient = origLight.Ambient
				Lighting.OutdoorAmbient = origLight.OutdoorAmbient
			end
		end)
	end)

	addToggle("F99_ESP", "Entity & Loot ESP", function(on)
		if not on then
			clearAllESP()
		end
	end)

	addToggle("F99_Speed", "Sprint Boost (28)", function(on)
		local _, hum = getCharacter()
		if hum then
			hum.WalkSpeed = on and 28 or 16
		end
	end)

	addToggle("F99_InfJump", "Infinite Jump", function() end)

	addConnection(UserInputService.JumpRequest:Connect(function()
		if running and State.Toggles.F99_InfJump then
			local _, hum = getCharacter()
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end))

	task.spawn(function()
		while running and State.Running do
			if State.Toggles.F99_Speed then
				local _, hum = getCharacter()
				if hum and hum.WalkSpeed ~= 28 then
					hum.WalkSpeed = 28
				end
			end
			if State.Toggles.F99_ESP then
				pcall(function()
					local _, _, root = getCharacter()
					local myPos = root and root.Position
					for _, obj in ipairs(workspace:GetDescendants()) do
						if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
							local mdl = obj.Parent
							if not Players:GetPlayerFromCharacter(mdl) and obj.Health > 0 then
								local part = mdl.PrimaryPart or mdl:FindFirstChildWhichIsA("BasePart")
								local dist = (myPos and part) and math.floor((part.Position - myPos).Magnitude) or 0
								if dist <= 350 then
									applyESP(mdl, mdl.Name .. " [" .. dist .. "m]", Color3.fromRGB(255, 80, 80))
								end
							end
						elseif obj:IsA("ProximityPrompt") and obj.Enabled and obj.Parent then
							local part = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstChildWhichIsA("BasePart")
							if part and myPos then
								local dist = math.floor((part.Position - myPos).Magnitude)
								if dist <= 180 then
									local tagName = obj.ObjectText ~= "" and obj.ObjectText or part.Name
									applyESP(part, tagName .. " [" .. dist .. "m]", Color3.fromRGB(255, 200, 50))
								end
							end
						end
					end
				end)
			end
			task.wait(0.5)
		end
	end)
end

--// 4. Murder Mystery 2
local function loadMM2()
	local running = true
	table.insert(State.Cleanups, function()
		running = false
		clearAllESP()
		local _, hum = getCharacter()
		if hum then
			hum.WalkSpeed = 16
		end
	end)

	local function getRole(plr)
		local function hasTool(container, name)
			return container and container:FindFirstChild(name) ~= nil
		end
		if hasTool(plr.Backpack, "Knife") or hasTool(plr.Character, "Knife") then
			return "Murderer", Color3.fromRGB(255, 59, 48)
		elseif hasTool(plr.Backpack, "Gun") or hasTool(plr.Character, "Gun") then
			return "Sheriff", Color3.fromRGB(59, 130, 246)
		end
		return "Innocent", Color3.fromRGB(52, 199, 89)
	end

	addToggle("MM2_ESP", "Role ESP", function(on)
		if not on then
			clearAllESP()
		end
	end)

	addToggle("MM2_Coins", "Auto Collect Coins", function() end)

	addToggle("MM2_Speed", "Speed Boost (24)", function(on)
		local _, hum = getCharacter()
		if hum then
			hum.WalkSpeed = on and 24 or 16
		end
	end)

	addToggle("MM2_Noclip", "Noclip", function() end)

	addButton("Grab Dropped Gun", function()
		pcall(function()
			local gun = workspace:FindFirstChild("GunDrop", true)
			local _, _, root = getCharacter()
			if gun and gun:IsA("BasePart") and root then
				local oldCF = root.CFrame
				root.CFrame = gun.CFrame + Vector3.new(0, 2, 0)
				task.wait(0.15)
				if root and root.Parent then
					root.CFrame = oldCF
				end
			end
		end)
	end)

	addConnection(RunService.Stepped:Connect(function()
		if running and State.Toggles.MM2_Noclip then
			local char = getCharacter()
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end
			end
		end
	end))

	task.spawn(function()
		while running and State.Running do
			if State.Toggles.MM2_Speed then
				local _, hum = getCharacter()
				if hum and hum.WalkSpeed ~= 24 then
					hum.WalkSpeed = 24
				end
			end
			if State.Toggles.MM2_ESP then
				pcall(function()
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= LocalPlayer and plr.Character then
							local role, col = getRole(plr)
							applyESP(plr.Character, plr.Name .. " (" .. role .. ")", col)
						end
					end
					local gun = workspace:FindFirstChild("GunDrop", true)
					if gun and gun:IsA("BasePart") then
						applyESP(gun, "GUN DROP", Color3.fromRGB(250, 204, 21))
					end
				end)
			end
			if State.Toggles.MM2_Coins then
				pcall(function()
					local _, _, root = getCharacter()
					local container = workspace:FindFirstChild("CoinContainer", true)
					if root and container then
						for _, coin in ipairs(container:GetChildren()) do
							if coin:IsA("BasePart") and coin:FindFirstChild("TouchInterest") then
								if firetouchinterest then
									firetouchinterest(root, coin, 0)
									firetouchinterest(root, coin, 1)
								else
									root.CFrame = coin.CFrame
									task.wait(0.12)
								end
								break
							end
						end
					end
				end)
			end
			task.wait(0.35)
		end
	end)
end

--// Module Loader & Switcher
local MODULES = {
	FunkyFriday = { Name = "Funky Friday", Load = loadFunkyFriday },
	MMM = { Name = "MMM", Load = loadMMM },
	Forest99 = { Name = "99 Nights", Load = loadForest99 },
	MM2 = { Name = "MM2", Load = loadMM2 },
}
local ORDER = { "FunkyFriday", "MMM", "Forest99", "MM2" }

local function switchGame(id)
	clearContent()
	State.ActiveGame = id
	local mod = MODULES[id] or MODULES.Forest99
	TitleLabel.Text = mod.Name
	Pill.Text = "HUB • " .. mod.Name
	pcall(mod.Load)
end

addConnection(SwitchButton.MouseButton1Click:Connect(function()
	local idx = table.find(ORDER, State.ActiveGame) or 1
	switchGame(ORDER[(idx % #ORDER) + 1])
end))

pcall(function()
	local env = (getgenv and getgenv()) or _G
	env._LiquidGlassHubCleanup = function()
		State.Running = false
		clearContent()
		for _, conn in ipairs(State.Connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		safeDestroy(ScreenGui)
	end
end)

switchGame(detectGame())
