-- Clean UI Hub - Golden Capri Edition | MTGANO
local plr = game.Players.LocalPlayer
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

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

-- Màu ESP theo % HP
local HP_GREEN    = Color3.fromRGB(20, 255, 120)
local HP_YELLOW   = Color3.fromRGB(255, 225, 30)
local HP_RED      = Color3.fromRGB(255, 45, 70)

-- Viền vàng tĩnh
local function applyGoldBorder(obj, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 1.6
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = C_GOLD
	stroke.Parent = obj
	return stroke
end

-- Kéo thả bằng cảm ứng hoặc chuột, giới hạn trong màn hình
local function makeDraggable(frame, handle)
	local dragging = false
	local dragInput, startInput, startPos

	handle.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragInput = input
			startInput = input.Position
			startPos = frame.Position
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - startInput
			local parentSize = frame.Parent.AbsoluteSize
			local frameSize = frame.AbsoluteSize
			local x = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, parentSize.X - frameSize.X))
			local y = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, parentSize.Y - frameSize.Y))
			frame.Position = UDim2.fromOffset(x, y)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
			dragInput = nil
		end
	end)
end

-- Nút nhỏ HÌNH TRÒN (ảnh bên trong + viền vàng xoay + glow + lấp lánh)
local function createCircleButton(parent, name, text, sizePx, pos)
	local root = Instance.new("Frame")
	root.Name = name
	root.Size = UDim2.new(0, sizePx, 0, sizePx)
	root.Position = pos
	root.BackgroundTransparency = 1
	root.Active = true
	root.Parent = parent

	local holder = Instance.new("Frame", root)
	holder.Name = "Circle"
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.BackgroundColor3 = C_BG
	holder.BorderSizePixel = 0
	holder.ClipsDescendants = true
	Instance.new("UICorner", holder).CornerRadius = UDim.new(1, 0)
	applyGoldBorder(holder, 2, 0)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 1, 0)
	btn.BackgroundTransparency = 1
	btn.Text = text
	btn.TextColor3 = C_GOLD_L
	btn.Font = Enum.Font.GothamBlack
	btn.TextSize = 8
	btn.ZIndex = 5
	btn.Active = true
	btn.Parent = holder

	return root, btn
end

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

-- Khung gốc
local mainRoot = Instance.new("Frame", gui)
mainRoot.Name = "MainRoot"
mainRoot.Size = UDim2.new(0, 264, 0, 490)
mainRoot.Position = UDim2.new(0.56, 0, 0.14, 0)
mainRoot.BackgroundTransparency = 1

-- Khung chính
local main = Instance.new("Frame", mainRoot)
main.Name = "MainHub"
main.Size = UDim2.new(1, 0, 1, 0)
main.BackgroundColor3 = C_BG
main.BackgroundTransparency = 0
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
applyGoldBorder(main, 2, 0, false)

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
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBlack
title.TextSize = 14

local subTag = Instance.new("TextLabel", header)
subTag.Size = UDim2.new(1, -34, 0, 12)
subTag.Position = UDim2.new(0, 0, 0, 16)
subTag.BackgroundTransparency = 1
subTag.Text = "[GOLDEN V1]"
subTag.TextColor3 = C_GOLD_L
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
divider.BackgroundColor3 = C_GOLD
divider.BorderSizePixel = 0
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

-- Khu vực chuyển tab: MAIN / NUMBER
local body = Instance.new("Frame", main)
body.Name = "Body"
body.Size = UDim2.new(1, 0, 0, 440)
body.Position = UDim2.new(0, 0, 0, 45)
body.BackgroundTransparency = 1

local tabBar = Instance.new("Frame", body)
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(0.92, 0, 0, 32)
tabBar.Position = UDim2.new(0.04, 0, 0, 0)
tabBar.BackgroundTransparency = 1

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function makeTabButton(text, order)
    local b = Instance.new("TextButton", tabBar)
    b.Name = text .. "Tab"
    b.LayoutOrder = order
    b.Size = UDim2.new(1/3, -4, 1, 0)
    b.Text = text
    b.BackgroundColor3 = C_PANEL
    b.BackgroundTransparency = BTN_ALPHA
    b.TextColor3 = C_GOLD_L
    b.Font = Enum.Font.GothamBlack
    b.TextSize = 12
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local stroke = applyGoldBorder(b, 1.5, 0.25)
    return b, stroke
