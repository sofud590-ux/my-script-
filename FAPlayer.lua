--[[
    FA Player  -  Roblox LocalScript (R6 + R15)
    Lấy cảm hứng từ pack "Fresh Animations - Player" (Minecraft):
      • idle thở nhẹ + trọng tâm dịch chuyển
      • đầu nhìn theo camera, giữ thăng bằng khi nghiêng người
      • đi / chạy: tay chân đối nhau, xoay thân, nghiêng người, nhấp nhô
      • đi lùi, đi ngang (strafe), nghiêng khi quay
      • nhảy, rơi, tiếp đất (đàn hồi)
      • leo thang, bơi, ngồi, cầm tool

    Cách dùng:
      - Dán vào StarterPlayer > StarterPlayerScripts (LocalScript),
        hoặc chạy bằng executor.
      - RightCtrl: ẩn/hiện UI.  Nút  –  /  +  : thu gọn / mở rộng.
      - Kéo thanh tiêu đề để di chuyển UI.

    Không cần asset ID: animation được tính bằng code và gán thẳng vào
    Motor6D.Transform, tự quy đổi trục theo từng rig nên R6 và R15 đều đúng.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local rad, sin, cos, abs, clamp, max, min, exp =
	math.rad, math.sin, math.cos, math.abs, math.clamp, math.max, math.min, math.exp

----------------------------------------------------------------------
-- Dọn bản cũ nếu chạy lại script
----------------------------------------------------------------------
local env = (getgenv and getgenv()) or _G
if env.__FAPlayerCleanup then
	pcall(env.__FAPlayerCleanup)
end

local connections = {}
local function track(conn)
	table.insert(connections, conn)
	return conn
end

----------------------------------------------------------------------
-- Cấu hình
----------------------------------------------------------------------
local STYLES = {
	Fresh = { swing = 1.0, bob = 1.0, lean = 1.0, breathe = 1.0, sway = 1.0, smooth = 14 },
	Chill = { swing = 0.7, bob = 0.6, lean = 0.5, breathe = 1.4, sway = 1.5, smooth = 8 },
	Bouncy = { swing = 1.25, bob = 1.7, lean = 1.4, breathe = 1.0, sway = 0.8, smooth = 18 },
}
local STYLE_ORDER = { "Fresh", "Chill", "Bouncy" }

local settings = {
	enabled = true,
	style = "Fresh",
	intensity = 1,
}

----------------------------------------------------------------------
-- ANIMATION ENGINE
----------------------------------------------------------------------
local ZERO = Vector3.zero
local function V(x, y, z)
	return Vector3.new(x or 0, y or 0, z or 0)
end

-- Khóa logic -> tên Motor6D (đã bỏ khoảng trắng) cho từng rig
local R15_MAP = {
	Root = "Root", Spine = "Waist", Neck = "Neck",
	RightShoulder = "RightShoulder", LeftShoulder = "LeftShoulder",
	RightElbow = "RightElbow", LeftElbow = "LeftElbow",
	RightHip = "RightHip", LeftHip = "LeftHip",
	RightKnee = "RightKnee", LeftKnee = "LeftKnee",
}
local R6_MAP = {
	Root = "RootJoint", Neck = "Neck",
	RightShoulder = "RightShoulder", LeftShoulder = "LeftShoulder",
	RightHip = "RightHip", LeftHip = "LeftHip",
}
local KEYS = {
	"Root", "Spine", "Neck", "RightShoulder", "LeftShoulder", "RightElbow",
	"LeftElbow", "RightHip", "LeftHip", "RightKnee", "LeftKnee",
}

local char, hum, root, isR15
local alive = false
local joints = {} -- [key] = {m, r0, r0i, rot, pos}
local P = {} -- pose mục tiêu của frame hiện tại
local rootPos = ZERO

local phase, climbPhase, swimPhase = 0, 0, 0
local wasAir, lastAirVy = false, 0
local landAmt = 0
local statusText = "—"
local animateScript

local function rotOnly(cf)
	return cf - cf.Position
end

local function stopTracks()
	if not hum then return end
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			tr:Stop(0)
		end
	end
end

local function resetJoints()
	for _, j in pairs(joints) do
		j.rot, j.pos = ZERO, ZERO
		if j.m and j.m.Parent then
			j.m.Transform = CFrame.identity
		end
	end
end

local function takeOver()
	if not char then return end
	animateScript = char:FindFirstChild("Animate")
	if animateScript then
		pcall(function() animateScript.Disabled = true end)
	end
	stopTracks()
end

local function release()
	resetJoints()
	if animateScript and animateScript.Parent then
		pcall(function() animateScript.Disabled = false end)
	end
end

local function bindCharacter(c)
	alive = false
	char, hum, root = nil, nil, nil
	joints = {}

	local h = c:WaitForChild("Humanoid", 10)
	local r = c:WaitForChild("HumanoidRootPart", 10)
	if not h or not r or player.Character ~= c then return end

	local r15 = h.RigType == Enum.HumanoidRigType.R15
	if r15 then
		for _, n in ipairs({ "Head", "UpperTorso", "LowerTorso", "RightLowerLeg", "LeftLowerLeg", "RightHand", "LeftHand" }) do
			c:WaitForChild(n, 5)
		end
	else
		c:WaitForChild("Torso", 5)
		c:WaitForChild("Right Leg", 5)
	end
	if player.Character ~= c then return end

	-- gom Motor6D theo tên (bỏ khoảng trắng: "Right Shoulder" -> "RightShoulder")
	local byName = {}
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("Motor6D") then
			byName[(d.Name:gsub("%s+", ""))] = d
		end
	end

	local map = r15 and R15_MAP or R6_MAP
	for key, jname in pairs(map) do
		local m = byName[jname]
		if m then
			local r0 = rotOnly(m.C0)
			joints[key] = { m = m, r0 = r0, r0i = r0:Inverse(), rot = ZERO, pos = ZERO }
		end
	end

	char, hum, root, isR15 = c, h, r, r15
	phase, climbPhase, swimPhase, landAmt, wasAir = 0, 0, 0, 0, false
	alive = true

	track(h.Died:Connect(function()
		alive = false
	end))

	if settings.enabled then
		-- chờ Animate được tạo rồi mới tắt
		c:WaitForChild("Animate", 3)
		if player.Character == c then takeOver() end
	end
end

-- Camera -> góc nhìn của đầu (yaw, pitch) trong không gian nhân vật
local function headLook()
	local cam = Workspace.CurrentCamera
	if not cam or not root then return 0, 0 end
	local look = root.CFrame:VectorToObjectSpace(cam.CFrame.LookVector)
	local yaw = math.atan2(-look.X, -look.Z)
	local pitch = math.asin(clamp(look.Y, -1, 1))
	return clamp(yaw * 0.5, -rad(50), rad(50)), clamp(pitch * 0.45, -rad(35), rad(35))
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function step(dt)
	if not (alive and settings.enabled and char and hum and root and root.Parent) then return end

	local S = STYLES[settings.style]
	local I = settings.intensity
	local t = os.clock()

	local vel = root.AssemblyLinearVelocity
	local horiz = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local st = hum:GetState()
	local cf = root.CFrame

	for _, k in ipairs(KEYS) do P[k] = ZERO end
	rootPos = ZERO

	-- Xác định trạng thái
	local mode
	if st == Enum.HumanoidStateType.Dead then
		return
	elseif st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll
		or st == Enum.HumanoidStateType.PlatformStanding or st == Enum.HumanoidStateType.GettingUp then
		mode = "none"
	elseif hum.Sit or st == Enum.HumanoidStateType.Seated then
		mode = "sit"
	elseif st == Enum.HumanoidStateType.Climbing then
		mode = "climb"
	elseif st == Enum.HumanoidStateType.Swimming then
		mode = "swim"
	elseif st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall then
		mode = (vel.Y > 1) and "jump" or "fall"
	elseif horiz > 0.6 and hum.MoveDirection.Magnitude > 0.05 then
		mode = "move"
	else
		mode = "idle"
	end

	-- Tiếp đất
	local air = (mode == "jump" or mode == "fall")
	if air then
		lastAirVy = vel.Y
	elseif wasAir and (mode == "idle" or mode == "move") then
		landAmt = clamp(-lastAirVy / 45, 0.25, 1)
	end
	wasAir = air
	landAmt = max(0, landAmt - dt * 4)

	local label = "Idle"
	local lookYaw, lookPitch = headLook()
	local neckExtra = ZERO

	-------------------------------------------------------------- IDLE
	if mode == "idle" or mode == "none" then
		local b = sin(t * 1.9)
		local b2 = sin(t * 0.7)
		local br = S.breathe
		rootPos = V(0, 0.02 * b * br, 0)
		P.Spine = V(rad(1.2 * b) * br, rad(2.5 * b2) * S.sway, rad(1.5 * sin(t * 0.9)) * S.sway)
		P.RightShoulder = V(rad(-1.5 + 1.5 * sin(t * 1.9 + 0.4)), 0, rad(4 + 1.2 * b) * br)
		P.LeftShoulder = V(rad(-1.5 + 1.5 * sin(t * 1.9 + 0.9)), 0, -rad(4 + 1.2 * sin(t * 1.9 + 0.5)) * br)
		P.RightElbow = V(rad(6 + 2 * b), 0, 0)
		P.LeftElbow = V(rad(6 + 2 * sin(t * 1.9 + 0.5)), 0, 0)
		P.RightHip = V(rad(1.2 * sin(t * 0.6)), 0, rad(1.5))
		P.LeftHip = V(rad(-1.2 * sin(t * 0.6)), 0, -rad(1.5))
		P.RightKnee = V(-rad(1.5), 0, 0)
		P.LeftKnee = V(-rad(1.5), 0, 0)
		if mode == "none" then label = "—" end

	-------------------------------------------------------------- MOVE
	elseif mode == "move" then
		local A = clamp(horiz / 16, 0.25, 1.5)
		local rn = clamp((horiz - 12) / 10, 0, 1) -- 0 = đi bộ, 1 = chạy
		label = rn > 0.5 and "Run" or "Walk"

		-- chiều di chuyển so với hướng nhìn của nhân vật
		local fwd = vel:Dot(cf.LookVector)
		local strafe = vel:Dot(cf.RightVector) / 16
		local dirSign = (fwd >= -0.2 * horiz) and 1 or -1

		phase += dt * clamp(horiz * 0.42, 2.2, 11) * dirSign
		local s, c = sin(phase), cos(phase)

		local legAmp = rad(24 + 16 * A) * S.swing
		local armAmp = rad(22 + 20 * A) * S.swing

		P.RightHip = V(s * legAmp, 0, rad(1.5))
		P.LeftHip = V(-s * legAmp, 0, -rad(1.5))
		local kneeBase = rad(30 + 45 * rn) * A
		P.RightKnee = V(-(rad(8) + kneeBase * max(0, c)), 0, 0)
		P.LeftKnee = V(-(rad(8) + kneeBase * max(0, -c)), 0, 0)

		P.RightShoulder = V(-s * armAmp, 0, rad(3))
		P.LeftShoulder = V(s * armAmp, 0, -rad(3))
		local elbow = rad(20 + 50 * rn)
		P.RightElbow = V(rad(12) + elbow * max(0, -s), 0, 0)
		P.LeftElbow = V(rad(12) + elbow * max(0, s), 0, 0)

		local turn = clamp(root.AssemblyAngularVelocity.Y, -4, 4)
		P.Spine = V(
			-rad(2 + 7 * A) * S.lean * dirSign,
			-s * rad(7 * A) * S.sway,
			rad(2 * s) * A * S.sway - strafe * rad(6) + turn * rad(1.5)
		)
		neckExtra = V(0, s * rad(4 * A) * S.sway, 0)

		rootPos = V(0, -0.1 * A * S.bob * abs(s), 0)

	-------------------------------------------------------------- JUMP
	elseif mode == "jump" then
		label = "Jump"
		P.RightShoulder = V(rad(115), 0, rad(20))
		P.LeftShoulder = V(rad(115), 0, -rad(20))
		P.RightElbow = V(rad(25), 0, 0)
		P.LeftElbow = V(rad(25), 0, 0)
		P.RightHip = V(rad(28), 0, rad(2))
		P.RightKnee = V(-rad(45), 0, 0)
		P.LeftHip = V(-rad(8), 0, -rad(2))
		P.LeftKnee = V(-rad(22), 0, 0)
		P.Spine = V(rad(3), 0, 0)

	-------------------------------------------------------------- FALL
	elseif mode == "fall" then
		label = "Fall"
		local f = sin(t * 9) * rad(8)
		P.RightShoulder = V(rad(20) + f, 0, rad(65))
		P.LeftShoulder = V(rad(20) - f, 0, -rad(65))
		P.RightElbow = V(rad(15), 0, 0)
		P.LeftElbow = V(rad(15), 0, 0)
		P.RightHip = V(rad(8) + sin(t * 7) * rad(6), 0, rad(4))
		P.LeftHip = V(rad(8) - sin(t * 7) * rad(6), 0, -rad(4))
		P.RightKnee = V(-rad(20), 0, 0)
		P.LeftKnee = V(-rad(20), 0, 0)
		P.Spine = V(-rad(2), 0, 0)

	-------------------------------------------------------------- SIT
	elseif mode == "sit" then
		label = "Sit"
		local b = sin(t * 1.7)
		P.RightHip = V(rad(88), 0, rad(4))
		P.LeftHip = V(rad(88), 0, -rad(4))
		P.RightKnee = V(-rad(8), 0, 0)
		P.LeftKnee = V(-rad(8), 0, 0)
		P.RightShoulder = V(rad(28), 0, rad(8))
		P.LeftShoulder = V(rad(28), 0, -rad(8))
		P.RightElbow = V(rad(50), 0, 0)
		P.LeftElbow = V(rad(50), 0, 0)
		P.Spine = V(rad(1.2 * b) * S.breathe, 0, 0)

	-------------------------------------------------------------- CLIMB
	elseif mode == "climb" then
		label = "Climb"
		local vy = vel.Y
		climbPhase += dt * clamp(abs(vy) * 0.55, 0, 9) * (vy >= 0 and 1 or -1)
		local cs = sin(climbPhase)
		P.RightShoulder = V(rad(150 + 30 * cs), 0, rad(8))
		P.LeftShoulder = V(rad(150 - 30 * cs), 0, -rad(8))
		P.RightElbow = V(rad(35 + 15 * max(0, -cs)), 0, 0)
		P.LeftElbow = V(rad(35 + 15 * max(0, cs)), 0, 0)
		P.RightHip = V(rad(18 + 32 * max(0, cs)), 0, rad(3))
		P.LeftHip = V(rad(18 + 32 * max(0, -cs)), 0, -rad(3))
		P.RightKnee = V(-rad(10 + 50 * max(0, cs)), 0, 0)
		P.LeftKnee = V(-rad(10 + 50 * max(0, -cs)), 0, 0)
		P.Spine = V(rad(2), rad(3 * cs), 0)

	-------------------------------------------------------------- SWIM
	elseif mode == "swim" then
		label = "Swim"
		local tilt = clamp(horiz / 6, 0, 1)
		swimPhase += dt * clamp(2.5 + horiz * 0.35, 2.5, 6)
		local sp = swimPhase
		local sw = sin(sp)

		P.Root = V(-rad(72) * tilt, 0, 0)
		rootPos = V(0, 0.05 * sin(sp * 0.8), 0)
		P.Spine = V(0, rad(6) * sw * tilt, 0)

		-- đạp nước (tread) <-> bơi sải (stroke)
		local treadR = V(rad(25) * sw, 0, rad(48 + 14 * sin(sp * 2)))
		local treadL = V(-rad(25) * sw, 0, -rad(48 + 14 * sin(sp * 2)))
		local strokeR = V(rad(90 + 90 * sw), 0, rad(8))
		local strokeL = V(rad(90 - 90 * sw), 0, -rad(8))
		P.RightShoulder = treadR:Lerp(strokeR, tilt)
		P.LeftShoulder = treadL:Lerp(strokeL, tilt)
		P.RightElbow = V(rad(25 + 25 * max(0, -sw)), 0, 0)
		P.LeftElbow = V(rad(25 + 25 * max(0, sw)), 0, 0)

		P.RightHip = V(rad(8 + 14 * sin(sp * 2.6)), 0, rad(2))
		P.LeftHip = V(rad(8 - 14 * sin(sp * 2.6)), 0, -rad(2))
		P.RightKnee = V(-rad(10 + 10 * max(0, sin(sp * 2.6 + 1))), 0, 0)
		P.LeftKnee = V(-rad(10 + 10 * max(0, -sin(sp * 2.6 + 1))), 0, 0)
		neckExtra = V(rad(62) * tilt, 0, 0)
		lookPitch, lookYaw = 0, 0
	end

	-- Overlay: tiếp đất
	if landAmt > 0 and not air then
		local a = landAmt
		P.RightHip += V(rad(32) * a, 0, 0)
		P.LeftHip += V(rad(32) * a, 0, 0)
		P.RightKnee += V(-rad(50) * a, 0, 0)
		P.LeftKnee += V(-rad(50) * a, 0, 0)
		P.Spine += V(-rad(9) * a, 0, 0)
		P.RightShoulder += V(-rad(15) * a, 0, rad(6) * a)
		P.LeftShoulder += V(-rad(15) * a, 0, -rad(6) * a)
		rootPos += V(0, -0.18 * a, 0)
	end

	-- Overlay: cầm tool (tay phải giơ ra trước)
	if (mode == "idle" or mode == "move" or air) and char:FindFirstChildOfClass("Tool") then
		local swing = (mode == "move") and sin(phase) * rad(4) or sin(t * 1.9) * rad(1.5)
		P.RightShoulder = V(rad(85) + swing, 0, rad(6))
		P.RightElbow = V(rad(8), 0, 0)
	end

	-- Đầu: nhìn theo camera + giữ thăng bằng khi nghiêng người
	local sp = P.Spine
	P.Neck = V(lookPitch, lookYaw, 0) + neckExtra + V(-sp.X * 0.6, -sp.Y * 0.5, -sp.Z * 0.5)

	-- R6 không có Waist: gộp Spine vào RootJoint
	if not isR15 then
		P.Root += P.Spine
		P.Spine = ZERO
	end

	statusText = (isR15 and "R15" or "R6") .. "  •  " .. label

	-- Áp dụng (làm mượt bằng lerp theo thời gian)
	local alpha = 1 - exp(-dt * S.smooth)
	for _, key in ipairs(KEYS) do
		local j = joints[key]
		if j then
			local targetRot = P[key] * I
			local targetPos = (key == "Root") and (rootPos * I) or ZERO
			j.rot = j.rot:Lerp(targetRot, alpha)
			j.pos = j.pos:Lerp(targetPos, alpha)
			-- Quy đổi quay từ không gian Part0 sang không gian khớp: R0⁻¹ · Q · R0
			local q = CFrame.Angles(j.rot.X, j.rot.Y, j.rot.Z)
			j.m.Transform = CFrame.new(j.r0i:VectorToWorldSpace(j.pos)) * (j.r0i * q * j.r0)
		end
	end
end

----------------------------------------------------------------------
-- UI
----------------------------------------------------------------------
local ACCENT = Color3.fromRGB(110, 132, 255)
local BG = Color3.fromRGB(22, 23, 29)
local CHIP = Color3.fromRGB(42, 44, 56)
local CHIP_HOVER = Color3.fromRGB(56, 59, 76)
local TEXT = Color3.fromRGB(236, 238, 248)
local MUTED = Color3.fromRGB(138, 142, 162)
local LINE = Color3.fromRGB(60, 63, 80)
local FONT = Enum.Font.SourceSansSemibold

local OPEN_SIZE = Vector2.new(210, 196)
local CLOSED_SIZE = Vector2.new(128, 32)
local HEADER_H = 32

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function round(o, r)
	return make("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function tween(o, time, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function label(parent, text, pos, size, color, textSize, align)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		Text = text,
		Font = FONT,
		TextSize = textSize or 14,
		TextColor3 = color or TEXT,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		Position = pos,
		Size = size,
	}, parent)
end

-- ScreenGui
local gui = make("ScreenGui", {
	Name = "FAPlayerUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, nil)
local okHui, huiParent = pcall(function()
	return gethui and gethui()
end)
gui.Parent = (okHui and huiParent) or player:WaitForChild("PlayerGui")

-- Cửa sổ
local win = make("Frame", {
	Name = "Window",
	Size = UDim2.fromOffset(OPEN_SIZE.X, OPEN_SIZE.Y),
	Position = UDim2.fromOffset(40, 120),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, gui)
round(win, 10)
local stroke = make("UIStroke", {
	Color = LINE, Thickness = 1.2, Transparency = 0.15,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, win)
local uiScale = make("UIScale", { Scale = 1 }, win)

-- Header (vùng kéo)
local dragHandle = make("TextButton", {
	Name = "Drag",
	BackgroundTransparency = 1,
	Text = "",
	AutoButtonColor = false,
	Size = UDim2.new(1, -40, 0, HEADER_H),
}, win)
local dot = make("Frame", {
	BackgroundColor3 = ACCENT, BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(8, 8),
}, dragHandle)
round(dot, 4)
label(dragHandle, "FA Player", UDim2.fromOffset(26, 0), UDim2.new(1, -26, 1, 0), TEXT, 16)

local collapseBtn = make("TextButton", {
	Name = "Collapse",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0, HEADER_H / 2),
	Size = UDim2.fromOffset(24, 22),
	BackgroundColor3 = CHIP,
	AutoButtonColor = false,
	Text = "–",
	Font = Enum.Font.SourceSansBold,
	TextSize = 18,
	TextColor3 = MUTED,
}, win)
round(collapseBtn, 6)

local divider = make("Frame", {
	BackgroundColor3 = LINE, BackgroundTransparency = 0.4, BorderSizePixel = 0,
	Position = UDim2.fromOffset(10, HEADER_H), Size = UDim2.new(1, -20, 0, 1),
}, win)

-- Thân
local body = make("CanvasGroup", {
	Name = "Body",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, HEADER_H + 1),
	Size = UDim2.new(1, 0, 0, OPEN_SIZE.Y - HEADER_H - 1),
}, win)

-- Hàng 1: công tắc
label(body, "Animation", UDim2.fromOffset(12, 8), UDim2.fromOffset(110, 22), TEXT, 15)
local swTrack = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 9),
	Size = UDim2.fromOffset(38, 20), Text = "", AutoButtonColor = false,
	BackgroundColor3 = ACCENT, BorderSizePixel = 0,
}, body)
round(swTrack, 10)
local swKnob = make("Frame", {
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, -18, 0.5, 0),
	Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, swTrack)
