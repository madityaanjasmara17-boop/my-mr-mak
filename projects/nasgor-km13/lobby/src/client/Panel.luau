-- The lobby screen: a hint while you are not in a party, short notices, and one panel:
-- in an empty tent the setup (size, access, BUAT PARTY), in a party its members, the
-- host's settings and the buttons. The panel is rebuilt from each snapshot and whenever
-- you step into or out of an empty tent; only the countdown changes in between. Theme
-- and fonts follow the game's UI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Lang = require(script.Parent.Lang)
local Tents = require(script.Parent.Tents)

local Panel = {}

local C = {
	panel = Color3.fromRGB(20, 23, 32),
	panel2 = Color3.fromRGB(30, 34, 46),
	text = Color3.fromRGB(242, 236, 222),
	muted = Color3.fromRGB(150, 156, 172),
	warm = Color3.fromRGB(255, 214, 150),
	red = Color3.fromRGB(205, 62, 52),
	green = Color3.fromRGB(110, 200, 120),
	blue = Color3.fromRGB(120, 180, 255),
	ink = Color3.fromRGB(40, 36, 50),
}
local F = {
	body = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
	bold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
	heavy = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy),
}

local player = Players.LocalPlayer
local send: (string, any?) -> () = function() end
local invite: () -> () = function() end

local gui: ScreenGui
local scale: UIScale
local hint: Frame
local toasts: Frame
local panel: Frame
local header: TextButton
local title: TextLabel
local chip: TextLabel
local chevron: TextLabel
local body: Frame
local collapsed = false
local latest: { any } = {}
local mine: any = nil -- the party this player is in
local here: number? = nil -- the empty tent this player stands in, when not in a party
-- settings picked before BUAT PARTY, kept for the next party
local draft = { max = Config.MAX_PARTY, access = Config.ACCESS[1] }

