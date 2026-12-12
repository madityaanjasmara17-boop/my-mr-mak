-- Malam Satu Suro: Catatan #7 before 02:00, Bapak Palsu at 02:30, Mbah Beringin's offer
-- at 03:00, the siege until 04:15 and the final choice.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Util = require(ReplicatedStorage.Shared.Util)

local Npc = require(script.Parent.Npc)
local State = require(script.Parent.State)

local Night7 = {}

local V = Vector3.new
local ctx: any = nil
local step = "idle"
local mbah: Model? = nil
local bapak: any = nil
local siegeThread: thread? = nil
local circleThread: thread? = nil

function Night7.init(context)
	ctx = context
end

local function despawnMbah()
	if circleThread then
		pcall(task.cancel, circleThread)
		circleThread = nil
	end
	if mbah and mbah.Parent then
		mbah:Destroy()
	end
	mbah = nil
end

function Night7.reset()
	step = "idle"
	bapak = nil
	if siegeThread then
		pcall(task.cancel, siegeThread)
		siegeThread = nil
	end
	despawnMbah()
end

local function rise()
	local tree = Config.POS.banyan
	local m = Npc.build("mbah_beringin", { seed = 7 }, nil)
	m:ScaleTo(1.5)
	for _, motor in m:GetDescendants() do
		local pivot = motor:GetAttribute("Pivot")
		if typeof(pivot) == "Vector3" then
			motor:SetAttribute("Pivot", pivot * 1.5)
		end
	end
	local start = CFrame.lookAt(V(tree.X, 0, tree.Z - 2), V(0, 0, 0))
	Npc.place(m, start, Workspace:FindFirstChild("Effects") or Workspace)
	m:SetAttribute("Step", "heavy")
	mbah = m
	State.sfx("woodCrack", V(tree.X, 6, tree.Z))
	State.sfx("rumble", V(tree.X, 2, tree.Z), { duration = 5 })
	Npc.walk(m, { V(-4, 0, 15) }, { speed = 2.2 })
	Npc.face(m, V(0, 0, 3))
end

local function circle()
	circleThread = Util.spawn("mbah circle", function()
		local t = 0
		while mbah and mbah.Parent do
			t += task.wait(0.05)
			local a = math.rad(90) + t * 0.18
			local p = V(math.cos(a) * 13, 0, 1 + math.sin(a) * 11)
			mbah:PivotTo(CFrame.lookAt(p, V(0, 0, 1)))
		end
	end)
end