round(swKnob, 7)

-- Hàng 2: phong cách
label(body, "Phong cách", UDim2.fromOffset(12, 40), UDim2.fromOffset(120, 18), MUTED, 14)
local chips = {}
for i, name in ipairs(STYLE_ORDER) do
	local chip = make("TextButton", {
		Position = UDim2.fromOffset(12 + (i - 1) * 64, 60),
		Size = UDim2.fromOffset(58, 26),
		BackgroundColor3 = CHIP, BorderSizePixel = 0, AutoButtonColor = false,
		Text = name, Font = FONT, TextSize = 14, TextColor3 = TEXT,
	}, body)
	round(chip, 7)
	chips[name] = chip
end

-- Hàng 3: cường độ
label(body, "Cường độ", UDim2.fromOffset(12, 96), UDim2.fromOffset(100, 18), MUTED, 14)
local valueLbl = label(body, "x1.00", UDim2.new(1, -12, 0, 96), UDim2.fromOffset(60, 18), TEXT, 14, Enum.TextXAlignment.Right)
valueLbl.AnchorPoint = Vector2.new(1, 0)

local sliderHit = make("TextButton", {
	Position = UDim2.fromOffset(12, 116), Size = UDim2.fromOffset(OPEN_SIZE.X - 24, 20),
	BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
}, body)
local track = make("Frame", {
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
	Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = CHIP, BorderSizePixel = 0,
}, sliderHit)
round(track, 3)
local fill = make("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = ACCENT, BorderSizePixel = 0 }, track)
round(fill, 3)
local knob = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, track)
round(knob, 7)

