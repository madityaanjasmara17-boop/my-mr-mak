-- Language layer. Indonesian is the source; English comes from Shared.LangEn. Players
-- choose Otomatis/Auto, Indonesia or English in Pengaturan; Auto follows the Roblox locale.
-- Fragments are replaced longest first, on word boundaries; "%s" and "%d" in a fragment
-- stand for any text and any number.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LangEn = require(ReplicatedStorage.Shared.LangEn)
local State = require(script.Parent.State)

local Lang = {}

local entries: { { pattern: string, repl: string, len: number } } = {}
local cache: { [string]: string } = {}
local cacheSize = 0

local function escape(s: string): string
	return (s:gsub("[%%%.%-%+%*%?%[%]%^%$%(%)]", "%%%0"))
end

local function build()
	for _, pair in LangEn do
		local id, en = pair[1], pair[2]
		local pattern, repl
		if id:find("%%[sd]") then
			-- placeholders become captures
			local pieces = {}
			local n = 0
			local last = 1
			for start, kind in id:gmatch("()%%([sd])") do
				table.insert(pieces, escape(id:sub(last, start - 1)))
				table.insert(pieces, if kind == "d" then "(%-?[%d%.]+)" else "(.-)")
				last = start + 2
			end
			table.insert(pieces, escape(id:sub(last)))
			pattern = table.concat(pieces)
			repl = en:gsub("%%", "%%%%"):gsub("%%%%([sd])", function()
				n += 1
				return "%" .. n
			end)
		else
			pattern = escape(id)
			if id:sub(1, 1):match("[%w]") then
				pattern = "%f[%w]" .. pattern
			end
			if id:sub(-1):match("[%w]") then
				pattern = pattern .. "%f[%W]"
			end
			repl = en:gsub("%%", "%%%%")
		end
		table.insert(entries, { pattern = pattern, repl = repl, len = #id })
	end
	table.sort(entries, function(a, b)
		return a.len > b.len
	end)
end
build()

function Lang.english(): boolean
	local choice = State.settings.lang or "auto"
	if choice == "en" then
		return true
	elseif choice == "id" then
		return false
	end
	local ok, locale = pcall(function()
		return Players.LocalPlayer.LocaleId ~= "" and Players.LocalPlayer.LocaleId or LocalizationService.RobloxLocaleId
	end)
	return not (ok and type(locale) == "string" and locale:sub(1, 2):lower() == "id")
end

function Lang.t(text: string?): string
	if not text or text == "" or not Lang.english() then
		return text or ""
	end
	local hit = cache[text]
	if hit then
		return hit
	end
	local out = text
	for _, e in entries do
		if out:find(e.pattern) then
			out = out:gsub(e.pattern, e.repl)
		end
	end
	if cacheSize > 3000 then
		cache = {}
		cacheSize = 0
	end
	cache[text] = out
	cacheSize += 1
	return out
end

function Lang.reset()
	cache = {}
	cacheSize = 0
end

return Lang
