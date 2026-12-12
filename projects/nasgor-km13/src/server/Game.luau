-- Game flow: runs, the night clock, checkpoints, Tanda, endings, badges and the intent
-- dispatcher. One warung per server, played by the lobby party (1-4 players). There is no
-- host and no title menu or night select: the night comes from the save that has reached
-- the fewest nights, everything reached is saved for every player, and the steps between
-- scenes (MULAI, LANJUT, MAIN LAGI, the prologue) wait until everyone is ready.

local BadgeService = game:GetService("BadgeService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Nights = require(ReplicatedStorage.Shared.Nights)
local Notes = require(ReplicatedStorage.Shared.Notes)
local Rules = require(ReplicatedStorage.Shared.Rules)
local Util = require(ReplicatedStorage.Shared.Util)

local Data = require(script.Parent.Data)
local State = require(script.Parent.State)

local Game = {}

local ctx: any = nil
local gasDone = false
local jagoDone = false
local lastFlush = 0
local stareCooldown = 0
local timeScale = 1
local dawnStarted = false
local runToken = 0
local ready: { [Player]: boolean } = {} -- the client has built its screens and listens
local leaving: { [Player]: boolean } = {} -- on the way to the lobby (no longer waited for)
local newGame: () -> ()

-- Where each player stands at the start of a night, in join order (behind the cart).
local SPOTS = { Vector3.new(0, 0, 3.4), Vector3.new(-2.4, 0, 3.6), Vector3.new(2.4, 0, 3.6), Vector3.new(0, 0, 5.6) }
-- How long the first arrivals wait for the rest of the party before the night starts.
local GATHER_SECONDS = 25

function Game.init(context)
	ctx = context
end

function Game.setTimeScale(s: number)
	timeScale = s
end

-------------------------------------------------------------------------------------------
-- Profile helpers
-------------------------------------------------------------------------------------------
-- The save the night and its checkpoint come from: the player who has reached the fewest
-- nights (the first to arrive on a tie), so nobody skips part of the story.
local function profile(): any
	local best = nil
	for _, player in State.players do
		local p = Data.get(player)
		if p and (best == nil or p.reachedNight < best.reachedNight) then
			best = p
		end
	end
	return best
end

-- Runs fn for every player in the warung whose save has loaded.
local function eachProfile(fn: (Player, any) -> ())
	for _, player in State.players do
		local p = Data.get(player)
		if p then
			fn(player, p)
		end
	end
end

local function saveAll()
	for _, player in State.players do
		Data.save(player)
	end
end

-- Config.TEST_UNLOCK_ALL opens every night and ending in Studio; the profile (and so the
-- DataStore) keeps only what was really reached.
local function testUnlock(): boolean
	return Config.TEST_UNLOCK_ALL == true and RunService:IsStudio()
end

local function nightOpen(p: any, n: number): boolean
	return n >= 1 and n <= 7 and (testUnlock() or n <= p.reachedNight)
end

local function endingOpen(p: any, id: string): boolean
	if testUnlock() then
		return string.match(id, "^E[1-7]$") ~= nil
	end
	return p.endings[id] == true
end

-- Config.LOBBY_PLACE_ID: every way out goes there, Studio included (a teleport cannot run in
-- Studio, so there the client's leaving screen says so).
local function lobbyId(): number
	return Config.LOBBY_PLACE_ID or 0
end

-- A teleport that fails after TeleportAsync returned.
game:GetService("TeleportService").TeleportInitFailed:Connect(function(player, result, message)
	if State.isMember(player) then
		warn("[KM13] teleport to the lobby failed:", result, message)
		State.pushTo(player, "LobbyFailed", { studio = RunService:IsStudio() })
	end
end)

-- What a player's client shows of their own save (settings, the gallery, the shop).
function Game.profileSummary(player: Player): { [string]: any }
	local p = Data.get(player)
	if not p then
		return {}
	end
	return {
		players = #State.players,
		endings = p.endings,
		testUnlock = testUnlock(),
		settings = p.settings,
		version = Config.VERSION,
		shop = if ctx and ctx.Shop then ctx.Shop.catalog(player) else {},
	}
end

-- Badges go to every player in the warung (or those whose save passes `only`).
local function award(key: string, only: ((any) -> boolean)?)
	eachProfile(function(player, p)
		if p.badges[key] or (only and not only(p)) then
			return
		end
		p.badges[key] = true
		local id = Config.BADGES[key]
		if id and id > 0 then
			task.spawn(function()
				local ok, err = pcall(BadgeService.AwardBadge, BadgeService, player.UserId, id)
				if not ok then
					warn("[KM13] badge", key, err)
				end
			end)
		end
	end)
end

-------------------------------------------------------------------------------------------
-- Waiting for everyone: a step between scenes runs once every player still here has asked
-- for it (pressed MULAI, LANJUT or MAIN LAGI, or finished the prologue). Players who left
-- or are on their way to the lobby are not waited for.
-------------------------------------------------------------------------------------------
local vote = { key = nil :: string?, who = {} :: { [Player]: boolean }, run = nil :: (() -> ())? }

local function clearVote()
	vote.key, vote.who, vote.run = nil, {}, nil
	State.push("Wait", { off = true })
end

local function checkVote()
	if not vote.key then
		return
	end
	local have, need = 0, 0
	for _, player in State.players do
		if not leaving[player] then
			need += 1
			if vote.who[player] then
				have += 1
			end
		end
	end
	if have >= need then
		local run = vote.run
		clearVote()
		if run then
			run()
		end
		return
	end
	for player in vote.who do
		State.pushTo(player, "Wait", { have = have, need = need })
	end
end

-- `timeout`: seconds after the first vote when the step runs anyway (a player away from
-- the keyboard must not hold the others forever).
local function castVote(key: string, player: Player, run: () -> (), timeout: number?)
	if vote.key ~= key then
		vote.key, vote.who = key, {}
		if timeout then
			local token = runToken
			task.delay(timeout, function()
				if vote.key == key and runToken == token then
					local pending = vote.run
					clearVote()
					if pending then
						pending()
					end
				end
			end)
		end
	end
	vote.run = run
	vote.who[player] = true
	checkVote()
end

-------------------------------------------------------------------------------------------
-- World reset helpers
-------------------------------------------------------------------------------------------
local function setNightLighting()
	Lighting.ClockTime = 0
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		atmosphere.Color = Config.ATMOSPHERE.Color
		atmosphere.Decay = Config.ATMOSPHERE.Decay
		atmosphere.Density = Config.ATMOSPHERE.Density
	end
	Lighting.Brightness = Config.LIGHTING.Brightness
end

local function startDawn(seconds: number)
	if dawnStarted then
		return
	end
	dawnStarted = true
	Lighting.ClockTime = 4.5
	TweenService:Create(Lighting, TweenInfo.new(seconds, Enum.EasingStyle.Sine), { ClockTime = 6, Brightness = 1.2 }):Play()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		TweenService:Create(atmosphere, TweenInfo.new(seconds), { Color = Config.DAWN_ATMOSPHERE, Density = 0.35 }):Play()
	end
	State.push("Ambience", { crickets = false, dawn = true })
end

local function notePart(n: number): BasePart?
	local km = Workspace:FindFirstChild("KM13")
	local part = km and km:FindFirstChild("Catatan" .. n, true)
	return part :: BasePart?
end

local function showNote(n: number, visible: boolean)
	local part = notePart(n)
	if not part then
		return
	end
	part.Transparency = if visible then 0 else 1
	local light = part:FindFirstChildOfClass("PointLight")
	if light then
		light.Enabled = visible
	end
	local prompt = part:FindFirstChild("Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = visible
	end
end

function Game.hideNote(n: number)
	showNote(n, false)
end

local function resetNotes()
	for n = 1, 7 do
		showNote(n, false)
	end
	local km = Workspace:FindFirstChild("KM13")
	local secret = km and km:FindFirstChild("LaciRahasia", true)
	local prompt = secret and secret:FindFirstChild("Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Enabled = false
	end
end

-- The notebook opens for whoever picked the page up; the others are told.
function Game.takeNote(n: number, player: Player?)
	if State.phase ~= "Play" and State.phase ~= "Intro" then
		return
	end
	if State.notes[n] then
		return
	end
	if n == 7 and State.clock >= Config.NIGHT7.noteDeadline then
		return
	end
	State.notes[n] = true
	showNote(n, false)
	State.sfx("paper")
	if player then
		State.pushTo(player, "Note", { n = n })
		for _, other in State.players do
			if other ~= player then
				State.pushTo(other, "Caption", { text = `{player.DisplayName} menemukan catatan Bapak.`, kind = "info" })
			end
		end
	else
		State.push("Note", { n = n })
	end
	if n == 7 then
		local km = Workspace:FindFirstChild("KM13")
		local secret = km and km:FindFirstChild("LaciRahasia", true)
		local prompt = secret and secret:FindFirstChild("Prompt") :: ProximityPrompt?
		if prompt then
			prompt.Enabled = true
		end
	end
	if State.noteCount() >= 7 then
		award("AnakBapak")
	end
	State.dirty()
end

-- Loads a player's character if needed and stands it at its spot behind the cart.
local function placeCharacter(player: Player)
	if not player.Parent then
		return
	end
	local spot = SPOTS[((table.find(State.players, player) or 1) - 1) % #SPOTS + 1]
	if not player.Character or not player.Character.Parent then
		local ok, err = pcall(player.LoadCharacter, player)
		if not ok then
			warn("[KM13] LoadCharacter failed", err)
		end
	end
	local char = player.Character
	if not char then
		return
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.WalkSpeed = Config.PLAYER_WALK_SPEED
		humanoid.UseJumpPower = true
		humanoid.JumpPower = 0
		humanoid.MaxHealth = 1e9
		humanoid.Health = 1e9
		humanoid.BreakJointsOnDeath = false
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	if root and root:IsA("BasePart") then
		local hip = if humanoid and humanoid:IsA("Humanoid") and humanoid.RigType == Enum.HumanoidRigType.R15 then humanoid.HipHeight + root.Size.Y / 2 else 3
		root.Anchored = false
		-- move by the root part: R6 characters pivot on the Head
		root.CFrame = CFrame.lookAt(spot + Vector3.new(0, hip, 0), spot + Vector3.new(0, hip, -10))
		root.AssemblyLinearVelocity = Vector3.zero
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "Player"
		end
	end
end

local function placeAll()
	for _, player in State.players do
		task.spawn(placeCharacter, player)
	end
end

-------------------------------------------------------------------------------------------
-- Runs
-------------------------------------------------------------------------------------------
local function stopAll()
	ctx.Director.stop()
	ctx.Env.stop()
	ctx.Night7.reset()
	ctx.Road.reset()
	ctx.Stall.endSiege()
	ctx.Stall.reset()
	State.dialog = nil
	State.current = nil
end

-- Every player watches the same cutscene at the same time; skipping and gentle mode follow
-- each player's own save (`seen`: who had already seen it). Kept for players who arrive
-- while it plays.
local cutscene: { data: { [string]: any }, seen: { [Player]: boolean } }? = nil

local function cutsceneFor(player: Player): { [string]: any }?
	if not cutscene then
		return nil
	end
	local p = Data.get(player)
	local d = table.clone(cutscene.data)
	d.canSkip = d.canSkip == true or cutscene.seen[player] == true or testUnlock()
	d.gentle = p ~= nil and p.settings.gentle == true
	return d
end

local function playCutscene(data: { [string]: any }, seen: { [Player]: boolean }?)
	cutscene = { data = data, seen = seen or {} }
	for _, player in State.players do
		State.pushTo(player, "Cutscene", cutsceneFor(player))
	end
end

-- The first run: the prologue, then Malam 1 (CutsceneDone from everyone starts it).
function newGame()
	clearVote()
	local seen = {}
	eachProfile(function(player, pp)
		seen[player] = pp.seenPrologue == true
		pp.seenPrologue = true
	end)
	State.phase = "Ending"
	State.flags.prolog = true
	playCutscene({ id = "Prolog" }, seen)
end

function Game.beginNight(night: number, cp: { [string]: any }?)
	runToken += 1
	local token = runToken
	clearVote()
	stopAll()
	resetNotes()
	setNightLighting()
	dawnStarted = false
	local p = profile()
	local checkpoint = cp or Data.getCheckpoint(p, night)
	State.mode = "Story"
	State.night = night
	State.clock = Config.NIGHT_START
	State.money = 0
	State.marks = 0
	State.savings = checkpoint.savings or 0
	State.arrears = checkpoint.arrears or 0
	State.kindness = checkpoint.kindness or 0
	State.kindTonight = false
	State.notes = {}
	for _, n in checkpoint.notes or {} do
		State.notes[n] = true
	end
	State.flags = {}
	State.stats = { served = 0, lost = 0, wrongServe = 0, closedNormal = 0, score = 0 }
	State.lastServedKind = nil
	State.seed = math.random(1, 1e9)
	local schedule = Nights.generate(night, State.seed)
	State.schedule = schedule
	State.quota = if night >= 2 and night <= 6 then schedule.quota else 0
	State.finish = schedule.finish
	gasDone = schedule.gasAt == nil
	jagoDone = schedule.jagoAt == nil
	stareCooldown = 0

	-- checkpoint at the start of every night, for every player (a guest keeps the nights
	-- played together)
	local values = {
		savings = State.savings,
		arrears = State.arrears,
		notes = State.noteList(),
		kindness = State.kindness,
	}
	eachProfile(function(_, pp)
		Data.checkpoint(pp, night, Util.copy(values))
	end)
	saveAll()

	placeAll()
	ctx.Director.start(schedule, State.seed)
	ctx.Env.start(schedule.env, State.seed)
	if night == 1 then
		State.notes[1] = true
	elseif not State.notes[night] then
		showNote(night, true)
	end
	if night == 7 and State.notes[7] then
		local km = Workspace:FindFirstChild("KM13")
		local secret = km and km:FindFirstChild("LaciRahasia", true)
		local prompt = secret and secret:FindFirstChild("Prompt") :: ProximityPrompt?
		if prompt then
			prompt.Enabled = true
		end
	end

	State.phase = "Intro"
	State.paused = true
	State.push("Ambience", { crickets = true, radio = "music", rain = false, drone = false, dawn = false })
	State.push("NightIntro", {
		night = night,
		title = schedule.title,
		quota = State.quota,
		arrears = State.arrears,
		noteHint = if night > 1 and not State.notes[night] then Notes.PAGES[night].hint else nil,
		tutorial = night == 1,
	})
	State.dirty()
	task.delay(45, function()
		if runToken == token and State.phase == "Intro" then
			Game.play()
		end
	end)
end

function Game.play()
	if State.phase ~= "Intro" then
		return
	end
	clearVote()
	State.phase = "Play"
	State.paused = false
	local sms = Notes.SMS[State.night]
	if sms and State.mode == "Story" then
		task.delay(2, function()
			State.push("Phone", { kind = "sms", from = "IBU", text = sms })
		end)
	end
	if State.night == 1 and State.mode == "Story" then
		State.push("Note", { n = 1, auto = true })
	end
	State.dirty()
end

function Game.startLembur()
	runToken += 1
	clearVote()
	stopAll()
	resetNotes()
	setNightLighting()
	dawnStarted = false
	State.mode = "Lembur"
	State.night = 7
	State.clock = Config.NIGHT_START
	State.money = 0
	State.marks = 0
	State.quota = 0
	State.arrears = 0
	State.flags = {}
	State.stats = { served = 0, lost = 0, wrongServe = 0, closedNormal = 0, score = 0 }
	State.seed = math.random(1, 1e9)
	State.schedule = { customers = {}, env = {} }
	State.finish = math.huge
	gasDone, jagoDone = true, true
	placeAll()
	ctx.Director.start({ customers = {} }, State.seed)
	ctx.Env.start({}, State.seed)
	State.phase = "Intro"
	State.paused = true
	State.push("Ambience", { crickets = true, radio = "music" })
	State.push("NightIntro", { night = 0, title = "Mode Lembur", lembur = true, best = profile().lemburBest })
	State.dirty()
	local token = runToken
	task.delay(45, function()
		if runToken == token and State.phase == "Intro" then
			Game.play()
		end
	end)
end

local function lemburOver()
	State.phase = "Summary"
	State.paused = true
	ctx.Director.stop()
	ctx.Env.stop()
	-- the score is shared; each player keeps their own record
	local score = State.stats.score
	eachProfile(function(player, p)
		local isBest = score > (p.lemburBest or 0)
		p.lemburBest = math.max(p.lemburBest or 0, score)
		Data.save(player)
		State.pushTo(player, "LemburOver", { score = score, best = p.lemburBest, isBest = isBest, clock = State.clock })
	end)
	State.screen = { name = "LemburOver", payload = { score = score, best = score, isBest = false, clock = State.clock } }
	State.dirty()
end

-------------------------------------------------------------------------------------------
-- Tanda and endings
-------------------------------------------------------------------------------------------
function Game.mark(n: number, source: string?, text: string?)
	if n <= 0 or (State.phase ~= "Play" and State.phase ~= "Dialog") then
		return
	end
	State.marks += n
	State.push("Mark", { count = State.marks, add = n, text = text })
	ctx.Stall.applyMarks()
	State.dirty()
	if State.marks >= 3 then
		if State.mode == "Lembur" then
			lemburOver()
		else
			local kind = State.lastServedKind
			if source and Nights.ENV[source] == nil and source ~= "early" and source ~= "fire" and source ~= "siege" and source ~= "road" and source ~= "stare" then
				kind = source
			end
			Game.ending(Rules.afterMark(State.marks) :: string, { lastKind = kind })
		end
	end
end

function Game.ending(id: string, extra: { [string]: any }?)
	if State.phase == "Ending" then
		return
	end
	runToken += 1
	clearVote()
	State.phase = "Ending"
	State.paused = true
	local seen = {}
	eachProfile(function(player, p)
		seen[player] = p.endings[id] == true
		p.endings[id] = true
	end)
	award(id)
	saveAll()
	local info = extra or {}
	task.delay(0.1, function()
		stopAll()
	end)
	playCutscene({
		id = id,
		lastKind = info.lastKind or State.lastServedKind or "pocong",
		night = State.night,
	}, seen)
	State.dirty()
end

-------------------------------------------------------------------------------------------
-- End of a night (1-6)
-------------------------------------------------------------------------------------------
local function endNight()
	local token = runToken
	State.phase = "Summary"
	State.paused = true
	ctx.Director.stop()
	ctx.Env.stop()
	ctx.Road.reset()
	local night = State.night
	if night == 1 then
		State.push("Phone", {
			kind = "callScript",
			from = "IBU",
			lines = {
				"Hati-hati, Mas. Bapakmu dulu juga pulangnya subuh terus.",
				"Dia selalu bilang, 'Le-ku jangan sampai ikut jualan malam.'",
			},
		})
		task.wait(7)
	else
		startDawn(5)
		State.sfx("rooster")
		task.wait(3)
	end
	if runToken ~= token then
		return
	end
	local arrears, paid, ending = Rules.endOfNight(night, State.money, State.quota, State.arrears)
	State.arrears = arrears
	State.savings += State.money
	local perfect = State.marks == 0 and State.stats.wrongServe == 0 and State.stats.closedNormal == 0 and State.stats.lost == 0
	local nextNight = if ending then nil else night + 1
	local values = {
		savings = State.savings,
		arrears = State.arrears,
		notes = State.noteList(),
		kindness = State.kindness,
	}
	eachProfile(function(_, p)
		p.stats.served += State.stats.served
		if perfect then
			p.stats.perfectNights += 1
		end
		if nextNight then
			Data.checkpoint(p, nextNight, Util.copy(values))
		end
	end)
	award("PelangganSetia", function(p)
		return p.stats.served >= 50
	end)
	if perfect then
		award("MataElang")
	end
	saveAll()
	State.push("Summary", {
		night = night,
		title = Nights.TITLES[night],
		money = State.money,
		quota = State.quota,
		paid = paid,
		checked = night >= 2 and night <= 6,
		arrears = State.arrears,
		marks = State.marks,
		served = State.stats.served,
		lost = State.stats.lost + State.stats.closedNormal,
		notes = State.noteCount(),
		noteTonight = State.notes[night] == true,
		kindness = State.kindness,
		perfect = perfect,
		ending = ending,
		nextNight = nextNight,
	})
	State.flags.summaryEnding = ending
	State.dirty()
end

-------------------------------------------------------------------------------------------
-- Heartbeat
-------------------------------------------------------------------------------------------
function Game.update(dt: number)
	if State.phase == "Play" and not State.paused then
		State.clock += dt / Config.SECONDS_PER_HOUR * timeScale
		local schedule = State.schedule
		if not gasDone and schedule and schedule.gasAt and State.clock >= schedule.gasAt and not State.cooking then
			gasDone = true
			ctx.Stall.gasOut()
		end
		if not jagoDone and schedule and schedule.jagoAt and State.clock >= schedule.jagoAt then
			jagoDone = true
			ctx.Director.visitor("BangJago")
		end
		stareCooldown = math.max(0, stareCooldown - dt)
		if State.mode == "Story" and State.night ~= 7 then
			if State.night >= 2 and State.clock >= Config.DAWN_START then
				startDawn((State.finish - Config.DAWN_START) * Config.SECONDS_PER_HOUR / timeScale)
			end
			if State.clock >= State.finish then
				Util.spawn("end night", endNight)
			end
		end
		if State.mode == "Lembur" and State.clock >= 30 then
			State.clock -= 6 -- the overtime night never ends
		end
	end
	ctx.Director.update(dt)
	ctx.Env.update(dt)
	ctx.Stall.update(dt)
	ctx.Night7.update(dt)
	ctx.Road.update(dt)
	lastFlush += dt
	if lastFlush > 1 then
		lastFlush = 0
		State.flush(true)
	else
		State.flush()
	end
end

-------------------------------------------------------------------------------------------
-- Intents
-------------------------------------------------------------------------------------------
local function stare()
	if State.mode ~= "Story" or State.phase ~= "Play" or State.paused then
		return
	end
	if State.night < 2 or State.night > 6 or State.clock < Config.STARE_HOUR or stareCooldown > 0 then
		return
	end
	stareCooldown = Config.STARE_COOLDOWN
	State.push("Glimpse", {})
	State.sfx("creakShort", Config.POS.banyanEyes)
	Game.mark(1, "stare", "Kamu menatap beringin terlalu lama.")
end

local HANDLERS: { [string]: (Player, ...any) -> () } = {
	Serve = function()
		ctx.Stall.startCook()
	end,
	-- only the player who is cooking finishes or cancels it
	CookDone = function(player, extras)
		if State.cooking and State.cooking.player == player then
			ctx.Stall.finishCook(extras)
		end
	end,
	CookCancel = function(player)
		if State.cooking and State.cooking.player == player then
			ctx.Stall.cancelCook("Masakan dibatalkan.")
		end
	end,
	Tarp = function(_, closed)
		if State.phase == "Play" and type(closed) == "boolean" then
			ctx.Stall.setTarp(closed)
		end
	end,
	Ask = function(_, index)
		if State.phase == "Play" and type(index) == "number" then
			ctx.Director.ask(math.floor(index))
		end
	end,
	Flash = function(_, id)
		if State.phase == "Play" and type(id) == "number" then
			ctx.Director.flash(id)
		end
	end,
	Look = function(player, id, watched)
		if type(id) == "number" then
			ctx.Director.look(id, watched == true, player)
		end
	end,
	Tek = function()
		if State.phase == "Play" then
			ctx.Director.tek()
		end
	end,
	Stare = function()
		stare()
	end,
	Phone = function()
		ctx.Env.answerPhone()
	end,
	-- the first player to choose decides (Night7 closes the dialog for the others)
	Choice = function(_, dialogId, choiceId)
		if type(dialogId) == "string" and type(choiceId) == "string" then
			ctx.Night7.choice(dialogId, choiceId)
		end
	end,
	-- MULAI on the night intro: the night starts once everyone pressed it (or after 45 s)
	IntroDone = function(player)
		if State.phase == "Intro" then
			castVote("intro", player, Game.play)
		end
	end,
	-- LANJUT on the night summary (Mode Lembur's summary only leads to the lobby)
	SummaryDone = function(player)
		if State.phase ~= "Summary" or State.mode == "Lembur" then
			return
		end
		castVote("next", player, function()
			if State.phase ~= "Summary" then
				return
			end
			local ending = State.flags.summaryEnding
			if ending then
				State.flags.summaryEnding = nil
				State.phase = "Play"
				return Game.ending(ending, {})
			end
			Game.beginNight(math.min(7, State.night + 1))
		end, 60)
	end,
	-- the prologue: night 1 starts once everyone has watched (or skipped) it
	CutsceneDone = function(player, id)
		if id == "Prolog" and State.phase == "Ending" and State.flags.prolog then
			castVote("prolog", player, function()
				if State.phase == "Ending" and State.flags.prolog then
					State.flags.prolog = nil
					Game.beginNight(1, { savings = 0, arrears = 0, notes = {}, kindness = 0 })
				end
			end)
		end
	end,
	-- the client has built its screens and listens for pushes (the start waits for it); a
	-- client that gets here after the night began is brought up to date
	Ready = function(player)
		if ready[player] then
			return
		end
		ready[player] = true
		if State.phase ~= "Boot" then
			Game.sync(player)
		end
	end,
	-- back to the lobby place (Config.LOBBY_PLACE_ID), for this player only; progress is
	-- kept at the checkpoint. The client covers the screen meanwhile; LobbyFailed lets it
	-- offer a retry.
	Lobby = function(player)
		local id = lobbyId()
		if id == 0 then
			return
		end
		if State.solo() and State.phase == "Play" and not State.paused then
			State.paused = true -- alone, the night waits while the teleport runs
			State.dirty()
		end
		-- the others stop waiting for this player
		leaving[player] = true
		checkVote()
		Data.save(player)
		task.spawn(function()
			local ok, err = pcall(function()
				game:GetService("TeleportService"):TeleportAsync(id, { player })
			end)
			if not ok then
				warn("[KM13] teleport to the lobby failed:", err)
				State.pushTo(player, "LobbyFailed", { studio = RunService:IsStudio() })
			end
		end)
	end,
	-- the end card's MAIN LAGI: the night of the ending again, from its checkpoint (after a
	-- replayed ending, the night that was left for it), once everyone pressed it
	PlayAgain = function(player)
		if State.phase ~= "Ending" then
			return
		end
		castVote("again", player, function()
			if State.phase ~= "Ending" then
				return
			end
			local p = profile()
			local n = if type(State.night) == "number" then math.floor(State.night) else 0
			Game.beginNight(if nightOpen(p, n) then n else math.clamp(p.reachedNight, 1, 7))
		end, 120)
	end,
	-- the pause panel's gallery replays an ending when playing alone (a party has none): the
	-- night stops, and the end card after the replay offers MAIN LAGI and KE LOBI
	Replay = function(player, id)
		local from = State.phase
		local p = Data.get(player)
		if not State.solo() or not p or (from ~= "Play" and from ~= "Intro") or type(id) ~= "string" or not endingOpen(p, id) then
			return
		end
		runToken += 1
		clearVote()
		stopAll()
		State.phase = "Ending"
		State.paused = true
		State.dirty()
		playCutscene({ id = id, canSkip = true, replay = true, lastKind = "pocong" })
	end,
	-- the pause panel: the clock, customers' patience and anomalies wait; in a party the
	-- night goes on
	Pause = function(_, on)
		if State.phase == "Play" and type(on) == "boolean" and State.paused ~= on and (State.solo() or not on) then
			State.paused = on
			State.dirty()
		end
	end,
	-- each player's own settings, in their own save
	Settings = function(player, settings)
		local p = Data.get(player)
		if type(settings) ~= "table" or not p then
			return
		end
		local s = p.settings
		if type(settings.subtitles) == "boolean" then
			s.subtitles = settings.subtitles
		end
		if type(settings.gentle) == "boolean" then
			s.gentle = settings.gentle
		end
		if type(settings.reduceFlash) == "boolean" then
			s.reduceFlash = settings.reduceFlash
		end
		if type(settings.sensitivity) == "number" then
			s.sensitivity = math.clamp(settings.sensitivity, 0.2, 3)
		end
		if type(settings.textSize) == "number" then
			s.textSize = math.clamp(math.floor(settings.textSize), 1, 3)
		end
		if type(settings.volume) == "number" then
			s.volume = math.clamp(settings.volume, 0, 1)
		end
		if type(settings.buttonsLeft) == "boolean" then
			s.buttonsLeft = settings.buttonsLeft
		end
		if settings.lang == "auto" or settings.lang == "id" or settings.lang == "en" then
			s.lang = settings.lang
		end
		Data.save(player)
	end,
}

local lastIntent: { [Player]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

function Game.intent(player: Player, action: any, ...: any)
	if not State.isMember(player) or type(action) ~= "string" then
		return
	end
	local handler = HANDLERS[action]
	if not handler then
		return
	end
	-- simple flood guard per player and action
	local now = os.clock()
	local last = lastIntent[player]
	if not last then
		last = {}
		lastIntent[player] = last
	end
	if action ~= "Look" and last[action] and now - last[action] < 0.12 then
		return
	end
	last[action] = now
	-- hints answering this intent go to this player only
	State.actor = player
	local ok, err = pcall(handler, player, ...)
	State.actor = nil
	if not ok then
		warn("[KM13] intent", action, err)
	end
end

-------------------------------------------------------------------------------------------
-- Players
-------------------------------------------------------------------------------------------
-- The lobby's teleport data, { party = { size = n, ... } } (absent in Studio).
local function partyData(player: Player): { [string]: any }?
	local data = player:GetJoinData().TeleportData
	local party = type(data) == "table" and data.party
	return if type(party) == "table" then party else nil
end

-- Brings a player who arrives (or finishes loading) after the night began up to date: the
-- state, the ambience and the screen the others are looking at.
function Game.sync(player: Player)
	State.flush(true)
	State.pushTo(player, "Ambience", State.ambience)
	local screen = State.screen
	local phase = State.phase
	if phase == "Ending" and cutscene then
		State.pushTo(player, "Cutscene", cutsceneFor(player))
	elseif screen and ((screen.name == "NightIntro" and phase == "Intro") or ((screen.name == "Summary" or screen.name == "LemburOver") and phase == "Summary") or (screen.name == "Dialog" and phase == "Dialog")) then
		State.pushTo(player, screen.name, screen.payload)
	end
end

local starting = false

-- There is no title menu: the game starts once the lobby party has arrived and every client
-- listens, or after GATHER_SECONDS with whoever is here (15 s when playing alone).
local function startWhenGathered()
	if starting then
		return
	end
	starting = true
	task.spawn(function()
		local began = os.clock()
		local shown = ""
		while State.phase == "Boot" and #State.players > 0 do
			local need = #State.players
			for _, p in State.players do
				local party = partyData(p)
				if party and type(party.size) == "number" then
					need = math.max(need, math.clamp(math.floor(party.size), 1, 4))
				end
			end
			local have = 0
			for _, p in State.players do
				if ready[p] and Data.get(p) then
					have += 1
				end
			end
			local limit = if need > 1 then GATHER_SECONDS else 15
			if have >= need or (os.clock() - began > limit and profile() ~= nil) then
				break
			end
			local text = `{have}/{need}`
			if need > 1 and text ~= shown then
				shown = text
				for _, p in State.players do
					if ready[p] then
						State.pushTo(p, "Wait", { have = have, need = need })
					end
				end
			end
			task.wait(0.25)
		end
		starting = false
		if State.phase == "Boot" and profile() ~= nil then
			State.push("Wait", { off = true })
			Game.autoStart()
		end
	end)
end

function Game.onPlayer(player: Player)
	if State.isMember(player) then
		return
	end
	table.insert(State.players, player)
	ready[player] = nil
	leaving[player] = nil
	Data.load(player)
	if not player.Parent then
		return
	end
	ctx.Shop.onPlayer(player)
	ctx.Actors.buildForPlayer(player, ctx.Shop.owns("CelemekBatik", player))
	placeCharacter(player)
	State.dirty()
	if State.phase == "Boot" then
		startWhenGathered()
	elseif ready[player] then
		Game.sync(player)
	end
end

-- Picks what to play once the party has gathered, from the save with the fewest nights: the
-- prologue on a first visit, otherwise the last night that save reached (Mode Lembur when a
-- lobby asks for it in its teleport data).
function Game.autoStart()
	local p = profile()
	if not p then
		return
	end
	for _, player in State.players do
		local data = player:GetJoinData().TeleportData
		if type(data) == "table" and data.mode == "lembur" and endingOpen(p, "E7") then
			return Game.startLembur()
		end
	end
	if not p.seenPrologue and p.reachedNight <= 1 and p.checkpoints["1"] == nil then
		return newGame()
	end
	Game.beginNight(math.clamp(p.reachedNight, 1, 7))
end

-- A player left: nobody waits for them any more. The warung closes only when the last
-- player is gone.
function Game.onLeave(player: Player)
	local i = table.find(State.players, player)
	if not i then
		return
	end
	table.remove(State.players, i)
	ready[player] = nil
	leaving[player] = nil
	Data.release(player)
	ctx.Shop.onLeave(player)
	ctx.Actors.removePlayer(player)
	if State.cooking and State.cooking.player == player then
		ctx.Stall.cancelCook("Juru masaknya pergi.")
	end
	if #State.players == 0 then
		runToken += 1
		clearVote()
		stopAll()
		State.phase = "Boot"
		return
	end
	State.dirty()
	checkVote()
end

function Game.profileFor(player: Player): any
	if not State.isMember(player) then
		return nil
	end
	return Game.profileSummary(player)
end

function Game.debugEndNight()
	Util.spawn("end night", endNight)
end

_ = Players
return Game
