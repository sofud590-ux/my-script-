-- NEXUS//TOOLS v7 (LocalScript)
-- Đặt vào StarterPlayer > StarterPlayerScripts
-- Mở/đóng: bấm orb ◈ bên trái, nút — ở góc panel, hoặc phím RightShift

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local lp = Players.LocalPlayer

---------------------------------------------------------------------
-- CẤU HÌNH
---------------------------------------------------------------------
-- Nền động: Roblox không phát được GIF -> tách GIF thành frame_01.png, frame_02.png...
-- upload lên repo GitHub rồi chỉnh số bên dưới. Để FRAME_COUNT = 0 nếu không dùng.
local FRAME_BASE = "https://raw.githubusercontent.com/sofud590-ux/my-script-/main/"
local FRAME_COUNT = 20
local FRAME_FPS = 12
local FRAME_NAME = "frame_%02d.png"

local state = { speed = false, jump = false, infjump = false, noclip = false, spin = false, esp = false }
local values = { speed = 50, jump = 100, spin = 10 }

local function getChar() return lp.Character end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getHRP()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end

---------------------------------------------------------------------
-- THEME + HELPER
---------------------------------------------------------------------
local C = {
	bg = Color3.fromRGB(7, 9, 16),
	bg2 = Color3.fromRGB(16, 12, 30),
	panel = Color3.fromRGB(14, 18, 32),
	field = Color3.fromRGB(10, 14, 26),
	accent = Color3.fromRGB(0, 229, 255),
	accent2 = Color3.fromRGB(170, 80, 255),
	text = Color3.fromRGB(215, 235, 255),
	dim = Color3.fromRGB(105, 125, 160),
	off = Color3.fromRGB(38, 46, 68),
	line = Color3.fromRGB(50, 70, 110),
	good = Color3.fromRGB(60, 255, 150),
}

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
	return c
end

local function stroke(o, color, thick, transp)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thick
	s.Transparency = transp or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

local function tween(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function label(parent, text, size, color, font, xalign)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = size
	l.TextColor3 = color
	l.Font = font or Enum.Font.GothamMedium
	l.TextXAlignment = xalign or Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

---------------------------------------------------------------------
-- GUI
---------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "NexusToolsGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = lp:WaitForChild("PlayerGui")

local main = Instance.new("CanvasGroup")
main.Size = UDim2.new(0, 300, 0, 372)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
corner(main, 14)

-- (UIGradient đặt trực tiếp trong CanvasGroup sẽ nhân màu lên TOÀN BỘ nội dung -> bị đen,
--  nên nền chuyển sắc nằm trong 1 Frame riêng)
local bgFrame = Instance.new("Frame")
bgFrame.Size = UDim2.new(1, 0, 1, 0)
bgFrame.BackgroundColor3 = Color3.new(1, 1, 1)
bgFrame.BorderSizePixel = 0
bgFrame.ZIndex = 0
bgFrame.Parent = main
local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new(C.bg, C.bg2)
bgGrad.Rotation = 90
bgGrad.Parent = bgFrame

-- Tự co lại cho vừa màn hình (điện thoại)
local scale = Instance.new("UIScale")
scale.Parent = main
local baseScale = 1
local function updateScale()
	local cam = workspace.CurrentCamera
	if cam then
		baseScale = math.clamp(cam.ViewportSize.Y * 0.85 / 372, 0.5, 1)
		if opened ~= false then scale.Scale = baseScale end
	end
end

-- Viền neon chuyển màu xoay vòng
local border = stroke(main, Color3.new(1, 1, 1), 1.6, 0)
local borderGrad = Instance.new("UIGradient")
borderGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.accent),
	ColorSequenceKeypoint.new(0.5, C.accent2),
	ColorSequenceKeypoint.new(1, C.accent),
})
borderGrad.Parent = border

-- Nền động (frame PNG), mờ nhẹ phía sau
local bgAnim = Instance.new("ImageLabel")
bgAnim.Size = UDim2.new(1, 0, 1, 0)
bgAnim.BackgroundTransparency = 1
bgAnim.ImageTransparency = 0.72
bgAnim.ScaleType = Enum.ScaleType.Crop
bgAnim.ZIndex = 1
bgAnim.Visible = false
bgAnim.Parent = main

