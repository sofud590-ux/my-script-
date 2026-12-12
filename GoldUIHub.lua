-- Clean UI Hub - Golden Capri Edition | MTGANO
local plr = game.Players.LocalPlayer
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

-- ================== ẢNH NỀN TỪ GITHUB ==================
local IMAGE_URL = "https://raw.githubusercontent.com/sofud590-ux/my-script-/main/images%20(1).jpeg"

local CAPRI_IMAGE
if writefile and getcustomasset then
	local ok, asset = pcall(function()
		writefile("mtgano_capri.jpg", game:HttpGet(IMAGE_URL))
		return getcustomasset("mtgano_capri.jpg")
	end)
	if ok then CAPRI_IMAGE = asset end
end
-- =======================================================

-- Bảng màu GOLDEN
local C_BG        = Color3.fromRGB(14, 11, 6)
local C_PANEL     = Color3.fromRGB(26, 20, 8)
local C_GOLD      = Color3.fromRGB(255, 200, 55)
local C_GOLD_L    = Color3.fromRGB(255, 240, 170)
local C_GOLD_D    = Color3.fromRGB(184, 126, 18)
local C_WHITE     = Color3.fromRGB(255, 250, 235)
local C_MUTED     = Color3.fromRGB(200, 180, 130)

-- Độ trong suốt của các nút: 0 = đặc, 1 = trong suốt hoàn toàn
local BTN_ALPHA   = 0.7

-- Tốc độ di chuyển UI: càng NHỎ càng chậm và mượt (gợi ý 4 - 10)
local SMOOTH_SPEED = 5

-- Màu ESP theo % HP
local HP_GREEN    = Color3.fromRGB(20, 255, 120)
local HP_YELLOW   = Color3.fromRGB(255, 225, 30)
local HP_RED      = Color3.fromRGB(255, 45, 70)

-- Dải màu vàng kim chạy vòng
local GOLD_SEQ = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, C_GOLD_D),
	ColorSequenceKeypoint.new(0.25, C_GOLD_L),
	ColorSequenceKeypoint.new(0.50, C_GOLD),
	ColorSequenceKeypoint.new(0.75, C_GOLD_L),
	ColorSequenceKeypoint.new(1.00, C_GOLD_D),
})

-- Danh sách UIGradient viền để xoay đồng bộ
local cyberGradients = {}
local function applyGoldBorder(obj, thickness, transparency, reverse)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 1.6
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.new(1, 1, 1)
	stroke.Parent = obj

	local grad = Instance.new("UIGradient")
	grad.Color = GOLD_SEQ
	grad.Parent = stroke

	table.insert(cyberGradients, { grad = grad, reverse = reverse or false })
	return stroke
end

-- GLOW phát sáng: nhiều lớp vàng mờ dần ra ngoài, nhấp nháy nhẹ
local glowLayers = {}
local function addGlow(parent, layers, step, circle, radius)
	for i = layers, 1, -1 do
		local g = Instance.new("Frame")
		g.Name = "Glow" .. i
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.new(0.5, 0, 0.5, 0)
		g.Size = UDim2.new(1, step * 2 * i, 1, step * 2 * i)
		g.BackgroundColor3 = C_GOLD
		g.BorderSizePixel = 0
		g.Active = false
		g.ZIndex = 0
		g.Parent = parent

		local c = Instance.new("UICorner", g)
		c.CornerRadius = circle and UDim.new(1, 0) or UDim.new(0, (radius or 12) + step * i)

		local base = 0.78 + (i - 1) * (0.2 / layers)
		g.BackgroundTransparency = base
		table.insert(glowLayers, { obj = g, base = base })
	end
end

-- Hạt lấp lánh ✦ nhấp nháy
local sparkles = {}
local function addSparkles(parent, count, zIdx)
	local holder = Instance.new("Frame")
	holder.Name = "Sparkles"
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundTransparency = 1
	holder.Active = false
	holder.ZIndex = zIdx
	holder.Parent = parent

	for _ = 1, count do
		local s = Instance.new("TextLabel")
		s.Text = "✦"
		s.Font = Enum.Font.GothamBold
		s.TextColor3 = C_GOLD_L
		s.TextSize = math.random(8, 15)
		s.BackgroundTransparency = 1
		s.Size = UDim2.new(0, 16, 0, 16)
		s.Position = UDim2.new(math.random(), -8, math.random(), -8)
		s.ZIndex = zIdx
		s.TextTransparency = 1
		s.Parent = holder
		table.insert(sparkles, {
			obj = s,
			phase = math.random() * 6.28,
			speed = 1.5 + math.random() * 2.5,
		})
	end
