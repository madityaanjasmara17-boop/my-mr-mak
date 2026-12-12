-- SULUR mission chain: vaults, fragments, bosses, helipad, endings.
local Shared = game:GetService("ReplicatedStorage").SulurShared
local Config = require(Shared.GameConfig)
local Data = require(Shared.GameData)
local Net = require(script.Parent.Net)
local State = require(script.Parent.State)
local PlayerData = require(script.Parent.PlayerData)

local Mission = {}

Mission.data = {
	vaults = {},        -- zoneId -> true
	bosses = {},        -- bossId -> true
	fragments = 0,
	helipadOpen = false,
	beacon = false,
	signalWaves = 0,
	ending = nil,
}

local STEPS = {
	{ title = "Nyalakan Genset", text = "Kumpulkan bahan dan nyalakan genset Lv1 sebelum malam pertama." },
	{ title = "Brankas Zona 1", text = "Buka Brankas Kamp Penebang, ambil Inti Daya dan Kapasitor Radio." },
	{ title = "Buka Zona 2-4", text = "Naikkan genset ke Lv5 dan buka brankas zona 2, 3, dan 4." },
	{ title = "Fragmen Helipad", text = "Buka brankas zona 5 dan 6, kumpulkan 3 Fragmen Peta Helipad." },
	{ title = "Zona 7 dan Lv8", text = "Buka brankas zona 7, naikkan genset ke Lv8, buka Helipad." },
	{ title = "Komandan Karantina", text = "Kalahkan Bos 1 di Pos Karantina untuk Kode Evakuasi." },
	{ title = "Mercusuar Sinyal", text = "Bangun Mercusuar di Helipad dan bertahan dari 3 Serbuan Sinyal." },
	{ title = "Hari 100", text = "Bertahan di Malam Terakhir lalu pilih ending di terminal." },
}

function Mission.stepIndex()
	local level = State.data.genset.level
	local vaults = Mission.data.vaults
	if not vaults[1] then return 1 end
	if level < 5 or not (vaults[2] and vaults[3] and vaults[4]) then return 2 end
	if Mission.data.fragments < 3 or not (vaults[5] and vaults[6]) then return 3 end
	if not vaults[7] or level < 8 then return 4 end
	if not Mission.data.bosses[1] then return 5 end
	if not Mission.data.beacon then return 6 end
	return 7
end