-- Trạng thái
local statusLbl = label(body, "—", UDim2.fromOffset(12, 140), UDim2.fromOffset(110, 16), MUTED, 13)
local hintLbl = label(body, "RCtrl: ẩn/hiện", UDim2.new(1, -12, 0, 140), UDim2.fromOffset(90, 16), Color3.fromRGB(100, 104, 124), 12, Enum.TextXAlignment.Right)
hintLbl.AnchorPoint = Vector2.new(1, 0)

----------------------------------------------------------------------
-- Logic UI
----------------------------------------------------------------------
local I_MIN, I_MAX = 0.4, 1.6

local function setIntensity(v)
	v = clamp(math.floor(v * 20 + 0.5) / 20, I_MIN, I_MAX)
	settings.intensity = v
	local rel = (v - I_MIN) / (I_MAX - I_MIN)
	fill.Size = UDim2.fromScale(rel, 1)
	knob.Position = UDim2.fromScale(rel, 0.5)
	valueLbl.Text = string.format("x%.2f", v)
end

local function selectStyle(name)
	settings.style = name
	for n, chip in pairs(chips) do
		local on = (n == name)
		tween(chip, 0.2, {
			BackgroundColor3 = on and ACCENT or CHIP,
			TextColor3 = on and Color3.fromRGB(14, 15, 22) or TEXT,
		})
	end
