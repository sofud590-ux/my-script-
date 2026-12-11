-- PlayerTools GUI (LocalScript)
-- Đặt vào StarterPlayer > StarterPlayerScripts (hoặc StarterGui)
-- Mở/đóng: bấm nút tròn "≡" hoặc phím RightShift

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer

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
-- GUI
---------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "PlayerToolsGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = lp:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 260, 0, 290)
main.Position = UDim2.new(0.5, -130, 0.5, -145)
main.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
title.BackgroundTransparency = 0.35
title.BorderSizePixel = 0
title.Text = "Player Tools"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = main
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

-- Banner video (link raw GitHub), chạy lặp liên tục, tắt tiếng
local VIDEO_URL = "https://raw.githubusercontent.com/sofud590-ux/my-script-/main/images.mp4"
local VIDEO_ASSET_ID = nil -- hoặc "rbxassetid://..." nếu bạn đã upload video lên Roblox (dùng cho Studio)

local banner = Instance.new("VideoFrame")
banner.Size = UDim2.new(1, 0, 1, 0)
banner.Position = UDim2.new(0, 0, 0, 0)
banner.ZIndex = 0 -- nằm dưới cùng, làm nền động cho cả UI
banner.BackgroundColor3 = Color3.fromRGB(10, 0, 5)
banner.BorderSizePixel = 0
banner.Looped = true
banner.Volume = 0
banner.Parent = main
Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 10)

task.spawn(function()
	local src = VIDEO_ASSET_ID
	if not src then
		-- Cần executor/môi trường có HttpGet + writefile + getcustomasset
		local ok, result = pcall(function()
			local data = game:HttpGet(VIDEO_URL)
			writefile("PlayerTools_banner.mp4", data)
			return getcustomasset("PlayerTools_banner.mp4")
		end)
		if ok then src = result end
	end
	if src then
		banner.Video = src
		banner.Looped = true
		banner.Playing = true
	end
end)

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -16, 1, -42)
list.Position = UDim2.new(0, 8, 0, 38)
list.BackgroundTransparency = 1
list.Parent = main
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0, 6)

-- Kéo thả bằng thanh tiêu đề
do
	local dragging, dragStart, startPos
	title.InputBegan:Connect(function(i)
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

local ON_COLOR = Color3.fromRGB(60, 190, 90)
local OFF_COLOR = Color3.fromRGB(190, 60, 60)

-- Tạo 1 hàng: tên + (ô nhập số) + nút ON/OFF
local function makeRow(label, key, valueKey, onToggle)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	row.BackgroundTransparency = 0.4 -- trong mờ để thấy video nền
	row.BorderSizePixel = 0
	row.Parent = list
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 80, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 14
	lbl.Parent = row

	if valueKey then
		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 60, 0, 22)
		box.Position = UDim2.new(0, 92, 0.5, -11)
		box.BackgroundColor3 = Color3.fromRGB(55, 55, 66)
		box.BorderSizePixel = 0
		box.Text = tostring(values[valueKey])
		box.PlaceholderText = "number"
		box.TextColor3 = Color3.new(1, 1, 1)
		box.Font = Enum.Font.Gotham
		box.TextSize = 14
		box.ClearTextOnFocus = false
		box.Parent = row
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
		box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n then
				values[valueKey] = n
			else
				box.Text = tostring(values[valueKey])
			end
		end)
	end

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 52, 0, 22)
	btn.Position = UDim2.new(1, -60, 0.5, -11)
	btn.BackgroundColor3 = OFF_COLOR
	btn.BorderSizePixel = 0
	btn.Text = "OFF"
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	btn.MouseButton1Click:Connect(function()
		state[key] = not state[key]
		btn.Text = state[key] and "ON" or "OFF"
		btn.BackgroundColor3 = state[key] and ON_COLOR or OFF_COLOR
		if onToggle then onToggle(state[key]) end
	end)
end

---------------------------------------------------------------------
-- Tính năng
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
-- Nút đóng/mở
---------------------------------------------------------------------
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 40, 0, 40)
toggle.Position = UDim2.new(0, 12, 0.5, -20)
toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
toggle.Text = "≡"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 24
toggle.Parent = gui
Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

toggle.MouseButton1Click:Connect(function()
	main.Visible = not main.Visible
end)

UIS.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
		main.Visible = not main.Visible
	end
end)
