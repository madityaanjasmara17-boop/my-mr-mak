-- Small UI kit: everything sized in Scale, text scaled, a consistent look (dark paper,
-- typewriter headings, amber accents), clear close buttons that work on touch.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Lang = require(script.Parent.Lang)

local UI = {}

local C = Config.COLORS
UI.C = C
UI.TITLE_FONT = Enum.Font.SpecialElite
UI.BODY_FONT = Enum.Font.GothamMedium
UI.BOLD_FONT = Enum.Font.GothamBold

local player = Players.LocalPlayer

function UI.gui(name: string, order: number?): ScreenGui
	local pg = player:WaitForChild("PlayerGui")
	local old = pg:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = order or 0
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = pg
	return g
end

function UI.frame(parent: Instance, props: { [string]: any }?): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = C.panel
	f.BorderSizePixel = 0
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	f.Parent = parent
	return f
end

function UI.corner(parent: Instance, scale: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scale or 0.08, 0)
	c.Parent = parent
	return c
end

function UI.stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color or C.amber
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0.3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

function UI.aspect(parent: Instance, ratio: number)
	local a = Instance.new("UIAspectRatioConstraint")
	a.AspectRatio = ratio
	a.Parent = parent
	return a
end

function UI.pad(parent: Instance, scale: number)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(scale, 0)
	p.PaddingRight = UDim.new(scale, 0)
	p.PaddingTop = UDim.new(scale, 0)
	p.PaddingBottom = UDim.new(scale, 0)
	p.Parent = parent
	return p
end

function UI.text(parent: Instance, text: string, props: { [string]: any }?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = UI.BODY_FONT
	t.TextScaled = true
	t.TextWrapped = true
	t.TextColor3 = C.paper
	t.Text = Lang.t(text)
	t.RichText = true
	if props then
		for k, v in props do
			if k ~= "MaxText" then
				(t :: any)[k] = v
			end
		end
	end
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = (props and props.MaxText) or 40
	cap.MinTextSize = 8
	cap.Parent = t
	t.Parent = parent
	return t
end

function UI.button(parent: Instance, text: string, onClick: () -> (), props: { [string]: any }?): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.BackgroundColor3 = Color3.fromRGB(58, 48, 36)
	b.BorderSizePixel = 0
	b.Font = UI.BOLD_FONT
	b.TextScaled = true
	b.TextColor3 = C.paper
	b.Text = Lang.t(text)
	b.RichText = true
	if props then
		for k, v in props do
			if k ~= "MaxText" then
				(b :: any)[k] = v
			end
		end
	end
	UI.corner(b, 0.2)
	UI.stroke(b, C.amber, 1.2, 0.5)
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = (props and props.MaxText) or 28
	cap.MinTextSize = 8
	cap.Parent = b
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.12, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.Parent = b
	b.Activated:Connect(function()
		UI.click()
		onClick()
	end)
	b.Parent = parent
	return b
end

-- A big "X / KEMBALI" button in the panel's top-right corner.
function UI.close(parent: Instance, onClose: () -> ()): TextButton
	local b = UI.button(parent, "X  KEMBALI", onClose, {
		Size = UDim2.fromScale(0.2, 0.07),
		Position = UDim2.fromScale(0.985, 0.015),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(110, 36, 30),
		ZIndex = 20,
	})
	return b
end

function UI.list(parent: Instance, padding: number?, horizontal: boolean?): UIListLayout
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(padding or 0.01, 0)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.FillDirection = if horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = parent
	return l
end

function UI.scroll(parent: Instance, props: { [string]: any }?): ScrollingFrame
	local s = Instance.new("ScrollingFrame")
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.ScrollBarThickness = 6
	s.ScrollBarImageColor3 = C.amber
	s.AutomaticCanvasSize = Enum.AutomaticSize.Y
	s.CanvasSize = UDim2.new()
	s.ScrollingDirection = Enum.ScrollingDirection.Y
	if props then
		for k, v in props do
			(s :: any)[k] = v
		end
	end
	s.Parent = parent
	return s
end

function UI.tween(inst: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?)
	local t = TweenService:Create(inst, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local clickSound: Sound? = nil
function UI.click()
	if not clickSound then
		local s = Instance.new("Sound")
		s.SoundId = "rbxasset://sounds/clickfast.wav"
		s.Volume = 0.35
		s.Parent = game:GetService("SoundService")
		clickSound = s
	end
	(clickSound :: Sound):Play()
end

-- A dim full-screen panel with a centred card; returns (gui, card).
function UI.panel(name: string, order: number?, ratio: number?): (ScreenGui, Frame)
	local g = UI.gui(name, order or 10)
	local dim = UI.frame(g, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35 })
	dim.Name = "Dim"
	local card = UI.frame(g, {
		Name = "Card",
		Size = UDim2.fromScale(0.86, 0.84),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(26, 22, 18),
	})
	UI.corner(card, 0.02)
	UI.stroke(card, C.amber, 2, 0.4)
	if ratio then
		UI.aspect(card, ratio)
	end
	return g, card
end

function UI.isTouch(): boolean
	local UserInputService = game:GetService("UserInputService")
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

return UI
