--[[
	FLY v0.1  (LocalScript)
	Dat vao StarterPlayer > StarterPlayerScripts (hoac StarterGui).

	- Vien UI: gradient 2 mau hoa vao nhau (mac dinh tim + hong, kieu galaxy), xoay cham
	- Nut trai: Home (main) / Settings (banh rang)
	- Nut phai: FLY on/off, Len/Xuong, + / - toc do
	- Keo thanh tieu de de di chuyen UI, bam nut "-" tren tieu de de dong/mo
	- Bay duoc ca luc dang ngoi tren ghe
	- Phim tat: F = bat/tat fly, E = len, Q = xuong
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

------------------------------------------------------------
-- Trang thai
------------------------------------------------------------
local flying = false
local speed = 50
local MIN_SPEED, MAX_SPEED = 5, 300

local btnUp, btnDown = false, false
local keyUp, keyDown = false, false

local theme = {
	bg = Color3.fromRGB(18, 14, 34),
	b1 = Color3.fromRGB(150, 70, 255), -- tim
	b2 = Color3.fromRGB(255, 80, 190), -- hong
}

local sel = "b1" -- mau dang chinh trong Settings
local page = "home"

------------------------------------------------------------
-- Helper
------------------------------------------------------------
local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function lum(c)
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end

local function onRelease(input, fn)
	local conn
	conn = input.Changed:Connect(function()
		if input.UserInputState == Enum.UserInputState.End then
			conn:Disconnect()
			fn()
		end
	end)
end

local textObjs, panelObjs, trackObjs, accentGrads = {}, {}, {}, {}
local active = {}

local refreshColors -- khai bao truoc
local updateUI

------------------------------------------------------------
-- ScreenGui + khung chinh
------------------------------------------------------------
local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("FlyV01")
if old then
	old:Destroy()
end

local gui = make("ScreenGui", {
	Name = "FlyV01",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
	IgnoreGuiInset = true,
}, playerGui)

local FULL = UDim2.fromOffset(262, 172)
local MINI = UDim2.fromOffset(124, 30)

local main = make("Frame", {
	Name = "Main",
	Size = MINI,
	Position = UDim2.fromOffset(24, 120),
	BackgroundColor3 = theme.bg,
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Active = true,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, main)

local stroke = make("UIStroke", {
	Thickness = 2.4,
	Color = Color3.new(1, 1, 1),
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, main)
local grad = make("UIGradient", { Rotation = 0 }, stroke)

------------------------------------------------------------
-- Widget helpers
------------------------------------------------------------
local function newLabel(parent, text, pos, size, textSize, align)
	local l = make("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = textSize,
		Position = pos,
		Size = size,
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = align or Enum.TextXAlignment.Center,
	}, parent)
	table.insert(textObjs, l)
	return l
end

local pressInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function newButton(parent, text, pos, size, textSize)
	local b = make("TextButton", {
		AutoButtonColor = false,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = textSize or 14,
		Position = pos,
		Size = size,
		BackgroundColor3 = Color3.fromRGB(50, 50, 60),
		TextColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
	local sc = make("UIScale", { Scale = 1 }, b)
	b.InputBegan:Connect(function(input)
		if isPress(input) then
			TweenService:Create(sc, pressInfo, { Scale = 0.92 }):Play()
			onRelease(input, function()
				TweenService:Create(sc, pressInfo, { Scale = 1 }):Play()
			end)
		end
	end)
	table.insert(textObjs, b)
	table.insert(panelObjs, b)
	return b
end

------------------------------------------------------------
-- Thanh tieu de (keo de di chuyen) + dong/mo
------------------------------------------------------------
local title = make("Frame", {
	Name = "Title",
	Size = UDim2.new(1, 0, 0, 30),
	BackgroundTransparency = 1,
	Active = true,
}, main)

newLabel(title, "FLY v0.1", UDim2.fromOffset(12, 0), UDim2.new(1, -48, 1, 0), 13, Enum.TextXAlignment.Left)

local collapseBtn = newButton(title, "-", UDim2.new(1, -30, 0, 5), UDim2.fromOffset(22, 20), 14)

local collapsed = true
local openInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function setCollapsed(state)
	collapsed = state
	TweenService:Create(main, openInfo, { Size = state and MINI or FULL }):Play()
	collapseBtn.Text = state and "+" or "-"
end

collapseBtn.Activated:Connect(function()
	setCollapsed(not collapsed)
end)

-- keo UI
do
	local dragging, dragStart, startPos = false, nil, nil
	title.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			onRelease(input, function()
				dragging = false
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			local sz = gui.AbsoluteSize
			local x = math.clamp(startPos.X.Offset + d.X, 0, math.max(0, sz.X - 60))
			local y = math.clamp(startPos.Y.Offset + d.Y, 0, math.max(0, sz.Y - 40))
			TweenService:Create(main, TweenInfo.new(0.06, Enum.EasingStyle.Linear), {
				Position = UDim2.fromOffset(x, y),
			}):Play()
		end
	end)
end

------------------------------------------------------------
-- Thanh ben trai: Home + Settings
------------------------------------------------------------
local homeTab = newButton(main, "🏠", UDim2.fromOffset(8, 38), UDim2.fromOffset(34, 34), 16)
local gearTab = newButton(main, "⚙️", UDim2.fromOffset(8, 78), UDim2.fromOffset(34, 34), 16)

local content = make("Frame", {
	Name = "Content",
	Position = UDim2.fromOffset(50, 36),
	Size = UDim2.fromOffset(204, 130),
	BackgroundTransparency = 1,
}, main)

local homePage = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, content)
local settingsPage = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, content)

------------------------------------------------------------
-- HOME: thong tin ben trai, nut ben phai
------------------------------------------------------------
local cap = newLabel(homePage, "SPEED", UDim2.fromOffset(4, 4), UDim2.fromOffset(108, 14), 11, Enum.TextXAlignment.Left)
cap.TextTransparency = 0.45
local speedLabel = newLabel(homePage, tostring(speed), UDim2.fromOffset(4, 18), UDim2.fromOffset(108, 38), 30, Enum.TextXAlignment.Left)

local statusLabel = make("TextLabel", {
	BackgroundTransparency = 1,
	Text = "● OFF",
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	Position = UDim2.fromOffset(4, 62),
	Size = UDim2.fromOffset(108, 16),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = Color3.new(1, 1, 1),
}, homePage)

local hint = newLabel(homePage, "Hold UP / DOWN to move\nF fly  |  E up  |  Q down", UDim2.fromOffset(4, 84), UDim2.fromOffset(108, 40), 10, Enum.TextXAlignment.Left)
hint.TextTransparency = 0.5
hint.TextWrapped = true
hint.TextYAlignment = Enum.TextYAlignment.Top
hint.Font = Enum.Font.Gotham

-- Khu 1: FLY (goc tren phai)
local flyBtn = newButton(homePage, "FLY: OFF", UDim2.fromOffset(118, 2), UDim2.fromOffset(86, 36), 14)
local flyGrad = make("UIGradient", { Enabled = false, Rotation = 20 }, flyBtn)

-- Khu 2: Len / Xuong
local upBtn = newButton(homePage, "▲", UDim2.fromOffset(118, 46), UDim2.fromOffset(41, 36), 16)
local downBtn = newButton(homePage, "▼", UDim2.fromOffset(163, 46), UDim2.fromOffset(41, 36), 16)

-- Khu 3: + / - toc do
local plusBtn = newButton(homePage, "+", UDim2.fromOffset(118, 90), UDim2.fromOffset(41, 36), 20)
local minusBtn = newButton(homePage, "-", UDim2.fromOffset(163, 90), UDim2.fromOffset(41, 36), 22)

local function changeSpeed(d)
	speed = math.clamp(speed + d, MIN_SPEED, MAX_SPEED)
	speedLabel.Text = tostring(speed)
end

local function repeatButton(btn, delta)
	btn.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		local held = true
		changeSpeed(delta)
		onRelease(input, function()
			held = false
		end)
		task.spawn(function()
			task.wait(0.4)
			while held do
				changeSpeed(delta)
				task.wait(0.06)
			end
		end)
	end)
end
repeatButton(plusBtn, 5)
repeatButton(minusBtn, -5)

local function holdButton(btn, setter)
	btn.InputBegan:Connect(function(input)
		if isPress(input) then
			setter(true)
			onRelease(input, function()
				setter(false)
			end)
		end
	end)
end
holdButton(upBtn, function(v) btnUp = v end)
holdButton(downBtn, function(v) btnDown = v end)

------------------------------------------------------------
-- SETTINGS: mau GUI + 2 mau vien (RGB)
------------------------------------------------------------
local chipNames = { { "bg", "GUI" }, { "b1", "Edge 1" }, { "b2", "Edge 2" } }
local chips = {}
local sliderUpdaters = {}

local swatch = make("Frame", {
	Position = UDim2.fromOffset(170, 38),
	Size = UDim2.fromOffset(34, 82),
	BackgroundColor3 = theme[sel],
	BorderSizePixel = 0,
}, settingsPage)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, swatch)
make("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), Transparency = 0.6 }, swatch)

local function selectTarget(name)
	sel = name
	for key, chip in pairs(chips) do
		active[chip] = (key == name)
	end
	for _, f in ipairs(sliderUpdaters) do
		f()
	end
	swatch.BackgroundColor3 = theme[sel]
	refreshColors()
end

for i, info in ipairs(chipNames) do
	local chip = newButton(settingsPage, info[2], UDim2.fromOffset((i - 1) * 70, 2), UDim2.fromOffset(64, 24), 11)
	chips[info[1]] = chip
	chip.Activated:Connect(function()
		selectTarget(info[1])
	end)
end

local function makeSlider(y, letter, channelIndex)
	newLabel(settingsPage, letter, UDim2.fromOffset(0, y), UDim2.fromOffset(14, 16), 11)

	local bar = make("Frame", {
		Position = UDim2.fromOffset(20, y + 2),
		Size = UDim2.fromOffset(110, 12),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(40, 40, 50),
	}, settingsPage)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	table.insert(trackObjs, bar)

	local fill = make("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, bar)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local fg = make("UIGradient", {}, fill)
	table.insert(accentGrads, fg)

	local knob = make("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, -7, 0.5, -7),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 2,
	}, bar)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)

	local valLabel = newLabel(settingsPage, "0", UDim2.fromOffset(134, y), UDim2.fromOffset(32, 16), 11)

	local function chans()
		local c = theme[sel]
		return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	end

	local function refresh()
		local v = chans()[channelIndex]
		fill.Size = UDim2.new(v / 255, 0, 1, 0)
		knob.Position = UDim2.new(v / 255, -7, 0.5, -7)
		valLabel.Text = tostring(v)
	end
	table.insert(sliderUpdaters, refresh)

	local function setFromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
		local rgb = chans()
		rgb[channelIndex] = math.floor(rel * 255 + 0.5)
		theme[sel] = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
		swatch.BackgroundColor3 = theme[sel]
		refresh()
		refreshColors()
	end

	local dragging = false
	bar.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			setFromX(input.Position.X)
			onRelease(input, function()
				dragging = false
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
end

makeSlider(40, "R", 1)
makeSlider(70, "G", 2)
makeSlider(100, "B", 3)

------------------------------------------------------------
-- Doi trang
------------------------------------------------------------
local function setPage(name)
	page = name
	homePage.Visible = (name == "home")
	settingsPage.Visible = (name == "settings")
	active[homeTab] = (name == "home")
	active[gearTab] = (name == "settings")
	refreshColors()
end
homeTab.Activated:Connect(function() setPage("home") end)
gearTab.Activated:Connect(function() setPage("settings") end)

------------------------------------------------------------
-- Ap mau
------------------------------------------------------------
refreshColors = function()
	local bright = lum(theme.bg) > 0.6
	local txt = bright and Color3.fromRGB(20, 20, 30) or Color3.new(1, 1, 1)
	local panel = theme.bg:Lerp(bright and Color3.new(0, 0, 0) or Color3.new(1, 1, 1), 0.1)

	main.BackgroundColor3 = theme.bg

	local seq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.b1),
		ColorSequenceKeypoint.new(0.5, theme.b2),
		ColorSequenceKeypoint.new(1, theme.b1),
	})
	grad.Color = seq

	local seq2 = ColorSequence.new(theme.b1, theme.b2)
	for _, g in ipairs(accentGrads) do
		g.Color = seq2
	end
	flyGrad.Color = seq2

	for _, o in ipairs(textObjs) do
		o.TextColor3 = txt
	end
	for _, b in ipairs(panelObjs) do
		if active[b] then
			b.BackgroundColor3 = theme.b1:Lerp(theme.bg, 0.3)
			b.TextColor3 = Color3.new(1, 1, 1)
		else
			b.BackgroundColor3 = panel
		end
	end
	for _, t in ipairs(trackObjs) do
		t.BackgroundColor3 = panel:Lerp(txt, 0.12)
	end

	flyGrad.Enabled = flying
	if flying then
		flyBtn.BackgroundColor3 = Color3.new(1, 1, 1)
		flyBtn.TextColor3 = Color3.new(1, 1, 1)
	end

	statusLabel.TextColor3 = flying and theme.b2 or txt:Lerp(theme.bg, 0.45)
