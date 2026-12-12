-- SULUR UI theme: quarantine field-kit look. Dark olive canvas, amber stencil, mono numbers.
local TweenService = game:GetService("TweenService")

local Theme = {}

Theme.c = {
	ink = Color3.fromRGB(8, 12, 9),
	panel = Color3.fromRGB(17, 23, 18),
	panel2 = Color3.fromRGB(24, 32, 25),
	panel3 = Color3.fromRGB(31, 41, 32),
	line = Color3.fromRGB(58, 71, 55),
	text = Color3.fromRGB(232, 230, 216),
	dim = Color3.fromRGB(154, 160, 144),
	faint = Color3.fromRGB(98, 106, 94),
	amber = Color3.fromRGB(232, 163, 61),
	amberDim = Color3.fromRGB(146, 100, 40),
	moss = Color3.fromRGB(127, 160, 90),
	blood = Color3.fromRGB(196, 74, 58),
	night = Color3.fromRGB(112, 152, 202),
	cyan = Color3.fromRGB(111, 211, 180),
	violet = Color3.fromRGB(174, 126, 202),
	paper = Color3.fromRGB(214, 208, 188),
	paperInk = Color3.fromRGB(36, 34, 28),
	shadow = Color3.fromRGB(0, 0, 0),
}

Theme.font = Enum.Font.Gotham
Theme.medium = Enum.Font.GothamMedium
Theme.bold = Enum.Font.GothamBold
Theme.black = Enum.Font.GothamBlack
Theme.mono = Enum.Font.Code

function Theme.corner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 4)
	c.Parent = inst
	return c
end

function Theme.stroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.c.line
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

function Theme.padding(inst, all, top, right, bottom, left)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or all or 0)
	p.PaddingRight = UDim.new(0, right or all or 0)
	p.PaddingBottom = UDim.new(0, bottom or all or 0)
	p.PaddingLeft = UDim.new(0, left or all or 0)
	p.Parent = inst
	return p
end

function Theme.new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then inst[k] = v end
	end
	inst.Parent = (props and props.Parent) or parent
	return inst
end

function Theme.frame(parent, props)
	props = props or {}
	props.BackgroundColor3 = props.BackgroundColor3 or Theme.c.panel
	props.BorderSizePixel = props.BorderSizePixel or 0
	return Theme.new("Frame", props, parent)
end

function Theme.text(parent, props)
	props = props or {}
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.BorderSizePixel = 0
	props.Font = props.Font or Theme.font
	props.TextColor3 = props.TextColor3 or Theme.c.text
	props.TextSize = props.TextSize or 14
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	props.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
	return Theme.new("TextLabel", props, parent)
end

function Theme.image(parent, props)
	props = props or {}
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.BorderSizePixel = 0
	return Theme.new("ImageLabel", props, parent)
end

function Theme.button(parent, props)
	props = props or {}
	local base = props.BackgroundColor3 or Theme.c.panel2
	local hover = props.HoverColor3 or Theme.c.panel3
	local textColor = props.TextColor3 or Theme.c.text
	local btn = Instance.new("TextButton")
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = base
	btn.BorderSizePixel = 0
	btn.Font = props.Font or Theme.medium
	btn.Text = props.Text or ""
	btn.TextColor3 = textColor
	btn.TextSize = props.TextSize or 13
	btn.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Center
	btn.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
	btn.Size = props.Size or UDim2.fromOffset(120, 34)
	btn.Position = props.Position or UDim2.fromOffset(0, 0)
	btn.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	btn.LayoutOrder = props.LayoutOrder or 0
	btn.Visible = props.Visible ~= false
	btn.TextWrapped = props.TextWrapped or false
	btn.RichText = props.RichText or false
	btn.ZIndex = props.ZIndex or 1
	btn.Parent = parent
	Theme.corner(btn, props.Radius or 3)
	Theme.stroke(btn, props.StrokeColor or Theme.c.line, props.StrokeThickness or 1, props.StrokeTransparency or 0)
	if props.Accent then
		local accent = Theme.frame(btn, {
			Name = "Accent",
			Size = UDim2.new(0, 3, 1, -8),
			Position = UDim2.new(0, 0, 0, 4),
			BackgroundColor3 = props.Accent,
			ZIndex = 2,
		})
		Theme.corner(accent, 2)
	end
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = hover }):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { BackgroundColor3 = base }):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.06), { BackgroundColor3 = Theme.c.panel }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.1), { BackgroundColor3 = hover }):Play()
	end)
	if props.OnClick then
		btn.MouseButton1Click:Connect(function()
			local ok, err = pcall(props.OnClick)
			if not ok then warn("[SULUR] button error: " .. tostring(err)) end
		end)
	end
	return btn