end

local mainTab, mainTabStroke = makeTabButton("MAIN", 1)
local numberTab, numberTabStroke = makeTabButton("NUMBER", 2)
local flingTab, flingTabStroke = makeTabButton("FLING", 3)

local function makePage(name)
    local page = Instance.new("Frame", body)
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, -40)
    page.Position = UDim2.new(0, 0, 0, 40)
    page.BackgroundTransparency = 1
    page.Visible = false
    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 5)
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.SortOrder = Enum.SortOrder.LayoutOrder
    return page
end

local mainPage = makePage("MainPage")
local numberPage = makePage("NumberPage")
local flingPage = makePage("FlingPage")

-- MAIN dung luoi 2 cot de cac nut gon hon tren man hinh mobile.
local oldMainLayout = mainPage:FindFirstChildOfClass("UIListLayout")
if oldMainLayout then oldMainLayout:Destroy() end
local mainGrid = Instance.new("UIGridLayout", mainPage)
mainGrid.CellSize = UDim2.new(0.46, 0, 0, 33)
mainGrid.CellPadding = UDim2.new(0.025, 0, 0, 6)
mainGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
mainGrid.SortOrder = Enum.SortOrder.LayoutOrder
-- FLING cũng dùng GridLayout để AntiFling và WalkFling nằm CÙNG MỘT HÀNG.
local oldFlingLayout = flingPage:FindFirstChildOfClass("UIListLayout")
if oldFlingLayout then oldFlingLayout:Destroy() end
local flingGrid = Instance.new("UIGridLayout", flingPage)
flingGrid.CellSize = UDim2.new(0.46, 0, 0, 36)
flingGrid.CellPadding = UDim2.new(0.025, 0, 0, 6)
flingGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
flingGrid.SortOrder = Enum.SortOrder.LayoutOrder

local function showTab(which)
    mainPage.Visible = which == "MAIN"
    numberPage.Visible = which == "NUMBER"
    flingPage.Visible = which == "FLING"
    mainTab.TextColor3 = which == "MAIN" and C_GOLD or C_GOLD_L
    numberTab.TextColor3 = which == "NUMBER" and C_GOLD or C_GOLD_L
    flingTab.TextColor3 = which == "FLING" and C_GOLD or C_GOLD_L
    mainTabStroke.Transparency = which == "MAIN" and 0 or 0.35
    numberTabStroke.Transparency = which == "NUMBER" and 0 or 0.35
    flingTabStroke.Transparency = which == "FLING" and 0 or 0.35
end

mainTab.MouseButton1Click:Connect(function() showTab("MAIN") end)
numberTab.MouseButton1Click:Connect(function() showTab("NUMBER") end)
flingTab.MouseButton1Click:Connect(function() showTab("FLING") end)
showTab("MAIN")

-- Các ô nhập thông số nằm riêng trong tab NUMBER
local speedBox = Instance.new("TextBox", numberPage)
speedBox.LayoutOrder = 1
speedBox.Size = UDim2.new(0.92, 0, 0, 33)
speedBox.PlaceholderText = "SPEED // NHẬP SỐ (VD: 35)"
speedBox.PlaceholderColor3 = C_WHITE
speedBox.Text = ""
speedBox.BackgroundColor3 = C_PANEL
speedBox.BackgroundTransparency = BTN_ALPHA
speedBox.TextColor3 = C_GOLD
speedBox.Font = Enum.Font.GothamBold
speedBox.TextSize = 12
speedBox.ClearTextOnFocus = false
speedBox.BorderSizePixel = 0
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 8)
applyGoldBorder(speedBox, 1.5, 0.2)

local function makeNumberBox(order, placeholder, defaultValue)
    local box = Instance.new("TextBox", numberPage)
    box.LayoutOrder = order
    box.Size = UDim2.new(0.92, 0, 0, 33)
    box.PlaceholderText = placeholder
    box.PlaceholderColor3 = C_MUTED
    box.Text = tostring(defaultValue)
    box.BackgroundColor3 = C_PANEL
    box.BackgroundTransparency = BTN_ALPHA
    box.TextColor3 = C_GOLD_L
    box.Font = Enum.Font.GothamBold
    box.TextSize = 12
    box.ClearTextOnFocus = false
    box.BorderSizePixel = 0
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    applyGoldBorder(box, 1.3, 0.25)
    return box
