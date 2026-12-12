-- SULUR panels: inventory, crafting, genset, class, terminal, build, admin, notes.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local Theme = require(script.Parent.Theme)
local HUD = require(script.Parent.HUD)

local c = Theme.c

local Panels = {}
Panels.profile = nil
Panels.state = nil
Panels.mission = nil
Panels.craftList = nil
Panels.onChanged = nil
Panels.onBuildSelect = nil
Panels.adminLog = {}
Panels.noteData = nil

local gui
local backdrop
local current
local currentName
local builders = {}

local CAT_ORDER = { Resource = 1, Food = 2, Ammo = 3, Consumable = 4, Throwable = 5, Tool = 6, Build = 7, Rare = 8, Mission = 9 }

local function itemMeta(id)
	return Data.Items[id]
end

local function itemName(id)
	local meta = Data.Items[id]
	if meta then return meta.name end
	if Data.Weapons[id] then return Data.Weapons[id].name end
	return id
end

local function owned(id)
	local p = Panels.profile
	if not p or not p.inventory then return 0 end
	return p.inventory[id] or 0
end

local function diamonds()
	local p = Panels.profile
	return p and p.diamonds or 0
end

local function sortedInventory()
	local list = {}
	local p = Panels.profile
	if not p or not p.inventory then return list end
	for id, count in pairs(p.inventory) do
		if count > 0 then
			local meta = Data.Items[id]
			table.insert(list, {
				id = id,
				count = count,
				name = meta and meta.name or id,
				cat = meta and meta.cat or "Resource",
				color = meta and meta.color or c.dim,
			})
		end
	end
	table.sort(list, function(a, b)
		local ca = CAT_ORDER[a.cat] or 99
		local cb = CAT_ORDER[b.cat] or 99
		if ca ~= cb then return ca < cb end
		return a.name < b.name
	end)
	return list
end

local function makeScroll(parent, position, size)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = size
	scroll.Position = position
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = c.line
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = parent
	return scroll
end

local function sectionLabel(parent, text, position, width)
	return Theme.text(parent, {
		Size = UDim2.fromOffset(width or 200, 14),
		Position = position,
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = text,
	})
end

-- ------------------------------------------------------------------ inventory
builders.inventory = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "TAS LAPANGAN",
		Subtitle = "FORM 03-A · ISI TAS · KLIK UNTUK PAKAI",
		Size = UDim2.fromOffset(900, 580),
		OnClose = Panels.close,
	})
	panel.Active = true

	local p = Panels.profile or { class = "Penyintas", diamonds = 0, inventory = {} }
	Theme.text(body, {
		Size = UDim2.fromOffset(300, 22),
		Position = UDim2.fromOffset(0, 0),
		Font = Theme.bold,
		TextSize = 13,
		TextColor3 = c.text,
		Text = "KELAS · " .. string.upper(p.class or "Penyintas"),
	})
	Theme.text(body, {
		Size = UDim2.fromOffset(300, 22),
		Position = UDim2.new(1, -300, 0, 0),
		Font = Theme.mono,
		TextSize = 12,
		TextColor3 = c.amber,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "DIAMOND " .. Theme.format(diamonds()),
	})

	local scroll = makeScroll(body, UDim2.fromOffset(0, 34), UDim2.new(1, 0, 1, -34))
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(204, 66)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.FillDirectionMaxCells = 4
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local list = sortedInventory()
	if #list == 0 then
		Theme.text(body, {
			Size = UDim2.new(1, 0, 0, 40),
			Position = UDim2.fromOffset(0, 160),
			Font = Theme.font,
			TextSize = 13,
			TextColor3 = c.faint,
			TextXAlignment = Enum.TextXAlignment.Center,
			Text = "Tas kosong. Cari peti, tebang pohon, tambang batu.",
		})
		return panel
	end

	for i, item in ipairs(list) do
		local card = Theme.button(scroll, {
			Size = UDim2.fromOffset(204, 66),
			BackgroundColor3 = c.panel2,
			HoverColor3 = c.panel3,
			Text = "",
			LayoutOrder = i,
			Radius = 3,
			OnClick = function()
				local meta = itemMeta(item.id)
				local cat = meta and meta.cat or ""
				if cat == "Consumable" or cat == "Food" or cat == "Throwable" then
					Net.send("UseItem", { item = item.id })
				elseif item.id == "Torch" then
					HUD.notify({ text = "Obor siap dipakai untuk membakar sarang.", kind = "info" })
				else
					HUD.notify({ text = item.name .. " disimpan di tas.", kind = "info" })
				end
			end,
		})
		local chip = Theme.frame(card, {
			Size = UDim2.fromOffset(32, 32),
			Position = UDim2.fromOffset(8, 8),
			BackgroundColor3 = item.color,
			ZIndex = 2,
		})
		Theme.corner(chip, 2)
		Theme.text(chip, {
			Size = UDim2.fromScale(1, 1),
			Font = Theme.black,
			TextSize = 14,
			TextColor3 = c.ink,
			TextXAlignment = Enum.TextXAlignment.Center,
			Text = string.upper(string.sub(item.name, 1, 1)),
			ZIndex = 3,
		})
		Theme.text(card, {
			Size = UDim2.fromOffset(152, 16),
			Position = UDim2.fromOffset(48, 7),
			Font = Theme.bold,
			TextSize = 11,
			TextColor3 = c.text,
			Text = item.name,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})
		Theme.text(card, {
			Size = UDim2.fromOffset(152, 12),
			Position = UDim2.fromOffset(48, 24),
			Font = Theme.mono,
			TextSize = 8,
			TextColor3 = c.faint,
			Text = string.upper(item.cat),
			ZIndex = 2,
		})
		Theme.text(card, {
			Size = UDim2.fromOffset(152, 16),
			Position = UDim2.fromOffset(48, 40),
			Font = Theme.mono,
			TextSize = 11,
			TextColor3 = c.amber,
			Text = "x" .. Theme.format(item.count),
			ZIndex = 2,
		})
	end
	return panel
