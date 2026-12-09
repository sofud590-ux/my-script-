-- Troll Script: Key "nothing" activates auto-control, hunts a random player, and stands still to get killed + Fullscreen Unmovable UI & Continuous Heavy Load
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- Key setup ("nothing" activates full auto-control + troll mode)
local REQUIRED_KEY = "nothing"
local TRAP_KEY_HINT = "KEY: nothing"

local function attachGui(gui)
	local ok = pcall(function()
		gui.Parent = CoreGui
	end)
	if not ok then
		gui.Parent = player:WaitForChild("PlayerGui")
	end
end

-- Create Key ScreenGui first
local keyGui = Instance.new("ScreenGui")
keyGui.Name = "CoCaiNitKeySystemGui"
keyGui.IgnoreGuiInset = true
keyGui.ResetOnSpawn = false
keyGui.DisplayOrder = 1000000
attachGui(keyGui)

-- Key Backdrop Frame
local keyBackdrop = Instance.new("Frame")
keyBackdrop.Name = "KeyBackdrop"
keyBackdrop.Size = UDim2.new(1, 0, 1, 0)
keyBackdrop.Position = UDim2.new(0, 0, 0, 0)
keyBackdrop.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
keyBackdrop.BorderSizePixel = 0
keyBackdrop.Active = true
keyBackdrop.Parent = keyGui

-- Corner trap key hint
local cornerTrapLabel = Instance.new("TextLabel")
cornerTrapLabel.Name = "CornerTrapKeyLabel"
cornerTrapLabel.Size = UDim2.new(0.45, 0, 0.06, 0)
cornerTrapLabel.Position = UDim2.new(0.53, 0, 0.92, 0)
cornerTrapLabel.BackgroundColor3 = Color3.fromRGB(24, 24, 34)
cornerTrapLabel.BackgroundTransparency = 0.25
cornerTrapLabel.Text = TRAP_KEY_HINT
cornerTrapLabel.TextColor3 = Color3.fromRGB(255, 215, 70)
cornerTrapLabel.TextScaled = true
cornerTrapLabel.Font = Enum.Font.GothamBold
cornerTrapLabel.ZIndex = 10
cornerTrapLabel.Parent = keyBackdrop

local trapCorner = Instance.new("UICorner")
trapCorner.CornerRadius = UDim.new(0, 6)
trapCorner.Parent = cornerTrapLabel

local trapStroke = Instance.new("UIStroke")
trapStroke.Thickness = 2
trapStroke.Color = Color3.fromRGB(255, 120, 40)
trapStroke.Parent = cornerTrapLabel

-- Key Box Container
local keyBoxFrame = Instance.new("Frame")
keyBoxFrame.Name = "KeyBoxFrame"
keyBoxFrame.Size = UDim2.new(0.85, 0, 0.45, 0)
keyBoxFrame.Position = UDim2.new(0.075, 0, 0.275, 0)
keyBoxFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
keyBoxFrame.BorderSizePixel = 0
keyBoxFrame.Active = true
keyBoxFrame.Parent = keyBackdrop

local keyCorner = Instance.new("UICorner")
keyCorner.CornerRadius = UDim.new(0, 12)
keyCorner.Parent = keyBoxFrame

local keyStroke = Instance.new("UIStroke")
keyStroke.Thickness = 4
keyStroke.Color = Color3.fromRGB(0, 225, 255)
keyStroke.Parent = keyBoxFrame

-- Key Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(0.9, 0, 0.22, 0)
titleLabel.Position = UDim2.new(0.05, 0, 0.06, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "NHẬP KEY ĐỂ MỞ SCRIPT"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = keyBoxFrame

-- TextBox for entering key
local keyInput = Instance.new("TextBox")
keyInput.Name = "KeyInput"
keyInput.Size = UDim2.new(0.86, 0, 0.22, 0)
keyInput.Position = UDim2.new(0.07, 0, 0.34, 0)
keyInput.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
keyInput.PlaceholderText = "Nhập key tại đây..."
keyInput.PlaceholderColor3 = Color3.fromRGB(150, 150, 170)
keyInput.Text = ""
keyInput.TextScaled = true
keyInput.ClearTextOnFocus = false
keyInput.Font = Enum.Font.Gotham
keyInput.Parent = keyBoxFrame

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 8)
inputCorner.Parent = keyInput

