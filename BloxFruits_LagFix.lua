--[[
    Blox Fruits - Lag Fix (FPS Booster)
    - GUI đóng/mở mượt (tween), kéo thả được, hỗ trợ cả điện thoại
    - Font pixel kiểu Minecraft (Enum.Font.Arcade)
    - Mỗi tính năng bật/tắt riêng, tự áp dụng cho vật thể mới sinh ra
    Lưu ý: rejoin game để khôi phục đồ họa gốc.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local FONT = Enum.Font.Arcade -- font pixel gần giống Minecraft nhất có sẵn trong Roblox

--------------------------------------------------------------------
-- Cấu hình bật/tắt
--------------------------------------------------------------------
local Flags = {
    Quality = false,      -- hạ chất lượng đồ họa + tắt bóng
    HeavyFX = false,      -- XÓA hẳn hiệu ứng nặng (hạt, trail, beam, đèn, khí quyển, mây...)
    Motion = false,       -- giảm chuyển động (đứng yên animation người chơi khác, mây, sóng)
    Materials = false,    -- vật liệu phẳng, bỏ phản chiếu
    Textures = false,     -- ẩn decal/texture
    Particles = false,    -- tắt hiệu ứng hạt, trail, lửa, khói, đèn, viền sáng
    SkinTex = false,      -- giảm texture skin (nhân vật, vũ khí, phụ kiện)
    PostFX = false,       -- tắt blur, bloom, sunrays...
    Water = false,        -- tắt sóng nước
    Unlock = false,       -- mở khóa FPS
}

--------------------------------------------------------------------
-- Hàm tối ưu
--------------------------------------------------------------------
local function inCharacter(inst)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character and inst:IsDescendantOf(plr.Character) then
            return true
        end
    end
    return false
end

local function isSkinPart(inst)
    return inCharacter(inst) or inst:FindFirstAncestorOfClass("Tool") ~= nil
        or inst:FindFirstAncestorOfClass("Accessory") ~= nil
end

local hookedAnimators = {}

local function freezeAnimator(animator)
    if not hookedAnimators[animator] then
        hookedAnimators[animator] = true
        animator.AnimationPlayed:Connect(function(track)
            if Flags.Motion then
                pcall(function() track:Stop(0) end)
            end
        end)
    end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        pcall(function() track:Stop(0) end)
    end
end

local function optimize(v)
    if Flags.HeavyFX then
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam")
            or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles")
            or v:IsA("Explosion") or v:IsA("Light") or v:IsA("Highlight")
            or v:IsA("ForceField") or v:IsA("PostEffect")
            or v:IsA("Atmosphere") or v:IsA("Clouds") then
            v:Destroy()
            return
        end
    end

    if Flags.Motion and v:IsA("Animator") then
        local char = v:FindFirstAncestorOfClass("Model")
        local plr = char and Players:GetPlayerFromCharacter(char)
        if plr and plr ~= LocalPlayer then -- chỉ người chơi khác, nhân vật của bạn vẫn bình thường
            freezeAnimator(v)
        end
    end

    if Flags.Particles then
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
            or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam")
            or v:IsA("Highlight") then
            v.Enabled = false
        elseif v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
            v.Enabled = false
        elseif v:IsA("ForceField") then
            v.Visible = false
        elseif v:IsA("Explosion") then
            v.BlastPressure = 0
            v.BlastRadius = 0
            v.Visible = false
        end
    end

    if Flags.SkinTex then
        if v:IsA("SurfaceAppearance") then
            v:Destroy() -- về màu gốc, không load texture PBR
        elseif v:IsA("MeshPart") and v.TextureID ~= "" and isSkinPart(v) then
            v.TextureID = ""
        elseif v:IsA("SpecialMesh") and v.TextureId ~= "" and isSkinPart(v) then
            v.TextureId = ""
        elseif (v:IsA("Decal") or v:IsA("Texture")) and v.Name ~= "face" and isSkinPart(v) then
            v.Transparency = 1
        end
    end

    if Flags.Textures and (v:IsA("Decal") or v:IsA("Texture")) and not inCharacter(v) then
        v.Transparency = 1
    end

    if Flags.Materials and v:IsA("BasePart") and not v:IsA("Terrain") then
        v.Material = Enum.Material.SmoothPlastic
        v.Reflectance = 0
    end

    if Flags.Quality and v:IsA("BasePart") and not v:IsA("Terrain") then
        v.CastShadow = false
    end

    if Flags.PostFX and v:IsA("PostEffect") then
        v.Enabled = false
    end
end

local function sweep(root)
    local list = root:GetDescendants()
    for i = 1, #list do
        pcall(optimize, list[i])
        if i % 400 == 0 then
            task.wait() -- chia nhỏ để không bị đơ khi quét
        end
    end
end

local function applyGlobal()
    if Flags.Quality then
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.ShadowSoftness = 0
        pcall(function() sethiddenproperty(Lighting, "Technology", Enum.Technology.Compatibility) end)
    end

    if Flags.Water then
        local t = workspace:FindFirstChildOfClass("Terrain")
        if t then
            t.WaterWaveSize = 0
            t.WaterWaveSpeed = 0
            t.WaterReflectance = 0
            t.WaterTransparency = 1
        end
    end

    if Flags.Motion then
        local t = workspace:FindFirstChildOfClass("Terrain")
        if t then
            t.WaterWaveSpeed = 0
            local clouds = t:FindFirstChildOfClass("Clouds")
            if clouds then clouds.Enabled = false end
        end
    end

    if setfpscap then
        pcall(setfpscap, Flags.Unlock and 240 or 60)
    end
end

local function runAll()
    applyGlobal()
    task.spawn(function()
        sweep(workspace)
        sweep(Lighting)
    end)
end

-- Áp dụng cho vật thể mới (map load thêm, skill mới...)
workspace.DescendantAdded:Connect(function(v)
    pcall(optimize, v)
end)
Lighting.DescendantAdded:Connect(function(v)
    pcall(optimize, v)
end)

--------------------------------------------------------------------
-- GUI
--------------------------------------------------------------------
local parent
pcall(function() parent = gethui and gethui() end)
parent = parent or CoreGui

local old = parent:FindFirstChild("BF_LagFix")
if old then old:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "BF_LagFix"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = parent

local COL_BG = Color3.fromRGB(46, 46, 46)
local COL_DARK = Color3.fromRGB(28, 28, 28)
local COL_GREEN = Color3.fromRGB(85, 170, 60)
local COL_OFF = Color3.fromRGB(110, 40, 40)
local COL_TEXT = Color3.fromRGB(255, 255, 255)
local COL_SHADOW = Color3.fromRGB(60, 60, 60)

local function stroke(obj, color, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.new(0, 0, 0)
    s.Thickness = thick or 2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function label(parentObj, text, size, pos, textSize, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = FONT
    l.Text = text
    l.TextColor3 = COL_TEXT
    l.TextSize = textSize or 16
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Size = size
    l.Position = pos or UDim2.new()
    l.Parent = parentObj
    return l
end

-- Kéo thả
local function makeDraggable(handle, target)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startInput
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- Cửa sổ chính (CanvasGroup để fade mượt cả nội dung)
local FULL = UDim2.new(0, 300, 0, 340)
local Main = Instance.new("CanvasGroup")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.Size = UDim2.new(0, 0, 0, 0)
Main.GroupTransparency = 1
Main.BackgroundColor3 = COL_BG
Main.BorderSizePixel = 0
Main.Visible = false
Main.Parent = Gui
stroke(Main, Color3.new(0, 0, 0), 3)

local Title = Instance.new("Frame")
Title.Size = UDim2.new(1, 0, 0, 36)
Title.BackgroundColor3 = COL_DARK
Title.BorderSizePixel = 0
Title.Parent = Main
label(Title, "BLOX FRUITS LAG FIX", UDim2.new(1, -44, 1, 0), UDim2.new(0, 10, 0, 0), 16)

local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0, 28, 0, 28)
Close.Position = UDim2.new(1, -32, 0, 4)
Close.BackgroundColor3 = COL_OFF
Close.BorderSizePixel = 0
Close.Font = FONT
Close.Text = "X"
Close.TextColor3 = COL_TEXT
Close.TextSize = 16
Close.AutoButtonColor = false
Close.Parent = Title
stroke(Close, Color3.new(0, 0, 0), 2)

local FpsLabel = label(Main, "FPS: --", UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 40), 14)
FpsLabel.TextColor3 = Color3.fromRGB(120, 255, 120)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Position = UDim2.new(0, 8, 0, 64)
Scroll.Size = UDim2.new(1, -16, 1, -72)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.CanvasSize = UDim2.new()
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Main
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = Scroll

local function addToggle(text, flagName)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -6, 0, 34)
    row.BackgroundColor3 = COL_DARK
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = Scroll
    stroke(row, Color3.new(0, 0, 0), 2)
    label(row, text, UDim2.new(1, -60, 1, 0), UDim2.new(0, 8, 0, 0), 14)

    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 40, 0, 22)
    box.Position = UDim2.new(1, -48, 0.5, -11)
    box.BackgroundColor3 = COL_OFF
    box.BorderSizePixel = 0
    box.Parent = row
    stroke(box, Color3.new(0, 0, 0), 2)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = COL_TEXT
    knob.BorderSizePixel = 0
    knob.Parent = box

    local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    row.MouseButton1Click:Connect(function()
        Flags[flagName] = not Flags[flagName]
        local on = Flags[flagName]
        TweenService:Create(box, info, { BackgroundColor3 = on and COL_GREEN or COL_OFF }):Play()
        TweenService:Create(knob, info, {
            Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }):Play()
        runAll()
    end)
