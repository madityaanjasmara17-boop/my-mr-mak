-- LAYANI mini-game (GDD §5.1), about 8-12 seconds:
--   1 pour oil (E) · 2 seasoning and rice (E) · 3 stir 4× on the "tek" beat (E)
--   4 extras 1-4 (telur, pedas, tanpa sayur, garam sedikit) · 5 serve (E)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Rules = require(Shared:WaitForChild("Rules"))

local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local UI = require(script.Parent.UI)
local World = require(script.Parent.World)

local Cooking = {}

local send: (string, ...any) -> () = function() end
local active = false
local step = 0
local stirs = 0
local extras: { [string]: boolean } = {}
local beatStart = 0
local sizzle: Sound? = nil
local token = 0
local missUntil = 0 -- a short lockout after a mistimed stir, so mashing E does not work
local servedAt = 0

local BEAT = 0.8
local WINDOW = 0.38

function Cooking.setSender(fn)
	send = fn
end

function Cooking.active(): boolean
	return active
end

function Cooking.justServed(): boolean
	return os.clock() - servedAt < 0.8
end

-- "Tekan E" on keyboards, "Tekan X" on gamepads, "Ketuk MASAK" on touch screens.
local function pressText(): string
	if UI.isTouch() then
		return "Ketuk MASAK"
	end
	return "Tekan " .. UI.keyLabel("E", "X")
end

local function render()
	if step == 1 then
		Hud.cookStep("1/5  Tuang minyak", pressText())
		Hud.cookBeat(false)
		Hud.cookChips(false)
	elseif step == 2 then
		Hud.cookStep("2/5  Masukkan bumbu & nasi", pressText())
	elseif step == 3 then
		Hud.cookStep("3/5  Aduk mengikuti ritme", `{pressText()} saat lingkaran \"tek\" menyala`, `Aduk {stirs}/4`)
		Hud.cookBeat(true, false)
	elseif step == 4 then
		Hud.cookStep("4/5  Tambahan pesanan", if UI.isTouch() then "Ketuk tambahan yang diminta, lalu ketuk MASAK" else "Tekan 1–4 sesuai pesanan, lalu E untuk menyajikan", "")
		Hud.cookBeat(false)
		Hud.cookChips(true, extras)
	end
end

function Cooking.start(order: any)
	token += 1
	active = true
	step = 1
	stirs = 0
	extras = {}
	Hud.cookOpen(true)
	Hud.showAsk(false)
	render()
	if order and order.free then
		Hud.cookStep("1/5  Tuang minyak", "Masak tanpa menghitung untung.", pressText())
	end
end

local function stopSizzle()
	if sizzle then
		sizzle:Stop()
		sizzle:Destroy()
		sizzle = nil
	end
end

function Cooking.stop()
	token += 1
	active = false
	step = 0
	Hud.cookOpen(false)
	stopSizzle()
	World.wok("clear")
end

-- Server confirmed or cancelled.
function Cooking.server(p: any)
	if p.state == "start" then
		Cooking.start(p.order)
	elseif p.state == "done" then
		servedAt = os.clock()
		active = false
		Hud.cookOpen(false)
		stopSizzle()
		World.wok("plate")
	elseif p.state == "cancel" then
		Cooking.stop()
		if p.reason then
			Hud.hint(p.reason, 3)
		end
	end
end

-- The main action key (E / ButtonX / AKSI).
function Cooking.press()
	if not active then
		return false
	end
	if step == 1 then
		World.wok("oil")
		sizzle = Audio.play("sizzle", Config.POS.wok, { duration = 20 })
		step = 2
		render()
	elseif step == 2 then
		World.wok("rice")
		Audio.play("metal", nil, { silentCaption = true })
		step = 3
		stirs = 0
		beatStart = os.clock()
		render()
		local t = token
		task.spawn(function()
			while active and step == 3 and token == t do
				local phase = (os.clock() - beatStart) % BEAT
				Hud.cookBeat(true, phase < WINDOW)
				task.wait()
			end
		end)
	elseif step == 3 then
		if os.clock() < missUntil then
			return true
		end
		local phase = (os.clock() - beatStart) % BEAT
		if phase < WINDOW then
			stirs += 1
			Audio.play("tek", nil, { silentCaption = true })
			World.wok("stir", stirs / 4)
			if stirs >= 4 then
				step = 4
			end
		else
			missUntil = os.clock() + 0.45
			Hud.cookStep("3/5  Aduk mengikuti ritme", "Meleset! Tunggu \"tek\" menyala.", `Aduk {stirs}/4`)
			Audio.play("metal", nil, { silentCaption = true, volume = 0.5 })
			return true
		end
		render()
	elseif step == 4 then
		step = 5
		Hud.cookStep("5/5  Sajikan", "Menyajikan...")
		send("CookDone", extras)
	end
	return true
end

function Cooking.extra(index: number)
	if not active or step ~= 4 then
		return false
	end
	local k = Rules.EXTRA_KEYS[index]
	if not k then
		return false
	end
	extras[k] = not extras[k] or nil
	Audio.play("ui", nil, { silentCaption = true })
	render()
	return true
end

function Cooking.cancel()
	if active then
		send("CookCancel")
		Cooking.stop()
	end
end

return Cooking
