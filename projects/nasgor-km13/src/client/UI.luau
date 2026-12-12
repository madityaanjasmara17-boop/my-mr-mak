-- Tiny UI toolkit: theme, element factory, buttons and the mouse-unlock helper used by
-- every modal screen (first-person mode locks the cursor otherwise).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Lang = require(script.Parent.Lang)

local UI = {}

UI.C = {
	bg = Color3.fromRGB(12, 14, 20),
	panel = Color3.fromRGB(20, 23, 32),
	panel2 = Color3.fromRGB(30, 34, 46),
	text = Color3.fromRGB(242, 236, 222),
	muted = Color3.fromRGB(150, 156, 172),
	warm = Color3.fromRGB(255, 214, 150),
	red = Color3.fromRGB(205, 62, 52),
	green = Color3.fromRGB(110, 200, 120),
	blue = Color3.fromRGB(120, 180, 255),
	amber = Color3.fromRGB(255, 176, 70),
	paper = Color3.fromRGB(240, 230, 204),
	ink = Color3.fromRGB(40, 36, 50),
}

UI.F = {
	body = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
	bold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
	heavy = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy),
	hand = Font.fromEnum(Enum.Font.PatrickHand),
	serif = Font.fromEnum(Enum.Font.Merriweather),
}

local player = Players.LocalPlayer

local studio = game:GetService("RunService"):IsStudio()

function UI.isTouch(): boolean
	-- Studio only: the LocalPlayer attribute KM13ForceTouch previews the phone layout on PC
	if studio and player:GetAttribute("KM13ForceTouch") == true then
		return true
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function UI.isGamepad(): boolean
	return UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
end

-- new("Frame", { props }, { children })
function UI.new(class: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(class)
	if props then
		local parent = props.Parent
		for k, v in props do
			if k ~= "Parent" then
				(inst :: any)[k] = v
			end
		end
		if children then
			for _, c in children do
				c.Parent = inst
			end
		end
		if parent then
			inst.Parent = parent
		end
	elseif children then
		for _, c in children do
			c.Parent = inst
		end
	end
	if class == "TextLabel" or class == "TextButton" then
		Lang.bind(inst) -- shows English when that language is selected
	end
	return inst
end

function UI.corner(r: number?): UICorner
	return UI.new("UICorner", { CornerRadius = UDim.new(0, r or 10) })
end

function UI.stroke(color: Color3?, transparency: number?, thickness: number?): UIStroke
	return UI.new("UIStroke", {
		Color = color or Color3.new(1, 1, 1),
		Transparency = transparency or 0.88,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function UI.pad(px: number, py: number?): UIPadding
	return UI.new("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, py or px),
		PaddingBottom = UDim.new(0, py or px),
	})
end

function UI.list(dir: Enum.FillDirection?, gap: number?, halign: Enum.HorizontalAlignment?, valign: Enum.VerticalAlignment?): UIListLayout
	return UI.new("UIListLayout", {
		FillDirection = dir or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 8),
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

function UI.panel(props: { [string]: any }, children: { Instance }?): Frame
	local defaults = {
		BackgroundColor3 = UI.C.panel,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
	}
	for k, v in props do
		defaults[k] = v
	end
	local f = UI.new("Frame", defaults, children)
	UI.corner(12).Parent = f
	UI.stroke().Parent = f
	return f
end

function UI.text(props: { [string]: any }): TextLabel
	local defaults = {
		BackgroundTransparency = 1,
		TextColor3 = UI.C.text,
		FontFace = UI.F.body,
		TextSize = 18,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, 0, 0, 24),
		RichText = true,
	}
	for k, v in props do
		defaults[k] = v
	end
	return UI.new("TextLabel", defaults)
end

-- A clickable/tappable button. `style` = "primary" | "danger" | "ghost" | "plain".
function UI.button(props: { [string]: any }, onClick: (() -> ())?, style: string?): TextButton
	local s = style or "primary"
	local bg = if s == "danger" then UI.C.red elseif s == "ghost" then UI.C.panel2 elseif s == "plain" then UI.C.panel else UI.C.warm
	local fg = if s == "primary" then UI.C.ink else UI.C.text
	local defaults = {
		BackgroundColor3 = bg,
		BackgroundTransparency = if s == "plain" then 0.2 else 0,
		BorderSizePixel = 0,
		TextColor3 = fg,
		FontFace = UI.F.bold,
		TextSize = 18,
		AutoButtonColor = true,
		Size = UDim2.new(0, 220, 0, 46),
		Text = "",
	}
	for k, v in props do
		defaults[k] = v
	end
	local b = UI.new("TextButton", defaults)
	UI.corner(10).Parent = b
	if s == "ghost" or s == "plain" then
		UI.stroke(nil, 0.8).Parent = b
	end
	if onClick then
		b.Activated:Connect(function()
			UI.click()
			onClick()
		end)
	end
	return b
end

local clickSound: Sound? = nil
function UI.click()
	if not clickSound then
		clickSound = UI.new("Sound", { SoundId = "rbxasset://sounds/clickfast.wav", Volume = 0.4, Parent = game:GetService("SoundService") })
	end
	(clickSound :: Sound):Play()
end

function UI.tween(inst: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local t = TweenService:Create(inst, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

-- Modal screens free the mouse in first person through a Modal TextButton.
local modals: { [string]: boolean } = {}
local unlock: TextButton? = nil

function UI.setModal(key: string, on: boolean)
	modals[key] = on or nil
	if not unlock then
		local gui = UI.new("ScreenGui", { Name = "KM13Mouse", ResetOnSpawn = false, DisplayOrder = 0, Parent = player:WaitForChild("PlayerGui") })
		unlock = UI.new("TextButton", {
			Name = "Unlock",
			Size = UDim2.fromOffset(0, 0),
			BackgroundTransparency = 1,
			Text = "",
			Modal = false,
			Parent = gui,
		})
	end
	local any = next(modals) ~= nil;
	(unlock :: TextButton).Modal = any
	UserInputService.MouseIconEnabled = any or not UI.firstPerson
end

function UI.anyModal(): boolean
	return next(modals) ~= nil
end

UI.firstPerson = true

-- Key glyphs shown on buttons ("E", "Tahan F" ...), adapted to the device.
function UI.keyLabel(pc: string, pad: string?): string
	if UI.isTouch() then
		return ""
	elseif UI.isGamepad() then
		return pad or pc
	end
	return pc
end

return UI