end

local function addButton(text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 34)
    b.BackgroundColor3 = COL_GREEN
    b.BorderSizePixel = 0
    b.Font = FONT
    b.Text = text
    b.TextColor3 = COL_TEXT
    b.TextSize = 14
    b.AutoButtonColor = false
    b.Parent = Scroll
    stroke(b, Color3.new(0, 0, 0), 2)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(105, 195, 75) }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = COL_GREEN }):Play()
    end)
    b.MouseButton1Click:Connect(callback)
end

addToggle("Giam do hoa + tat bong", "Quality")
addToggle("Vat lieu phang", "Materials")
addToggle("An texture / decal", "Textures")
addToggle("Giam hieu ung (skill, den)", "Particles")
addToggle("XOA hieu ung nang", "HeavyFX")
addToggle("Giam chuyen dong", "Motion")
addToggle("Giam texture skin", "SkinTex")
addToggle("Tat blur / bloom / rays", "PostFX")
addToggle("Tat song nuoc", "Water")
addToggle("Mo khoa FPS (240)", "Unlock")

addButton("BAT TAT CA", function()
    for k in pairs(Flags) do Flags[k] = true end
    runAll()
    -- cập nhật giao diện công tắc
    for _, row in ipairs(Scroll:GetChildren()) do
        local box = row:IsA("TextButton") and row:FindFirstChildOfClass("Frame")
        if box then
            box.BackgroundColor3 = COL_GREEN
            box:FindFirstChildOfClass("Frame").Position = UDim2.new(1, -19, 0.5, -8)
        end
    end
end)