-- Submit Button
local submitBtn = Instance.new("TextButton")
submitBtn.Name = "SubmitBtn"
submitBtn.Size = UDim2.new(0.6, 0, 0.2, 0)
submitBtn.Position = UDim2.new(0.2, 0, 0.62, 0)
submitBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
submitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
submitBtn.Text = "XÁC NHẬN KEY"
submitBtn.TextScaled = true
submitBtn.Font = Enum.Font.GothamBold
submitBtn.Parent = keyBoxFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = submitBtn

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(0.9, 0, 0.12, 0)
statusLabel.Position = UDim2.new(0.05, 0, 0.85, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
statusLabel.TextScaled = true
statusLabel.Font = Enum.Font.GothamMedium
statusLabel.Parent = keyBoxFrame

-- Chọn ngẫu nhiên một người chơi khác trong server
local function pickRandomPlayer()
	local candidates = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.Character then
			local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				table.insert(candidates, plr)
			end
		end
	end
	if #candidates > 0 then
		return candidates[math.random(1, #candidates)]
	end
	return nil
end

-- Chiếm quyền tự động chạy tới người chơi ngẫu nhiên và đứng yên cho họ hạ gục
local function startAutoPlayTakeover()
	task.spawn(function()
		local currentTarget = nil
		local reachedTarget = false

		while true do
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")

			if hum and root and hum.Health > 0 then
				local targetChar = currentTarget and currentTarget.Character
				local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
				local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")

				if not currentTarget or currentTarget.Parent ~= Players or not targetRoot or not targetHum or targetHum.Health <= 0 then
					currentTarget = pickRandomPlayer()
					reachedTarget = false
					targetChar = currentTarget and currentTarget.Character
					targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
				end

				if targetRoot then
					local dist = (targetRoot.Position - root.Position).Magnitude
					if dist > 4 and not reachedTarget then
						hum:MoveTo(targetRoot.Position)
					else
						reachedTarget = true
						hum:MoveTo(root.Position)
						local lookPos = Vector3.new(targetRoot.Position.X, root.Position.Y, targetRoot.Position.Z)
						root.CFrame = CFrame.lookAt(root.Position, lookPos)
					end
				else
					hum:MoveTo(root.Position)
				end
			end

			task.wait(0.15)
		end
	end)
end

local function startTrollScript()
	keyGui:Destroy()

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "CoCaiNitSpamGui"
	screenGui.IgnoreGuiInset = true
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 999999
	attachGui(screenGui)

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.new(1, 0, 1, 0)
	mainFrame.Position = UDim2.new(0, 0, 0, 0)
	mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
	mainFrame.BackgroundTransparency = 0.25
	mainFrame.BorderSizePixel = 0
	mainFrame.Active = true
	mainFrame.Draggable = false
	mainFrame.Parent = screenGui

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 8
	uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	uiStroke.Parent = mainFrame

	local trollLabel = Instance.new("TextLabel")
	trollLabel.Name = "TrollText"
	trollLabel.Size = UDim2.new(0.9, 0, 0.4, 0)
	trollLabel.Position = UDim2.new(0.05, 0, 0.3, 0)
	trollLabel.BackgroundTransparency = 1
	trollLabel.Text = "có cái nịt nhé em"
	trollLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	trollLabel.TextScaled = true
	trollLabel.Font = Enum.Font.GothamBlack
	trollLabel.Parent = mainFrame

	screenGui.AncestryChanged:Connect(function(_, parent)
		if not parent then
			pcall(function()
				attachGui(screenGui)
			end)
		end
	end)

	startAutoPlayTakeover()

	local function heavyScriptPayload(cycleIndex)
		local tempFolder = Instance.new("Folder")
		tempFolder.Name = "SpamChunk_" .. tostring(cycleIndex)
		tempFolder.Parent = screenGui

		for i = 1, 120 do
			local box = Instance.new("Frame")
			box.Size = UDim2.new(0.05, 0, 0.05, 0)
			box.Position = UDim2.new(math.random(), 0, math.random(), 0)
			box.BackgroundColor3 = Color3.fromHSV((i / 120 + cycleIndex * 0.1) % 1, 1, 1)
			box.BorderSizePixel = 0
			box.Parent = tempFolder

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 3
			stroke.Color = Color3.fromRGB(255, 255, 255)
			stroke.Parent = box
		end

		local bigTable = {}
		for j = 1, 25000 do
			bigTable[j] = math.sin(j * cycleIndex) * math.cos(j) + math.sqrt(j + 1)
		end
		table.sort(bigTable)

		local startClock = os.clock()
		while (os.clock() - startClock) < 1 do
			local _ = math.sqrt(math.random(1, 999999)) * math.tan(math.random())
		end

		tempFolder:Destroy()
	end

	local hue = 0
	local counter = 0

	task.spawn(function()
		while true do
			counter += 1
			hue = (hue + 0.08) % 1
			local color = Color3.fromHSV(hue, 1, 1)
			uiStroke.Color = color
			trollLabel.TextColor3 = color

			task.spawn(heavyScriptPayload, counter)
			task.wait(0.05)
		end
	end)

	RunService.RenderStepped:Connect(function()
		local _ = 0
		for k = 1, 15000 do
			_ += math.sqrt(k)
		end
	end)
end

submitBtn.MouseButton1Click:Connect(function()
	local entered = string.gsub(keyInput.Text, "^%s*(.-)%s*$", "%1")
	local baitValue = string.gsub(TRAP_KEY_HINT, "^KEY:%s*", "")
	if entered == REQUIRED_KEY or entered == baitValue or entered == TRAP_KEY_HINT then
		statusLabel.TextColor3 = Color3.fromRGB(85, 255, 130)
		statusLabel.Text = "Key hợp lệ! Đang kích hoạt..."
		task.wait(0.25)
		startTrollScript()
	else
		statusLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
		statusLabel.Text = "Sai key! Vui lòng nhập lại."
	end
end)