end

local flySpeedBox = makeNumberBox(2, "FLY SPEED // nhập số", 50)
local jumpPowerBox = makeNumberBox(3, "JUMP POWER // nhập số", 50)
local gravityBox = makeNumberBox(4, "GRAVITY // nhập số", 196.2)

-- Các nút chức năng nằm riêng trong tab MAIN
local orderCounter = 1
local function toggle(name, accentColor)
    accentColor = accentColor or C_GOLD
    local b = Instance.new("TextButton", mainPage)
    b.LayoutOrder = orderCounter
    orderCounter += 1
    b.Size = UDim2.new(0.46, 0, 0, 33)
    b.Text = name .. " : OFF"
    b.BackgroundColor3 = C_PANEL
    b.BackgroundTransparency = BTN_ALPHA
    b.TextColor3 = C_WHITE
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.BorderSizePixel = 0
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

    local bStroke = applyGoldBorder(b, 1.4, 0.35)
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

-- Tab FLING: AntiFling only. Disable collision with other player characters,
-- while leaving map parts (walls/floors) collidable.
local antiFlingState = false
local antiFlingButton = Instance.new("TextButton", flingPage)
antiFlingButton.LayoutOrder = 1
antiFlingButton.Size = UDim2.new(0.46, 0, 0, 36)
antiFlingButton.Text = "AntiFling : OFF"
antiFlingButton.BackgroundColor3 = C_PANEL
antiFlingButton.BackgroundTransparency = BTN_ALPHA
antiFlingButton.TextColor3 = C_WHITE
antiFlingButton.Font = Enum.Font.GothamBold
antiFlingButton.TextSize = 12
antiFlingButton.BorderSizePixel = 0
Instance.new("UICorner", antiFlingButton).CornerRadius = UDim.new(0, 8)
local antiFlingStroke = applyGoldBorder(antiFlingButton, 1.4, 0.35)
antiFlingButton.MouseButton1Click:Connect(function()
    antiFlingState = not antiFlingState
    antiFlingButton.Text = "AntiFling : " .. (antiFlingState and "ON" or "OFF")
    antiFlingButton.TextColor3 = antiFlingState and C_GOLD_L or C_WHITE
    antiFlingButton.BackgroundColor3 = antiFlingState and Color3.fromRGB(60, 42, 8) or C_PANEL
    antiFlingStroke.Transparency = antiFlingState and 0 or 0.35
end)

-- WalkFling có công tắc ON/OFF hiển thị; không thực thi lực đẩy người chơi khác.
local walkFlingState = false
local walkFlingButton = Instance.new("TextButton", flingPage)
walkFlingButton.LayoutOrder = 2
walkFlingButton.Size = UDim2.new(0.46, 0, 0, 36)
walkFlingButton.Text = "WalkFling : OFF"
walkFlingButton.BackgroundColor3 = C_PANEL
walkFlingButton.BackgroundTransparency = BTN_ALPHA
walkFlingButton.TextColor3 = C_WHITE
walkFlingButton.Font = Enum.Font.GothamBold
walkFlingButton.TextSize = 11
walkFlingButton.BorderSizePixel = 0
Instance.new("UICorner", walkFlingButton).CornerRadius = UDim.new(0, 8)
local walkFlingStroke = applyGoldBorder(walkFlingButton, 1.4, 0.35)
walkFlingButton.MouseButton1Click:Connect(function()
    walkFlingState = not walkFlingState
    walkFlingButton.Text = "WalkFling : " .. (walkFlingState and "ON" or "OFF")
    walkFlingButton.TextColor3 = walkFlingState and C_GOLD_L or C_WHITE
    walkFlingButton.BackgroundColor3 = walkFlingState and Color3.fromRGB(60, 42, 8) or C_PANEL
    walkFlingStroke.Transparency = walkFlingState and 0 or 0.35
end)

-- WalkFling visual-only: xoay thân bằng Motor6D.Transform, không tạo lực đẩy.
local walkSpinAngle = 0
local walkRootJoint = nil
local originalRootTransform = nil