-- Lưới mờ trang trí
local gridLine = Instance.new("Frame")
gridLine.Size = UDim2.new(1, 0, 0, 1)
gridLine.Position = UDim2.new(0, 0, 0, 56)
gridLine.BackgroundColor3 = C.accent
gridLine.BorderSizePixel = 0
gridLine.ZIndex = 2
gridLine.Parent = main
local lg = Instance.new("UIGradient")
lg.Color = ColorSequence.new(C.accent2, C.accent)
lg.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0.2),
	NumberSequenceKeypoint.new(1, 1),
})
lg.Parent = gridLine

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 56)
header.BackgroundTransparency = 1
header.ZIndex = 2
header.Parent = main

local title = label(header, '<font color="#00E5FF">NEXUS</font><font color="#AA50FF">//</font>TOOLS', 20, C.text, Enum.Font.GothamBlack)
title.RichText = true
title.Position = UDim2.new(0, 16, 0, 9)
title.Size = UDim2.new(1, -70, 0, 22)
title.ZIndex = 2

local sub = label(header, "SYSTEM ONLINE  ·  v7.0", 10, C.dim, Enum.Font.Code)
sub.Position = UDim2.new(0, 34, 0, 32)
sub.Size = UDim2.new(1, -90, 0, 14)
sub.ZIndex = 2

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 8, 0, 8)
dot.Position = UDim2.new(0, 18, 0, 35)
dot.BackgroundColor3 = C.good
dot.BorderSizePixel = 0
dot.ZIndex = 2
dot.Parent = header
corner(dot, 4)
TweenService:Create(
	dot,
	TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ BackgroundTransparency = 0.75 }
):Play()

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -40, 0, 14)
closeBtn.BackgroundColor3 = C.panel
closeBtn.BackgroundTransparency = 0.2
closeBtn.Text = "-"
closeBtn.TextColor3 = C.dim
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 3
closeBtn.Parent = header
corner(closeBtn, 8)
local closeStroke = stroke(closeBtn, C.line, 1, 0.3)
closeBtn.MouseEnter:Connect(function()
	tween(closeStroke, 0.15, { Color = C.accent })
	tween(closeBtn, 0.15, { TextColor3 = C.accent })
end)
closeBtn.MouseLeave:Connect(function()
	tween(closeStroke, 0.15, { Color = C.line })
	tween(closeBtn, 0.15, { TextColor3 = C.dim })
end)

-- List
local list = Instance.new("Frame")
list.Size = UDim2.new(1, -24, 0, 268)
list.Position = UDim2.new(0, 12, 0, 66)
list.BackgroundTransparency = 1
list.ZIndex = 2
list.Parent = main
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

-- Footer
local footer = label(main, "tap orb N to toggle  ·  drag header to move", 10, C.dim, Enum.Font.Code, Enum.TextXAlignment.Center)
footer.Size = UDim2.new(1, 0, 0, 16)
footer.Position = UDim2.new(0, 0, 1, -22)
footer.ZIndex = 2

-- Kéo thả bằng header
do
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, i.Position, main.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Animation: viền xoay
RunService.RenderStepped:Connect(function(dt)
	borderGrad.Rotation = (borderGrad.Rotation + dt * 70) % 360
end)

