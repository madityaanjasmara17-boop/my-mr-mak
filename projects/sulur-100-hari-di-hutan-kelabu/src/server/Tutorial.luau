-- SULUR tutorial: six steps, in-world, no menus.
local Net = require(script.Parent.Net)
local PlayerData = require(script.Parent.PlayerData)
local State = require(script.Parent.State)

local Tutorial = {}

Tutorial.steps = {
	{ id = 1, text = "Buka Kotak Perlengkapan di base", hint = "Kotak kayu di kanan genset." },
	{ id = 2, text = "Perbaiki genset: 3 Bensin + 2 Kabel", hint = "Tekan E di genset, lalu pilih Perbaiki." },
	{ id = 3, text = "Tebang pohon sampai 6 Kayu", hint = "Pinus besar di timur base." },
	{ id = 4, text = "Tambang batu sampai 4 Batu", hint = "Bongkahan batu di utara base." },
	{ id = 5, text = "Rakit Kapak Batu di Meja Kerja", hint = "Meja kerja di barat genset." },
	{ id = 6, text = "Bertahan sampai fajar pertama", hint = "Bunuh semua musuh malam ini." },
}

function Tutorial.push(player)
	local p = PlayerData.get(player)
	local step = Tutorial.steps[p.tutorialStep]
	Net.push(player, "Tutorial", {
		step = p.tutorialStep,
		total = #Tutorial.steps,
		text = step and step.text or "Tutorial selesai",
		hint = step and step.hint or "",
		done = p.tutorialStep > #Tutorial.steps,
	})
end

function Tutorial.complete(player, stepId)
	local p = PlayerData.get(player)
	if p.tutorialStep ~= stepId then return end
	p.tutorialStep += 1
	PlayerData.push(player)
	Tutorial.push(player)
	if p.tutorialStep > #Tutorial.steps then
		State.data.tutorialDone = true
		Net.push(player, "Notify", { text = "TUTORIAL SELESAI. Base kalian aman untuk malam ini.", kind = "levelup" })
		PlayerData.addItem(player, "Diamond", 1, true)
		p.diamonds += 1
		PlayerData.push(player)
	else
		Net.push(player, "Notify", { text = "Tutorial: " .. Tutorial.steps[p.tutorialStep].text, kind = "objective" })
	end
end

return Tutorial
