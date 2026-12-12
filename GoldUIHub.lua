-- Clean UI Hub (Drag + Hide + Restore + Speed + InfJump + Noclip + ESP + AimLock Turn Only)
-- Styled with Gold Theme, Main Image UI, and Circular Mini Image UI
local plr = game.Players.LocalPlayer
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local cam = workspace.CurrentCamera

local MAIN_IMAGE = "https://raw.githubusercontent.com/sofud590-ux/my-script-/main/images%20(1).jpeg"
local MINI_IMAGE = "https://raw.githubusercontent.com/sofud590-ux/my-script-/main/images.jpeg"

local GOLD_BG = Color3.fromRGB(255, 200, 40)
local GOLD_DARK = Color3.fromRGB(185, 130, 15)
local GOLD_BUTTON = Color3.fromRGB(235, 175, 25)
local GOLD_TEXT = Color3.fromRGB(25, 18, 5)

-- Helper to load external image via custom asset if available, or fallback safely
local function applyImage(targetObj, url)
	if not targetObj then return end
	if typeof(getcustomasset) == "function" and typeof(game.HttpGet) == "function" then
		pcall(function()
			local fileName = "ui_img_" .. tostring(math.abs(url:len() * 131 + url:byte(1))) .. ".jpg"
			if typeof(writefile) == "function" then
				writefile(fileName, game:HttpGet(url))
				targetObj.Image = getcustomasset(fileName)
				return
			end
		end)
	end
	targetObj.Image = url
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GoldUIHub"
gui.ResetOnSpawn = false
pcall(function()
	gui.Parent = game:GetService("CoreGui")
end)
if not gui.Parent then
	gui.Parent = plr:WaitForChild("PlayerGui")
end

-- Main UI
local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 280, 0, 340)
main.Position = UDim2.new(0.75, 0, 0.2, 0)
main.BackgroundColor3 = GOLD_BG
main.BackgroundTransparency = 0
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = GOLD_DARK
mainStroke.Thickness = 2.5
mainStroke.Transparency = 0

-- Main Background Image
local mainBgImg = Instance.new("ImageLabel", main)
mainBgImg.Size = UDim2.new(1, 0, 1, 0)
mainBgImg.Position = UDim2.new(0, 0, 0, 0)
mainBgImg.BackgroundTransparency = 1
mainBgImg.ImageTransparency = 0.25
mainBgImg.ScaleType = Enum.ScaleType.Crop
mainBgImg.ZIndex = 0
Instance.new("UICorner", mainBgImg).CornerRadius = UDim.new(0, 16)
applyImage(mainBgImg, MAIN_IMAGE)

-- Subtle gold tint overlay so text & buttons remain crisp and gold-themed
local goldTint = Instance.new("Frame", main)
goldTint.Size = UDim2.new(1, 0, 1, 0)
goldTint.BackgroundColor3 = GOLD_BG
goldTint.BackgroundTransparency = 0.65
goldTint.ZIndex = 1
Instance.new("UICorner", goldTint).CornerRadius = UDim.new(0, 16)

-- Content container above background
local content = Instance.new("Frame", main)
content.Size = UDim2.new(1, 0, 1, 0)
content.BackgroundTransparency = 1
content.ZIndex = 2

-- Hide / Restore
local hide = Instance.new("TextButton", content)
hide.Size = UDim2.new(0, 28, 0, 28)
hide.Position = UDim2.new(1, -33, 0, 5)
hide.Text = "-"
hide.BackgroundColor3 = GOLD_BUTTON
hide.TextColor3 = GOLD_TEXT
hide.Font = Enum.Font.GothamBold
hide.TextSize = 18
Instance.new("UICorner", hide).CornerRadius = UDim.new(1, 0)
local hideStroke = Instance.new("UIStroke", hide)
hideStroke.Color = GOLD_DARK
hideStroke.Thickness = 1.5

-- Small Circular UI (ImageButton)
local restore = Instance.new("ImageButton", gui)
restore.Name = "MiniCircularUI"
restore.Size = UDim2.new(0, 58, 0, 58)
restore.Position = UDim2.new(0.92, 0, 0.5, 0)
restore.Visible = false
restore.BackgroundColor3 = GOLD_BG
restore.BackgroundTransparency = 0
restore.ScaleType = Enum.ScaleType.Crop
restore.Active = true
restore.Draggable = true
Instance.new("UICorner", restore).CornerRadius = UDim.new(1, 0)