end

local function setEnabled(on, instant)
	if settings.enabled == on and not instant then return end
	settings.enabled = on
	tween(swTrack, instant and 0 or 0.2, { BackgroundColor3 = on and ACCENT or CHIP })
	tween(swKnob, instant and 0 or 0.2, {
		Position = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
	}, Enum.EasingStyle.Back)
	tween(dot, 0.2, { BackgroundColor3 = on and ACCENT or MUTED })
	if on then takeOver() else release() end
end

swTrack.MouseButton1Click:Connect(function() setEnabled(not settings.enabled) end)

for name, chip in pairs(chips) do
	chip.MouseButton1Click:Connect(function() selectStyle(name) end)
	chip.MouseEnter:Connect(function()
		if settings.style ~= name then tween(chip, 0.15, { BackgroundColor3 = CHIP_HOVER }) end
	end)
	chip.MouseLeave:Connect(function()
		if settings.style ~= name then tween(chip, 0.15, { BackgroundColor3 = CHIP }) end
	end)
end

-- Slider
local sliding = false
local function sliderFromX(x)
	local rel = clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
	setIntensity(I_MIN + rel * (I_MAX - I_MIN))
end
sliderHit.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sliding = true
		tween(knob, 0.12, { Size = UDim2.fromOffset(18, 18) })
		sliderFromX(input.Position.X)
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				sliding = false
				tween(knob, 0.12, { Size = UDim2.fromOffset(14, 14) })
			end
		end)
	end
