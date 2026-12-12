-- CrewRun (GDD 4 layer 4, 5.6, 7, 9, 10): the crew's campaign.
-- Warehouse -> pick 1 of 2 houses and buy tools -> night -> appraisal (Taksir) with the
-- Jual / Ruwat / Simpan choice -> after night 3 the deposit day (Hari Setor) -> next
-- contract, or fired (Ending C). After contract 4: Malam Pelunasan (Ending A or B).
-- Then Mode Tanpa Akhir (endless contracts, +25 % each) for those who unlocked it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Util = require(ReplicatedStorage.Shared.Util)
local Items = require(ReplicatedStorage.Shared.Items)
local Tools = require(ReplicatedStorage.Shared.Tools)
local GhostData = require(ReplicatedStorage.Shared.Ghosts)
local Campaign = require(ReplicatedStorage.Shared.Campaign)
local Crew = require(script.Parent.Crew)
local Profile = require(script.Parent.Profile)
local Haunt = require(script.Parent.Haunt)

local Run = {}

local V = Vector3.new
local CF = CFrame.new

local ctx: any = nil

Run.state = {
	phase = "Gudang",
	contract = 1,
	night = 1,
	kas = 0,
	simpan = {} :: { string },
	ikutan = 0,
	mandor = 0,
	endless = false,
	offer = {} :: { string },
	votes = {} :: { [Player]: string },
	modifiers = {} :: { string },
	lostTotal = 0,
	started = false,
	tutorial = false,
	taksir = nil :: any,
	lastResult = nil :: any,
	ending = nil :: string?,
	history = {} :: { any },
}

function Run.init(c: any)
	ctx = c
end

local function S()
	return Run.state
end

-------------------------------------------------------------------------------------------
-- Rules that depend on crew size and Mandor tier
-------------------------------------------------------------------------------------------
local function crewSize(): number
	return math.clamp(Crew.count(), 1, 4)
end