---------------------------------------------------------------------
-- HÀNG ĐIỀU KHIỂN
---------------------------------------------------------------------
local order = 0
local function makeRow(name, key, valueKey, onToggle)
	order += 1

	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = C.panel
	row.BackgroundTransparency = 0.25
	row.BorderSizePixel = 0
	row.ZIndex = 2
	row.Parent = list
	corner(row, 9)
	local rowStroke = stroke(row, C.line, 1, 0.55)

	-- thanh sáng bên trái
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 0, 18)
	bar.Position = UDim2.new(0, 0, 0.5, -9)
	bar.BackgroundColor3 = C.off
	bar.BorderSizePixel = 0
	bar.ZIndex = 3
	bar.Parent = row
	corner(bar, 2)

	local lbl = label(row, string.upper(name), 12, C.text, Enum.Font.GothamBold)
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.Size = UDim2.new(0, 96, 1, 0)
	lbl.ZIndex = 3

	if valueKey then
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 56, 0, 24)
		box.Position = UDim2.new(0, 112, 0.5, -12)
		box.BackgroundColor3 = C.field
		box.BorderSizePixel = 0
		box.Text = tostring(values[valueKey])
		box.PlaceholderText = "num"
		box.PlaceholderColor3 = C.dim
		box.TextColor3 = C.accent
		box.Font = Enum.Font.Code
		box.TextSize = 13
		box.ClearTextOnFocus = false
		box.ZIndex = 3
		box.Parent = row
		corner(box, 6)
		local bs = stroke(box, C.accent, 1, 0.7)
		box.Focused:Connect(function() tween(bs, 0.15, { Transparency = 0 }) end)
		box.FocusLost:Connect(function()
			tween(bs, 0.15, { Transparency = 0.7 })
			local n = tonumber(box.Text)
			if n then
				values[valueKey] = n
			else
				box.Text = tostring(values[valueKey])
			end
		end)
	end

	-- công tắc trượt
	local track = Instance.new("Frame")
	track.Size = UDim2.new(0, 42, 0, 20)
	track.Position = UDim2.new(1, -54, 0.5, -10)
	track.BackgroundColor3 = C.off
	track.BorderSizePixel = 0
	track.ZIndex = 3
	track.Parent = row
	corner(track, 10)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = UDim2.new(0, 3, 0.5, -7)
	knob.BackgroundColor3 = C.dim
	knob.BorderSizePixel = 0
	knob.ZIndex = 4
	knob.Parent = track
	corner(knob, 7)

	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 1, 0)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.ZIndex = 5
	hit.Parent = row

	local function render(on)
		tween(track, 0.2, { BackgroundColor3 = on and C.accent or C.off })
		tween(knob, 0.2, {
			Position = on and UDim2.new(0, 25, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
			BackgroundColor3 = on and Color3.new(1, 1, 1) or C.dim,
		})
		tween(bar, 0.2, { BackgroundColor3 = on and C.accent or C.off, Size = on and UDim2.new(0, 3, 0, 26) or UDim2.new(0, 3, 0, 18), Position = on and UDim2.new(0, 0, 0.5, -13) or UDim2.new(0, 0, 0.5, -9) })
		tween(rowStroke, 0.2, { Color = on and C.accent or C.line, Transparency = on and 0.25 or 0.55 })
	end

	hit.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		render(state[key])
		if onToggle then onToggle(state[key]) end
	end)
	hit.MouseEnter:Connect(function()
		if not state[key] then tween(rowStroke, 0.15, { Transparency = 0.3 }) end
	end)
	hit.MouseLeave:Connect(function()
		if not state[key] then tween(rowStroke, 0.15, { Transparency = 0.55 }) end
	end)
end

---------------------------------------------------------------------
-- TÍNH NĂNG
---------------------------------------------------------------------
local defaultSpeed, defaultJump = 16, 50

makeRow("Speed", "speed", "speed", function(on)
	if not on then
		local h = getHum()
		if h then h.WalkSpeed = defaultSpeed end
	end
end)

makeRow("Jump Power", "jump", "jump", function(on)
	if not on then
		local h = getHum()
		if h then h.JumpPower = defaultJump end
	end
end)

makeRow("Inf Jump", "infjump")
makeRow("No Clip", "noclip")
makeRow("Spin", "spin", "spin")
makeRow("ESP", "esp", nil, function(on)
	if not on then
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p.Character
			local h = c and c:FindFirstChild("HP_ESP")
			if h then h:Destroy() end
		end
	end
end)

-- Speed + Jump Power: lặp lại mỗi 0.1s (ghi đè nếu game reset lại)
task.spawn(function()
	while task.wait(0.1) do
		local hum = getHum()
		if hum then
			if state.speed then
				hum.WalkSpeed = values.speed
			end
			if state.jump then
				hum.UseJumpPower = true
				hum.JumpPower = values.jump
			end
		end
	end
end)

