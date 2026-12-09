-- Troll Script: Fullscreen Unmovable UI + FPS Drop (1 FPS)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- Tạo ScreenGui ưu tiên gắn vào CoreGui và phủ kín toàn màn hình (kể cả thanh TopBar)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CoCaiNitTrollGui"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999999

local success = pcall(function()
    screenGui.Parent = CoreGui
end)
if not success then
    screenGui.Parent = player:WaitForChild("PlayerGui")
end

-- Khung nền tràn màn hình, khóa kéo và chặn click xuyên qua
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(1, 0, 1, 0)
mainFrame.Position = UDim2.new(0, 0, 0, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = false
mainFrame.Parent = screenGui

-- Viền cầu vồng xung quanh màn hình
local uiStroke = Instance.new("UIStroke")
uiStroke.Thickness = 8
uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
uiStroke.Parent = mainFrame

-- Dòng chữ ở chính giữa màn hình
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

-- Tự động gắn lại nếu bị xóa khỏi giao diện
screenGui.AncestryChanged:Connect(function(_, parent)
    if not parent then
        pcall(function()
            screenGui.Parent = CoreGui
        end)
    end
end)

-- Vòng lặp đổi màu cầu vồng + ghìm FPS xuống ~1 FPS
local hue = 0
local targetFPS = 1
local frameTime = 1 / targetFPS

RunService.RenderStepped:Connect(function()
    hue = (hue + 0.05) % 1
    local color = Color3.fromHSV(hue, 1, 1)
    uiStroke.Color = color
    trollLabel.TextColor3 = color

    -- Vòng lặp chiếm dụng CPU trong 1 giây mỗi khung hình để khóa ở mức ~1 FPS
    local startTime = os.clock()
    while (os.clock() - startTime) < frameTime do
        local _ = math.sqrt(math.random(1, 100000)) * math.sin(os.clock())
    end
end)