function Run.contractDef(): any
	local st = S()
	local index = math.min(st.contract, #Campaign.CONTRACTS)
	return Campaign.CONTRACTS[index]
end

function Run.target(): number
	local st = S()
	local def = Run.contractDef()
	local base = def.target
	if st.contract > #Campaign.CONTRACTS then
		-- endless: +25 % per contract beyond the fourth
		base = Campaign.CONTRACTS[#Campaign.CONTRACTS].target * (1 + Campaign.ENDLESS_GROWTH) ^ (st.contract - #Campaign.CONTRACTS)
	end
	local scale = Config.SCALE[crewSize()].target
	local mandor = if st.mandor >= 1 then 1.1 else 1
	return math.floor(base * scale * mandor + 0.5)
end

function Run.hideLearn(): number
	return if S().mandor >= 3 then 2 else Config.HIDE_LEARN
end

function Run.fragileBreak(): number
	return if S().mandor >= 4 then 3 else Config.FRAGILE_BREAK
end

function Run.knockCooldown(): number
	return if S().mandor >= 5 then 40 else Config.KNOCK_COOLDOWN
end

function Run.closeSeconds(): number
	return if S().mandor >= 7 then 40 else Config.CLOSE_SECONDS
end

function Run.fakeRate(): number
	return if S().mandor >= 8 then 0.2 else Config.APPRAISE.fake
end

-------------------------------------------------------------------------------------------
-- Snapshot for the clients
-------------------------------------------------------------------------------------------
local function builtHouses(): { [string]: boolean }
	local out = {}
	for id in ctx.Houses do
		out[id] = true
	end
	return out
end

function Run.snapshot(): any
	local st = S()
	local def = Run.contractDef()
	local votes = {}
	for p, h in st.votes do
		votes[p.Name] = h
	end
	local ready = {}
	local members = {}
	for _, s in Crew.list() do
		ready[s.player.Name] = s.ready
		local tools = {}
		for _, t in s.tools do
			table.insert(tools, { id = t.id, uses = t.uses })
		end
		table.insert(members, { name = s.player.Name, display = s.player.DisplayName, slot = s.slot, ready = s.ready, vote = st.votes[s.player], tools = tools })
	end
	local offer = {}
	for _, id in st.offer do
		local h = Campaign.HOUSES[id]
		table.insert(offer, {
			id = id,
			name = h.name,
			size = h.size,
			owner = if st.mandor >= 9 then "(Tingkat Mandor 9: riwayat rumah dirahasiakan)" else h.owner,
			feature = h.feature,
			value = h.value,
		})
	end
	local mods = {}
	for _, id in st.modifiers do
		local m = Campaign.MODIFIER_BY_ID[id]
		table.insert(mods, { id = id, name = m.name, desc = m.desc })
	end
	return {
		phase = st.phase,
		contract = st.contract,
		contractName = if st.contract > #Campaign.CONTRACTS then "Tanpa Akhir " .. (st.contract - #Campaign.CONTRACTS) else def.name,
		night = st.night,
		nights = Campaign.NIGHTS_PER_CONTRACT,
		target = Run.target(),
		kas = st.kas,
		simpan = #st.simpan,
		ikutan = st.ikutan,
		mandor = st.mandor,
		endless = st.endless,
		offer = offer,
		votes = votes,
		members = members,
		modifiers = mods,
		crew = crewSize(),
		canTutorial = not st.started and st.contract == 1 and st.night == 1,
		tutorialSuggested = (function()
			for _, s in Crew.list() do
				if not Profile.get(s.player).tutorialDone then
					return true
				end
			end
			return false
		end)(),
	}
end

function Run.push()
	Crew.pushAll("Run", Run.snapshot())
	Run.updateBoard()
end

function Run.updateBoard()
	local root = Workspace:FindFirstChild("RumahSitaan")
	local gudang = root and root:FindFirstChild("Gudang")
	if not gudang then
		return
	end
	local st = S()
	local board = gudang:FindFirstChild("PapanKru")
	local label = board and board:FindFirstChildWhichIsA("SurfaceGui") and board:FindFirstChildWhichIsA("SurfaceGui"):FindFirstChild("Text")
	if label then
		label.Text = string.format("KONTRAK %d · %s\nMalam %d dari %d\nTarget setor: %s\nKas kru: %s",
			st.contract, Run.snapshot().contractName, st.night, Campaign.NIGHTS_PER_CONTRACT, Util.money(Run.target()), Util.money(st.kas))
	end
	for _, d in gudang:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("LockerSign") then
			local t = d:FindFirstChildWhichIsA("SurfaceGui")
			local txt = t and t:FindFirstChild("Text")
			if txt then
				txt.Text = "LOKER KRU · BARANG DISIMPAN: " .. #st.simpan .. " / " .. Campaign.ENDING_B_ITEMS
			end
		end
	end
end

-------------------------------------------------------------------------------------------
-- Warehouse
-------------------------------------------------------------------------------------------
local function gudangSpawn(i: number): CFrame
	local root = Workspace.RumahSitaan.Gudang.Points
	local s = root:FindFirstChild("Spawn" .. (((i - 1) % 4) + 1)) :: BasePart
	return s.CFrame
end

function Run.placeInGudang(s: any)
	local char = s.player.Character
	if char then
		local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			root.Anchored = false
		end
		char:PivotTo(gudangSpawn(s.slot) * CF(0, 3, 0))
	end
end

local function rollModifiers(): { string }
	local st = S()
	local def = Run.contractDef()
	local n = def.modifiers or 0
	if st.contract > #Campaign.CONTRACTS then
		n = 2
	end
	if st.mandor >= 6 then
		n = math.max(n, 1)
	end
	local out = {}
	if def.rainNight and st.night == 2 then
		table.insert(out, "Hujan")
	end
	local pool = {}
	for _, m in Campaign.MODIFIERS do
		if not table.find(out, m.id) then
			table.insert(pool, m.id)
		end
	end
	local rng = Random.new()
	while #out < n + (if def.rainNight and st.night == 2 then 1 else 0) and #pool > 0 do
		table.insert(out, table.remove(pool, rng:NextInteger(1, #pool)))
	end
	return out
end

local function rollOffer(): { string }
	local st = S()
	local def = Run.contractDef()
	local built = builtHouses()
	local out = {}
	local offer = def.offer
	if st.contract > #Campaign.CONTRACTS then
		offer = { "Loji", "Rusun", "Ruko", "Jahit" }
	end
	for _, id in offer do
		if built[id] then
			table.insert(out, id)
		end
	end
	if #out == 0 then
		-- not every house is built yet: offer what exists, smallest first
		for _, id in { "Petak", "Jahit", "Ruko", "Loji", "Rusun" } do
			if built[id] and #out < 2 then
				table.insert(out, id)
			end
		end
	end
	while #out > 2 do
		table.remove(out, math.random(1, #out))
	end
	return out
end

function Run.enterGudang()
	local st = S()
	st.phase = "Gudang"
	st.votes = {}
	st.offer = rollOffer()
	st.modifiers = rollModifiers()
	for _, s in Crew.list() do
		s.ready = false
		s.status = "gudang"
		ctx.Night.setArwahLook(s, false)
		Crew.resetNight(s)
		Run.placeInGudang(s)
		Crew.pushSelf(s)
	end
	if #st.offer == 1 then
		for _, s in Crew.list() do
			st.votes[s.player] = st.offer[1]
		end
	end
	ctx.Cosmetics.paintTruck(Workspace.RumahSitaan.Gudang:FindFirstChild("PickUp") :: Model?)
	for _, s in Crew.list() do
		ctx.Cosmetics.dress(s)
	end
	Crew.pushAll("Mode", { mode = "Gudang" })
	Run.push()
end

function Run.vote(s: any, houseId: string)
	local st = S()
	if st.phase ~= "Gudang" or not table.find(st.offer, houseId) then
		return
	end
	st.votes[s.player] = houseId
	Run.push()
end

local function slotsUsed(s: any): number
	return #s.tools
end

function Run.buy(s: any, toolId: string)
	local st = S()
	local def = Tools.byId[toolId]
	if st.phase ~= "Gudang" or not def then
		return
	end
	local level = Profile.level(Profile.get(s.player).rep)
	if def.rep and level < def.rep and not (Config.STUDIO and Config.TEST_UNLOCK_ALL) then
		Crew.toast(s.player, def.name .. " terbuka di Level Reputasi " .. def.rep .. ".", "warn")
		return
	end
	local owned = nil
	for _, t in s.tools do
		if t.id == toolId then
			owned = t
		end
	end
	if toolId == "Jimat" and owned then
		Crew.toast(s.player, "Maksimal 1 Jimat per pemain.", "warn")
		return
	end
	if not owned and slotsUsed(s) >= Config.TOOL_SLOTS then
		Crew.toast(s.player, "Setiap pemain hanya bisa membawa 3 alat.", "warn")
		return
	end
	if owned and not def.uses then
		Crew.toast(s.player, "Kamu sudah punya " .. def.name .. ".", "warn")
		return
	end
	local price = def.price
	if toolId == "Jimat" and crewSize() == 1 then
		price = math.floor(price * (1 - Config.SCALE[1].charmDiscount) + 0.5)
	end
	if st.kas < price then
		Crew.toast(s.player, "Kas kru tidak cukup (" .. Util.money(price) .. ").", "warn")
		return
	end
	st.kas -= price
	if owned then
		owned.uses = (owned.uses or 0) + (def.uses or 1)
	else
		table.insert(s.tools, { id = toolId, uses = def.uses })
	end
	Crew.cue("coins", nil)
	Crew.toast(nil, s.player.DisplayName .. " membeli " .. def.name .. " (" .. Util.money(price) .. ").", "info")
	Crew.pushSelf(s)
	Run.push()
end

function Run.sell(s: any, toolId: string)
	local st = S()
	if st.phase ~= "Gudang" then
		return
	end
	for i, t in s.tools do
		if t.id == toolId then
			local def = Tools.byId[toolId]
			local refund = math.floor(def.price * 0.5)
			table.remove(s.tools, i)
			st.kas += refund
			Crew.toast(s.player, "Dijual kembali " .. Util.money(refund) .. ".", "info")
			Crew.pushSelf(s)
			Run.push()
			return
		end
	end
end

function Run.setReady(s: any, ready: boolean)
	local st = S()
	if st.phase ~= "Gudang" then
		return
	end
	s.ready = ready
	Run.push()
	Run.checkDepart()
end

local departing = false
function Run.checkDepart()
	local st = S()
	if departing or st.phase ~= "Gudang" then
		return
	end
	local list = Crew.list()
	if #list == 0 then
		return
	end
	for _, s in list do
		if not s.ready then
			return
		end
	end
	-- the house with most votes (ties: the first offered)
	local counts = {}
	for _, h in st.votes do
		counts[h] = (counts[h] or 0) + 1
	end
	local choice, best = nil, 0
	for _, id in st.offer do
		if (counts[id] or 0) > best then
			choice, best = id, counts[id]
		end
	end
	if not choice then
		Crew.toast(nil, "Pilih rumah dulu di papan kru.", "warn")
		for _, s in list do
			s.ready = false
		end
		Run.push()
		return
	end
	departing = true
	Crew.pushAll("Fx", { kind = "fadeOut", text = Campaign.HOUSES[choice].name })
	task.delay(1.6, function()
		departing = false
		Run.startNight(choice)
	end)
end

-------------------------------------------------------------------------------------------
-- Night
-------------------------------------------------------------------------------------------
local function chooseGhosts(houseId: string, rng: Random): { string }
	local st = S()
	local h = Campaign.HOUSES[houseId]
	local available = {}
	for _, id in h.ghosts do
		if Haunt and ctx.GhostModules[id] then
			table.insert(available, id)
		end
	end
	local out = {}
	if h.fixed and ctx.GhostModules[h.fixed] then
		table.insert(out, h.fixed)
	end
	-- how many main Penunggu in all (the fixed one counts)
	local total = h.count or 1
	if h.fixed then
		total = math.max(total, 2)
	end
	local def = Run.contractDef()
	if def.doubleGhost and (houseId == "Loji" or houseId == "Rusun") then
		total = math.max(total, 2)
	end
	if table.find(st.modifiers, "Tamu") then
		total += 1
		for id in ctx.GhostModules do
			if not table.find(available, id) and id ~= "Juragan" and id ~= "Sentosa" then
				table.insert(available, id)
			end
		end
	end
	available = Util.shuffle(available, rng)
	-- 6.3: two at once are chosen so their rules press against each other
	if total >= 2 then
		local pairs = Util.shuffle(Campaign.PAIRS, rng)
		if #out == 0 then
			for _, pair in pairs do
				if table.find(available, pair[1]) and table.find(available, pair[2]) then
					out = { pair[1], pair[2] }
					break
				end
			end
		elseif #out == 1 then
			for _, pair in pairs do
				local other = if pair[1] == out[1] then pair[2] elseif pair[2] == out[1] then pair[1] else nil
				if other and table.find(available, other) then
					table.insert(out, other)
					break
				end
			end
		end
	end
	for _, id in available do
		if #out >= total then
			break
		end
		if not table.find(out, id) then
			table.insert(out, id)
		end
	end
	if #out == 0 then
		table.insert(out, "BuKos")
	end
	return out
end

function Run.startNight(houseId: string)
	local st = S()
	st.phase = "Night"
	st.started = true
	local seed = os.time() + math.random(1, 100000)
	local rng = Random.new(seed)
	local mods = st.modifiers
	local ghosts = chooseGhosts(houseId, rng)
	st.currentHouse = houseId
	st.currentGhosts = ghosts
	st.met = st.met or {}
	for _, id in ghosts do
		st.met[id] = true
	end
	for _, s in Crew.list() do
		-- per-night charges of durable tools come back
		for _, t in s.tools do
			local def = Tools.byId[t.id]
			if t.id == "Lonceng" then
				t.uses = math.max(t.uses or 0, def.uses)
			elseif t.id == "Polaroid" then
				t.uses = math.max(t.uses or 0, def.uses)
			end
		end
	end
	-- Mandor 10: one life; the lost are out until the contract is paid
	local out = st.out or {}
	local anyIn = false
	for _, s in Crew.list() do
		if not out[s.player.UserId] then
			anyIn = true
		end
	end
	if not anyIn then
		Run.ending("C")
		return
	end
	local opts = {
		house = houseId,
		seed = seed,
		ghosts = ghosts,
		exclude = out,
		startWrath = math.min(45, st.ikutan * Config.APPRAISE.ikutanWrath),
		valueMult = if table.find(mods, "Lapar") then 1.3 else 1,
		wrathMult = if table.find(mods, "Lapar") then 1.3 else 1,
		pusakaMult = if table.find(mods, "Kliwon") then 2 else 1,
		kliwon = table.find(mods, "Kliwon") ~= nil,
		padam = table.find(mods, "Padam") ~= nil,
		rain = table.find(mods, "Hujan") ~= nil,
		fog = table.find(mods, "Kabut") ~= nil,
		lockExtra = if table.find(mods, "Kunci") then 2 else 0,
		fakeRate = Run.fakeRate(),
		noiseWrath = Config.SCALE[crewSize()].noiseWrath,
		ikutan = st.ikutan,
		tutorial = st.tutorial,
	}
	st.ikutan = 0
	ctx.Night.start(opts)
	for _, s in Crew.list() do
		for _, g in ghosts do
			local e = Profile.bookEntry(s.player, g)
			e.seen += 1
			Profile.bookUpdate(s.player, g)
		end
	end
	if #mods > 0 then
		local names = {}
		for _, id in mods do
			table.insert(names, Campaign.MODIFIER_BY_ID[id].name)
		end
		Crew.pushAll("Radio", { from = "Mandor Udin", text = "Malam terkutuk: " .. table.concat(names, ", ") .. ". Hati-hati." })
	end
	if opts.startWrath > 0 then
		Crew.pushAll("Radio", { from = "Mandor Udin", text = "Ada yang ikut dari barang yang kalian jual kemarin... Rumah sudah gelisah sejak awal." })
	end
	Run.push()
end

-- Malam Nol: Rumah Petak with Bu Kos and Mandor Udin on the radio.
function Run.startTutorial()
	local st = S()
	if st.phase ~= "Gudang" or st.started then
		return
	end
	st.tutorial = true
	st.phase = "Night"
	st.currentHouse = "Petak"
	st.currentGhosts = { "BuKos" }
	ctx.Night.start({ house = "Petak", seed = os.time(), ghosts = { "BuKos" }, tutorial = true, pusakaId = "KotakPerhiasan", fakeRate = 0 })
	ctx.Tutorial.start()
	Run.push()
end

function Run.onBanked(s: any?, n: number)
	local _ = s
	if n > 0 then
		ctx.Analytics.trip()
	end
end

function Run.recordDeath(s: any, ghostId: string, cause: string)
	local e = Profile.bookEntry(s.player, ghostId)
	e.caught += 1
	e.lastCause = cause
	s.caughtBy = ghostId
	ctx.Analytics.caught(s.player, ghostId, cause)
	Profile.get(s.player).stats.caught += 1
	Profile.bookUpdate(s.player, ghostId)
end

-------------------------------------------------------------------------------------------
-- Appraisal (Taksir)
-------------------------------------------------------------------------------------------
local function quizOptions(ghosts: { string }): { any }
	local opts = {}
	local seen = {}
	for _, id in ghosts do
		seen[id] = true
	end
	local all = {}
	for _, g in GhostData.list do
		table.insert(all, g.id)
	end
	all = Util.shuffle(all, Random.new())
	local list = table.clone(ghosts)
	for _, id in all do
		if #list >= 4 then
			break
		end
		if not seen[id] then
			table.insert(list, id)
			seen[id] = true
		end
	end
	list = Util.shuffle(list, Random.new())
	for _, id in list do
		table.insert(opts, { id = id, name = GhostData.byId[id].name })
	end
	return opts
end

function Run.afterNight(result: any)
	local st = S()
	if st.pelunasan and ctx.Final then
		for _, s in Crew.list() do
			s.status = "gudang"
			Crew.resetNight(s)
			Run.placeInGudang(s)
			Crew.pushSelf(s)
		end
		ctx.Final.result(result)
		return
	end
	st.phase = "Taksir"
	st.lastResult = result
	if not st.tutorial then
		local players = {}
		for _, s in Crew.list() do
			if s.status ~= "away" then
				table.insert(players, s.player)
			end
		end
		ctx.Analytics.nightEnd(players, st.contract)
	end
	-- 15.1: a one-tap "was that fair?" for everyone caught tonight
	for _, s in Crew.list() do
		if s.caughtBy then
			local def = GhostData.byId[s.caughtBy]
			s.surveyGhost = s.caughtBy
			Crew.push(s.player, "Survey", { ghost = s.caughtBy, name = def and def.name or s.caughtBy })
			s.caughtBy = nil
		end
	end
	if st.tutorial and ctx.Tutorial then
		ctx.Tutorial.fixBed(result.bed)
		ctx.Tutorial.finish()
	end
	local items = {}
	local rate = if result.allLost then Config.ALL_LOST_RATE else 1
	for _, rec in result.bed do
		local def = Items.byId[rec.id]
		local est = ctx.Loot.estimate(rec)
		local value = est
		if rec.verdict == "Palsu" then
			value = math.floor(est * Config.APPRAISE.fakeRate + 0.5)
		elseif rec.verdict == "Berpenghuni" then
			value = est * Config.APPRAISE.hauntedRate
		end
		value = math.floor(value * rate + 0.5)
		table.insert(items, {
			uid = rec.uid,
			id = rec.id,
			name = def.name,
			class = rec.class,
			cracks = rec.cracks,
			verdict = rec.verdict,
			value = value,
			choice = if rec.verdict == "Berpenghuni" then nil else "Jual",
			needsChoice = rec.verdict == "Berpenghuni",
		})
	end
	table.sort(items, function(a, b)
		return a.value < b.value
	end)
	local lostCount = 0
	for _, s in result.lost do
		lostCount += 1
		if st.mandor >= 10 then
			st.out = st.out or {}
			st.out[s.player.UserId] = true
			Crew.toast(s.player, "Tingkat Mandor 10: kamu keluar dari kontrak ini.", "bad")
		end
	end
	st.taksir = {
		items = items,
		lostCount = lostCount,
		lostCost = lostCount * Config.LOST_COST,
		allLost = result.allLost,
		quiz = quizOptions(result.ghosts),
		answers = {},
		done = {},
		ghosts = result.ghosts,
		house = result.house,
		startedAt = os.clock(),
	}
	for _, s in Crew.list() do
		s.status = "gudang"
		s.ready = false
		Crew.resetNight(s)
		Run.placeInGudang(s)
		Crew.pushSelf(s)
		local p = Profile.get(s.player)
		p.stats.nights += 1
	end
	Crew.pushAll("Mode", { mode = "Taksir" })
	Run.pushTaksir()
	Run.push()
end

function Run.pushTaksir()
	local t = S().taksir
	if not t then
		return
	end
	local done = {}
	for p, v in t.done do
		done[p.Name] = v
	end
	Crew.pushAll("Taksir", {
		items = t.items,
		lostCount = t.lostCount,
		lostCost = t.lostCost,
		allLost = t.allLost,
		quiz = t.quiz,
		done = done,
		total = Run.taksirTotal(),
		house = t.house,
	})
end

function Run.taksirTotal(): number
	local t = S().taksir
	local sum = 0
	for _, it in t.items do
		if it.choice == "Jual" then
			sum += it.value
		elseif it.choice == "Ruwat" then
			sum += math.floor(it.value * (1 - Config.APPRAISE.ruwatCost) + 0.5)
		end
	end
	return sum - t.lostCost
end

function Run.choose(s: any, uid: string, choice: string)
	local t = S().taksir
	if S().phase ~= "Taksir" or not t then
		return
	end
	if choice ~= "Jual" and choice ~= "Ruwat" and choice ~= "Simpan" then
		return
	end
	for _, it in t.items do
		if it.uid == uid and it.needsChoice then
			it.choice = choice
			it.chosenBy = s.player.DisplayName
		end
	end
	Run.pushTaksir()
end

function Run.quiz(s: any, ghostId: string)
	local t = S().taksir
	if S().phase ~= "Taksir" or not t or t.answers[s.player] then
		return
	end
	t.answers[s.player] = ghostId
	local right = table.find(t.ghosts, ghostId) ~= nil
	if right then
		local e = Profile.bookEntry(s.player, ghostId)
		e.identified += 1
		local grew = Profile.bookUpdate(s.player, ghostId)
		local _, up = Profile.addRep(s.player, Config.REP_IDENTIFY)
		s.repNight += Config.REP_IDENTIFY
		Crew.toast(s.player, "Benar! +" .. Config.REP_IDENTIFY .. " Reputasi" .. (if grew then " · Buku Penunggu bertambah" else ""), "good")
		if up then
			Crew.toast(s.player, "Level Reputasi naik!", "good")
		end
	else
		local names = {}
		for _, id in t.ghosts do
			table.insert(names, GhostData.byId[id].name)
		end
		Crew.toast(s.player, "Salah. Penunggunya: " .. table.concat(names, " & ") .. ".", "bad")
	end
	Crew.push(s.player, "QuizResult", { right = right, answer = t.ghosts })
end

function Run.taksirDone(s: any)
	local st = S()
	local t = st.taksir
	if st.phase ~= "Taksir" or not t then
		return
	end
	for _, it in t.items do
		if it.needsChoice and not it.choice then
			Crew.toast(s.player, "Masih ada barang Berpenghuni yang belum diputuskan.", "warn")
			return
		end
	end
	t.done[s.player] = true
	Run.pushTaksir()
	for _, other in Crew.list() do
		if not t.done[other.player] then
			return
		end
	end
	Run.finishTaksir()
end

function Run.finishTaksir()
	local st = S()
	local t = st.taksir
	if not t then
		return
	end
	local total = Run.taksirTotal()
	local banked = 0
	for _, it in t.items do
		banked += it.value
		if it.choice == "Jual" and it.verdict == "Berpenghuni" then
			st.ikutan += 1
		elseif it.choice == "Simpan" then
			table.insert(st.simpan, it.id)
		end
	end
	st.kas += total
	st.lostTotal += t.lostCount
	table.insert(st.history, { house = t.house, total = total, lost = t.lostCount })
	for _, s in Crew.list() do
		local gain = banked * Config.REP_PER_VALUE
		local _, up = Profile.addRep(s.player, gain)
		s.repNight += gain
		Profile.get(s.player).stats.banked += #t.items
		if up then
			Crew.toast(s.player, "Level Reputasi naik!", "good")
		end
	end
	st.taksir = nil
	if st.tutorial then
		-- Malam Nol does not count as a night of the contract
		st.tutorial = false
		st.started = false
		for _, s in Crew.list() do
			Profile.get(s.player).tutorialDone = true
		end
		Crew.pushAll("Radio", { from = "Mandor Udin", text = "Latihan selesai. Kontrak pertama dimulai malam ini. Kas latihan boleh kalian pakai belanja alat." })
		Run.saveAll()
		Run.enterGudang()
		return
	end
	if st.night >= Campaign.NIGHTS_PER_CONTRACT then
		Run.setor()
	else
		st.night += 1
		Run.saveAll()
		Run.enterGudang()
	end
end

-------------------------------------------------------------------------------------------
-- Deposit day, endings, endless
-------------------------------------------------------------------------------------------
function Run.setor()
	local st = S()
	st.phase = "Setor"
	local target = Run.target()
	local before = st.kas
	local ok = st.kas >= target
	if ok then
		st.kas -= target
	end
	Crew.pushAll("Mode", { mode = "Setor" })
	Crew.pushAll("Setor", { ok = ok, target = target, before = before, after = st.kas, contract = st.contract, name = Run.snapshot().contractName })
	for _, s in Crew.list() do
		local stats = Profile.get(s.player).stats
		stats.tries = stats.tries or {}
		local k = tostring(st.contract)
		stats.tries[k] = (stats.tries[k] or 0) + 1
		ctx.Analytics.contract(s.player, st.contract, ok, stats.tries[k])
	end
	if ok then
		st.out = {}
		for _, s in Crew.list() do
			Profile.addRep(s.player, Config.REP_CONTRACT)
			if st.contract == 1 then
				Profile.badge(s.player, "FirstContract")
			end
		end
		if st.endless then
			for _, s in Crew.list() do
				local p = Profile.get(s.player)
				p.endlessBest = math.max(p.endlessBest, st.contract - #Campaign.CONTRACTS)
			end
			ctx.Leaderboard.submit(st.contract - #Campaign.CONTRACTS)
		end
	end
	task.delay(7, function()
		if not ok then
			Run.ending("C")
			return
		end
		st.contract += 1
		st.night = 1
		if st.contract > #Campaign.CONTRACTS and not st.endless then
			-- the four contracts are paid: Malam Pelunasan
			Run.saveAll()
			Run.pelunasan()
			return
		end
		Run.saveAll()
		Run.enterGudang()
	end)
end

function Run.pelunasan()
	local st = S()
	if ctx.Houses.Gudang and ctx.GhostModules.Sentosa then
		st.phase = "Night"
		st.pelunasan = true
		ctx.Final.start()
	else
		-- the final night is not built in this place: the debt is settled at the table
		Run.ending(if #st.simpan >= Campaign.ENDING_B_ITEMS then "B" else "A")
	end
end

local ENDING_TEXT = {
	A = { title = "Mandor Baru", text = "Juragan Sentosa menyerahkan kunci gudang kepadamu. Di dinding, kalender menunjukkan nama-nama peminjam berikutnya." },
	B = { title = "Lelang Terakhir", text = "Barang-barang dibakar di tungku. Para pemilik rumah yang hilang terlihat pulang satu per satu, dan Juragan Sentosa menjadi barang lelang terakhir." },
	C = { title = "Barang No. 47", text = "Katalog lelang berikutnya menampilkan wajahmu sebagai \"patung antik\". Kru dipecat. Reputasi tetap tersimpan." },
}

function Run.ending(id: string)
	local st = S()
	st.phase = "Ending"
	st.ending = id
	for _, s in Crew.list() do
		local p = Profile.get(s.player)
		p.endings[id] = true
		Profile.badge(s.player, "Ending" .. id)
		if id ~= "C" then
			p.campaigns += 1
			p.mandorMax = math.max(p.mandorMax, math.min(10, st.mandor + 1))
		end
		p.checkpoint = nil
		Profile.save(s.player)
	end
	local level = 1
	for _, s in Crew.list() do
		level = math.max(level, Profile.level(Profile.get(s.player).rep))
	end
	local canEndless = false
	for _, s in Crew.list() do
		local p = Profile.get(s.player)
		if p.campaigns > 0 or Profile.level(p.rep) >= 8 or (Config.STUDIO and Config.TEST_UNLOCK_ALL) then
			canEndless = true
		end
	end
	Crew.pushAll("Mode", { mode = "Ending" })
	Crew.pushAll("Ending", {
		id = id,
		title = ENDING_TEXT[id].title,
		text = ENDING_TEXT[id].text,
		contract = st.contract,
		kas = st.kas,
		simpan = #st.simpan,
		canEndless = canEndless and id ~= "C",
		mandorNext = math.min(10, st.mandor + 1),
	})
end

-- After an ending: "new" campaign, "endless" (keep going), or "mandor" (new campaign one
-- tier harder).
function Run.restart(kind: string, mandor: number?)
	local st = S()
	if st.phase ~= "Ending" and st.phase ~= "Lobby" and st.started then
		return
	end
	if kind == "endless" then
		st.endless = true
		st.contract = #Campaign.CONTRACTS + 1
		st.night = 1
		Run.enterGudang()
		return
	end
	Run.state = {
		phase = "Gudang",
		contract = 1,
		night = 1,
		kas = 0,
		simpan = {},
		ikutan = 0,
		mandor = math.clamp(mandor or 0, 0, 10),
		endless = false,
		offer = {},
		votes = {},
		modifiers = {},
		lostTotal = 0,
		started = false,
		history = {},
	}
	for _, s in Crew.list() do
		s.tools = {}
	end
	Run.enterGudang()
end

-- A crew leaves the lobby in Studio (no teleport): the campaign starts in this server.
function Run.startCampaign(_members: { Player })
	Run.state.started = false
	Run.enterGudang()
end

function Run.saveAll()
	local st = S()
	for _, s in Crew.list() do
		local p = Profile.get(s.player)
		p.checkpoint = {
			contract = st.contract,
			night = st.night,
			kas = st.kas,
			simpan = table.clone(st.simpan),
			mandor = st.mandor,
			endless = st.endless,
			ikutan = st.ikutan,
		}
		Profile.save(s.player)
	end
end

-- A crew can continue the host's last checkpoint (taken at the start of a night).
function Run.continueFrom(player: Player): boolean
	local p = Profile.get(player)
	local cp = p.checkpoint
	local st = S()
	if not cp or st.started then
		return false
	end
	st.contract = cp.contract
	st.night = cp.night
	st.kas = cp.kas
	st.simpan = table.clone(cp.simpan or {})
	st.mandor = cp.mandor or 0
	st.endless = cp.endless == true
	st.ikutan = cp.ikutan or 0
	Run.enterGudang()
	Crew.toast(nil, "Melanjutkan Kontrak " .. st.contract .. ", malam " .. st.night .. ".", "info")
	return true
end

local nameCache: { [string]: string } = {}

function Run.query(player: Player, what: string): any
	if what == "book" then
		local p = Profile.get(player)
		local out = {}
		for _, g in GhostData.list do
			local e = p.book[g.id]
			table.insert(out, {
				id = g.id,
				name = g.name,
				stage = if Config.STUDIO and Config.TEST_UNLOCK_ALL then math.max(e and e.stage or 0, 0) else (e and e.stage or 0),
				signs = g.signs,
				rule = g.rule,
				counter = g.counter,
				story = g.story,
				hint = g.hint,
				caught = e and e.caught or 0,
				identified = e and e.identified or 0,
			})
		end
		return out
	elseif what == "profile" then
		local p = Profile.get(player)
		return {
			rep = p.rep,
			level = Profile.level(p.rep),
			next = Config.REP_LEVELS[Profile.level(p.rep) + 1],
			endings = p.endings,
			campaigns = p.campaigns,
			mandorMax = if Config.STUDIO and Config.TEST_UNLOCK_ALL then 10 else p.mandorMax,
			endlessBest = p.endlessBest,
			checkpoint = p.checkpoint,
			settings = p.settings,
			unlocks = Campaign.UNLOCKS,
			testUnlock = Config.STUDIO and Config.TEST_UNLOCK_ALL,
		}
	elseif what == "leaderboard" then
		local out = {}
		for _, e in ctx.Leaderboard.top(10) do
			local names = {}
			for _, id in string.split(e.key, "_") do
				if not nameCache[id] then
					local ok, name = pcall(function()
						return Players:GetNameFromUserIdAsync(tonumber(id) :: number)
					end)
					nameCache[id] = if ok then name else id
				end
				table.insert(names, nameCache[id])
			end
			table.insert(out, { rank = e.rank, crew = table.concat(names, ", "), value = e.value })
		end
		return out
	elseif what == "shop" then
		local level = Profile.level(Profile.get(player).rep)
		local out = {}
		for _, t in Tools.list do
			table.insert(out, {
				id = t.id,
				name = t.name,
				price = if t.id == "Jimat" and crewSize() == 1 then math.floor(t.price * 0.7 + 0.5) else t.price,
				desc = t.desc,
				weak = t.weak,
				uses = t.uses,
				icon = t.icon,
				locked = t.rep ~= nil and level < t.rep and not (Config.STUDIO and Config.TEST_UNLOCK_ALL),
				rep = t.rep,
			})
		end
		return out
	end
	return nil
end

local _ = Players
local _2 = V
return Run
