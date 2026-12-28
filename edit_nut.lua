-- Edit Button: kéo / phóng to / thu nhỏ / ẩn nút trên màn hình
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
local root = (gethui and gethui()) or game:GetService("CoreGui")
local FILE = "editnut_" .. game.PlaceId .. ".json"

if getgenv and getgenv().EditNutOff then getgenv().EditNutOff() end

local config = {}  -- path -> {x, y, s, hide}
local orig = setmetatable({}, {__mode = "k"})
local alive, editing, selected, trash = true, false, nil, {}

local function pathOf(obj)
	local parts = {}
	while obj and obj ~= pg do
		local n = 0
		for _, c in ipairs(obj.Parent:GetChildren()) do
			if c.Name == obj.Name then
				n += 1
				if c == obj then break end
			end
		end
		table.insert(parts, 1, obj.Name .. "#" .. n)
		obj = obj.Parent
	end
	return table.concat(parts, "/")
end

local function find(path)
	local cur = pg
	for part in string.gmatch(path, "[^/]+") do
		local name, idx = string.match(part, "^(.*)#(%d+)$")
		local n, nxt = 0, nil
		for _, c in ipairs(cur:GetChildren()) do
			if c.Name == name then
				n += 1
				if n == tonumber(idx) then nxt = c break end
			end
		end
		if not nxt then return nil end
		cur = nxt
	end
	return cur
end

local function remember(obj)
	if not orig[obj] then
		local sc = obj:FindFirstChildOfClass("UIScale")
		orig[obj] = {pos = obj.Position, vis = obj.Visible, sc = sc,
			base = sc and sc.Scale or 1, made = false}
	end
	return orig[obj]
end

local function apply(obj, d)
	local o = remember(obj)
	obj.Position = o.pos + UDim2.fromOffset(d.x, d.y)
	if d.s ~= 1 then
		if not o.sc or not o.sc.Parent then
			o.sc = Instance.new("UIScale")
			o.sc.Parent = obj
			o.made = true
		end
	end
	if o.sc then o.sc.Scale = o.base * d.s end
	if d.hide then obj.Visible = false end
end

local function restoreAll()
	for obj, o in pairs(orig) do
		if obj.Parent then
			obj.Position = o.pos
			obj.Visible = o.vis
			if o.sc then
				if o.made then o.sc:Destroy() else o.sc.Scale = o.base end
			end
		end
	end
	table.clear(orig)
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "EditNut"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = root

-- lớp chặn: đang edit thì bấm vào nút game không bị kích hoạt
local blocker = Instance.new("TextButton")
blocker.Size = UDim2.fromScale(1, 1)
blocker.BackgroundTransparency = 1
blocker.Text = ""
blocker.Visible = false
blocker.Parent = gui

local box = Instance.new("Frame")
box.BackgroundTransparency = 1
box.Visible = false
box.Parent = gui
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 255, 200)
stroke.Thickness = 2
stroke.Parent = box

local function button(parent, text, color, size, pos, fn)
	local b = Instance.new("TextButton")
	b.Text, b.Size, b.Position = text, size, pos or UDim2.new()
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.ZIndex = 5
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.Activated:Connect(function() fn(b) end)
	return b
end

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(120, 171)
panel.Position = UDim2.new(0, 45, 0.3, 0)
panel.BackgroundTransparency = 1
panel.Parent = gui
Instance.new("UIListLayout", panel).Padding = UDim.new(0, 3)

local bar = Instance.new("Frame")
bar.Size = UDim2.fromOffset(200, 30)
bar.Position = UDim2.new(0.5, -100, 0, 60)
bar.BackgroundTransparency = 1
bar.Visible = false
bar.Parent = gui

local function data(obj)
	local p = pathOf(obj)
	config[p] = config[p] or {x = 0, y = 0, s = 1, hide = false}
	return config[p], p
end

local function resize(k)
	if selected and selected.Parent then
		local d = data(selected)
		d.s = math.clamp(d.s + k, 0.3, 3)
		apply(selected, d)
	end
end

local RED, BLUE, GREEN = Color3.fromRGB(200, 50, 60), Color3.fromRGB(50, 110, 220), Color3.fromRGB(40, 150, 80)
button(bar, "+ Size", BLUE, UDim2.fromOffset(62, 30), UDim2.fromOffset(0, 0), function() resize(0.1) end)
button(bar, "- Size", BLUE, UDim2.fromOffset(62, 30), UDim2.fromOffset(68, 0), function() resize(-0.1) end)

local trashBtn
button(bar, "Delete", RED, UDim2.fromOffset(62, 30), UDim2.fromOffset(136, 0), function()
	if not (selected and selected.Parent) then return end
	local d, p = data(selected)
	remember(selected)
	d.hide = true
	apply(selected, d)
	table.insert(trash, p)
	trashBtn.Text = "Trash (" .. #trash .. ")"
	selected = nil
end)

local S = UDim2.fromOffset(120, 26)
local editBtn
local drag
local function setEditing(v)
	editing = v
	editBtn.Text = "Edit Mode: " .. (v and "ON" or "OFF")
	editBtn.BackgroundColor3 = v and GREEN or BLUE
	blocker.Visible, bar.Visible = v, v
	if not v then selected, drag = nil, nil end
end
editBtn = button(panel, "Edit Mode: OFF", BLUE, S, nil, function() setEditing(not editing) end)

button(panel, "Save Config", GREEN, S, nil, function(b)
	if writefile then
		writefile(FILE, Http:JSONEncode(config))
		b.Text = "Đã lưu!"
	else
		b.Text = "Không lưu được"
	end
	task.delay(1.5, function() b.Text = "Save Config" end)
end)