function Mission.push(player)
	local idx = Mission.stepIndex()
	local step = STEPS[idx] or STEPS[#STEPS]
	local payload = {
		index = idx,
		title = step.title,
		text = step.text,
		step = step,
		steps = STEPS,
		progress = {
			vaults = Mission.data.vaults,
			bosses = Mission.data.bosses,
			fragments = Mission.data.fragments,
			helipadOpen = Mission.data.helipadOpen,
			beacon = Mission.data.beacon,
			ending = Mission.data.ending,
		},
	}
	if player then
		Net.push(player, "Mission", payload)
	else
		Net.pushAll("Mission", payload)
	end
end

local VAULT_REWARDS = {
	[1] = { PowerCore = 1, RadioCapacitor = 1, Iron = 8, Cable = 6, AmmoPistol = 24 },
	[2] = { PowerCore = 1, Iron = 12, Fuel = 6, AmmoShotgun = 12, Cloth = 6 },
	[3] = { PowerCore = 1, Iron = 14, Electronic = 6, Herb = 4, Ammo556 = 20 },
	[4] = { PowerCore = 1, HeliFragment = 1, Electronic = 8, Ammo762 = 20, Bandage = 4 },
	[5] = { PowerCore = 1, HeliFragment = 1, VineCrystal = 5, Iron = 20, AmmoHeavy = 8 },
	[6] = { PowerCore = 1, HeliFragment = 1, VineCrystal = 4, Electronic = 10, MoonBlood = 1 },
	[7] = { PowerCore = 1, Electronic = 14, VineCrystal = 3, AmmoHeavy = 10, Fuel = 10 },
}

function Mission.openVault(player, zoneId)
	if Mission.data.vaults[zoneId] then
		Net.push(player, "Notify", { text = "Brankas zona ini sudah dibuka.", kind = "info" })
		return false
	end
	Mission.data.vaults[zoneId] = true
	local rewards = VAULT_REWARDS[zoneId] or {}
	local parts = {}
	for itemId, count in pairs(rewards) do
		PlayerData.addItem(player, itemId, count, true)
		if itemId == "HeliFragment" then
			Mission.data.fragments += 1
		end
		table.insert(parts, (Data.Items[itemId] and Data.Items[itemId].name or itemId) .. " x" .. count)
	end
	if Mission.data.fragments >= 3 and not Mission.data.helipadOpen then
		Mission.data.helipadOpen = true
		Net.pushAll("Notify", { text = "LOKASI HELIPAD TERUNGKAP di tepi peta timur laut.", kind = "levelup" })
	end
	PlayerData.push(player)
	Net.push(player, "Notify", { text = "Brankas Zona " .. zoneId .. ": " .. table.concat(parts, ", "), kind = "loot" })
	Mission.push()
	return true
end

function Mission.bossKilled(bossId)
	if Mission.data.bosses[bossId] then return end
	Mission.data.bosses[bossId] = true
	if bossId == 1 then
		Net.pushAll("Notify", { text = "KODE EVAKUASI didapat dari Komandan Karantina.", kind = "levelup" })
	elseif bossId == 2 then
		Net.pushAll("Notify", { text = "KODE PEMBATALAN PROTOKOL API didapat.", kind = "levelup" })
	end
	Mission.push()
end

function Mission.setBeacon(player)
	if not Mission.data.helipadOpen then
		Net.push(player, "Notify", { text = "Helipad belum ditemukan.", kind = "warn" })
		return false
	end
	if Mission.data.beacon then
		Net.push(player, "Notify", { text = "Mercusuar sudah menyala.", kind = "info" })
		return false
	end
	if State.data.genset.level < 8 then
		Net.push(player, "Notify", { text = "Butuh genset Lv8 untuk Mercusuar.", kind = "warn" })
		return false
	end
	if PlayerData.count(player, "Iron") < 40 or PlayerData.count(player, "Electronic") < 20 then
		Net.push(player, "Notify", { text = "Mercusuar butuh 40 Besi dan 20 Elektronik.", kind = "warn" })
		return false
	end
	PlayerData.removeItem(player, "Iron", 40)
	PlayerData.removeItem(player, "Electronic", 20)
	Mission.data.beacon = true
	Mission.data.signalWaves = 0
	Net.pushAll("Notify", { text = "MERCUSUAR SINYAL AKTIF. Bertahan dari 3 Serbuan Sinyal.", kind = "levelup" })
	Mission.push()
	return true
end

function Mission.canEnd()
	if State.data.day < 100 then return false, "Hari belum 100." end
	if Mission.data.ending then return false, "Ending sudah dipilih." end
	return true
end

function Mission.chooseEnding(player, choice)
	local ok, why = Mission.canEnd()
	if not ok then
		Net.push(player, "Notify", { text = why, kind = "warn" })
		return false
	end
	if choice == "A" then
		if not Mission.data.beacon then
			Net.push(player, "Notify", { text = "Butuh Mercusuar aktif untuk evakuasi.", kind = "warn" })
			return false
		end
		if not Mission.data.bosses[1] then
			Net.push(player, "Notify", { text = "Butuh Kode Evakuasi dari Bos 1.", kind = "warn" })
			return false
		end
		Mission.data.ending = "A"
		State.data.ending = "A"
		Net.pushAll("Ending", { ending = "A", text = "EVakuasi. Helikopter mendarat saat fajar. Hutan terbakar di belakang kalian." })
		Net.pushAll("Radio", { text = Config.Radio.EndingA })
	elseif choice == "B" then
		if not Mission.data.bosses[2] then
			Net.push(player, "Notify", { text = "Butuh Kode Pembatalan dari Bos 2 (Induk Sulur).", kind = "warn" })
			return false
		end
		Mission.data.ending = "B"
		State.data.ending = "B"
		Net.pushAll("Ending", { ending = "B", text = "MENETAP. Api dibatalkan. Hutan menjadi rumah. Mode Penjaga terbuka." })
		Net.pushAll("Radio", { text = Config.Radio.EndingB })
	elseif choice == "C" then
		Mission.data.ending = "C"
		State.data.ending = "C"
		Net.pushAll("Ending", { ending = "C", text = "SIMBIOSIS. Serum Dr. Halim mengalir. Kroco tidak lagi menyerang di siang hari, tetapi evakuasi tertutup selamanya." })
	end
	Mission.push()
	return true
end

return Mission