end

updateUI = function()
	active[flyBtn] = flying
	flyBtn.Text = flying and "FLY: ON" or "FLY: OFF"
	refreshColors()
end

------------------------------------------------------------
-- FLY logic
------------------------------------------------------------
local lv, ao, att

local function getParts()
	local char = player.Character
	if not char then
		return
	end
	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local function cleanupFly()
	if lv then lv:Destroy() lv = nil end
	if ao then ao:Destroy() ao = nil end
	if att then att:Destroy() att = nil end
end

local function setupFly(root)
	cleanupFly()
	att = make("Attachment", { Name = "FlyAtt" }, root)
	lv = make("LinearVelocity", {
		Attachment0 = att,
		RelativeTo = Enum.ActuatorRelativeTo.World,
		VelocityConstraintMode = Enum.VelocityConstraintMode.Vector,
		MaxForce = math.huge,
		VectorVelocity = Vector3.zero,
	}, root)
	ao = make("AlignOrientation", {
		Attachment0 = att,
		Mode = Enum.OrientationAlignmentMode.OneAttachment,
		MaxTorque = math.huge,
		Responsiveness = 40,
		RigidityEnabled = false,
		CFrame = root.CFrame,
	}, root)
end

local function setFlying(state)
	local _, hum, root = getParts()
	if state and not (hum and root) then
		state = false
	end
	flying = state
	if state then
		setupFly(root)
	else
		cleanupFly()
		if hum then
			hum.PlatformStand = false
		end
	end
	updateUI()