end

-- ================== KÉO THẢ: 1 NGÓN, CHẬM MƯỢT, KHÔNG RA NGOÀI MÀN HÌNH ==================

-- Theo dõi các ngón tay đang chạm màn hình
local touchSet = {}
UIS.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		touchSet[input] = true
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch then
		touchSet[input] = nil
	end
end)

-- Đếm số ngón khác (ngoài ngón "except") đang chạm
local function otherTouches(except)
	local n = 0
	for t in pairs(touchSet) do
		if t.UserInputState == Enum.UserInputState.End or t.UserInputState == Enum.UserInputState.Cancel then
			touchSet[t] = nil
		elseif t ~= except then
			n += 1
		end
	end
	return n
end

-- Giữ UI luôn nằm trong màn hình
local function clampTarget(frame, target)
	local screenGui = frame:FindFirstAncestorOfClass("ScreenGui")
	if not screenGui then
		return target
	end
	local screen = screenGui.AbsoluteSize
	local w, h = frame.Size.X.Offset, frame.Size.Y.Offset
	local px = target.X.Scale * screen.X + target.X.Offset
	local py = target.Y.Scale * screen.Y + target.Y.Offset
	local cx = math.clamp(px, 0, math.max(0, screen.X - w))
	local cy = math.clamp(py, 0, math.max(0, screen.Y - h))
	if cx ~= px or cy ~= py then
		return UDim2.fromOffset(cx, cy)
	end
	return target
end

local function makeDraggable(frame, dragHandle)
	dragHandle = dragHandle or frame
	local dragging = false
	local activeInput, dragInput, dragStart, startPos
	local target = frame.Position

	dragHandle.InputBegan:Connect(function(input)
		local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not (isMouse or isTouch) then
			return
		end
		-- Có ngón khác đang chạm (2-3 ngón) thì KHÔNG kéo
		if isTouch and otherTouches(input) > 0 then
			return
		end

		dragging = true
		activeInput = input
		dragInput = input
		dragStart = input.Position
		startPos = target

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging or not activeInput then
			return
		end
		if activeInput.UserInputType == Enum.UserInputType.Touch then
			-- chỉ nhận chuyển động của đúng ngón đã bắt đầu kéo
			if input == activeInput then
				dragInput = input
			end
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end)

	RS.RenderStepped:Connect(function(dt)
		if dragging and activeInput then
			-- Thêm ngón thứ 2/3 xuống thì hủy kéo, UI đứng yên
			if activeInput.UserInputType == Enum.UserInputType.Touch and otherTouches(activeInput) > 0 then
				dragging = false
			elseif dragInput then
				local delta = dragInput.Position - dragStart
				target = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end

		-- Luôn giữ đích đến trong màn hình (kể cả lỡ tay ném ra ngoài)
		target = clampTarget(frame, target)

		local alpha = 1 - math.exp(-SMOOTH_SPEED * dt)
		frame.Position = frame.Position:Lerp(target, alpha)
	end)
end

-- =============================================================================================

-- Nút nhỏ HÌNH TRÒN (ảnh bên trong + viền vàng xoay + glow + lấp lánh)
local function createCircleButton(parent, name, text, sizePx, pos)
	local root = Instance.new("Frame")
	root.Name = name
	root.Size = UDim2.new(0, sizePx, 0, sizePx)
	root.Position = pos
	root.BackgroundTransparency = 1
	root.Active = true
	root.Parent = parent

	-- Glow nằm sau hình tròn
	addGlow(root, 5, 3, true)

	local holder = Instance.new("Frame", root)
	holder.Name = "Circle"
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundColor3 = C_BG
	holder.BorderSizePixel = 0
	holder.ClipsDescendants = true
	Instance.new("UICorner", holder).CornerRadius = UDim.new(1, 0)
	applyGoldBorder(holder, 2, 0, false)

	if CAPRI_IMAGE then
		local img = Instance.new("ImageLabel", holder)
		img.Name = "CircleImage"
		img.Size = UDim2.new(1, 0, 1, 0)
		img.BackgroundTransparency = 1
		img.Image = CAPRI_IMAGE
		img.ImageTransparency = 0.25
		img.ScaleType = Enum.ScaleType.Crop
		img.ZIndex = 1
		Instance.new("UICorner", img).CornerRadius = UDim.new(1, 0)
	end

	addSparkles(holder, 3, 3)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 1, 0)
	btn.BackgroundTransparency = 1
	btn.Text = text
	btn.TextColor3 = C_GOLD_L
	btn.TextStrokeTransparency = 0.2
	btn.TextStrokeColor3 = C_BG
	btn.Font = Enum.Font.GothamBlack
	btn.TextSize = 8
	btn.ZIndex = 5
	btn.Active = true
	btn.Parent = holder

	return root, btn
