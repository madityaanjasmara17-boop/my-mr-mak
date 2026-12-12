-- The ten tutorial steps. New players only; each step passes when the thing is
-- actually done, and a step left alone for 90 seconds moves on by itself.
local Tutorial = {}

Tutorial.Steps = {
	{ step = 1, text = "Jalan ke rak mie yang menyala.", event = "nearShelf", auto = 90 },
	{ step = 2, text = "Beli rak pertama. Gratis.", event = "shelfBought", auto = 90 },
	{ step = 3, text = "Isi stok supaya bisa dijual.", event = "stocked", auto = 90 },
	{ step = 4, text = "Pelanggan bayar di kasir. Scan barangnya.", event = "sale", auto = 90 },
	{ step = 5, text = "Uang masuk. Buka menu Bangun.", event = "buildMenu", auto = 90 },
	{ step = 6, text = "Pasang Kipas Freezer di pad hijau.", event = "towerBuilt", auto = 120 },
	{ step = 7, text = "Malam datang. Pencuri lewat sini.", event = "waveCleared", auto = 240 },
	{ step = 8, text = "Rating toko turun kalau mereka sampai ke brankas. Habis: toko tutup.", event = "shown", auto = 5 },
	{ step = 9, text = "Naikkan rak jadi level 2.", event = "shelfLevel2", auto = 120 },
	{ step = 10, text = "Bertahan 20 gelombang. Bos tiap 5. Selesai: toko naik tingkat.", event = "shown", auto = 6 },
}

function Tutorial.stepData(step)
	return Tutorial.Steps[math.clamp(step or 1, 1, #Tutorial.Steps)]
end

function Tutorial.start(plot)
	plot.tutorialDone = false
	plot.tutorialStep = 1
	plot.tutorialPaused = true
	plot.tutorialAt = os.clock()
	plot.wave = math.max(1, plot.wave or 1)
	plot.phase = "day"
	plot.phaseEnds = os.clock() + 30
end

function Tutorial.finish(plot)
	plot.tutorialDone = true
	plot.tutorialStep = 0
	plot.tutorialPaused = false
	if plot.phase == "day" then plot.phaseEnds = os.clock() + 30 end
end

function Tutorial.advance(plot, announce)
	if plot.tutorialDone then return end
	plot.tutorialStep += 1
	plot.tutorialAt = os.clock()
	if plot.tutorialStep >= 7 then
		-- From the first wave on, the day timer runs like a normal night.
		plot.tutorialPaused = false
		if plot.phase == "day" then plot.phaseEnds = os.clock() + 20 end
	end
	if plot.tutorialStep > #Tutorial.Steps then
		Tutorial.finish(plot)
		return
	end
	if announce then announce(plot.tutorialStep) end
end

function Tutorial.notify(plot, event, data, announce)
	if plot.tutorialDone then return end
	local current = Tutorial.stepData(plot.tutorialStep)
	if not current then return end
	if current.event ~= event then return end
	if event == "towerBuilt" and data and data.towerId ~= "fan" then return end
	if event == "shelfBought" and data and data.shelfId ~= "noodle" then return end
	Tutorial.advance(plot, announce)
end

local SATISFIED = {
	[2] = function(plot)
		return plot:shelfCount() > 0
	end,
	[3] = function(plot)
		for _, shelf in pairs(plot.shelves) do
			if shelf.stock > 0 then return true end
		end
		return false
	end,
	[4] = function(plot)
		return plot.lastSale ~= nil
	end,
	[6] = function(plot)
		return plot:towerCount() > 0
	end,
	[7] = function(plot)
		return (plot.wave or 1) > 1 or plot.wonNight == true
	end,
	[9] = function(plot)
		for _, shelf in pairs(plot.shelves) do
			if shelf.level >= 2 then return true end
		end
		return false
	end,
}

function Tutorial.update(plot, dt, announce)
	if plot.tutorialDone then return end
	for _ = 1, 3 do
		local current = Tutorial.stepData(plot.tutorialStep)
		if not current then return end
		local check = SATISFIED[plot.tutorialStep]
		if check and check(plot) then
			Tutorial.advance(plot, announce)
		else
			if os.clock() - (plot.tutorialAt or 0) >= (current.auto or 90) then
				Tutorial.advance(plot, announce)
			end
			return
		end
	end
end

return Tutorial
