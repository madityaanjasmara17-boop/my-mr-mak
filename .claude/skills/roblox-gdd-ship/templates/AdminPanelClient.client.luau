-- STUDIO_ONLY_ADMIN_PANEL
-- Studio-only admin panel, client side. F2 or the ADMIN button opens it.
-- The panel is made entirely here, so StarterGui stays free of it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if not RunService:IsStudio() then
	script:Destroy()
	return
end

local remote = ReplicatedStorage:WaitForChild("StudioAdminRemote", 15)
if not remote then
	warn("[StudioAdmin] No server side found")
	return
end

local gui = Instance.new("ScreenGui")
gui.Name = "StudioAdminPanel"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.IgnoreGuiInset = true

local function style(item: GuiObject, color: Color3)
	item.BackgroundColor3 = color
	item.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = item
end

local function label(parent: Instance, text: string, height: number): TextLabel
	local item = Instance.new("TextLabel")
	item.Size = UDim2.new(1, 0, 0, height)
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.GothamBold
	item.TextSize = 13
	item.TextColor3 = Color3.fromRGB(235, 235, 240)
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.TextWrapped = true
	item.Text = text
	item.Parent = parent
	return item
end

local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.AnchorPoint = Vector2.new(1, 0)
toggle.Position = UDim2.new(1, -12, 0, 60)
toggle.Size = UDim2.fromOffset(70, 28)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 13
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.Text = "ADMIN"
style(toggle, Color3.fromRGB(170, 45, 45))
toggle.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(1, 0)
panel.Position = UDim2.new(1, -12, 0, 94)
panel.Size = UDim2.fromOffset(270, 420)
panel.Visible = false
style(panel, Color3.fromRGB(28, 28, 34))
panel.Parent = gui

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = panel

local status = label(panel, "Studio only. F2 to close.", 34)
status.Name = "Status"
status.Font = Enum.Font.Gotham

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Commands"
scroll.Position = UDim2.fromOffset(0, 38)
scroll.Size = UDim2.new(1, 0, 1, -38)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.CanvasSize = UDim2.new()
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function run(id: string, value: string?)
	status.Text = "Running..."
	local ok, message = remote:InvokeServer("run", id, value)
	status.Text = message
	status.TextColor3 = if ok then Color3.fromRGB(130, 225, 150) else Color3.fromRGB(255, 130, 130)
end

local function addCommand(command, order: number)
	local row = Instance.new("Frame")
	row.Name = command.id
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -8, 0, 30)
	row.BackgroundTransparency = 1
	row.Parent = scroll

	local box: TextBox? = nil
	if command.input then
		box = Instance.new("TextBox")
		box.Name = "Value"
		box.AnchorPoint = Vector2.new(1, 0)
		box.Position = UDim2.fromScale(1, 0)
		box.Size = UDim2.new(0, 64, 1, 0)
		box.Font = Enum.Font.Gotham
		box.TextSize = 13
		box.TextColor3 = Color3.new(1, 1, 1)
		box.ClearTextOnFocus = false
		box.Text = command.input
		style(box, Color3.fromRGB(58, 58, 68))
		box.Parent = row
	end

	local button = Instance.new("TextButton")
	button.Name = "Run"
	button.Size = if box then UDim2.new(1, -70, 1, 0) else UDim2.fromScale(1, 1)
	button.Font = Enum.Font.Gotham
	button.TextSize = 13
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Text = command.label
	style(button, Color3.fromRGB(62, 82, 130))
	button.Parent = row
	button.Activated:Connect(function()
		run(command.id, box and box.Text)
	end)
end

local order = 0
local groups: { [string]: { any } } = {}
local groupNames = {}
for _, command in remote:InvokeServer("list") do
	if not groups[command.group] then
		groups[command.group] = {}
		table.insert(groupNames, command.group)
	end
	table.insert(groups[command.group], command)
end
for _, name in groupNames do
	order += 1
	local heading = label(scroll, name, 20)
	heading.LayoutOrder = order
	for _, command in groups[name] do
		order += 1
		addCommand(command, order)
	end
end

local function flip()
	panel.Visible = not panel.Visible
end
toggle.Activated:Connect(flip)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F2 then
		flip()
	end
end)

gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