end

-- Xoay viền vàng + nhấp nháy hạt lấp lánh + glow đập nhẹ
RS.RenderStepped:Connect(function(dt)
	for _, item in ipairs(cyberGradients) do
		if item.grad and item.grad.Parent then
			local dir = item.reverse and -1 or 1
			item.grad.Rotation = (item.grad.Rotation + dt * 75 * dir) % 360
		end
	end

	local t = os.clock()
	for _, sp in ipairs(sparkles) do
		if sp.obj and sp.obj.Parent then
			local v = math.sin(t * sp.speed + sp.phase)
			sp.obj.TextTransparency = v > 0 and (1 - v) or 1
			sp.obj.Rotation = (t * 40) % 360
		end
	end

	local pulse = 0.5 + 0.5 * math.sin(t * 2)
	for _, gl in ipairs(glowLayers) do
		if gl.obj and gl.obj.Parent then
			gl.obj.BackgroundTransparency = math.min(1, gl.base + 0.07 * (1 - pulse))
		end
	end
end)

-- Xóa UI cũ nếu chạy lại
local oldGui = game.CoreGui:FindFirstChild("MTGANO_Capri_UI")
if oldGui then
	oldGui:Destroy()
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MTGANO_Capri_UI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = game.CoreGui

-- Khung gốc (chứa glow + khung chính, không cắt nên glow tràn ra ngoài)
local mainRoot = Instance.new("Frame", gui)
mainRoot.Name = "MainRoot"
mainRoot.Size = UDim2.new(0, 264, 0, 244)
mainRoot.Position = UDim2.new(0.56, 0, 0.14, 0)
mainRoot.BackgroundTransparency = 1

-- Glow phát sáng cho UI to
addGlow(mainRoot, 6, 4, false, 12)

-- Khung chính
local main = Instance.new("Frame", mainRoot)
main.Name = "MainHub"
main.Size = UDim2.new(1, 0, 1, 0)
main.BackgroundColor3 = C_BG
main.BackgroundTransparency = 0.08
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
applyGoldBorder(main, 2, 0, false)

-- Ảnh nền
if CAPRI_IMAGE then
	local bg = Instance.new("ImageLabel", main)
	bg.Name = "CapriBackground"
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundTransparency = 1
	bg.Image = CAPRI_IMAGE
	bg.ImageTransparency = 0.35 -- 0 = rõ nhất, 1 = ẩn
	bg.ScaleType = Enum.ScaleType.Crop
	bg.ZIndex = 0
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 12)
end

-- Header
local header = Instance.new("Frame", main)
header.Name = "Header"
header.Size = UDim2.new(1, -16, 0, 30)
header.Position = UDim2.new(0, 8, 0, 5)
header.BackgroundTransparency = 1
header.Active = true
makeDraggable(mainRoot, header)

local title = Instance.new("TextLabel", header)
title.Size = UDim2.new(1, -34, 0, 16)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MTGANO  //  CAPRI"
title.TextColor3 = C_GOLD
title.TextStrokeTransparency = 0.5
title.TextStrokeColor3 = C_BG
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBlack
title.TextSize = 14

local subTag = Instance.new("TextLabel", header)
subTag.Size = UDim2.new(1, -34, 0, 12)
subTag.Position = UDim2.new(0, 0, 0, 16)
subTag.BackgroundTransparency = 1
subTag.Text = "[GOLDEN V1]"
subTag.TextColor3 = C_GOLD_L
subTag.TextStrokeTransparency = 0.5
subTag.TextStrokeColor3 = C_BG
subTag.TextXAlignment = Enum.TextXAlignment.Left
subTag.Font = Enum.Font.Code
subTag.TextSize = 10