local SIEGE_EVENTS = {
	function()
		State.sfx("knock", V(math.random(-6, 6), 3, -2.3))
		State.caption("[akar gantung mengetuk terpal]")
	end,
	function()
		State.sfx("thudTarp", V(-8, 4, 2))
		State.push("TarpShadow", { kind = "big" })
		State.caption("[sesuatu mendorong terpal samping]")
	end,
	function()
		local lines = { "Mas... buka, Mas... saya lapar...", "Dimas... Bapak di sini...", "Buka sebentar saja..." }
		State.push("Say", { who = "???", text = lines[math.random(1, #lines)] })
		State.sfx("whisper", V(0, 4, -3), { volume = 0.5 })
	end,
	function()
		State.sfx("giggle", V(8, 4, 2))
		State.push("TarpShadow", { kind = "float" })
	end,
	function()
		State.sfx("creak", V(-4, 8, 15))
		State.caption("[pohon berderit, makin dekat]")
	end,
	function()
		State.sfx("hop", V(5, 0, -4))
		State.caption("[duk... duk... di luar terpal]")
	end,
}

local function startSiege()
	step = "siege"
	ctx.Stall.setTarp(true, true)
	ctx.Stall.startSiege()
	State.push("Ambience", { crickets = false, drone = true })
	State.hint("Jaga terpal tetap tertutup. Tahan E di kompor agar api tidak padam (setiap 15 detik).", 9)
	circle()
	siegeThread = Util.spawn("siege", function()
		while step == "siege" do
			task.wait(math.random(55, 95) / 10)
			if step ~= "siege" or State.phase ~= "Play" then
				continue
			end
			SIEGE_EVENTS[math.random(1, #SIEGE_EVENTS)]()
		end
	end)
end

local function offer()
	step = "offer"
	ctx.Director.scatter()
	State.phase = "Dialog"
	State.paused = true
	State.dirty()
	Util.spawn("mbah rise", function()
		rise()
		State.dialog = { id = "mbah" }
		State.push("Dialog", {
			id = "mbah",
			speaker = "Mbah Beringin",
			lines = {
				"Anak Karto. Bau wajanmu sama dengan bapakmu.",
				"Dua puluh satu tahun aku membuat warung ini ramai. Dua puluh satu tahun bapakmu hidup dari kemurahanku.",
				"Malam ini utangnya jatuh tempo. Aku tawarkan yang lebih baik: teruskan perjanjiannya. Masak untukku. Warungmu laris, ibumu sembuh, bapakmu kulepas.",
				"Dua puluh satu tahun lagi, kau bawakan aku satu dari darahmu. Adil, bukan?",
			},
			choices = {
				{ id = "Terima", label = "Terima perjanjian" },
				{ id = "Tolak", label = "Tolak" },
			},
			camera = { from = V(0, 5, 3.4), to = V(-4, 9, 15) },
		})
	end)
end

local function finalChoice()
	step = "final"
	if siegeThread then
		pcall(task.cancel, siegeThread)
		siegeThread = nil
	end
	ctx.Stall.endSiege()
	State.phase = "Dialog"
	State.paused = true
	local options = Rules.finalOptions(State.noteCount(), State.kindness)
	State.dialog = { id = "final", options = options }
	State.push("Dialog", {
		id = "final",
		speaker = "Mbah Beringin",
		lines = { "Langit sebentar lagi putih. Pilih, anak Karto." },
		choices = options,
		camera = { from = V(0, 5, 3.4), to = V(0, 6, 14) },
	})
	State.dirty()
end

function Night7.choice(dialogId: string, choiceId: string)
	if not State.dialog or State.dialog.id ~= dialogId then
		return
	end
	if dialogId == "mbah" and step == "offer" then
		State.dialog = nil
		-- the first player to choose decides for the whole warung
		State.push("DialogClose")
		if choiceId == "Terima" then
			State.push("Say", { who = "Mbah Beringin", text = "Pedagang yang pintar." })
			task.delay(2, function()
				ctx.Game.ending("E5", {})
			end)
		elseif choiceId == "Tolak" then
			State.push("Say", { who = "Mbah Beringin", text = "Kalau begitu, sebelum subuh aku ambil yang menjadi hakku." })
			State.phase = "Play"
			State.paused = false
			startSiege()
			State.dirty()
		end
	elseif dialogId == "final" and step == "final" then
		local chosen = nil
		for _, o in State.dialog.options do
			if o.id == choiceId then
				chosen = o
			end
		end
		if not chosen or chosen.locked or not chosen.ending then
			return
		end
		State.dialog = nil
		State.push("DialogClose")
		step = "done"
		despawnMbah()
		ctx.Game.ending(chosen.ending, { choice = choiceId })
	end
end

-- Called every heartbeat while night 7 is playing.
function Night7.update(_dt: number)
	if State.night ~= 7 or State.mode ~= "Story" or State.phase ~= "Play" or State.paused then
		return
	end
	local clock = State.clock
	local km = Workspace:FindFirstChild("KM13")
	if step == "idle" and clock >= Config.NIGHT7.noteDeadline then
		step = "afterNote"
		local note = km and km:FindFirstChild("Catatan7", true)
		local prompt = note and note:FindFirstChild("Prompt") :: ProximityPrompt?
		if prompt and prompt.Enabled then
			prompt.Enabled = false
			ctx.Game.hideNote(7)
			State.caption("[lubang batang beringin menutup]", "warn")
		end
	end
	if (step == "idle" or step == "afterNote") and clock >= Config.NIGHT7.bapak then
		step = "bapak"
		ctx.Director.stopSpawning()
		bapak = ctx.Director.spawnNow("bapak_palsu")
	end
	if step == "bapak" then
		local resolved = not bapak or not bapak.alive or bapak.state == "Leaving" or bapak.state == "Gone"
		if clock >= Config.NIGHT7.mbah and (resolved or clock >= Config.NIGHT7.mbah + 0.25) then
			offer()
		end
	end
	if step == "siege" and clock >= Config.NIGHT7.final then
		finalChoice()
	end
end

function Night7.step(): string
	return step
end

-- Tests: jump straight to a stage.
function Night7.debugJump(stage: string)
	if stage == "offer" then
		State.clock = Config.NIGHT7.mbah
		step = "bapak"
		bapak = nil
	elseif stage == "final" then
		State.clock = Config.NIGHT7.final - 0.01
		if step ~= "siege" then
			startSiege()
		end
	end
end

return Night7