-------------------------------------------------------------------------------------------
-- Small element helpers
-------------------------------------------------------------------------------------------
local function new(class: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(class)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, c in children or {} do
		c.Parent = inst
	end
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(r: number): UICorner
	return new("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function stroke(transparency: number?): UIStroke
	return new("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = transparency or 0.88, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function list(dir: Enum.FillDirection, gap: number, halign: Enum.HorizontalAlignment?): UIListLayout
	return new("UIListLayout", {
		FillDirection = dir,
		Padding = UDim.new(0, gap),
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

local function pad(px: number, py: number): UIPadding
	return new("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, py),
		PaddingBottom = UDim.new(0, py),
	})
end

local function text(props: { [string]: any }): TextLabel
	local defaults: { [string]: any } = {
		BackgroundTransparency = 1,
		TextColor3 = C.text,
		FontFace = F.body,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 20),
	}
	for k, v in props do
		defaults[k] = v
	end
	return new("TextLabel", defaults)
end

local clickSound: Sound? = nil
local function click()
	if not clickSound then
		clickSound = new("Sound", { SoundId = "rbxasset://sounds/clickfast.wav", Volume = 0.4, Parent = game:GetService("SoundService") })
	end
	(clickSound :: Sound):Play()
end

-- style: "primary" | "danger" | "ghost" | "on" (a selected option) | "off"
local function button(label: string, style: string, props: { [string]: any }, onClick: (() -> ())?): TextButton
	local bg = if style == "primary" or style == "on" then C.warm elseif style == "danger" then C.red else C.panel2
	local defaults: { [string]: any } = {
		BackgroundColor3 = bg,
		BorderSizePixel = 0,
		TextColor3 = if style == "primary" or style == "on" then C.ink else C.text,
		FontFace = F.bold,
		TextSize = 15,
		AutoButtonColor = onClick ~= nil,
		Text = label,
		Size = UDim2.new(1, 0, 0, 40),
	}
	for k, v in props do
		defaults[k] = v
	end
	local b = new("TextButton", defaults, { corner(8) })
	if style == "ghost" or style == "off" then
		stroke(0.8).Parent = b
	end
	if onClick then
		b.Activated:Connect(function()
			click()
			onClick()
		end)
	end
	return b
end

-------------------------------------------------------------------------------------------
-- Notices
-------------------------------------------------------------------------------------------
function Panel.notice(message: string)
	local toast = new("Frame", {
		BackgroundColor3 = C.panel,
		BackgroundTransparency = 0.1,
		Size = UDim2.fromOffset(0, 38),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = toasts,
	}, { corner(19), stroke(), pad(18, 0) })
	local label = text({
		Text = message,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		TextWrapped = false,
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = F.bold,
		Parent = toast,
	})
	local items = {}
	for _, c in toasts:GetChildren() do
		if c:IsA("Frame") then
			table.insert(items, c)
		end
	end
	if #items > 3 then
		items[1]:Destroy()
	end
	task.delay(4, function()
		if toast.Parent then
			local info = TweenInfo.new(0.4)
			TweenService:Create(toast, info, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(label, info, { TextTransparency = 1 }):Play()
			local s = toast:FindFirstChildOfClass("UIStroke")
			if s then
				TweenService:Create(s, info, { Transparency = 1 }):Play()
			end
			task.wait(0.45)
			toast:Destroy()
		end
	end)
end

-------------------------------------------------------------------------------------------
-- The party panel
-------------------------------------------------------------------------------------------
local function caption(value: string, order: number)
	text({ Text = value, FontFace = F.bold, TextSize = 12, TextColor3 = C.muted, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = order, Parent = body })
end

-- A row of options; the selected one is highlighted. `enabled(value)` greys out choices.
local function options(order: number, choices: { { any } }, selected: any, host: boolean, onPick: (any) -> (), enabled: ((any) -> boolean)?)
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order, Parent = body }, { list(Enum.FillDirection.Horizontal, 6) })
	local n = #choices
	for i, choice in choices do
		local value, label = choice[1], choice[2]
		local on = value == selected
		local usable = host and not on and (enabled == nil or enabled(value))
		local b = button(label, if on then "on" else "off", {
			Size = UDim2.new(1 / n, -6 * (n - 1) / n, 1, 0),
			TextSize = 14,
			LayoutOrder = i,
			Parent = row,
		}, if usable then function()
			onPick(value)
		end else nil)
		if not on and not usable then
			b.TextTransparency = 0.55
			b.BackgroundTransparency = 0.4
		end
	end
end

local function memberRow(order: number, member: any?, party: any, host: boolean)
	local row = new("Frame", {
		BackgroundColor3 = C.panel2,
		BackgroundTransparency = if member then 0.2 else 0.6,
		Size = UDim2.new(1, 0, 0, 40),
		LayoutOrder = order,
		Parent = body,
	}, { corner(8) })
	if not member then
		text({ Text = Lang.t("Slot kosong"), TextColor3 = C.muted, Position = UDim2.fromOffset(44, 10), Size = UDim2.new(1, -52, 0, 20), Parent = row })
		new("Frame", { BackgroundColor3 = C.panel, Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(4, 4), Parent = row }, { corner(16), stroke(0.85) })
		return
	end
	new("ImageLabel", {
		BackgroundColor3 = C.panel,
		Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48", member.id),
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromOffset(4, 4),
		Parent = row,
	}, { corner(16) })
	local you = member.id == player.UserId
	local function escape(s: string): string
		return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
	end
	local handle = if member.user ~= member.name then '  <font color="#969CAC" size="12">@' .. escape(member.user) .. "</font>" else ""
	text({
		Text = escape(member.name) .. handle,
		RichText = true,
		FontFace = F.bold,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextWrapped = false,
		Position = UDim2.fromOffset(44, 10),
		Size = UDim2.new(1, -112, 0, 20),
		TextColor3 = if you then C.warm else C.text,
		Parent = row,
	})
	if member.id == party.host then
		new("TextLabel", {
			BackgroundColor3 = C.warm,
			Text = Lang.t("HOST"),
			TextColor3 = C.ink,
			FontFace = F.heavy,
			TextSize = 11,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(52, 22),
			Parent = row,
		}, { corner(11) })
	elseif host and party.state ~= "teleport" then
		button("X", "ghost", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -6, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			TextSize = 14,
			TextColor3 = C.red,
			Parent = row,
		}, function()
			send("Kick", member.id)
		end)
	end
end

local function chipState(party: any): (string, Color3)
	if party.state == "teleport" then
		return Lang.t("BERANGKAT..."), C.green
	end
	local s = Tents.secondsLeft(party)
	return Lang.t("BERANGKAT %d", s), if s <= Config.COUNTDOWN_FULL then C.green else C.warm
end

local function sizeChoices(): { { any } }
	local sizes = {}
	for n = 1, Config.MAX_PARTY do
		table.insert(sizes, { n, tostring(n) })
	end
	return sizes
end

local ACCESS_CHOICES = { { "publik", "Publik" }, { "teman", "Teman saja" } }
local function accessChoices(): { { any } }
	local out = {}
	for _, c in ACCESS_CHOICES do
		table.insert(out, { c[1], Lang.t(c[2]) })
	end
	return out
end

local function countdownNote(order: number, extra: string?)
	local note = Lang.t("Berangkat otomatis: %d detik, atau %d detik saat party penuh.", Config.COUNTDOWN_WAIT, Config.COUNTDOWN_FULL)
	if extra then
		note ..= "\n" .. extra
	end
	text({ Text = note, TextSize = 12, TextColor3 = C.muted, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = order, Parent = body })
end

local rebuild: () -> ()

-- In an empty tent: pick the size and access, then BUAT PARTY.
local function buildSetup(id: number)
	caption(Lang.t("JUMLAH PEMAIN"), 1)
	options(2, sizeChoices(), draft.max, true, function(n)
		draft.max = n
		rebuild()
	end)
	caption(Lang.t("AKSES"), 3)
	options(4, accessChoices(), draft.access, true, function(v)
		draft.access = v
		rebuild()
	end)
	countdownNote(5)
	button(Lang.t("BUAT PARTY"), "primary", { LayoutOrder = 6, TextSize = 17, Size = UDim2.new(1, 0, 0, 46), Parent = body }, function()
		send("Create", { tent = id, max = draft.max, access = draft.access })
	end)
end

function rebuild()
	for _, c in body:GetChildren() do
		if not c:IsA("UIListLayout") then
			c:Destroy()
		end
	end
	local party = mine
	if not party then
		if here then
			buildSetup(here)
		end
		return
	end
	local host = party.host == player.UserId
	local editable = host and party.state == "open"
	local count = #party.members

	caption(Lang.t("PEMAIN %d/%d", count, party.max), 1)
	for i = 1, party.max do
		memberRow(1 + i, party.members[i], party, host)
	end
	-- Members beyond the size (cannot happen, the server refuses it) still show.
	for i = party.max + 1, count do
		memberRow(1 + i, party.members[i], party, host)
	end

	caption(Lang.t("JUMLAH PEMAIN"), 10)
	options(11, sizeChoices(), party.max, editable, function(n)
		send("SetMax", n)
	end, function(n)
		return n >= count
	end)
	caption(Lang.t("AKSES"), 12)
	options(13, accessChoices(), party.access, editable, function(v)
		send("SetAccess", v)
	end)
	countdownNote(16, if host then nil else Lang.t("Hanya host yang bisa mengubah pengaturan."))

	if party.state == "teleport" then
		return
	end
	local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 21, Parent = body }, { list(Enum.FillDirection.Horizontal, 8) })
	button(Lang.t("UNDANG TEMAN"), "ghost", { Size = UDim2.new(0.5, -4, 1, 0), TextSize = 13, LayoutOrder = 1, Parent = row }, invite)
	button(Lang.t(if host then "BUBARKAN" else "KELUAR"), "danger", { Size = UDim2.new(0.5, -4, 1, 0), TextSize = 13, LayoutOrder = 2, Parent = row }, function()
		send(if host then "Disband" else "Leave")
	end)
	text({ Text = Lang.t("Keluar dari tenda = keluar dari party."), TextSize = 12, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 22, Parent = body })