-- Nút thu nhỏ
local hide = Instance.new("TextButton", header)
hide.Size = UDim2.new(0, 24, 0, 24)
hide.Position = UDim2.new(1, -24, 0, 3)
hide.Text = "-"
hide.BackgroundColor3 = C_PANEL
hide.BackgroundTransparency = BTN_ALPHA
hide.TextColor3 = C_GOLD
hide.Font = Enum.Font.GothamBlack
hide.TextSize = 16
hide.BorderSizePixel = 0
Instance.new("UICorner", hide).CornerRadius = UDim.new(1, 0)
applyGoldBorder(hide, 1.5, 0.1, true)

-- Đường kẻ phân cách
local divider = Instance.new("Frame", main)
divider.Size = UDim2.new(0.92, 0, 0, 2)
divider.Position = UDim2.new(0.04, 0, 0, 38)
divider.BackgroundColor3 = Color3.new(1, 1, 1)
divider.BorderSizePixel = 0
local divGrad = Instance.new("UIGradient", divider)
divGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C_GOLD_D),
	ColorSequenceKeypoint.new(0.5, C_GOLD_L),
	ColorSequenceKeypoint.new(1, C_GOLD_D),
})

-- Nút nhỏ hình tròn để mở lại UI (44px)
local restoreRoot, restore = createCircleButton(gui, "RestoreCircleBtn", "MTGANO", 44, UDim2.new(0.62, 0, 0.45, 0))
restoreRoot.Visible = false
makeDraggable(restoreRoot, restore)

hide.MouseButton1Click:Connect(function()
	mainRoot.Visible = false
	restoreRoot.Visible = true
end)

restore.MouseButton1Click:Connect(function()
	mainRoot.Visible = true
	restoreRoot.Visible = false
end)

-- Khu vực nút
local body = Instance.new("Frame", main)
body.Name = "Body"
body.Size = UDim2.new(1, 0, 0, 192)
body.Position = UDim2.new(0, 0, 0, 45)
body.BackgroundTransparency = 1

local layout = Instance.new("UIListLayout", body)
layout.Padding = UDim.new(0, 5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder

-- Speed Box
local speedBox = Instance.new("TextBox", body)
speedBox.LayoutOrder = 1
speedBox.Size = UDim2.new(0.92, 0, 0, 33)
speedBox.PlaceholderText = "SPEED // NHẬP SỐ (VD: 35)"
speedBox.PlaceholderColor3 = C_WHITE
speedBox.Text = ""
speedBox.BackgroundColor3 = C_PANEL
speedBox.BackgroundTransparency = BTN_ALPHA
speedBox.TextStrokeTransparency = 0.4
speedBox.TextStrokeColor3 = C_BG
speedBox.TextColor3 = C_GOLD
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 12
speedBox.ClearTextOnFocus = false
speedBox.BorderSizePixel = 0
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 8)
applyGoldBorder(speedBox, 1.5, 0.2, true)

-- Toggle Creator
local orderCounter = 2
local function toggle(name, accentColor)
	accentColor = accentColor or C_GOLD
	local b = Instance.new("TextButton", body)
	b.LayoutOrder = orderCounter
	orderCounter += 1
	b.Size = UDim2.new(0.92, 0, 0, 33)
	b.Text = name .. " : OFF"
	b.BackgroundColor3 = C_PANEL
	b.BackgroundTransparency = BTN_ALPHA
	b.TextStrokeTransparency = 0.4
	b.TextStrokeColor3 = C_BG
	b.TextColor3 = C_WHITE
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.BorderSizePixel = 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

	local bStroke = applyGoldBorder(b, 1.4, 0.35, orderCounter % 2 == 0)

	local state = false
	b.MouseButton1Click:Connect(function()
		state = not state
		if state then
			b.Text = name .. " : ON"
			b.TextColor3 = accentColor
			b.BackgroundColor3 = Color3.fromRGB(60, 42, 8)
			bStroke.Transparency = 0
			bStroke.Thickness = 1.9
		else
			b.Text = name .. " : OFF"
			b.TextColor3 = C_WHITE
			b.BackgroundColor3 = C_PANEL
			bStroke.Transparency = 0.35
			bStroke.Thickness = 1.4
		end
	end)

	return function() return state end
end

local infJump = toggle("Infinite Jump", C_GOLD_L)
local noclip = toggle("Noclip", C_GOLD)
local aimlock = toggle("ClickLock (Turn Only)", C_GOLD)
local espToggle = toggle("ESP HP", C_GOLD_L)