end

-- ------------------------------------------------------------------ crafting
local selectedRecipe = nil

local function recipeRows(scroll, onPick)
	local list = Panels.craftList
	if not list then
		local rows = {}
		for _, r in ipairs(Data.Recipes) do
			table.insert(rows, {
				id = r.id,
				out = r.out,
				outName = itemName(r.out),
				count = r.count,
				station = r.station,
				stationOpen = true,
				canCraft = false,
				req = {},
			})
		end
		list = rows
	end
	for i, r in ipairs(list) do
		local row = Theme.button(scroll, {
			Size = UDim2.new(1, -6, 0, 44),
			BackgroundColor3 = c.panel2,
			HoverColor3 = c.panel3,
			Text = "",
			LayoutOrder = i,
			Radius = 3,
			OnClick = function() onPick(r) end,
		})
		local dot = Theme.frame(row, {
			Size = UDim2.fromOffset(5, 5),
			Position = UDim2.fromOffset(10, 19),
			BackgroundColor3 = r.canCraft and c.moss or (r.stationOpen and c.amberDim or c.faint),
			ZIndex = 2,
		})
		Theme.corner(dot, 3)
		Theme.text(row, {
			Size = UDim2.new(1, -70, 0, 18),
			Position = UDim2.fromOffset(22, 5),
			Font = Theme.medium,
			TextSize = 12,
			TextColor3 = r.canCraft and c.text or c.dim,
			Text = r.outName .. (r.count > 1 and (" x" .. r.count) or ""),
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})
		Theme.text(row, {
			Size = UDim2.new(1, -70, 0, 12),
			Position = UDim2.fromOffset(22, 24),
			Font = Theme.mono,
			TextSize = 8,
			TextColor3 = r.stationOpen and c.faint or c.blood,
			Text = string.upper(r.station) .. (r.stationOpen and "" or " · TERKUNCI"),
			ZIndex = 2,
		})
	end
end