addButton("DON RAM", function()
    collectgarbage("collect")
end)

-- Nút mở/đóng nổi
local Toggle = Instance.new("TextButton")
Toggle.Name = "Toggle"
Toggle.Size = UDim2.new(0, 56, 0, 56)
Toggle.Position = UDim2.new(0, 16, 0.5, -28)
Toggle.BackgroundColor3 = COL_GREEN
Toggle.BorderSizePixel = 0
Toggle.Font = FONT
Toggle.Text = "LAG"
Toggle.TextColor3 = COL_TEXT
Toggle.TextSize = 16
Toggle.AutoButtonColor = false
Toggle.Parent = Gui
stroke(Toggle, Color3.new(0, 0, 0), 3)
makeDraggable(Toggle, Toggle)
makeDraggable(Title, Main)

Toggle.MouseEnter:Connect(function()
    TweenService:Create(Toggle, TweenInfo.new(0.12), { Size = UDim2.new(0, 62, 0, 62) }):Play()
end)
Toggle.MouseLeave:Connect(function()
    TweenService:Create(Toggle, TweenInfo.new(0.12), { Size = UDim2.new(0, 56, 0, 56) }):Play()
end)

-- Đóng / mở mượt
local isOpen = false
local busy = false

local function setOpen(state)
    if busy or state == isOpen then return end
    busy = true
    isOpen = state
    if state then
        Main.Visible = true
        local t = TweenService:Create(Main,
            TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = FULL, GroupTransparency = 0 })
        t:Play()
        t.Completed:Wait()
    else
        local t = TweenService:Create(Main,
            TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
            { Size = UDim2.new(0, 0, 0, 0), GroupTransparency = 1 })
        t:Play()
        t.Completed:Wait()
        Main.Visible = false
    end
    busy = false
end

-- Phân biệt "kéo" và "bấm" cho nút nổi
local downPos
Toggle.MouseButton1Down:Connect(function() downPos = Toggle.AbsolutePosition end)
Toggle.MouseButton1Up:Connect(function()
    if downPos and (Toggle.AbsolutePosition - downPos).Magnitude < 6 then
        setOpen(not isOpen)
    end
end)
Close.MouseButton1Click:Connect(function() setOpen(false) end)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not isOpen)
    end
end)

-- Đếm FPS
local frames, last = 0, tick()
RunService.RenderStepped:Connect(function()
    frames += 1
    local now = tick()
    if now - last >= 0.5 then
        FpsLabel.Text = "FPS: " .. math.floor(frames / (now - last))
        frames, last = 0, now
    end
end)

setOpen(true)