end)

-- Thu gọn / mở rộng
local open = true
local function setOpen(v)
	open = v
	local size = v and OPEN_SIZE or CLOSED_SIZE
	collapseBtn.Text = v and "–" or "+"
	tween(win, 0.32, { Size = UDim2.fromOffset(size.X, size.Y) }, Enum.EasingStyle.Quint)
	tween(body, 0.22, { GroupTransparency = v and 0 or 1 })
	tween(divider, 0.22, { BackgroundTransparency = v and 0.4 or 1 })
end
collapseBtn.MouseButton1Click:Connect(function() setOpen(not open) end)
collapseBtn.MouseEnter:Connect(function() tween(collapseBtn, 0.15, { BackgroundColor3 = CHIP_HOVER, TextColor3 = TEXT }) end)
collapseBtn.MouseLeave:Connect(function() tween(collapseBtn, 0.15, { BackgroundColor3 = CHIP, TextColor3 = MUTED }) end)

-- Ẩn / hiện toàn bộ bằng RightCtrl
local shown = true
local function setShown(v)
	shown = v
	if v then
		win.Visible = true
		tween(uiScale, 0.38, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	else
		tween(uiScale, 0.2, { Scale = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		task.delay(0.2, function()
			if not shown then win.Visible = false end
		end)
	end
end
track(UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightControl then setShown(not shown) end
end))

-- Kéo cửa sổ (mượt: vị trí thật bám theo vị trí đích bằng nội suy mũ)
local dragging, dragStart, startPos = false, Vector2.zero, Vector2.zero
local targetPos = Vector2.new(40, 120)
local currentPos = targetPos

local function clampPos(p)
	local vp = gui.AbsoluteSize
	local sz = win.AbsoluteSize
	return Vector2.new(
		clamp(p.X, 6, math.max(6, vp.X - sz.X - 6)),
		clamp(p.Y, 6, math.max(6, vp.Y - sz.Y - 6))
	)
end

dragHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		startPos = targetPos
		tween(stroke, 0.15, { Color = ACCENT, Transparency = 0 })
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				tween(stroke, 0.3, { Color = LINE, Transparency = 0.15 })
			end
		end)
	end
end)