end

local function refreshHeader()
	chevron.Text = if collapsed then "+" else "-"
	if mine then
		title.Text = Lang.t("PARTY %d", mine.id)
		local label, color = chipState(mine)
		chip.Text = label
		chip.TextColor3 = color
	elseif here then
		title.Text = Lang.t("PARTY %d", here)
		chip.Text = Lang.t("TENDA KOSONG")
		chip.TextColor3 = C.muted
	end
end

local function refresh()
	panel.Visible = mine ~= nil or here ~= nil
	hint.Visible = not panel.Visible
	rebuild()
	refreshHeader()
end

-- The empty tent the local player stands in, when they are not in a party.
local function emptyTentHere(): number?
	if mine then
		return nil
	end
	for _, party in latest do
		if party.state == "idle" and Tents.standingIn(party.id, 0) then
			return party.id
		end
	end
	return nil
end

function Panel.set(parties: { any })
	latest = parties
	mine = nil
	for _, party in parties do
		for _, m in party.members do
			if m.id == player.UserId then
				mine = party
			end
		end
	end
	here = emptyTentHere()
	refresh()
end

-- Every frame: stepping into or out of an empty tent, and the countdown in the header.
function Panel.step()
	local now = emptyTentHere()
	if now ~= here then
		here = now
		refresh()
	elseif mine and mine.state == "open" then
		refreshHeader()
	end