end

-- Returns bar object with set(value 0..1, text)
function Theme.bar(parent, opts)
	opts = opts or {}
	local holder = Theme.frame(parent, {
		Name = opts.Name or "Bar",
		Size = opts.Size or UDim2.new(1, 0, 0, 8),
		Position = opts.Position,
		AnchorPoint = opts.AnchorPoint,
		BackgroundColor3 = opts.TrackColor or Color3.fromRGB(12, 16, 13),
		LayoutOrder = opts.LayoutOrder or 0,
		ClipsDescendants = true,
		ZIndex = opts.ZIndex or 1,
	})
	Theme.corner(holder, opts.Radius or 2)
	Theme.stroke(holder, opts.StrokeColor or Theme.c.line, 1, 0.55)

	local fill = Theme.frame(holder, {
		Name = "Fill",
		Size = UDim2.fromScale(math.clamp(opts.Value or 0, 0, 1), 1),
		BackgroundColor3 = opts.Color or Theme.c.amber,
		ZIndex = holder.ZIndex,
	})
	Theme.corner(fill, opts.Radius or 2)

	if opts.Gradient then
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(opts.Color or Theme.c.amber, opts.Gradient)
		g.Rotation = 0
		g.Parent = fill
	end

	local label
	if opts.ShowText then
		label = Theme.text(holder, {
			Name = "Value",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromOffset(-6, 0),
			AnchorPoint = Vector2.new(1, 0),
			Font = Theme.mono,
			TextSize = opts.TextSize or 10,
			TextColor3 = opts.TextColor or Theme.c.text,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextStrokeTransparency = 0.4,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			ZIndex = holder.ZIndex + 2,
			Text = opts.Text or "",
		})
	end

	local obj = { holder = holder, fill = fill, label = label, value = opts.Value or 0 }
	function obj.set(value, text, instant)
		value = math.clamp(value or 0, 0, 1)
		obj.value = value
		if instant then
			fill.Size = UDim2.fromScale(value, 1)
		else
			TweenService:Create(fill, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
				Size = UDim2.fromScale(value, 1),
			}):Play()
		end
		if label and text then label.Text = text end
	end
	function obj.setColor(color)
		fill.BackgroundColor3 = color
	end
	return obj
end

function Theme.tag(parent, props)
	props = props or {}
	local tag = Theme.text(parent, {
		Name = props.Name or "Tag",
		Size = props.Size or UDim2.fromOffset(60, 16),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 0,
		BackgroundColor3 = props.Color or Theme.c.amber,
		Font = Theme.bold,
		TextSize = props.TextSize or 9,
		TextColor3 = props.TextColor or Theme.c.ink,
		Text = props.Text or "",
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = props.ZIndex or 2,
	})
	Theme.corner(tag, 2)
	return tag
end

function Theme.divider(parent, position, width)
	return Theme.frame(parent, {
		Name = "Divider",
		Size = UDim2.new(0, width or 1, 0, 1),
		Position = position,
		BackgroundColor3 = Theme.c.line,
		BackgroundTransparency = 0.35,
	})
end