builders.craft = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "MEJA KERJA",
		Subtitle = "FORM 04-C · RESEP & PERAKITAN",
		Size = UDim2.fromOffset(920, 600),
		OnClose = Panels.close,
	})
	panel.Active = true

	local list = Panels.craftList
	local firstCraftable = nil
	for _, r in ipairs(list or {}) do
		if r.canCraft then firstCraftable = r.id break end
	end
	if not selectedRecipe or not (list and #list > 0) then
		selectedRecipe = firstCraftable or (list and list[1] and list[1].id) or "AxeStone"
	end
	if firstCraftable == nil and selectedRecipe == nil and list and list[1] then
		selectedRecipe = list[1].id
	end

	local left = Theme.frame(body, {
		Size = UDim2.new(0, 330, 1, 0),
		BackgroundTransparency = 1,
	})
	local right = Theme.frame(body, {
		Size = UDim2.new(1, -348, 1, 0),
		Position = UDim2.fromOffset(348, 0),
		BackgroundColor3 = c.panel2,
		BackgroundTransparency = 0.35,
	})
	Theme.corner(right, 4)
	Theme.stroke(right, c.line, 1, 0.5)

	sectionLabel(left, "DAFTAR RESEP", UDim2.fromOffset(0, 0), 200)
	local scroll = makeScroll(left, UDim2.fromOffset(0, 22), UDim2.new(1, 0, 1, -22))
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local detail = Theme.frame(right, {
		Size = UDim2.new(1, -32, 1, -32),
		Position = UDim2.fromOffset(16, 16),
		BackgroundTransparency = 1,
	})

	local function showRecipe(r)
		selectedRecipe = r.id
		for _, child in ipairs(detail:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
		local def = nil
		for _, entry in ipairs(Data.Recipes) do
			if entry.id == r.id then def = entry break end
		end
		local stationLevel = ({ Workbench = 1, Workshop = 2, Smithy = 4, AmmoLab = 4 })[r.station] or 1
		local gensetLevel = (Panels.state and Panels.state.genset and Panels.state.genset.level) or 1

		Theme.text(detail, {
			Size = UDim2.new(1, 0, 0, 28),
			Font = Theme.black,
			TextSize = 22,
			TextColor3 = c.text,
			Text = r.outName,
		})
		Theme.text(detail, {
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.fromOffset(0, 30),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = r.stationOpen and c.moss or c.blood,
			Text = "STASIUN " .. string.upper(r.station) .. " · GENSET LV" .. stationLevel .. (r.stationOpen and " · TERBUKA" or " · TERKUNCI (LV" .. gensetLevel .. ")"),
		})
		Theme.text(detail, {
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.fromOffset(0, 52),
			Font = Theme.font,
			TextSize = 11,
			TextColor3 = c.dim,
			Text = "Hasil: " .. r.outName .. " x" .. (r.count or 1),
		})

		sectionLabel(detail, "KEBUTUHAN", UDim2.fromOffset(0, 84), 200)
		local y = 104
		if def then
			local sorted = {}
			for itemId, count in pairs(def.req) do
				table.insert(sorted, { id = itemId, count = count })
			end
			table.sort(sorted, function(a, b) return itemName(a.id) < itemName(b.id) end)
			for _, req in ipairs(sorted) do
				local have = owned(req.id)
				local color = have >= req.count and Theme.hex(c.moss) or Theme.hex(c.blood)
				local label = Theme.text(detail, {
					Size = UDim2.new(1, 0, 0, 20),
					Position = UDim2.fromOffset(0, y),
					Font = Theme.font,
					TextSize = 12,
					TextColor3 = c.text,
					RichText = true,
					Text = string.format('<font color="%s">%d</font>/%d  %s', color, have, req.count, itemName(req.id)),
				})
				y += 22
			end
		end

		local can = r.canCraft
		if def then
			local hasAll = true
			for itemId, count in pairs(def.req) do
				if owned(itemId) < count then hasAll = false end
			end
			can = r.stationOpen and hasAll
		end

		local craftBtn = Theme.button(detail, {
			Size = UDim2.fromOffset(240, 42),
			Position = UDim2.new(0, 0, 1, -46),
			BackgroundColor3 = can and c.amber or c.panel3,
			HoverColor3 = can and Color3.fromRGB(245, 182, 88) or c.panel3,
			TextColor3 = can and c.ink or c.faint,
			Font = Theme.bold,
			TextSize = 13,
			Text = can and "RAKIT SEKARANG" or "BAHAN BELUM CUKUP",
			OnClick = function()
				if can then
					Net.send("Craft", { recipeId = r.id })
				else
					HUD.notify({ text = "Bahan atau stasiun belum cukup.", kind = "warn" })
				end
			end,
		})
		if not can then
			craftBtn.TextColor3 = c.faint
		end
	end

	recipeRows(scroll, function(r)
		showRecipe(r)
	end)

	local chosen = nil
	for _, r in ipairs(list or {}) do
		if r.id == selectedRecipe then chosen = r break end
	end
	if not chosen and list and list[1] then chosen = list[1] end
	if chosen then
		showRecipe(chosen)
	else
		Theme.text(detail, {
			Size = UDim2.new(1, 0, 0, 30),
			Font = Theme.font,
			TextSize = 13,
			TextColor3 = c.faint,
			Text = "Daftar resep belum dimuat.",
		})
	end
	return panel
end

-- ------------------------------------------------------------------ genset
local gensetRefs = {}

builders.genset = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "GENSET",
		Subtitle = "UNIT PEMBANGKIT · JANTUNG BASE",
		Size = UDim2.fromOffset(660, 580),
		OnClose = Panels.close,
	})
	panel.Active = true

	local g = (Panels.state and Panels.state.genset) or { level = 1, hp = 1000, maxHp = 1000, fuel = 40, fuelMax = 100, on = false }
	local cfg = Config.Genset[g.level] or Config.Genset[1]

	Theme.text(body, {
		Size = UDim2.new(1, 0, 0, 26),
		Font = Theme.black,
		TextSize = 22,
		TextColor3 = c.text,
		Text = string.upper(cfg.Name),
	})
	Theme.text(body, {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.fromOffset(0, 28),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = g.on and c.moss or c.blood,
		Text = (g.on and "STATUS MENYALA" or "STATUS PADAM") .. " · SEKTOR " .. cfg.Range .. " STUD",
	})

	local hp = Theme.bar(body, {
		Size = UDim2.new(1, 0, 0, 12),
		Position = UDim2.fromOffset(0, 56),
		Color = c.moss,
		ShowText = true,
		TextSize = 10,
		Text = "HP " .. math.floor(g.hp) .. "/" .. math.floor(g.maxHp),
		Value = g.hp / math.max(1, g.maxHp),
	})
	local fuel = Theme.bar(body, {
		Size = UDim2.new(1, 0, 0, 12),
		Position = UDim2.fromOffset(0, 76),
		Color = c.amber,
		ShowText = true,
		TextSize = 10,
		Text = "BBM " .. math.floor(g.fuel) .. "/" .. math.floor(g.fuelMax),
		Value = g.fuel / math.max(1, g.fuelMax),
	})

	Theme.text(body, {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.fromOffset(0, 100),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "FITUR AKTIF",
	})
	Theme.text(body, {
		Size = UDim2.new(1, 0, 0, 32),
		Position = UDim2.fromOffset(0, 116),
		Font = Theme.font,
		TextSize = 11,
		TextColor3 = c.dim,
		TextWrapped = true,
		Text = table.concat(cfg.Features or {}, " · "),
	})

	-- actions
	local actions = Theme.frame(body, {
		Size = UDim2.new(1, 0, 0, 40),
		Position = UDim2.fromOffset(0, 156),
		BackgroundTransparency = 1,
	})
	local buttons = {
		{ text = "PERBAIKI", action = "repair", color = c.moss },
		{ text = "ISI BENSIN", action = "fuel", color = c.amber },
		{ text = g.on and "MATIKAN" or "NYALAKAN", action = "toggle", color = c.night },
	}
	for i, b in ipairs(buttons) do
		Theme.button(actions, {
			Size = UDim2.fromOffset(150, 38),
			Position = UDim2.fromOffset((i - 1) * 160, 0),
			BackgroundColor3 = c.panel3,
			HoverColor3 = c.line,
			Text = b.text,
			TextSize = 11,
			Font = Theme.bold,
			Accent = b.color,
			OnClick = function()
				Net.send("GensetAction", { action = b.action })
				task.delay(0.4, function()
					if currentName == "genset" then Panels.refresh() end
				end)
			end,
		})
	end

	-- upgrade
	Theme.frame(body, {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 208),
		BackgroundColor3 = c.line,
		BackgroundTransparency = 0.4,
	})
	if g.level >= 8 then
		Theme.text(body, {
			Size = UDim2.new(1, 0, 0, 24),
			Position = UDim2.fromOffset(0, 224),
			Font = Theme.bold,
			TextSize = 13,
			TextColor3 = c.moss,
			Text = "GENSET SUDAH LEVEL MAKSIMUM (8).",
		})
	else
		local nextCfg = Config.Genset[g.level + 1]
		Theme.text(body, {
			Size = UDim2.new(1, 0, 0, 18),
			Position = UDim2.fromOffset(0, 222),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = c.faint,
			Text = "NAIK KE LV" .. (g.level + 1) .. " · SEKTOR " .. nextCfg.Range .. " · HP " .. nextCfg.MaxHP,
		})
		local y = 246
		local sorted = {}
		for itemId, count in pairs(nextCfg.Req or {}) do
			table.insert(sorted, { id = itemId, count = count })
		end
		table.sort(sorted, function(a, b) return itemName(a.id) < itemName(b.id) end)
		for _, req in ipairs(sorted) do
			local have = owned(req.id)
			local color = have >= req.count and Theme.hex(c.moss) or Theme.hex(c.blood)
			Theme.text(body, {
				Size = UDim2.new(1, 0, 0, 18),
				Position = UDim2.fromOffset(0, y),
				Font = Theme.font,
				TextSize = 11,
				RichText = true,
				Text = string.format('<font color="%s">%d</font>/%d  %s', color, have, req.count, itemName(req.id)),
			})
			y += 20
		end
		if (nextCfg.Core or 0) > 0 then
			local haveCore = owned("PowerCore")
			local color = haveCore >= nextCfg.Core and Theme.hex(c.moss) or Theme.hex(c.blood)
			Theme.text(body, {
				Size = UDim2.new(1, 0, 0, 18),
				Position = UDim2.fromOffset(0, y),
				Font = Theme.font,
				TextSize = 11,
				RichText = true,
				Text = string.format('<font color="%s">%d</font>/%d  Inti Daya', color, haveCore, nextCfg.Core),
			})
			y += 20
		end
		local canUpgrade = true
		for itemId, count in pairs(nextCfg.Req or {}) do
			if owned(itemId) < count then canUpgrade = false end
		end
		if (nextCfg.Core or 0) > owned("PowerCore") then canUpgrade = false end
		Theme.button(body, {
			Size = UDim2.fromOffset(240, 40),
			Position = UDim2.new(0, 0, 1, -44),
			BackgroundColor3 = canUpgrade and c.amber or c.panel3,
			HoverColor3 = canUpgrade and Color3.fromRGB(245, 182, 88) or c.panel3,
			TextColor3 = canUpgrade and c.ink or c.faint,
			Font = Theme.bold,
			TextSize = 12,
			Text = "NAIKKAN KE LV" .. (g.level + 1),
			OnClick = function()
				Net.send("GensetAction", { action = "upgrade" })
				task.delay(0.6, function()
					if currentName == "genset" then Panels.refresh() end
				end)
			end,
		})
	end

	gensetRefs = { hp = hp, fuel = fuel, level = g.level }
	return panel