end

local function fit()
	local camera = Workspace.CurrentCamera
	if camera then
		local vp = camera.ViewportSize
		scale.Scale = math.clamp(math.min(vp.X / 1100, vp.Y / 720), 0.6, 1)
	end
end

function Panel.build(sendFn: (string, any?) -> (), inviteFn: () -> ())
	send = sendFn
	invite = inviteFn
	gui = new("ScreenGui", {
		Name = "LobbyUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	})
	scale = new("UIScale", { Parent = gui })

	hint = new("Frame", {
		BackgroundColor3 = C.panel,
		BackgroundTransparency = 0.15,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(0, 40),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = gui,
	}, { corner(20), stroke(), pad(20, 0) })
	text({
		Text = Lang.t("Masuk ke salah satu tenda untuk membuat atau ikut party."),
		FontFace = F.bold,
		TextColor3 = C.warm,
		TextWrapped = false,
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Parent = hint,
	})

	toasts = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 60),
		Size = UDim2.new(0, 600, 0, 200),
		Parent = gui,
	}, { list(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center) })
	local toastLayout = toasts:FindFirstChildOfClass("UIListLayout") :: UIListLayout
	toastLayout.VerticalAlignment = Enum.VerticalAlignment.Top

	panel = new("Frame", {
		Name = "Party",
		BackgroundColor3 = C.panel,
		BackgroundTransparency = 0.08,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(330, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		Parent = gui,
	}, { corner(12), stroke(), pad(14, 12), list(Enum.FillDirection.Vertical, 10) })

	header = new("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 0, Parent = panel })
	title = text({ Text = "PARTY", FontFace = F.heavy, TextSize = 22, Size = UDim2.new(1, -150, 1, 0), Parent = header })
	chip = text({
		Text = "",
		FontFace = F.heavy,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 0),
		Size = UDim2.new(0, 130, 1, 0),
		Parent = header,
	})
	chevron = text({
		Text = "-",
		FontFace = F.bold,
		TextColor3 = C.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 18, 1, 0),
		Parent = header,
	})
	header.Activated:Connect(function()
		collapsed = not collapsed
		body.Visible = not collapsed
		refreshHeader()
	end)

	body = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
		Parent = panel,
	}, { list(Enum.FillDirection.Vertical, 8) })

	fit()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
end

return Panel
