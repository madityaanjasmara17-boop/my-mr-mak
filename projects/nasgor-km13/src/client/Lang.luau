-- Language layer: Indonesian is the source language; English comes from Shared.LangEn
-- (generated from data/lang-en.json). Every text object made by the UI toolkit, every
-- sign and speech bubble in the world and every ProximityPrompt is bound once and
-- re-translated whenever its text changes, so server-sent captions, lines and hints are
-- covered without touching each call site. Composite strings (numbers, quotes, rich text,
-- several lines) are translated piece by piece.

local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EN: { [string]: string } = require(Shared:WaitForChild("LangEn"))

local Lang = {}

local current = "id"

-- Strings with {name} (the player's display name) become patterns.
local namePatterns: { { pattern: string, english: string } } = {}
for source, english in EN do
	if source:find("{name}", 1, true) then
		local escaped = source:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"):gsub("{name}", "(.+)")
		table.insert(namePatterns, { pattern = "^" .. escaped .. "$", english = english })
	end
end

local function lookup(s: string): string?
	local v = EN[s]
	if v then
		return v
	end
	local lead, core, trail = s:match("^(%s*)(.-)(%s*)$")
	if core and core ~= s and core ~= "" then
		v = EN[core]
		if v then
			return lead .. v .. trail
		end
	end
	for _, p in namePatterns do
		local name = s:match(p.pattern)
		if name then
			return (p.english:gsub("{name}", function()
				return name
			end))
		end
	end
	return nil
end

local translate: (string) -> string

-- Patterns tried in order; each returns a translation or nil.
local RULES: { { any } } = { -- { pattern, function(...captures): string? }
	{ "^MALAM (%d+)$", function(n) return "NIGHT " .. n end },
	{ "^MALAM (%d+) SELESAI$", function(n) return "NIGHT " .. n .. " COMPLETE" end },
	{ "^LANJUT KE MALAM (%d+)$", function(n) return "CONTINUE TO NIGHT " .. n end },
	{ "^LANJUTKAN — Malam (%d+)$", function(n) return "CONTINUE — Night " .. n end },
	{ "^Malam (%d+)$", function(n) return "Night " .. n end },
	{ "^Mode Lembur · skor (%d+)$", function(n) return "Overtime Mode · score " .. n end },
	{ "^MODE LEMBUR  %(rekor (%d+)%)$", function(n) return "OVERTIME MODE  (record " .. n .. ")" end },
	{ "^Setoran (Rp [%d%.]+)$", function(m) return "Quota " .. m end },
	{ "^Setoran malam ini: (Rp [%d%.]+)$", function(m) return "Tonight's quota: " .. m end },
	{ "^Tunggakan (%d)/2$", function(n) return "Arrears " .. n .. "/2" end },
	{ "^Tunggakan ke Bang Jago: (%d)/2 — sekali lagi kurang, gerobak disita%.$", function(n) return "Debt to Bang Jago: " .. n .. "/2 — one more shortfall and the cart is seized." end },
	{ "^Catatan Bapak malam ini: (.+)$", function(h) return "Father's note tonight: " .. translate(h) end },
	{ "^Ending terbuka: (%d)/7$", function(n) return "Endings unlocked: " .. n .. "/7" end },
	{ "^ENDING (%d)/7$", function(n) return "ENDING " .. n .. "/7" end },
	{ "^Aduk (%d)/4$", function(n) return "Stir " .. n .. "/4" end },
	{ "^Tekan (%S+)$", function(k) return "Press " .. k end },
	{ "^Tekan (%S+) saat lingkaran \"tek\" menyala$", function(k) return "Press " .. k .. " when the \"tek\" circle lights up" end },
	{ "^Ketuk MASAK saat lingkaran \"tek\" menyala$", function() return "Tap COOK when the \"tek\" circle lights up" end },
	{ "^Catatan #(%d)$", function(n) return "Note #" .. n end },
	{ "^Kamu bertahan sampai (.+)%.$", function(t) return "You lasted until " .. t .. "." end },
	{ "^Skor: (%d+)$", function(n) return "Score: " .. n end },
	{ "^Rekor: (%d+)$", function(n) return "Record: " .. n end },
	{ "^Badge: (.+)$", function(b) return "Badge: " .. translate(b) end },
	{ "^%[gemerincing koin%.%.%. kaleng uangmu berkurang (Rp [%d%.]+)%]$", function(m) return "[coins jingle... your cash tin is " .. m .. " lighter]" end },
	{ "^Makasih, Mas! — Ucup %((%d+)×%)$", function(n) return "Thanks, Mas! — Ucup (" .. n .. "×)" end },
	{ "^Menunggu pemain lain %((%d+)/(%d+)%)$", function(a, b) return "Waiting for the other players (" .. a .. "/" .. b .. ")" end },
	-- random buyers' orders: "Nasi goreng satu, pedas, tanpa sayur. Dibungkus, Mas."
	{ "^(Nasi goreng[^%.]*)(%. .+)$", function(items, tail)
		local parts = string.split(items, ", ")
		for i, p in parts do
			parts[i] = translate(p)
		end
		return table.concat(parts, ", ") .. translate(tail)
	end },
	-- decorations around a translatable core
	{ "^“(.+)”$", function(s) return "“" .. translate(s) .. "”" end },
	{ "^\"(.+)\"$", function(s) return "\"" .. translate(s) .. "\"" end },
	{ "^💬 (.+)$", function(s) return "💬 " .. translate(s) end },
	{ "^(%+Rp [%d%.]+)(.+)$", function(a, b) return a .. translate(b) end },
	{ "^(%d+/7)(  %(.+%))$", function(a, b) return a .. translate(b) end },
	{ "^(.+)(  %(%d+/3%))$", function(a, b) return translate(a) .. b end },
	{ "^(%d+%.%s+)(.+)$", function(a, b) return a .. translate(b) end },
	{ "^(%d+ )(%D.*)$", function(a, b) return a .. translate(b) end },
	-- "·" joins separate items, so split there before trying the dash inside a sentence
	{ "^(.-)(%s+·%s+)(.+)$", function(a, b, c) return translate(a) .. b .. translate(c) end },
	{ "^(.-)(%s+—%s+)(.+)$", function(a, b, c) return translate(a) .. b .. translate(c) end },
	{ "^(.+):$", function(a) return translate(a) .. ":" end },
}

local function translatePlain(s: string): string
	if s == "" or not s:find("%a") then
		return s
	end
	local found = lookup(s)
	if found then
		return found
	end
	if s:find("\n", 1, true) then
		local parts = string.split(s, "\n")
		for i, line in parts do
			parts[i] = translatePlain(line)
		end
		return table.concat(parts, "\n")
	end
	for _, rule in RULES do
		local caps = { s:match(rule[1]) }
		if #caps > 0 then
			local out = rule[2](table.unpack(caps))
			if out and out ~= s then
				return out
			end
		end
	end
	return s
end

-- Rich text: translate the text between tags, keep the tags.
translate = function(s: string): string
	if not s:find("<", 1, true) then
		return translatePlain(s)
	end
	local out = {}
	local pos = 1
	while pos <= #s do
		local a, b = s:find("<[^<>]*>", pos)
		if not a then
			table.insert(out, translatePlain(s:sub(pos)))
			break
		end
		if a > pos then
			table.insert(out, translatePlain(s:sub(pos, a - 1)))
		end
		table.insert(out, s:sub(a, b))
		pos = b + 1
	end
	return table.concat(out)
end

function Lang.t(s: string?): string
	if current ~= "en" or type(s) ~= "string" then
		return s or ""
	end
	return translate(s)
end

function Lang.current(): string
	return current
end

-------------------------------------------------------------------------------------------
-- Binding: text objects keep their Indonesian source and show the current language.
-------------------------------------------------------------------------------------------
type Bound = { prop: string, source: string, shown: string }
local bound: { [Instance]: { [string]: Bound } } = setmetatable({}, { __mode = "k" }) :: any

local function show(inst: Instance, prop: string)
	local entry = bound[inst] and bound[inst][prop]
	if not entry then
		return
	end
	local text = if current == "en" then translate(entry.source) else entry.source
	entry.shown = text
	if (inst :: any)[prop] ~= text then
		(inst :: any)[prop] = text
	end
end

local function bindProp(inst: Instance, prop: string)
	bound[inst] = bound[inst] or {}
	if bound[inst][prop] then
		return
	end
	local entry = { prop = prop, source = (inst :: any)[prop], shown = (inst :: any)[prop] }
	bound[inst][prop] = entry
	inst:GetPropertyChangedSignal(prop):Connect(function()
		local value = (inst :: any)[prop]
		if value == entry.shown then
			return -- our own write
		end
		entry.source = value
		show(inst, prop)
	end)
	show(inst, prop)
end

function Lang.bind(inst: Instance)
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		bindProp(inst, "Text")
	elseif inst:IsA("ProximityPrompt") then
		bindProp(inst, "ActionText")
		bindProp(inst, "ObjectText")
	end
end

-- Signs, speech bubbles and prompts in the world (server-made or cutscene-made).
function Lang.watchWorld()
	for _, d in Workspace:GetDescendants() do
		Lang.bind(d)
	end
	Workspace.DescendantAdded:Connect(function(d)
		Lang.bind(d)
	end)
end

-- setting: "auto" | "id" | "en"
function Lang.set(setting: string?)
	local wanted = setting or "auto"
	if wanted == "auto" then
		local ok, locale = pcall(function()
			return LocalizationService.RobloxLocaleId
		end)
		wanted = if ok and type(locale) == "string" and locale:sub(1, 2) ~= "id" then "en" else "id"
	end
	if wanted ~= "en" then
		wanted = "id"
	end
	if wanted == current then
		return
	end
	current = wanted
	for inst, props in bound do
		if inst.Parent then
			for prop in props do
				show(inst, prop)
			end
		end
	end
end

return Lang