-- Infinite jump
UIS.JumpRequest:Connect(function()
	if state.infjump then
		local hum = getHum()
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

-- No clip
RunService.Stepped:Connect(function()
	if state.noclip then
		local c = getChar()
		if c then
			for _, part in ipairs(c:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end
end)

-- Spin (số = độ xoay mỗi khung hình ở 60fps)
RunService.RenderStepped:Connect(function(dt)
	if state.spin then
		local hrp = getHRP()
		if hrp then
			hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(values.spin * 60 * dt), 0)
		end
	end
end)

-- ESP đổi màu theo máu: 🟢 >75%  🟡 >50%  🟠 >25%  🔴 còn lại
local function hpColor(ratio)
	if ratio > 0.75 then
		return Color3.fromRGB(0, 255, 0)
	elseif ratio > 0.5 then
		return Color3.fromRGB(255, 235, 0)
	elseif ratio > 0.25 then
		return Color3.fromRGB(255, 140, 0)
	else
		return Color3.fromRGB(255, 0, 0)
	end
end

task.spawn(function()
	while task.wait(0.1) do
		if state.esp then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= lp and p.Character then
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					if hum and hum.MaxHealth > 0 then
						local hl = p.Character:FindFirstChild("HP_ESP")
						if not hl then
							hl = Instance.new("Highlight")
							hl.Name = "HP_ESP"
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.FillTransparency = 0.5
							hl.OutlineColor = Color3.new(1, 1, 1)
							hl.Parent = p.Character
						end
						hl.FillColor = hpColor(math.clamp(hum.Health / hum.MaxHealth, 0, 1))
					end
				end
			end
		end
	end
end)

---------------------------------------------------------------------
-- ĐÓNG / MỞ (hiệu ứng mờ + zoom)
---------------------------------------------------------------------
opened = true
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end
local function setOpen(v)
	opened = v
	if v then
		main.Visible = true
		scale.Scale = baseScale * 0.9
		main.GroupTransparency = 1
		tween(main, 0.2, { GroupTransparency = 0 })
		tween(scale, 0.2, { Scale = baseScale })
	else
		tween(main, 0.15, { GroupTransparency = 1 })
		tween(scale, 0.15, { Scale = baseScale * 0.9 })
		task.delay(0.16, function()
			if not opened then main.Visible = false end
		end)
	end
end

closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

-- Orb mở/đóng
local orb = Instance.new("TextButton")
orb.Size = UDim2.new(0, 46, 0, 46)
orb.Position = UDim2.new(0, 14, 0.5, -23)
orb.BackgroundColor3 = C.bg
orb.Text = "N"
orb.TextColor3 = C.accent
orb.Font = Enum.Font.GothamBold
orb.TextSize = 24
orb.AutoButtonColor = false
orb.Parent = gui
corner(orb, 23)
local orbStroke = stroke(orb, Color3.new(1, 1, 1), 2, 0)
local orbGrad = Instance.new("UIGradient")
orbGrad.Color = borderGrad.Color
orbGrad.Parent = orbStroke
RunService.RenderStepped:Connect(function(dt)
	orbGrad.Rotation = (orbGrad.Rotation + dt * 120) % 360
end)
orb.MouseButton1Click:Connect(function() setOpen(not opened) end)

UIS.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not opened)
	end
end)

---------------------------------------------------------------------
-- NỀN ĐỘNG (tải frame PNG, cần executor: HttpGet + writefile + getcustomasset)
---------------------------------------------------------------------
task.spawn(function()
	if FRAME_COUNT <= 0 then return end
	local assets = {}
	for i = 1, FRAME_COUNT do
		local ok, result = pcall(function()
			local file = "NexusTools_" .. string.format(FRAME_NAME, i)
			writefile(file, game:HttpGet(FRAME_BASE .. string.format(FRAME_NAME, i)))
			return getcustomasset(file)
		end)
		if ok then assets[#assets + 1] = result end
	end
	if #assets == 0 then return end
	bgAnim.Visible = true
	local i = 1
	while task.wait(1 / FRAME_FPS) do
		bgAnim.Image = assets[i]
		i = i % #assets + 1
	end
end)