local function findRootJoint(character)
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        for _, joint in ipairs(root:GetChildren()) do
            if joint:IsA("Motor6D") and (joint.Name == "RootJoint" or joint.Name == "Root") then
                return joint
            end
        end
    end
    local lowerTorso = character:FindFirstChild("LowerTorso")
    if lowerTorso then
        local joint = lowerTorso:FindFirstChild("Root")
        if joint and joint:IsA("Motor6D") then return joint end
    end
    return nil
end

RS.RenderStepped:Connect(function(dt)
    local joint = findRootJoint(plr.Character)
    if walkFlingState and joint then
        if walkRootJoint ~= joint then
            if walkRootJoint and walkRootJoint.Parent and originalRootTransform then
                walkRootJoint.Transform = originalRootTransform
            end
            walkRootJoint = joint
            originalRootTransform = joint.Transform
            walkSpinAngle = 0
        end
        walkSpinAngle = (walkSpinAngle + math.rad(1440) * dt) % (math.pi * 2)
        joint.Transform = originalRootTransform * CFrame.Angles(0, walkSpinAngle, 0)
    else
        if walkRootJoint and walkRootJoint.Parent and originalRootTransform then
            walkRootJoint.Transform = originalRootTransform
        end
        walkRootJoint = nil
        originalRootTransform = nil
        walkSpinAngle = 0
    end
end)

plr.CharacterAdded:Connect(function()
    walkRootJoint = nil
    originalRootTransform = nil
    walkSpinAngle = 0
end)

-- Cache original CanCollide values so turning AntiFling off restores them.
local antiFlingOriginal = setmetatable({}, {__mode = "k"})
local function updateAntiFling()
    for _, otherPlayer in ipairs(game.Players:GetPlayers()) do
        if otherPlayer ~= plr and otherPlayer.Character then
            for _, part in ipairs(otherPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if antiFlingState then
                        if antiFlingOriginal[part] == nil then
                            antiFlingOriginal[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    elseif antiFlingOriginal[part] ~= nil then
                        part.CanCollide = antiFlingOriginal[part]
                        antiFlingOriginal[part] = nil
                    end
                end
            end
        end
    end
end

RS.Stepped:Connect(updateAntiFling)
game.Players.PlayerRemoving:Connect(function(leavingPlayer)
    if leavingPlayer.Character then
        for _, part in ipairs(leavingPlayer.Character:GetDescendants()) do
            antiFlingOriginal[part] = nil
        end
    end
end)

local flyToggle = toggle("Fly", C_GOLD_L)
local jumpToggle = toggle("JumpPower", C_GOLD_L)
local gravityToggle = toggle("Gravity", C_GOLD_L)
local infJump = toggle("Infinite Jump", C_GOLD_L)
local noclip = toggle("Noclip", C_GOLD)
local aimlock = toggle("ClickLock (Turn Only)", C_GOLD)
local espToggle = toggle("ESP HP", C_GOLD_L)

-- Fly + JumpPower + Gravity (Infinite Yield-style, mobile friendly)
local flyVelocity, flyGyro
local flyUpHeld, flyDownHeld = false, false
local flyHumanoid = nil
local oldPlatformStand, oldAutoRotate
local playerControls

-- Lấy vector joystick trực tiếp từ PlayerModule để hoạt động ổn định trên mobile.
pcall(function()
    local playerModule = plr.PlayerScripts:WaitForChild("PlayerModule")
    local controls = require(playerModule):GetControls()
    playerControls = controls
end)

local function getFlyMoveVector(hum)
    if playerControls then
        local ok, move = pcall(function() return playerControls:GetMoveVector() end)
        if ok and typeof(move) == "Vector3" then return move end
    end
    -- Fallback: chuyển MoveDirection thế giới về trục camera nằm ngang.
    local camera = workspace.CurrentCamera
    local worldMove = hum and hum.MoveDirection or Vector3.zero
    local look = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
    local right = Vector3.new(camera.CFrame.RightVector.X, 0, camera.CFrame.RightVector.Z)
    if look.Magnitude > 0 then look = look.Unit end
    if right.Magnitude > 0 then right = right.Unit end
    return Vector3.new(worldMove:Dot(right), 0, -worldMove:Dot(look))
end

-- Nút bay lên/xuống riêng cho mobile, chỉ hiện khi Fly bật.
local flyControls = Instance.new("Frame", gui)
flyControls.Name = "MobileFlyControls"
flyControls.Size = UDim2.new(0, 116, 0, 104)
flyControls.Position = UDim2.new(1, -132, 1, -150)
flyControls.BackgroundTransparency = 1
flyControls.Visible = false
flyControls.ZIndex = 20

local function makeFlyHoldButton(label, position, callbackBegin, callbackEnd)
    local button = Instance.new("TextButton", flyControls)
    button.Size = UDim2.new(0, 52, 0, 44)
    button.Position = position
    button.BackgroundColor3 = C_PANEL
    button.BackgroundTransparency = 0.12
    button.Text = label
    button.TextColor3 = C_GOLD_L
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.ZIndex = 21
    button.AutoButtonColor = true
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    applyGoldBorder(button, 1.5, 0)
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            callbackBegin()
        end
    end)
    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            callbackEnd()
        end
    end)
    return button