-- Hạt lấp lánh phủ lên khung chính
addSparkles(main, 16, 3)

-- Speed
RS.RenderStepped:Connect(function()
	local char = plr.Character
	local spd = tonumber(speedBox.Text)
	if char and spd then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = spd
		end
	end
end)

-- Infinite Jump
UIS.JumpRequest:Connect(function()
	if infJump() and plr.Character then
		local hum = plr.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- Noclip
RS.Stepped:Connect(function()
	if noclip() and plr.Character then
		for _, v in ipairs(plr.Character:GetDescendants()) do
			if v:IsA("BasePart") then
				v.CanCollide = false
			end
		end
	end
end)

-- AimLock
local function getNearest()
	local closest, dist = nil, math.huge
	if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
	local myPos = plr.Character.HumanoidRootPart.Position
	for _, p in ipairs(game.Players:GetPlayers()) do
		if p ~= plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local d = (myPos - p.Character.HumanoidRootPart.Position).Magnitude
			if d < dist then
				dist = d
				closest = p.Character.HumanoidRootPart
			end
		end
	end
	return closest
end

RS.RenderStepped:Connect(function()
	if aimlock() and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
		local target = getNearest()
		if target then
			local hrp = plr.Character.HumanoidRootPart
			local look = CFrame.new(hrp.Position, Vector3.new(target.Position.X, hrp.Position.Y, target.Position.Z))
			hrp.CFrame = look
		end
	end
end)

-- Màu theo % HP
local function getHpColor(hpPercent)
	if hpPercent <= 30 then
		return HP_RED
	elseif hpPercent <= 70 then
		return HP_YELLOW
	else
		return HP_GREEN
	end
end

-- ESP
local espFolder = Instance.new("Folder", gui)
espFolder.Name = "CapriESP"

local NAME_SHOW_DIST = 80

RS.RenderStepped:Connect(function()
	local myHRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	local isOn = espToggle()

	for _, p in ipairs(game.Players:GetPlayers()) do
		local char = p.Character
		local pHRP = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")

		if p ~= plr and isOn and myHRP and pHRP and hum and hum.Health > 0 then
			local maxHp = hum.MaxHealth > 0 and hum.MaxHealth or 100
			local hpPercent = math.clamp((hum.Health / maxHp) * 100, 0, 100)
			local hpColor = getHpColor(hpPercent)
			local dist = (myHRP.Position - pHRP.Position).Magnitude

			local hl = char:FindFirstChild("MTGANO_Highlight")
			if not hl then
				hl = Instance.new("Highlight")
				hl.Name = "MTGANO_Highlight"
				hl.FillTransparency = 0.55
				hl.OutlineTransparency = 0.1
				hl.Parent = char
			end
			hl.Adornee = char
			hl.FillColor = hpColor
			hl.OutlineColor = hpColor

			local bill = espFolder:FindFirstChild(p.Name)
			if not bill then
				bill = Instance.new("BillboardGui", espFolder)
				bill.Name = p.Name
				bill.Size = UDim2.new(0, 86, 0, 14)
				bill.StudsOffset = Vector3.new(0, 2.3, 0)
				bill.AlwaysOnTop = true
				bill.Adornee = pHRP

				local txt = Instance.new("TextLabel", bill)
				txt.Name = "TextLabel"
				txt.Size = UDim2.new(1, 0, 1, 0)
				txt.BackgroundTransparency = 1
				txt.TextStrokeColor3 = C_BG
				txt.Font = Enum.Font.GothamBold
				txt.TextSize = 11
			else
				bill.Adornee = pHRP
			end

			local txt = bill:FindFirstChild("TextLabel")
			if txt then
				txt.TextColor3 = hpColor
				if dist <= NAME_SHOW_DIST then
					txt.Text = p.Name .. " [" .. math.floor(dist) .. "m]"
					txt.TextTransparency = 0
					txt.TextStrokeTransparency = 0.2
				else
					txt.Text = ""
					txt.TextTransparency = 1
					txt.TextStrokeTransparency = 1
				end
			end
		else
			if char then
				local oldHl = char:FindFirstChild("MTGANO_Highlight")
				if oldHl then
					oldHl:Destroy()
				end
			end
			local existing = espFolder:FindFirstChild(p.Name)
			if existing then
				existing:Destroy()
			end
		end
	end
end)