end

flyBtn.Activated:Connect(function()
	setFlying(not flying)
end)

-- Huong di chuyen (theo camera, ho tro PC + mobile)
local controls
task.spawn(function()
	local ok, res = pcall(function()
		return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls()
	end)
	if ok then
		controls = res
	end
end)

local function getMoveVector()
	if controls then
		local ok, v = pcall(function()
			return controls:GetMoveVector()
		end)
		if ok and typeof(v) == "Vector3" then
			return v
		end
	end
	local x = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
	local z = (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
	return Vector3.new(x, 0, z)
end

local lastStatus = ""

RunService.RenderStepped:Connect(function()
	-- vien galaxy xoay cham
	grad.Rotation = (os.clock() * 45) % 360

	local _, hum, root = getParts()
	if not (hum and root) then
		return
	end

	local seated = hum.SeatPart ~= nil
	local up = btnUp or keyUp
	local down = btnDown or keyDown
	local vy = (up and 1 or 0) - (down and 1 or 0)

	if flying then
		if not (lv and lv.Parent and ao) then
			setupFly(root)
		end

		local cam = workspace.CurrentCamera
		local dir = cam.CFrame:VectorToWorldSpace(getMoveVector())
		lv.VectorVelocity = dir * speed + Vector3.new(0, vy * speed, 0)

		if seated then
			-- ngoi tren ghe van bay: de ghe keo theo, khong khoa xoay nguoi
			ao.Enabled = false
			hum.PlatformStand = false
		else
			hum.PlatformStand = true
			ao.Enabled = true
			local look = cam.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.01 then
				ao.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
			end
		end
	elseif vy ~= 0 then
		-- khong fly van day len/xuong duoc
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, vy * speed, v.Z)
	end

	local status = (flying and "● ON" or "● OFF") .. (seated and "  · seated" or "")
	if status ~= lastStatus then
		lastStatus = status
		statusLabel.Text = status
	end
end)

-- Phim tat
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		setFlying(not flying)
	elseif input.KeyCode == Enum.KeyCode.E then
		keyUp = true
	elseif input.KeyCode == Enum.KeyCode.Q then
		keyDown = true
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.E then
		keyUp = false
	elseif input.KeyCode == Enum.KeyCode.Q then
		keyDown = false
	end
end)

-- Hoi sinh -> tat fly
player.CharacterAdded:Connect(function()
	btnUp, btnDown, keyUp, keyDown = false, false, false, false
	flying = false
	cleanupFly()
	updateUI()
end)

------------------------------------------------------------
-- Khoi tao
------------------------------------------------------------
selectTarget("b1")
setPage("home")
updateUI()
task.defer(function()
	setCollapsed(false) -- mo ra nhe nhang luc vua chay
end)