-- Panel shell with header. Returns panel, body, closeButton
function Theme.panel(parent, opts)
	opts = opts or {}
	local size = opts.Size or UDim2.fromOffset(640, 460)
	local panel = Theme.frame(parent, {
		Name = opts.Name or "Panel",
		Size = size,
		Position = opts.Position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = opts.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Theme.c.panel,
		ZIndex = 20,
	})
	Theme.corner(panel, 5)
	Theme.stroke(panel, Theme.c.line, 1, 0.1)

	local top = Theme.frame(panel, {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, opts.HeaderHeight or 54),
		BackgroundColor3 = Theme.c.panel2,
		ZIndex = 21,
	})
	Theme.corner(top, 5)
	local cover = Theme.frame(top, {
		Name = "Square",
		Size = UDim2.new(1, 0, 0, 10),
		Position = UDim2.new(0, 0, 1, -10),
		BackgroundColor3 = Theme.c.panel2,
		ZIndex = 21,
	})
	local accent = Theme.frame(top, {
		Name = "Accent",
		Size = UDim2.new(1, 0, 0, 3),
		Position = UDim2.new(0, 0, 1, -3),
		BackgroundColor3 = opts.Accent or Theme.c.amber,
		ZIndex = 22,
	})

	local title = Theme.text(top, {
		Name = "Title",
		Size = UDim2.new(1, -110, 0, 24),
		Position = UDim2.fromOffset(18, 8),
		Font = Theme.black,
		TextSize = opts.TitleSize or 18,
		TextColor3 = Theme.c.text,
		Text = string.upper(opts.Title or "PANEL"),
		ZIndex = 22,
	})
	local subtitle = Theme.text(top, {
		Name = "Subtitle",
		Size = UDim2.new(1, -110, 0, 14),
		Position = UDim2.fromOffset(19, 32),
		Font = Theme.mono,
		TextSize = 10,
		TextColor3 = Theme.c.faint,
		Text = opts.Subtitle or "",
		ZIndex = 22,
	})

	local close = Theme.button(top, {
		Name = "Close",
		Size = UDim2.fromOffset(30, 26),
		Position = UDim2.new(1, -40, 0, 13),
		BackgroundColor3 = Theme.c.panel3,
		Text = "X",
		TextSize = 13,
		Font = Theme.bold,
		TextColor3 = Theme.c.dim,
		HoverColor3 = Theme.c.blood,
		OnClick = opts.OnClose,
		ZIndex = 23,
	})

	local body = Theme.frame(panel, {
		Name = "Body",
		Size = UDim2.new(1, 0, 1, -(opts.HeaderHeight or 54)),
		Position = UDim2.fromOffset(0, opts.HeaderHeight or 54),
		BackgroundTransparency = 1,
		ZIndex = 20,
	})
	Theme.padding(body, 16)
	return panel, body, close, title, subtitle
end

function Theme.hex(color)
	return string.format("#%02X%02X%02X", math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255))
end

function Theme.format(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(n)
	local out = ""
	local count = 0
	for i = #s, 1, -1 do
		out = string.sub(s, i, i) .. out
		count += 1
		if count % 3 == 0 and i > 1 then out = "." .. out end
	end
	return out
end

function Theme.clock(seconds)
	seconds = math.max(0, math.floor(seconds or 0))
	return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

function Theme.roman(n)
	local map = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII" }
	return map[n] or tostring(n)
end

function Theme.phase(phase)
	if phase == "Night" then
		return "MALAM", Theme.c.night
	elseif phase == "Dusk" then
		return "SENJA", Theme.c.amber
	elseif phase == "Dawn" then
		return "FAJAR", Theme.c.moss
	elseif phase == "Ending" then
		return "AKHIR", Theme.c.blood
	end
	return "SIANG", Theme.c.amber
end

function Theme.fade(inst, transparency, duration)
	TweenService:Create(inst, TweenInfo.new(duration or 0.2), { BackgroundTransparency = transparency }):Play()
end

return Theme