end

function Panels.updateGenset(g)
	if not g or not gensetRefs.hp then return end
	gensetRefs.hp.set((g.hp or 0) / math.max(1, g.maxHp or 1), "HP " .. math.floor(g.hp or 0) .. "/" .. math.floor(g.maxHp or 1))
	gensetRefs.fuel.set((g.fuel or 0) / math.max(1, g.fuelMax or 1), "BBM " .. math.floor(g.fuel or 0) .. "/" .. math.floor(g.fuelMax or 1))
end

-- ------------------------------------------------------------------ class
builders.class = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "PILIH KELAS",
		Subtitle = "FORM 01-K · DIAMOND DIPAKAI SEKALI",
		Size = UDim2.fromOffset(920, 620),
		OnClose = Panels.close,
	})
	panel.Active = true
	Theme.text(body, {
		Size = UDim2.fromOffset(400, 22),
		Position = UDim2.fromOffset(0, 0),
		Font = Theme.mono,
		TextSize = 12,
		TextColor3 = c.amber,
		Text = "DIAMOND " .. Theme.format(diamonds()),
	})
	Theme.text(body, {
		Size = UDim2.fromOffset(400, 22),
		Position = UDim2.new(1, -400, 0, 0),
		Font = Theme.font,
		TextSize = 11,
		TextColor3 = c.faint,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "KELAS AKTIF: " .. string.upper((Panels.profile and Panels.profile.class) or "Penyintas"),
	})

	local scroll = makeScroll(body, UDim2.fromOffset(0, 32), UDim2.new(1, 0, 1, -32))
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(424, 126)
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.FillDirectionMaxCells = 2
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local active = (Panels.profile and Panels.profile.class) or "Penyintas"
	for i, def in ipairs(Config.Classes) do
		local card = Theme.frame(scroll, {
			Size = UDim2.fromOffset(424, 126),
			BackgroundColor3 = c.panel2,
			LayoutOrder = i,
		})
		Theme.corner(card, 3)
		Theme.stroke(card, def.id == active and c.amber or c.line, def.id == active and 2 or 1, def.id == active and 0 or 0.4)
		Theme.frame(card, {
			Size = UDim2.fromOffset(4, 106),
			Position = UDim2.fromOffset(0, 10),
			BackgroundColor3 = def.color or c.dim,
		})
		Theme.text(card, {
			Size = UDim2.fromOffset(260, 20),
			Position = UDim2.fromOffset(16, 8),
			Font = Theme.bold,
			TextSize = 14,
			TextColor3 = c.text,
			Text = string.upper(def.id),
		})
		Theme.text(card, {
			Size = UDim2.fromOffset(110, 20),
			Position = UDim2.new(1, -126, 0, 8),
			Font = Theme.mono,
			TextSize = 10,
			TextColor3 = def.price == 0 and c.moss or c.amber,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = def.price == 0 and "GRATIS" or (def.price .. " DIAMOND"),
		})
		Theme.text(card, {
			Size = UDim2.new(1, -32, 0, 14),
			Position = UDim2.fromOffset(16, 30),
			Font = Theme.font,
			TextSize = 10,
			TextColor3 = c.moss,
			Text = def.passive,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Theme.text(card, {
			Size = UDim2.new(1, -32, 0, 14),
			Position = UDim2.fromOffset(16, 46),
			Font = Theme.font,
			TextSize = 10,
			TextColor3 = c.cyan,
			Text = "Skill: " .. def.skill,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Theme.text(card, {
			Size = UDim2.new(1, -32, 0, 14),
			Position = UDim2.fromOffset(16, 62),
			Font = Theme.font,
			TextSize = 10,
			TextColor3 = c.blood,
			Text = "Kelemahan: " .. def.weakness,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		if def.id == active then
			Theme.tag(card, {
				Size = UDim2.fromOffset(70, 16),
				Position = UDim2.fromOffset(16, 88),
				Color = c.amber,
				Text = "AKTIF",
			})
		else
			Theme.button(card, {
				Size = UDim2.fromOffset(110, 28),
				Position = UDim2.fromOffset(16, 84),
				BackgroundColor3 = c.panel3,
				HoverColor3 = c.line,
				Text = "PILIH",
				TextSize = 10,
				Font = Theme.bold,
				Accent = def.color,
				OnClick = function()
					Net.send("SelectClass", { class = def.id })
					task.delay(0.4, function()
						if currentName == "class" then Panels.refresh() end
					end)
				end,
			})
		end
	end
	return panel
end

-- ------------------------------------------------------------------ terminal
builders.terminal = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "TERMINAL BASE",
		Subtitle = "FORM 09-T · MISI & KEPUTUSAN",
		Size = UDim2.fromOffset(920, 620),
		OnClose = Panels.close,
	})
	panel.Active = true

	local mission = Panels.mission
	local state = Panels.state or { day = 1, multiplierCap = 11, genset = { level = 1 } }
	local left = Theme.frame(body, {
		Size = UDim2.new(0, 500, 1, 0),
		BackgroundTransparency = 1,
	})
	local right = Theme.frame(body, {
		Size = UDim2.new(1, -520, 1, 0),
		Position = UDim2.fromOffset(520, 0),
		BackgroundColor3 = c.panel2,
		BackgroundTransparency = 0.35,
	})
	Theme.corner(right, 4)
	Theme.stroke(right, c.line, 1, 0.5)

	sectionLabel(left, "RANTAI MISI", UDim2.fromOffset(0, 0), 200)
	local steps = (mission and mission.steps) or {}
	local idx = (mission and mission.index) or 1
	for i, step in ipairs(steps) do
		local y = 24 + (i - 1) * 58
		local done = i < idx
		local active = i == idx
		local row = Theme.frame(left, {
			Size = UDim2.new(1, 0, 0, 52),
			Position = UDim2.fromOffset(0, y),
			BackgroundColor3 = active and c.panel3 or c.panel2,
			BackgroundTransparency = active and 0 or 0.5,
		})
		Theme.corner(row, 3)
		Theme.stroke(row, active and c.amber or c.line, 1, active and 0.1 or 0.6)
		Theme.text(row, {
			Size = UDim2.fromOffset(28, 18),
			Position = UDim2.fromOffset(8, 6),
			Font = Theme.mono,
			TextSize = 10,
			TextColor3 = done and c.moss or (active and c.amber or c.faint),
			Text = done and "OK" or string.format("%02d", i),
		})
		Theme.text(row, {
			Size = UDim2.new(1, -46, 0, 16),
			Position = UDim2.fromOffset(38, 5),
			Font = Theme.bold,
			TextSize = 11,
			TextColor3 = active and c.text or (done and c.faint or c.dim),
			Text = step.title,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		Theme.text(row, {
			Size = UDim2.new(1, -46, 0, 26),
			Position = UDim2.fromOffset(38, 22),
			Font = Theme.font,
			TextSize = 9,
			TextColor3 = c.faint,
			Text = step.text,
			TextWrapped = true,
		})
	end

	-- right side
	local y = 16
	Theme.text(right, {
		Size = UDim2.new(1, -32, 0, 18),
		Position = UDim2.fromOffset(16, y),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "HARI " .. string.format("%03d", state.day or 1) .. " / 100 · GENSET LV" .. ((state.genset and state.genset.level) or 1),
	})
	y += 24

	Theme.text(right, {
		Size = UDim2.new(1, -32, 0, 16),
		Position = UDim2.fromOffset(16, y),
		Font = Theme.medium,
		TextSize = 12,
		TextColor3 = c.text,
		Text = "Batas multiplier fajar",
	})
	y += 20
	Theme.text(right, {
		Size = UDim2.fromOffset(60, 28),
		Position = UDim2.fromOffset(16, y),
		Font = Theme.black,
		TextSize = 20,
		TextColor3 = c.amber,
		Text = "x" .. (state.multiplierCap or 11),
	})
	local capValue = state.multiplierCap or 11
	Theme.button(right, {
		Size = UDim2.fromOffset(30, 26),
		Position = UDim2.fromOffset(80, y + 1),
		BackgroundColor3 = c.panel3,
		Text = "-",
		TextSize = 14,
		OnClick = function()
			Net.send("Terminal", { action = "cap", value = math.max(1, capValue - 1) })
			task.delay(0.3, function()
				if currentName == "terminal" then Panels.refresh() end
			end)
		end,
	})
	Theme.button(right, {
		Size = UDim2.fromOffset(30, 26),
		Position = UDim2.fromOffset(116, y + 1),
		BackgroundColor3 = c.panel3,
		Text = "+",
		TextSize = 14,
		OnClick = function()
			Net.send("Terminal", { action = "cap", value = math.min(11, capValue + 1) })
			task.delay(0.3, function()
				if currentName == "terminal" then Panels.refresh() end
			end)
		end,
	})
	y += 44

	Theme.frame(right, {
		Size = UDim2.new(1, -32, 0, 1),
		Position = UDim2.fromOffset(16, y),
		BackgroundColor3 = c.line,
		BackgroundTransparency = 0.4,
	})
	y += 12

	local progress = (mission and mission.progress) or {}
	Theme.text(right, {
		Size = UDim2.new(1, -32, 0, 16),
		Position = UDim2.fromOffset(16, y),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "MERCUSUAR SINYAL",
	})
	y += 18
	Theme.text(right, {
		Size = UDim2.new(1, -32, 0, 14),
		Position = UDim2.fromOffset(16, y),
		Font = Theme.font,
		TextSize = 10,
		TextColor3 = progress.beacon and c.moss or c.dim,
		Text = progress.beacon and "AKTIF · SERBUAN SINYAL BERJALAN" or "BELUM AKTIF · BUTUH HELIPAD + 40 BESI + 20 ELEKTRONIK",
		TextWrapped = true,
	})
	y += 30
	Theme.button(right, {
		Size = UDim2.new(1, -32, 0, 34),
		Position = UDim2.fromOffset(16, y),
		BackgroundColor3 = progress.helipadOpen and c.panel3 or c.panel,
		HoverColor3 = c.line,
		Text = progress.beacon and "MERCUSUAR SUDAH MENYALA" or "NYALAKAN MERCUSUAR",
		TextSize = 10,
		Font = Theme.bold,
		TextColor3 = progress.helipadOpen and c.text or c.faint,
		Accent = c.cyan,
		OnClick = function()
			Net.send("Terminal", { action = "beacon" })
		end,
	})
	y += 46

	Theme.frame(right, {
		Size = UDim2.new(1, -32, 0, 1),
		Position = UDim2.fromOffset(16, y),
		BackgroundColor3 = c.line,
		BackgroundTransparency = 0.4,
	})
	y += 12

	Theme.text(right, {
		Size = UDim2.new(1, -32, 0, 16),
		Position = UDim2.fromOffset(16, y),
		Font = Theme.mono,
		TextSize = 9,
		TextColor3 = c.faint,
		Text = "ENDING · HARI 100",
	})
	y += 20
	local canEnd = (state.day or 1) >= 100
	local endings = {
		{ id = "A", label = "A · EVAKUASI", desc = "Butuh Mercusuar + Kode Evakuasi" },
		{ id = "B", label = "B · MENETAP", desc = "Butuh Kode Pembatalan (Induk Sulur)" },
		{ id = "C", label = "C · SIMBIOSIS", desc = "Butuh Serum Dr. Halim" },
	}
	for _, e in ipairs(endings) do
		Theme.button(right, {
			Size = UDim2.new(1, -32, 0, 38),
			Position = UDim2.fromOffset(16, y),
			BackgroundColor3 = canEnd and c.panel3 or c.panel,
			HoverColor3 = canEnd and c.line or c.panel,
			Text = e.label .. (canEnd and "" or "  · TERKUNCI"),
			TextSize = 10,
			Font = Theme.bold,
			TextColor3 = canEnd and c.text or c.faint,
			Accent = e.id == "A" and c.moss or (e.id == "B" and c.night or c.violet),
			OnClick = function()
				Net.send("Terminal", { action = "ending", choice = e.id })
			end,
		})
		y += 44
	end

	Theme.button(right, {
		Size = UDim2.new(1, -32, 0, 30),
		Position = UDim2.new(0, 16, 1, -46),
		BackgroundColor3 = c.panel3,
		HoverColor3 = c.line,
		Text = "MUAT ULANG MISI",
		TextSize = 10,
		OnClick = function()
			Net.send("Terminal", { action = "mission" })
		end,
	})
	return panel
end

-- ------------------------------------------------------------------ build
local BUILD_LIST = {
	{ id = "WallKit", name = "Dinding Kayu", desc = "10x8 · penahan jalur" },
	{ id = "SpikeKit", name = "Paku Kayu", desc = "8x8 · damage area" },
	{ id = "BearTrap", name = "Perangkap Beruang", desc = "menahan musuh" },
	{ id = "Campfire", name = "Api Unggun", desc = "hangat · masak" },
	{ id = "TurretKit", name = "Turret Otomatis", desc = "menembak otomatis" },
	{ id = "BedStraw", name = "Kasur Jerami", desc = "multiplier +1" },
	{ id = "BedComfort", name = "Kasur Nyaman", desc = "multiplier +2" },
	{ id = "DayMachine1", name = "Mesin Hari Mk1", desc = "multiplier +1" },
	{ id = "DayMachine2", name = "Mesin Hari Mk2", desc = "multiplier +1" },
	{ id = "DayMachine3", name = "Mesin Hari Mk3", desc = "multiplier +1" },
	{ id = "DayMachine4", name = "Mesin Hari Mk4", desc = "multiplier +1" },
	{ id = "WorkbenchKit", name = "Meja Kerja", desc = "stasiun rakit" },
}

builders.build = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "BANGUN",
		Subtitle = "FORM 06-D · HANYA DI AREA BASE",
		Size = UDim2.fromOffset(760, 580),
		OnClose = Panels.close,
	})
	panel.Active = true
	Theme.text(body, {
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.fromOffset(0, 0),
		Font = Theme.font,
		TextSize = 11,
		TextColor3 = c.dim,
		Text = "Pilih bangunan, lalu klik tanah untuk menempatkan. R memutar, klik kanan batal.",
	})
	local scroll = makeScroll(body, UDim2.fromOffset(0, 26), UDim2.new(1, 0, 1, -26))
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(340, 62)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.FillDirectionMaxCells = 2
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	for i, item in ipairs(BUILD_LIST) do
		local count = owned(item.id)
		local card = Theme.button(scroll, {
			Size = UDim2.fromOffset(340, 62),
			BackgroundColor3 = c.panel2,
			HoverColor3 = c.panel3,
			Text = "",
			LayoutOrder = i,
			OnClick = function()
				if count <= 0 then
					HUD.notify({ text = "Belum punya " .. item.name .. ". Rakit dulu di Meja Kerja.", kind = "warn" })
					return
				end
				Panels.close()
				if Panels.onBuildSelect then Panels.onBuildSelect(item.id) end
			end,
		})
		Theme.text(card, {
			Size = UDim2.new(1, -90, 0, 18),
			Position = UDim2.fromOffset(12, 8),
			Font = Theme.bold,
			TextSize = 12,
			TextColor3 = count > 0 and c.text or c.faint,
			Text = item.name,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})
		Theme.text(card, {
			Size = UDim2.new(1, -90, 0, 14),
			Position = UDim2.fromOffset(12, 28),
			Font = Theme.mono,
			TextSize = 9,
			TextColor3 = c.faint,
			Text = item.desc,
			ZIndex = 2,
		})
		Theme.text(card, {
			Size = UDim2.fromOffset(70, 20),
			Position = UDim2.new(1, -82, 0, 20),
			Font = Theme.mono,
			TextSize = 12,
			TextColor3 = count > 0 and c.amber or c.faint,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "x" .. count,
			ZIndex = 2,
		})
	end
	return panel
end

-- ------------------------------------------------------------------ admin
local function splitWords(text)
	local parts = {}
	for word in string.gmatch(text, "%S+") do
		table.insert(parts, word)
	end
	return parts
end

local adminOutput

local function refreshAdminOutput()
	if not adminOutput then return end
	adminOutput.Text = table.concat(Panels.adminLog, "\n")
end

builders.admin = function(parent)
	local panel, body = Theme.panel(parent, {
		Title = "ADMIN · STUDIO ONLY",
		Subtitle = "TIDAK PERNAH IKUT KE SERVER PUBLIK",
		Size = UDim2.fromOffset(700, 600),
		OnClose = Panels.close,
		Accent = c.blood,
	})
	panel.Active = true

	if not RunService:IsStudio() then
		Theme.text(body, {
			Size = UDim2.new(1, 0, 0, 40),
			Font = Theme.bold,
			TextSize = 14,
			TextColor3 = c.blood,
			Text = "Panel admin hanya tersedia di Roblox Studio.",
		})
		return panel
	end

	local scroll = Theme.frame(body, {
		Size = UDim2.new(1, 0, 1, -100),
		BackgroundColor3 = c.ink,
		BackgroundTransparency = 0.15,
	})
	Theme.corner(scroll, 3)
	Theme.stroke(scroll, c.line, 1, 0.4)
	adminOutput = Theme.text(scroll, {
		Size = UDim2.new(1, -20, 1, -20),
		Position = UDim2.fromOffset(10, 10),
		Font = Theme.mono,
		TextSize = 11,
		TextColor3 = c.cyan,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Text = #Panels.adminLog > 0 and table.concat(Panels.adminLog, "\n") or "Ketik perintah. Contoh: setday 10, setgenset 8, give Iron 100, spawn Walker 10, unlockall.",
	})

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -140, 0, 38)
	box.Position = UDim2.fromOffset(0, 468)
	box.BackgroundColor3 = c.panel2
	box.BorderSizePixel = 0
	box.Font = Theme.mono
	box.TextSize = 12
	box.TextColor3 = c.text
	box.PlaceholderText = "/admin help"
	box.PlaceholderColor3 = c.faint
	box.Text = ""
	box.ClearTextOnFocus = true
	box.Parent = body
	Theme.corner(box, 3)
	Theme.stroke(box, c.line, 1, 0.3)

	local function run(text)
		local parts = splitWords(text)
		if #parts == 0 then return end
		local cmd = table.remove(parts, 1)
		Net.send("Admin", { cmd = cmd, args = parts })
		table.insert(Panels.adminLog, "> " .. text)
		if #Panels.adminLog > 18 then table.remove(Panels.adminLog, 1) end
		refreshAdminOutput()
		box.Text = ""
	end

	box.FocusLost:Connect(function(enter)
		if enter then run(box.Text) end
	end)

	Theme.button(body, {
		Size = UDim2.fromOffset(130, 38),
		Position = UDim2.new(1, -130, 0, 468),
		BackgroundColor3 = c.blood,
		HoverColor3 = Color3.fromRGB(220, 96, 78),
		Text = "JALANKAN",
		Font = Theme.bold,
		TextSize = 11,
		TextColor3 = c.ink,
		OnClick = function() run(box.Text) end,
	})

	local quick = {
		{ "Hari 10", "setday 10" },
		{ "Genset Lv8", "setgenset 8" },
		{ "Besi 100", "give Iron 100" },
		{ "10 Walker", "spawn Walker 10" },
		{ "God", "god" },
		{ "Heal", "heal" },
		{ "Unlock", "unlockall" },
		{ "Bloodmoon", "bloodmoon" },
	}
	for i, q in ipairs(quick) do
		Theme.button(body, {
			Size = UDim2.fromOffset(78, 26),
			Position = UDim2.fromOffset((i - 1) * 84, 432),
			BackgroundColor3 = c.panel2,
			HoverColor3 = c.line,
			Text = q[1],
			TextSize = 9,
			OnClick = function() run(q[2]) end,
		})
	end
	return panel
end

function Panels.adminReply(data)
	if not data or not data.text then return end
	for line in string.gmatch(data.text, "[^\n]+") do
		table.insert(Panels.adminLog, line)
	end
	while #Panels.adminLog > 18 do
		table.remove(Panels.adminLog, 1)
	end
	refreshAdminOutput()
end

-- ------------------------------------------------------------------ note
builders.note = function(parent)
	local data = Panels.noteData or { zone = 0, text = "Catatan usang." }
	local panel = Theme.frame(parent, {
		Name = "Note",
		Size = UDim2.fromOffset(600, 470),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = c.paper,
		ZIndex = 20,
	})
	panel.Active = true
	Theme.corner(panel, 3)
	Theme.stroke(panel, Color3.fromRGB(90, 84, 64), 2, 0)

	Theme.frame(panel, {
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Color3.fromRGB(160, 150, 120),
		ZIndex = 21,
	})
	Theme.text(panel, {
		Size = UDim2.new(1, -40, 0, 18),
		Position = UDim2.fromOffset(20, 18),
		Font = Theme.mono,
		TextSize = 10,
		TextColor3 = Color3.fromRGB(110, 100, 74),
		Text = "CATATAN LAPANGAN · ZONA " .. tostring(data.zone or 0),
		ZIndex = 21,
	})
	Theme.text(panel, {
		Size = UDim2.new(1, -40, 1, -110),
		Position = UDim2.fromOffset(20, 44),
		Font = Theme.mono,
		TextSize = 13,
		TextColor3 = c.paperInk,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = data.text or "",
		ZIndex = 21,
	})

	local stamp = Theme.frame(panel, {
		Size = UDim2.fromOffset(120, 34),
		Position = UDim2.new(1, -150, 1, -96),
		BackgroundTransparency = 1,
		Rotation = -6,
		ZIndex = 21,
	})
	Theme.stroke(stamp, Color3.fromRGB(150, 50, 40), 2, 0.15)
	Theme.text(stamp, {
		Size = UDim2.fromScale(1, 1),
		Font = Theme.black,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(150, 50, 40),
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = "ARSIP ZONA",
		ZIndex = 22,
	})

	Theme.button(panel, {
		Size = UDim2.fromOffset(120, 34),
		Position = UDim2.new(1, -140, 1, -46),
		BackgroundColor3 = Color3.fromRGB(70, 64, 50),
		HoverColor3 = Color3.fromRGB(96, 88, 68),
		Text = "TUTUP",
		TextSize = 10,
		Font = Theme.bold,
		TextColor3 = c.paper,
		OnClick = Panels.close,
		ZIndex = 22,
	})
	return panel
end

-- ------------------------------------------------------------------ manager
function Panels.init(playerGui)
	gui = playerGui
	backdrop = Theme.frame(gui, {
		Name = "SulurPanels",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.ink,
		BackgroundTransparency = 0.42,
		Visible = false,
		ZIndex = 18,
		Active = true,
	})
end

function Panels.isOpen()
	return backdrop and backdrop.Visible
end

function Panels.name()
	return currentName
end

function Panels.open(name, payload)
	local builder = builders[name]
	if not builder then return end
	local wasOpen = backdrop.Visible
	currentName = name
	backdrop.Visible = true
	if current then current:Destroy() end
	current = builder(backdrop, payload)
	if not wasOpen and Panels.onChanged then Panels.onChanged(true) end
end

function Panels.close()
	if not backdrop then return end
	backdrop.Visible = false
	if current then current:Destroy() end
	current = nil
	currentName = nil
	gensetRefs = {}
	adminOutput = nil
	if Panels.onChanged then Panels.onChanged(false) end
end

function Panels.toggle(name)
	if currentName == name and backdrop.Visible then
		Panels.close()
	else
		Panels.open(name)
	end
end

function Panels.refresh()
	if currentName and backdrop.Visible then
		local name = currentName
		currentName = nil
		Panels.open(name)
	end
end

function Panels.setProfile(p)
	Panels.profile = p
	if currentName == "inventory" or currentName == "craft" or currentName == "class" or currentName == "genset" then
		Panels.refresh()
	end
end

function Panels.setCraftList(list)
	Panels.craftList = list
	if currentName == "craft" then Panels.refresh() end
end

function Panels.setState(s)
	local oldLevel = Panels.state and Panels.state.genset and Panels.state.genset.level
	Panels.state = s
	if s and s.genset then Panels.updateGenset(s.genset) end
	if currentName == "genset" and s and s.genset and oldLevel and oldLevel ~= s.genset.level then
		Panels.refresh()
	end
end

function Panels.setMission(m)
	Panels.mission = m
	if currentName == "terminal" then Panels.refresh() end
end

function Panels.note(data)
	Panels.noteData = data
	Panels.open("note")
end

function Panels.adminPanel()
	Panels.open("admin")
end

return Panels