local function refreshTrash()
	table.clear(trash)
	for p, d in pairs(config) do
		if d.hide then table.insert(trash, p) end
	end
	trashBtn.Text = "Trash (" .. #trash .. ")"
end

button(panel, "Load Config", Color3.fromRGB(180, 130, 30), S, nil, function()
	if isfile and isfile(FILE) then
		restoreAll()
		config = Http:JSONDecode(readfile(FILE))
		refreshTrash()
	end
end)

-- bấm Trash = lấy lại nút ẩn gần nhất
trashBtn = button(panel, "Trash (0)", RED, S, nil, function()
	local p = table.remove(trash)
	if p and config[p] then
		config[p].hide = false
		local obj = find(p)
		if obj and orig[obj] then obj.Visible = orig[obj].vis end
	end
	trashBtn.Text = "Trash (" .. #trash .. ")"
end)

local sure = false
button(panel, "Reset tất cả", Color3.fromRGB(120, 70, 190), S, nil, function(b)
	if not sure then
		sure = true
		b.Text = "Bấm lần nữa"
		task.delay(3, function()
			sure = false
			b.Text = "Reset tất cả"
		end)
		return
	end
	sure = false
	b.Text = "Reset tất cả"
	restoreAll()
	config = {}
	table.clear(trash)
	trashBtn.Text = "Trash (0)"
	selected, drag = nil, nil
	if delfile and isfile and isfile(FILE) then delfile(FILE) end
end)

local conns = {}
local function off()
	alive = false
	for _, c in ipairs(conns) do c:Disconnect() end
	restoreAll()
	gui:Destroy()
end
button(panel, "Remove Script", RED, S, nil, off)
if getgenv then getgenv().EditNutOff = off end

-- chọn và kéo
table.insert(conns, blocker.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
	for _, obj in ipairs(pg:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)) do
		if obj:IsA("GuiButton") then
			selected = obj
			local d = data(obj)
			remember(obj)
			drag = {input = input, start = input.Position, x = d.x, y = d.y, d = d}
			return
		end
	end
	selected = nil
end))

table.insert(conns, UIS.InputChanged:Connect(function(input)
	if not (drag and selected and selected.Parent) then return end
	if input == drag.input or input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - drag.start
		drag.d.x, drag.d.y = drag.x + delta.X, drag.y + delta.Y
		apply(selected, drag.d)
	end
end))

table.insert(conns, UIS.InputEnded:Connect(function(input)
	if drag and (input == drag.input or input.UserInputType == Enum.UserInputType.MouseButton1) then
		drag = nil
	end
end))

table.insert(conns, game:GetService("RunService").RenderStepped:Connect(function()
	local show = editing and selected ~= nil and selected.Parent ~= nil
	box.Visible = show
	if show then
		local p, s = selected.AbsolutePosition, selected.AbsoluteSize
		box.Position, box.Size = UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(s.X, s.Y)
	end
end))

-- nút nhỏ mở/đóng bảng: bấm để mở/đóng, giữ kéo để dời chỗ
panel.Visible = false
local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(32, 32)
mini.Position = UDim2.new(0, 8, 0.3, 0)
mini.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
mini.BackgroundTransparency = 0.3
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 14
mini.Text = "UI"
mini.ZIndex = 10
mini.Parent = gui
Instance.new("UICorner", mini).CornerRadius = UDim.new(1, 0)

-- giữ nút UI và bảng luôn nằm trong màn hình
local function moveMini(x, y)
	local screen = gui.AbsoluteSize
	if screen.X < 50 or screen.Y < 50 then return end
	x = math.clamp(x, 0, screen.X - 32)
	y = math.clamp(y, 0, screen.Y - 32)
	mini.Position = UDim2.fromOffset(x, y)
	local px = x + 38
	if px + 120 > screen.X then px = x - 126 end -- sát mép phải thì mở sang trái
	panel.Position = UDim2.fromOffset(px, math.clamp(y, 0, math.max(0, screen.Y - 171)))
end

local function startPos()
	moveMini(8, gui.AbsoluteSize.Y * 0.3)
end
startPos()
task.defer(startPos)

-- xoay máy / đổi kích thước thì kéo lại vào trong
table.insert(conns, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	moveMini(mini.Position.X.Offset, mini.Position.Y.Offset)
end))

local mInput, mStart, mPos, moved
table.insert(conns, mini.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
		mInput, mStart, mPos, moved = input, input.Position, Vector2.new(mini.Position.X.Offset, mini.Position.Y.Offset), false
	end
end))
table.insert(conns, UIS.InputChanged:Connect(function(input)
	if not mInput then return end
	if input == mInput or input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - mStart
		if delta.Magnitude > 8 then moved = true end
		if moved then
			moveMini(mPos.X + delta.X, mPos.Y + delta.Y)
		end
	end
end))
table.insert(conns, UIS.InputEnded:Connect(function(input)
	if not mInput then return end
	if input == mInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
		mInput = nil
		if not moved then
			panel.Visible = not panel.Visible
			if not panel.Visible then setEditing(false) end
		end
	end
end))

-- tự load, và áp lại khi hồi sinh / game vẽ lại UI
if isfile and isfile(FILE) then
	pcall(function() config = Http:JSONDecode(readfile(FILE)) end)
	refreshTrash()
end
task.spawn(function()
	while alive do
		for p, d in pairs(config) do
			local obj = find(p)
			if obj and obj:IsA("GuiObject") then apply(obj, d) end
		end
		task.wait(0.5)
	end
end)
