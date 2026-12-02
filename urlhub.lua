--// Liquid Glass iOS 26 Hub (~7.5 KB) | FF | MMM (ASWD) | 99 Nights | MM2
local P, RS, UIS, L, CG, TS = game:GetService("Players"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("Lighting"), game:GetService("CoreGui"), game:GetService("TweenService")
local LP, VIM = P.LocalPlayer, nil
pcall(function() VIM = game:GetService("VirtualInputManager") end)
pcall(function() local e = (getgenv and getgenv()) or _G if type(e._HubClean) == "function" then e._HubClean() end end)

local S = { Run = true, Game = "Forest99", C = {}, Cln = {}, T = {}, O = { FF_P = 1, FF_T = 24, MMM_M = 1, MMM_T = 32, MMM_S = 1 } }
local function cn(c) if c then table.insert(S.C, c) end return c end
local function kl(i) if i and typeof(i) == "Instance" then pcall(function() i:Destroy() end) end end
local function ch() local c = LP and LP.Character return c, c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart") end
local function tw(o, p, t) pcall(function() TS:Create(o, TweenInfo.new(t or 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), p):Play() end) end
local function key(k, d)
	if VIM then pcall(function() VIM:SendKeyEvent(d, k, false, game) end)
	elseif keypress and keyrelease then pcall(function() if d then keypress(k.Value) else keyrelease(k.Value) end end) end
end
local function mk(cls, pr, par) local o = Instance.new(cls) for k, v in pairs(pr) do o[k] = v end o.Parent = par return o end
local function tx(o, mn, mx, f) o.TextScaled, o.Font = true, f or Enum.Font.GothamMedium mk("UITextSizeConstraint", { MinTextSize = mn or 10, MaxTextSize = mx or 14 }, o) end
local function rd(o, r) mk("UICorner", { CornerRadius = UDim.new(0, r or 14) }, o) end
local function rim(o, th, a1, a2)
	local s = mk("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = th or 1, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(130, 145, 175)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, a1 or 0.35), NumberSequenceKeypoint.new(0.5, 0.78), NumberSequenceKeypoint.new(1, a2 or 0.55) }) }, s)
end
local function fill(o, c1, c2) mk("UIGradient", { Rotation = 125, ColorSequence.new(c1, c2) }, o) end

local GAMES = {
	{ "FunkyFriday", "Funky Friday", { [6447798030] = 1 }, { [2404080894] = 1 } },
	{ "MMM", "MMM", { [7205641391] = 1 }, { [2802559498] = 1 } },
	{ "Forest99", "99 Nights", { [79546208627805] = 1 }, { [7326934954] = 1 } },
	{ "MM2", "MM2", { [142823291] = 1 }, { [66654135] = 1 } },
}
local function detect()
	local pid, gid, pg = game.PlaceId, game.GameId, LP and LP:FindFirstChild("PlayerGui")
	for _, g in ipairs(GAMES) do if g[3][pid] or g[4][gid] then return g[1] end end
	if pg then
		if pg:FindFirstChild("Window") and pg.Window:FindFirstChild("Game") then return "FunkyFriday" end
		if pg:FindFirstChild("ArrowGui") then return "MMM" end
	end
	return (workspace:FindFirstChild("Lobby") and workspace:FindFirstChild("Map")) and "MM2" or "Forest99"
end

local gp = (gethui and select(2, pcall(gethui))) or (select(2, pcall(function() return CG.Name and CG end))) or LP:WaitForChild("PlayerGui", 5)
local SG = mk("ScreenGui", { Name = "LiquidGlassHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true }, gp)
local Main = mk("Frame", { Size = UDim2.fromScale(0.42, 0.64), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(18, 20, 26), BackgroundTransparency = 0.22, BorderSizePixel = 0 }, SG)
rd(Main, 22) rim(Main, 1.5, 0.2, 0.5) fill(Main, Color3.fromRGB(32, 36, 48), Color3.fromRGB(10, 11, 16))
mk("UIAspectRatioConstraint", { AspectRatio = 0.86, AspectType = Enum.AspectType.ScaleWithParentSize }, Main)
mk("UISizeConstraint", { MinSize = Vector2.new(240, 278), MaxSize = Vector2.new(390, 450) }, Main)

local Top = mk("Frame", { Size = UDim2.fromScale(0.94, 0.13), Position = UDim2.fromScale(0.03, 0.025), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.91, BorderSizePixel = 0 }, Main)
rd(Top, 16) rim(Top, 1, 0.4, 0.7)
rd(mk("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromScale(0.045, 0.5), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromRGB(52, 199, 89) }, Top), 99)
local Title = mk("TextLabel", { Size = UDim2.fromScale(0.58, 0.72), Position = UDim2.fromScale(0.1, 0.14), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(248, 250, 255), TextXAlignment = Enum.TextXAlignment.Left, Text = "HUB" }, Top)
tx(Title, 10, 14, Enum.Font.GothamBold)
local Sw = mk("TextButton", { Size = UDim2.fromScale(0.17, 0.66), Position = UDim2.fromScale(0.7, 0.17), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, TextColor3 = Color3.fromRGB(220, 230, 255), Text = "Game" }, Top)
rd(Sw, 10) rim(Sw, 0.9, 0.45, 0.75) tx(Sw, 9, 12)
local Min = mk("TextButton", { Size = UDim2.fromScale(0.095, 0.66), Position = UDim2.fromScale(0.885, 0.17), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, TextColor3 = Color3.fromRGB(245, 245, 250), Text = "–" }, Top)
rd(Min, 10) rim(Min, 0.9, 0.45, 0.75) tx(Min, 11, 16, Enum.Font.GothamBold)

local Scroll = mk("ScrollingFrame", { Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.175), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(160, 175, 205), ScrollBarImageTransparency = 0.45, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, Main)
mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Scroll)
mk("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4) }, Scroll)

local Pill = mk("TextButton", { Size = UDim2.fromScale(0.2, 0.068), Position = UDim2.fromScale(0.03, 0.12), BackgroundColor3 = Color3.fromRGB(20, 23, 30), BackgroundTransparency = 0.2, TextColor3 = Color3.fromRGB(245, 250, 255), Text = "HUB", Visible = false }, SG)
rd(Pill, 99) rim(Pill, 1.4, 0.25, 0.55) fill(Pill, Color3.fromRGB(36, 42, 56), Color3.fromRGB(14, 16, 22)) tx(Pill, 10, 14, Enum.Font.GothamBold)
mk("UISizeConstraint", { MinSize = Vector2.new(82, 32), MaxSize = Vector2.new(148, 42) }, Pill)

local function drag(h, t, tap)
	local dr, di, sp, si, mv
	cn(h.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dr, mv, di, si, sp = true, false, i, i.Position, t.Position end end))
	cn(UIS.InputChanged:Connect(function(i) if dr and (i == di or i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then local d = i.Position - si if d.Magnitude > 6 then mv = true end t.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y) end end))
	cn(UIS.InputEnded:Connect(function(i) if dr and (i == di or i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then dr = false if not mv and tap then tap() end end end))
end
drag(Top, Main) drag(Pill, Pill, function() Pill.Visible = false Main.Visible = true end)
cn(Min.MouseButton1Click:Connect(function() Main.Visible = false Pill.Visible = true end))

local function clrUI() for _, f in ipairs(S.Cln) do pcall(f) end table.clear(S.Cln) table.clear(S.T) for _, c in ipairs(Scroll:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
local function tog(id, lbl, cb)
	S.T[id] = false
	local r = mk("TextButton", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.92, Text = "", AutoButtonColor = false }, Scroll)
	rd(r, 14) rim(r, 1, 0.45, 0.78)
	tx(mk("TextLabel", { Size = UDim2.fromScale(0.7, 0.76), Position = UDim2.fromScale(0.05, 0.12), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(242, 245, 252), TextXAlignment = Enum.TextXAlignment.Left, Text = lbl }, r), 10, 14)
	local tr = mk("Frame", { Size = UDim2.fromOffset(40, 22), Position = UDim2.new(0.95, 0, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromRGB(58, 58, 62), BackgroundTransparency = 0.15 }, r) rd(tr, 99)
	local kn = mk("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 2, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1) }, tr) rd(kn, 99)
	cn(r.MouseButton1Click:Connect(function()
		local v = not S.T[id] S.T[id] = v
		tw(tr, { BackgroundColor3 = v and Color3.fromRGB(52, 199, 89) or Color3.fromRGB(58, 58, 62) })
		tw(kn, { Position = v and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) })
		pcall(cb, v)
	end))
end
local function btn(lbl, cb)
	local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.89, TextColor3 = Color3.fromRGB(235, 242, 255), Text = lbl, AutoButtonColor = false }, Scroll)
	rd(b, 14) rim(b, 1, 0.4, 0.72) tx(b, 10, 14)
	cn(b.MouseButton1Click:Connect(function() tw(b, { BackgroundTransparency = 0.78 }, 0.08) task.delay(0.1, function() tw(b, { BackgroundTransparency = 0.89 }, 0.15) end) pcall(cb, b) end))
end
local function esp(t, text, col)
	if not t or not t:IsA("Instance") then return end
	local h = t:FindFirstChild("_H") or mk("Highlight", { Name = "_H", FillTransparency = 0.65, OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, t)
	h.FillColor, h.OutlineColor = col, col
	local ad = t:IsA("Model") and (t.PrimaryPart or t:FindFirstChildWhichIsA("BasePart")) or t
	if ad and ad:IsA("BasePart") then
		local bb = t:FindFirstChild("_T") or mk("BillboardGui", { Name = "_T", Size = UDim2.fromOffset(100, 22), StudsOffset = Vector3.new(0, 2.5, 0), AlwaysOnTop = true, Adornee = ad }, t)
		local l = bb:FindFirstChild("L") or mk("TextLabel", { Name = "L", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextStrokeTransparency = 0.2 }, bb)
		tx(l, 9, 13) l.TextColor3, l.Text = col, text
	end
end
local function clrESP() for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "_H" or d.Name == "_T" then kl(d) end end end

--// 1. Funky Friday
local FF_P = { { "DFJK", { Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K } }, { "ASWD", { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.W, Enum.KeyCode.D } }, { "Arrows", { Enum.KeyCode.Left, Enum.KeyCode.Down, Enum.KeyCode.Up, Enum.KeyCode.Right } } }
local function loadFF()
	local run, dn = true, {} table.insert(S.Cln, function() run = false end)
	local function lanes()
		local pg = LP:FindFirstChild("PlayerGui") local gf = pg and pg:FindFirstChild("Window") and pg.Window:FindFirstChild("Game") local f = gf and gf:FindFirstChild("Fields") if not f then return end
		local ps = gf:FindFirstChild("PlayerSide")
		for _, sn in ipairs({ "Left", "Right" }) do
			local sd = f:FindFirstChild(sn) local inn = sd and sd:FindFirstChild("Inner")
			if inn and sd.Visible then
				local l = {} for i = 1, 4 do l[i] = inn:FindFirstChild("Lane" .. i) or inn:FindFirstChild(tostring(i)) end
				if #l == 4 and ((ps and ps.Value == sn) or sd:GetAttribute("IsLocal") or sn == "Right") then return l end
			end
		end
		for _, sn in ipairs({ "Left", "Right" }) do
			local sd = f:FindFirstChild(sn) local inn = sd and sd:FindFirstChild("Inner")
			if inn and sd.Visible then local l = {} for i = 1, 4 do l[i] = inn:FindFirstChild("Lane" .. i) or inn:FindFirstChild(tostring(i)) end if #l == 4 then return l end end
		end
	end
	task.spawn(function()
		while run and S.Run do
			if S.T.FF_A then
				pcall(function()
					local ls = lanes() if not ls then return end
					local ks, th = FF_P[S.O.FF_P][2], S.O.FF_T
					for i = 1, 4 do
						local ln = ls[i] local rec = ln:FindFirstChild("Receptor") or ln:FindFirstChild("Outer") or ln
						local ry, nf, hit = rec.AbsolutePosition.Y + rec.AbsoluteSize.Y * 0.5, ln:FindFirstChild("Notes") or ln, false
						for _, n in ipairs(nf:GetChildren()) do
							if n:IsA("GuiObject") and n.Visible and n.Name ~= "Receptor" and n.Name ~= "Outer" and math.abs((n.AbsolutePosition.Y + n.AbsoluteSize.Y * 0.5) - ry) <= th then hit = true break end
						end
						if hit ~= (dn[i] == true) then dn[i] = hit key(ks[i], hit) end
					end
				end)
				RS.Heartbeat:Wait()
			else
				for i, d in pairs(dn) do if d then key(FF_P[S.O.FF_P][2][i], false) dn[i] = false end end
				task.wait(0.2)
			end
		end
		for i, d in pairs(dn) do if d then key(FF_P[S.O.FF_P][2][i], false) end end
	end)
	tog("FF_A", "Autoplay Notes", function() end)
	btn("Keybind: " .. FF_P[S.O.FF_P][1], function(b) S.O.FF_P = S.O.FF_P % 3 + 1 b.Text = "Keybind: " .. FF_P[S.O.FF_P][1] end)
	btn("Hit Window: " .. S.O.FF_T .. "px", function(b) local t = { 16, 24, 34 } S.O.FF_T = t[(table.find(t, S.O.FF_T) or 2) % 3 + 1] b.Text = "Hit Window: " .. S.O.FF_T .. "px" end)
end

--// 2. Monday Morning Misery (ArrowGui -> [Left/Right].Main.Arrows & Notes[i])
local MMM_M = {
	{ "4K (ASWD)", { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.W, Enum.KeyCode.D } },
	{ "6K", { Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L } },
	{ "9K", { Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D, Enum.KeyCode.F, Enum.KeyCode.Space, Enum.KeyCode.H, Enum.KeyCode.J, Enum.KeyCode.K, Enum.KeyCode.L } },
}
local MMM_S = { "Auto", "Left", "Right" }
local function sortX(p)
	local t = {} if not p then return t end
	for _, c in ipairs(p:GetChildren()) do if c:IsA("GuiObject") then table.insert(t, c) end end
	table.sort(t, function(a, b) return a.AbsolutePosition.X < b.AbsolutePosition.X end)
	return t
end
local function loadMMM()
	local run, dn = true, {} table.insert(S.Cln, function() run = false end)
	local function getSide()
		if S.O.MMM_S ~= 1 then return MMM_S[S.O.MMM_S] end
		local side = "Right"
		if getgc then
			pcall(function()
				for _, v in ipairs(getgc(true)) do
					if type(v) == "table" and rawget(v, "ArrowGui") and rawget(v, "PlayerType") then
						side = rawget(v, "PlayerType") == 1 and "Left" or "Right" break
					end
				end
			end)
		end
		return side
	end
	local function getBoard()
		local pg = LP:FindFirstChild("PlayerGui") local ag = pg and pg:FindFirstChild("ArrowGui")
		if not ag then return end
		local sf = ag:FindFirstChild(getSide()) local m = sf and sf:FindFirstChild("Main")
		if not m then return end
		return sortX(m:FindFirstChild("Arrows")), sortX(m:FindFirstChild("Notes")), sortX(m:FindFirstChild("LongNotes"))
	end
	task.spawn(function()
		while run and S.Run do
			if S.T.MMM_A then
				pcall(function()
					local recs, notes, longs = getBoard()
					if not (recs and notes) or #recs == 0 then return end
					local ks = MMM_M[S.O.MMM_M][2]
					if #recs == 4 then
						pcall(function()
							local opt = getrenv and getrenv()._G and getrenv()._G.PlayerData and getrenv()._G.PlayerData.Options
							if opt and opt.LeftKey then ks = { opt.LeftKey, opt.DownKey, opt.UpKey, opt.RightKey } end
						end)
					end
					local th = S.O.MMM_T
					for i = 1, math.min(#recs, #notes, #ks) do
						local rec, hit = recs[i], false
						local rp = rec.AbsolutePosition
						for _, n in ipairs(notes[i]:GetChildren()) do
							if n:IsA("GuiObject") and n.Visible and (n.AbsolutePosition - rp).Magnitude <= th then hit = true break end
						end
						if not hit and longs[i] then
							for _, ln in ipairs(longs[i]:GetChildren()) do
								if ln:IsA("GuiObject") and ln.Visible and (ln.AbsolutePosition - rp).Magnitude <= th then hit = true break end
							end
						end
						if hit ~= (dn[i] == true) then dn[i] = hit key(ks[i], hit) end
					end
				end)
				RS.Heartbeat:Wait()
			else
				local ks = MMM_M[S.O.MMM_M][2] for i, d in pairs(dn) do if d and ks[i] then key(ks[i], false) end dn[i] = false end
				task.wait(0.2)
			end
		end
		local ks = MMM_M[S.O.MMM_M][2] for i, d in pairs(dn) do if d and ks[i] then key(ks[i], false) end end
	end)
	tog("MMM_A", "Autoplay Notes", function() end)
	btn("Side: " .. MMM_S[S.O.MMM_S], function(b) S.O.MMM_S = S.O.MMM_S % 3 + 1 b.Text = "Side: " .. MMM_S[S.O.MMM_S] end)
	btn("Key Mode: " .. MMM_M[S.O.MMM_M][1], function(b) S.O.MMM_M = S.O.MMM_M % 3 + 1 b.Text = "Key Mode: " .. MMM_M[S.O.MMM_M][1] end)
	btn("Hit Window: " .. S.O.MMM_T .. "px", function(b) local t = { 22, 32, 44 } S.O.MMM_T = t[(table.find(t, S.O.MMM_T) or 2) % 3 + 1] b.Text = "Hit Window: " .. S.O.MMM_T .. "px" end)
end

--// 3. 99 Nights in the Forest
local function loadF99()
	local run, og = true, { L.Brightness, L.FogEnd, L.Ambient, L.OutdoorAmbient }
	table.insert(S.Cln, function() run = false clrESP() pcall(function() L.Brightness, L.FogEnd, L.Ambient, L.OutdoorAmbient = og[1], og[2], og[3], og[4] end) local _, h = ch() if h then h.WalkSpeed = 16 end end)
	tog("F_B", "Fullbright / No Fog", function(on) pcall(function() if on then L.Brightness, L.FogEnd, L.Ambient, L.OutdoorAmbient = 2.2, 1e6, Color3.fromRGB(185, 185, 185), Color3.fromRGB(185, 185, 185) else L.Brightness, L.FogEnd, L.Ambient, L.OutdoorAmbient = og[1], og[2], og[3], og[4] end end) end)
	tog("F_E", "Entity & Loot ESP", function(on) if not on then clrESP() end end)
	tog("F_S", "Sprint Boost (28)", function(on) local _, h = ch() if h then h.WalkSpeed = on and 28 or 16 end end)
	tog("F_J", "Infinite Jump", function() end)
	cn(UIS.JumpRequest:Connect(function() if run and S.T.F_J then local _, h = ch() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end end))
	task.spawn(function()
		while run and S.Run do
			if S.T.F_S then local _, h = ch() if h and h.WalkSpeed ~= 28 then h.WalkSpeed = 28 end end
			if S.T.F_E then
				pcall(function()
					local _, _, r = ch() local mp = r and r.Position
					for _, o in ipairs(workspace:GetDescendants()) do
						if o:IsA("Humanoid") and o.Parent and o.Parent:IsA("Model") and not P:GetPlayerFromCharacter(o.Parent) and o.Health > 0 then
							local p = o.Parent.PrimaryPart or o.Parent:FindFirstChildWhichIsA("BasePart")
							local d = (mp and p) and math.floor((p.Position - mp).Magnitude) or 0
							if d <= 350 then esp(o.Parent, o.Parent.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 80, 80)) end
						elseif o:IsA("ProximityPrompt") and o.Enabled and o.Parent then
							local p = o.Parent:IsA("BasePart") and o.Parent or o.Parent:FindFirstChildWhichIsA("BasePart")
							if p and mp then local d = math.floor((p.Position - mp).Magnitude) if d <= 180 then esp(p, (o.ObjectText ~= "" and o.ObjectText or p.Name) .. " [" .. d .. "m]", Color3.fromRGB(255, 200, 50)) end end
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
	local run = true table.insert(S.Cln, function() run = false clrESP() local _, h = ch() if h then h.WalkSpeed = 16 end end)
	local function role(plr)
		local function has(c, n) return c and c:FindFirstChild(n) ~= nil end
		if has(plr.Backpack, "Knife") or has(plr.Character, "Knife") then return "Murderer", Color3.fromRGB(255, 59, 48)
		elseif has(plr.Backpack, "Gun") or has(plr.Character, "Gun") then return "Sheriff", Color3.fromRGB(59, 130, 246) end
		return "Innocent", Color3.fromRGB(52, 199, 89)
	end
	tog("M_E", "Role ESP", function(on) if not on then clrESP() end end)
	tog("M_C", "Auto Collect Coins", function() end)
	tog("M_S", "Speed Boost (24)", function(on) local _, h = ch() if h then h.WalkSpeed = on and 24 or 16 end end)
	tog("M_N", "Noclip", function() end)
	btn("Grab Dropped Gun", function()
		pcall(function() local g, _, r = workspace:FindFirstChild("GunDrop", true), ch() if g and g:IsA("BasePart") and r then local o = r.CFrame r.CFrame = g.CFrame + Vector3.new(0, 2, 0) task.wait(0.15) if r and r.Parent then r.CFrame = o end end end)
	end)
	cn(RS.Stepped:Connect(function() if run and S.T.M_N then local c = ch() if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end end end))
	task.spawn(function()
		while run and S.Run do
			if S.T.M_S then local _, h = ch() if h and h.WalkSpeed ~= 24 then h.WalkSpeed = 24 end end
			if S.T.M_E then
				pcall(function()
					for _, plr in ipairs(P:GetPlayers()) do if plr ~= LP and plr.Character then local rl, col = role(plr) esp(plr.Character, plr.Name .. " (" .. rl .. ")", col) end end
					local g = workspace:FindFirstChild("GunDrop", true) if g and g:IsA("BasePart") then esp(g, "GUN DROP", Color3.fromRGB(250, 204, 21)) end
				end)
			end
			if S.T.M_C then
				pcall(function()
					local _, _, r = ch() local cc = workspace:FindFirstChild("CoinContainer", true)
					if r and cc then for _, c in ipairs(cc:GetChildren()) do if c:IsA("BasePart") and c:FindFirstChild("TouchInterest") then if firetouchinterest then firetouchinterest(r, c, 0) firetouchinterest(r, c, 1) else r.CFrame = c.CFrame task.wait(0.12) end break end end end
				end)
			end
			task.wait(0.35)
		end
	end)
end

local MODS = { FunkyFriday = { "Funky Friday", loadFF }, MMM = { "MMM", loadMMM }, Forest99 = { "99 Nights", loadF99 }, MM2 = { "MM2", loadMM2 } }
local ORD = { "FunkyFriday", "MMM", "Forest99", "MM2" }
local function switch(id) clrUI() S.Game = id local m = MODS[id] or MODS.Forest99 Title.Text, Pill.Text = m[1], "HUB • " .. m[1] pcall(m[2]) end
cn(Sw.MouseButton1Click:Connect(function() switch(ORD[(table.find(ORD, S.Game) or 1) % 4 + 1]) end))
pcall(function() local e = (getgenv and getgenv()) or _G e._HubClean = function() S.Run = false clrUI() for _, c in ipairs(S.C) do pcall(function() c:Disconnect() end) end kl(SG) end end)
switch(detect())