local restoreStroke = Instance.new("UIStroke", restore)
restoreStroke.Color = GOLD_DARK
restoreStroke.Thickness = 2.5
restoreStroke.Transparency = 0

applyImage(restore, MINI_IMAGE)

hide.MouseButton1Click:Connect(function()
	main.Visible = false
	restore.Visible = true
end)
restore.MouseButton1Click:Connect(function()
	main.Visible = true
	restore.Visible = false
end)

-- Layout
local layout = Instance.new("UIListLayout", content)
layout.Padding = UDim.new(0, 8)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", content).PaddingTop = UDim.new(0, 35)

-- Speed Box
local speedBox = Instance.new("TextBox", content)
speedBox.Size = UDim2.new(0.9, 0, 0, 40)
speedBox.PlaceholderText = "Speed (ตัวเลข)"
speedBox.PlaceholderColor3 = Color3.fromRGB(90, 65, 10)
speedBox.BackgroundColor3 = GOLD_BUTTON
speedBox.TextColor3 = GOLD_TEXT
speedBox.Font = Enum.Font.GothamBold
speedBox.TextScaled = true
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0, 12)
local speedStroke = Instance.new("UIStroke", speedBox)
speedStroke.Color = GOLD_DARK
speedStroke.Thickness = 1.5

-- Toggle Creator
local function toggle(name)
	local b = Instance.new("TextButton", content)
	b.Size = UDim2.new(0.9, 0, 0, 40)
	b.Text = name .. " : OFF"
	b.BackgroundColor3 = GOLD_BUTTON
	b.TextColor3 = GOLD_TEXT
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)

	local bStroke = Instance.new("UIStroke", b)
	bStroke.Color = GOLD_DARK
	bStroke.Thickness = 1.5

	local state = false
	b.MouseButton1Click:Connect(function()
		state = not state
		b.Text = name .. " : " .. (state and "ON" or "OFF")
		b.BackgroundColor3 = state and Color3.fromRGB(255, 220, 75) or GOLD_BUTTON
	end)
	return function() return state end
end

local infJump = toggle("Infinite Jump")
local noclip = toggle("Noclip")
local aimlock = toggle("ClickLock (Turn Only)")
local espToggle = toggle("ESP Distance")

-- Speed ไม่หาย
RS.RenderStepped:Connect(function()
	local char = plr.Character
	if char and tonumber(speedBox.Text) then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = tonumber(speedBox.Text) end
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
			if v:IsA("BasePart") then v.CanCollide = false end
		end
	end
end)

-- AimLock (หันอย่างเดียว ไม่เดิน)
local function getNearest()
	local closest, dist = nil, math.huge
	if not plr.Character or not plr.Character:FindFirstChild("HumanoidRootPart") then return end
	for _, p in ipairs(game.Players:GetPlayers()) do
		if p ~= plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			local d = (plr.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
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
			hrp.CFrame = look -- หันอย่างเดียว ไม่ขยับเดิน
		end
	end
end)

-- ESP ระยะ
local espFolder = Instance.new("Folder", gui)
RS.RenderStepped:Connect(function()
	for _, p in ipairs(game.Players:GetPlayers()) do
		if p ~= plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and espToggle() then
			if not espFolder:FindFirstChild(p.Name) then
				local bill = Instance.new("BillboardGui", espFolder)
				bill.Name = p.Name
				bill.Size = UDim2.new(0, 100, 0, 25)
				bill.AlwaysOnTop = true
				bill.Adornee = p.Character.HumanoidRootPart

				local txt = Instance.new("TextLabel", bill)
				txt.Size = UDim2.new(1, 0, 1, 0)
				txt.BackgroundTransparency = 1
				txt.TextColor3 = Color3.fromRGB(255, 215, 50)
				txt.TextScaled = true
			end
			local d = (plr.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
			espFolder[p.Name].TextLabel.Text = p.Name .. " [" .. math.floor(d) .. "]"
		elseif espFolder:FindFirstChild(p.Name) then
			espFolder[p.Name]:Destroy()
		end
	end
end)