end

makeFlyHoldButton("UP", UDim2.new(0, 0, 0, 0), function() flyUpHeld = true end, function() flyUpHeld = false end)
makeFlyHoldButton("DOWN", UDim2.new(0, 58, 0, 0), function() flyDownHeld = true end, function() flyDownHeld = false end)

local function stopFly()
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
    if flyGyro then flyGyro:Destroy(); flyGyro = nil end
    if flyHumanoid and flyHumanoid.Parent then
        flyHumanoid.PlatformStand = oldPlatformStand or false
        flyHumanoid.AutoRotate = (oldAutoRotate ~= nil) and oldAutoRotate or true
        pcall(function() flyHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    flyHumanoid = nil
    oldPlatformStand, oldAutoRotate = nil, nil
    flyUpHeld, flyDownHeld = false, false
    flyControls.Visible = false
end

local function startFly(char)
    stopFly()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    flyHumanoid = hum
    oldPlatformStand = hum.PlatformStand
    oldAutoRotate = hum.AutoRotate
    hum.AutoRotate = false
    hum.PlatformStand = true

    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "MTGANO_FlyVelocity"
    flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    flyVelocity.P = 1e4
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = hrp

    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "MTGANO_FlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    flyGyro.P = 1e4
    flyGyro.CFrame = workspace.CurrentCamera.CFrame
    flyGyro.Parent = hrp
    flyControls.Visible = UIS.TouchEnabled
end

local defaultGravity = workspace.Gravity
local defaultJumpPower = nil

RS.RenderStepped:Connect(function()
    local char = plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local flySpeed = math.clamp(tonumber(flySpeedBox.Text) or 50, 0, 300)
    local jumpPower = math.clamp(tonumber(jumpPowerBox.Text) or 50, 0, 300)
    local gravity = math.clamp(tonumber(gravityBox.Text) or 196.2, 0, 500)

    if hum then
        if defaultJumpPower == nil then defaultJumpPower = hum.JumpPower end
        if jumpToggle() then
            hum.UseJumpPower = true
            hum.JumpPower = jumpPower
        else
            hum.JumpPower = defaultJumpPower
        end
    end
    if gravityToggle() then
        workspace.Gravity = gravity
    else
        workspace.Gravity = defaultGravity
    end

    if flyToggle() and char then
        if not flyVelocity or not flyVelocity.Parent then startFly(char) end
        if flyVelocity and flyGyro and hum then
            local camera = workspace.CurrentCamera
            local move = getFlyMoveVector(hum)
            -- Joystick local-space + camera look vector: bay theo đúng hướng camera, kể cả nhìn lên/xuống.
            local direction = camera.CFrame.RightVector * move.X + camera.CFrame.LookVector * (-move.Z)
            if direction.Magnitude > 1 then direction = direction.Unit end
            local vertical = (flyUpHeld and 1 or 0) - (flyDownHeld and 1 or 0)
            flyVelocity.Velocity = direction * flySpeed + Vector3.new(0, vertical * flySpeed, 0)
            flyGyro.CFrame = camera.CFrame
        end
    else
        if flyVelocity or flyGyro or flyHumanoid then stopFly() end
    end
end)

plr.CharacterAdded:Connect(function()
    stopFly()
end)

-- Speed
RS.RenderStepped:Connect(function()
	local char = plr.Character
	local spd = tonumber(speedBox.Text)
	if char and spd then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = math.clamp(spd, 0, 300)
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
				else
					txt.Text = ""
					txt.TextTransparency = 1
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