track(UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if dragging then
			local d = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			targetPos = clampPos(startPos + d)
		elseif sliding then
			sliderFromX(input.Position.X)
		end
	end
end))

-- Khởi tạo trạng thái UI
setIntensity(settings.intensity)
selectStyle(settings.style)
setEnabled(settings.enabled, true)

----------------------------------------------------------------------
-- Vòng lặp chính
----------------------------------------------------------------------
local statusTimer = 0
track(RunService.RenderStepped:Connect(function(dt)
	-- UI: bám vị trí đích
	targetPos = clampPos(targetPos)
	currentPos = currentPos:Lerp(targetPos, 1 - exp(-dt * 16))
	win.Position = UDim2.fromOffset(math.floor(currentPos.X + 0.5), math.floor(currentPos.Y + 0.5))

	-- Animation
	step(dt)

	statusTimer += dt
	if statusTimer > 0.12 then
		statusTimer = 0
		statusLbl.Text = settings.enabled and statusText or "Tắt"
		if settings.enabled and alive and hum and hum:FindFirstChildOfClass("Animator") then
			-- đảm bảo không còn track mặc định đè lên
			local animator = hum:FindFirstChildOfClass("Animator")
			if #animator:GetPlayingAnimationTracks() > 0 then stopTracks() end
		end
	end
end))

-- Nhân vật
track(player.CharacterAdded:Connect(function(c)
	task.spawn(bindCharacter, c)
end))
if player.Character then
	task.spawn(bindCharacter, player.Character)
end

env.__FAPlayerCleanup = function()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	table.clear(connections)
	alive = false
	pcall(release)
	if gui then gui:Destroy() end
	env.__FAPlayerCleanup = nil
end
