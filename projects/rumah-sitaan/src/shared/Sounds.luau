-- Sound bank. Most ids are Pro Sound Effects / APM tracks that Roblox publishes for use in
-- any experience; `fallback` is a built-in sound used if an id fails to load.
-- `caption` is the subtitle (11.3: every important cue has a directional subtitle).

export type SoundDef = {
	id: string,
	volume: number?,
	looped: boolean?,
	speed: number?,
	caption: string?,
	fallback: string?,
	rolloff: number?,
}

local function asset(n: number): string
	return "rbxassetid://" .. n
end

local FOOT = "rbxasset://sounds/action_footsteps_plastic.mp3"
local PING = "rbxasset://sounds/electronicpingshort.wav"

local Sounds: { [string]: SoundDef } = {
	-- Ambience
	crickets = { id = asset(9112764573), volume = 0.4, looped = true },
	wind = { id = asset(9113286969), volume = 0.22, looped = true },
	drone = { id = asset(9112795571), volume = 0.35, looped = true },
	eerie = { id = asset(9112775612), volume = 0.3, looped = true },
	rain = { id = asset(9112857056), volume = 0.6, looped = true },
	thunder = { id = asset(127971380132284), volume = 0.8, caption = "[petir menyambar]", fallback = asset(9112777364) },
	heartbeat = { id = asset(9043365842), volume = 0.5, looped = true },
	clockTick = { id = asset(4940109913), volume = 0.25, looped = true, rolloff = 26, fallback = asset(9125594711) },
	wallBreath = { id = asset(9113586144), volume = 0.6, looped = true, speed = 0.5, caption = "[napas berat di dinding]" },
	warehouse = { id = asset(9112784381), volume = 0.08, looped = true },
	engineIdle = { id = asset(9125350177), volume = 0.35, looped = true, rolloff = 60 },
	tvStatic = { id = asset(9112851664), volume = 0.4, looped = true, rolloff = 30, caption = "[TV berdesis]" },

	-- Player
	step = { id = FOOT, volume = 0.3, rolloff = 24 },
	cough = { id = asset(9116461348), volume = 1, rolloff = 60, caption = "[batuk keras]" },
	gasp = { id = asset(9113586280), volume = 0.7, rolloff = 20, caption = "[tarikan napas]" },
	breathe = { id = asset(9113586280), volume = 0.35, speed = 0.8, rolloff = 14 },
	pickup = { id = asset(9113849445), volume = 0.4, rolloff = 20 },
	bagIn = { id = asset(9125723704), volume = 0.4, rolloff = 16 },
	bank = { id = asset(9116779986), volume = 0.6, rolloff = 30, caption = "[barang masuk bak]" },
	thud = { id = asset(9126267420), volume = 0.7, rolloff = 50, caption = "[barang jatuh]" },
	shatter = { id = asset(9117860419), volume = 0.9, rolloff = 60, caption = "[keramik retak]" },
	breakAll = { id = asset(9117859012), volume = 1, rolloff = 70, caption = "[barang pecah berantakan]" },
	drag = { id = asset(9120879233), volume = 0.5, speed = 0.8, rolloff = 40, fallback = FOOT },
	trolley = { id = asset(9112892531), volume = 0.4, looped = true, rolloff = 40 },
	flashOn = { id = asset(9120484192), volume = 0.4, rolloff = 10 },
	horn = { id = asset(139406690582387), volume = 0.7, rolloff = 160, caption = "[klakson pick-up]", fallback = PING },
	hornDouble = { id = asset(139406690582387), volume = 0.7, speed = 1.2, rolloff = 160, caption = "[klakson pendek 2×]", fallback = PING },
	engineStart = { id = asset(9125350177), volume = 0.7, rolloff = 80, caption = "[mesin pick-up menyala]" },
	carDoor = { id = asset(9114661790), volume = 0.6, rolloff = 30 },
	keysIgnition = { id = asset(9116176803), volume = 0.6, rolloff = 20 },

	-- Doors and house
	doorSoft = { id = asset(9120839581), volume = 0.35, rolloff = 22 },
	doorFast = { id = asset(9120839870), volume = 0.8, rolloff = 50, caption = "[pintu dibuka cepat]" },
	doorSlam = { id = asset(9126239755), volume = 0.9, rolloff = 60, caption = "[pintu terbanting]" },
	doorLocked = { id = asset(9120839848), volume = 0.5, rolloff = 24, caption = "[pintu terkunci]" },
	creak = { id = asset(9126282474), volume = 0.7, rolloff = 40, caption = "[derit kayu]" },
	fuse = { id = asset(9120484192), volume = 0.9, rolloff = 60, caption = "[sekering menyala — lampu hidup]" },
	lampBuzz = { id = asset(9119997638), volume = 0.25, speed = 0.5, looped = true, rolloff = 24 },
	clockStop = { id = "", caption = "[jam dinding berhenti berdetak]" },
	cricketsStop = { id = "", caption = "[jangkrik berhenti]" },
	gong = { id = asset(9113584316), volume = 1, speed = 0.32, caption = "[gong rendah bergema]" },
	azan = { id = asset(9112795571), volume = 0.6, speed = 1.4, looped = true, rolloff = 120, caption = "[angin dingin dan azan subuh samar]" },
	photoTurn = { id = asset(9120839010), volume = 0.6, rolloff = 30, caption = "[bingkai foto berbalik]" },
	wardrobe = { id = asset(9120839010), volume = 0.4, rolloff = 18 },
	curtain = { id = asset(9113818119), volume = 0.4, rolloff = 18 },

	-- Ghosts
	knock3 = { id = asset(9120918417), volume = 0.9, rolloff = 60, caption = "[ketukan 3×]" },
	bayarKos = { id = asset(9125469893), volume = 0.8, speed = 1.25, rolloff = 60, caption = "\"Bayar kos!\"" },
	bayarKosScream = { id = asset(9125469893), volume = 1, speed = 1.5, rolloff = 80, caption = "\"BAYAR KOS!!\"" },
	keysJingle = { id = asset(9113849375), volume = 0.55, looped = true, rolloff = 34, caption = "[gemerincing kunci]" },
	sewing = { id = asset(9126030100), volume = 0.7, looped = true, speed = 1.6, rolloff = 90, caption = "[mesin jahit berderak]" },
	sewingStop = { id = "", caption = "[mesin jahit berhenti]" },
	scratch = { id = asset(9120832273), volume = 0.6, rolloff = 40, caption = "[garukan di atas kepala]" },
	childGiggle = { id = asset(9113784466), volume = 0.6, speed = 1.15, rolloff = 40, caption = "[tawa kecil]" },
	whisperName = { id = asset(9125440130), volume = 0.7, rolloff = 30, caption = "[bisikan memanggil namamu]" },
	mirrorFog = { id = asset(9125440141), volume = 0.35, looped = true, rolloff = 22, caption = "[cermin berembun]" },
	cold = { id = asset(9113286969), volume = 0.5, speed = 0.6, rolloff = 30, caption = "[udara mendadak dingin]" },
	snore = { id = asset(9113586144), volume = 0.6, speed = 0.45, looped = true, rolloff = 40, caption = "[dengkur berat]" },
	growl = { id = asset(9125469893), volume = 0.8, speed = 0.6, rolloff = 60, caption = "[geraman berat]" },
	doorBash = { id = asset(9126241187), volume = 1, rolloff = 80, caption = "[pintu didobrak]" },
	giggle = { id = asset(9114398138), volume = 0.6, speed = 1.3, rolloff = 30, caption = "[cekikikan]" },
	fakeVoice = { id = asset(9125440130), volume = 0.7, speed = 1.1, rolloff = 40, caption = "\"Sini, ada lemari bagus!\"" },
	stinger = { id = asset(9047014318), volume = 0.9 },
	stingerSoft = { id = asset(9047014546), volume = 0.4 },
	chaseSting = { id = asset(9047014546), volume = 0.8, speed = 0.7, caption = "[!! kamu terlihat]" },
	ketuk = { id = asset(9120918417), volume = 0.8, speed = 1.3, rolloff = 40, caption = "[ketukan arwah]" },

	-- Tools
	salt = { id = asset(9125723704), volume = 0.5, speed = 0.6, rolloff = 18 },
	bell = { id = asset(9113584164), volume = 1, rolloff = 80, caption = "[lonceng kuningan berdentang]" },
	flash = { id = asset(9120484192), volume = 1, speed = 1.6, rolloff = 30, caption = "[blitz kamera]" },
	radio = { id = asset(9112851664), volume = 0.3, rolloff = 10 },
	charm = { id = asset(9125557365), volume = 0.8, caption = "[jimat hangus — kamu lolos]" },

	-- UI and warehouse
	ui = { id = "rbxasset://sounds/clickfast.wav", volume = 0.4 },
	uiOpen = { id = PING, volume = 0.25 },
	coins = { id = asset(9113849492), volume = 0.5 },
	stamp = { id = asset(9126267420), volume = 0.5, speed = 1.4 },
	appraiseBad = { id = asset(9047014546), volume = 0.3, speed = 1.3 },
	hauntedReveal = { id = asset(9125440130), volume = 0.6 },
}

return Sounds
