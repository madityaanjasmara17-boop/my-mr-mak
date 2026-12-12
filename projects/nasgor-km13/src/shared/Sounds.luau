-- Sound bank. Most ids are Pro Sound Effects / APM tracks published by Roblox for use
-- in any experience; `fallback` is a built-in Roblox sound used if an id fails to load.
-- `caption` is the subtitle shown for the cue (accessibility: every cue has one).

export type SoundDef = {
	id: string,
	volume: number?,
	looped: boolean?,
	speed: number?,
	caption: string?,
	fallback: string?,
	rolloff: number?,
	start: number?,
	length: number?,
}

local function asset(n: number): string
	return "rbxassetid://" .. n
end

local FOOT = "rbxasset://sounds/action_footsteps_plastic.mp3"

local Sounds: { [string]: SoundDef } = {
	-- Ambience
	crickets = { id = asset(9112764573), volume = 0.45, looped = true },
	wind = { id = asset(9113286969), volume = 0.25, looped = true },
	leaves = { id = asset(9116258071), volume = 0.35, looped = true, caption = "[daun beringin berdesir]" },
	drone = { id = asset(9112795571), volume = 0.4, looped = true },
	eerie = { id = asset(9112775612), volume = 0.35, looped = true },
	rain = { id = asset(9112857056), volume = 0.7, looped = true, caption = "[hujan deras di atas terpal]" },
	radioMusic = { id = asset(1840694476), volume = 0.12, looped = true },
	radioStatic = { id = asset(9112851664), volume = 0.25, looped = true, caption = "[radio berdesis]" },
	radioNews = { id = asset(9125774208), volume = 0.35, looped = true },
	traffic = { id = asset(9112784381), volume = 0.08, looped = true },
	engineHum = { id = asset(9112754989), volume = 0.35, looped = true, speed = 0.7, caption = "[dengung mesin bus]" },
	crowd = { id = asset(9112875348), volume = 0.4, looped = true },
	birds = { id = asset(9116968904), volume = 0.4, looped = true, caption = "[burung pagi berkicau]" },
	heartbeat = { id = asset(9043365842), volume = 0.5, looped = true },
	whisperLoop = { id = asset(9125440141), volume = 0.35, looped = true, caption = "[bisikan]" },

	-- Stall
	sizzle = { id = asset(9114542867), volume = 0.55, looped = true, caption = "[sreng... cesss]" },
	tek = { id = asset(9125594711), volume = 0.6, caption = "[tek]" },
	tekTek = { id = asset(9125594711), volume = 0.7, caption = "[tek-tek-tek]" },
	metal = { id = asset(9116653976), volume = 0.4 },
	plate = { id = asset(9116779986), volume = 0.5, caption = "[piring diletakkan]" },
	coins = { id = asset(9113849492), volume = 0.5, caption = "[gemerincing koin]" },
	tarp = { id = asset(9113818119), volume = 0.7, caption = "[terpal diturunkan]" },
	tarpUp = { id = asset(9113837941), volume = 0.6, caption = "[terpal dinaikkan]" },
	switch = { id = asset(9120484192), volume = 0.6, caption = "[tik — lampu mati]" },
	gasHiss = { id = asset(9116496050), volume = 0.5, caption = "[desis gas]" },
	paper = { id = asset(9125723704), volume = 0.7, caption = "[kertas dibuka]" },
	lampBuzz = { id = asset(9119997638), volume = 0.3, speed = 0.5, caption = "[dengung listrik]" },

	-- Cues the player learns
	meow = { id = asset(136138461897866), volume = 0.8, caption = "[kucing mengeong — aman]", fallback = "rbxasset://sounds/electronicpingshort.wav" },
	cricketsStop = { id = "", caption = "[jangkrik berhenti]" },
	cricketsBack = { id = "", caption = "[jangkrik kembali berbunyi]" },
	step = { id = FOOT, volume = 0.35, speed = 0.9, rolloff = 28 },
	stepHeavy = { id = asset(9114166413), volume = 0.9, speed = 0.7, rolloff = 60, fallback = FOOT },
	stepSmall = { id = FOOT, volume = 0.3, speed = 1.6, rolloff = 22 },
	drag = { id = asset(9120879233), volume = 0.5, speed = 0.8, rolloff = 30, fallback = FOOT },
	hop = { id = asset(9113480915), volume = 0.8, speed = 0.9, rolloff = 40, caption = "[duk... duk...]" },
	drip = { id = asset(9126190654), volume = 0.6, looped = true, rolloff = 24, caption = "[tetes air]" },
	rumble = { id = asset(9112777364), volume = 0.6, looped = true, rolloff = 50, caption = "[tanah bergetar pelan]" },

	-- Voices and creatures
	giggle = { id = asset(9114398138), volume = 0.6, speed = 0.75, caption = "[hihihi...]" },
	laughEar = { id = asset(9114398138), volume = 0.9, speed = 0.7, caption = "[tawa di telinga kiri]" },
	childGiggle = { id = asset(9113784466), volume = 0.5, speed = 1.15, caption = "[cekikikan kecil]" },
	growl = { id = asset(9125469893), volume = 0.7, speed = 0.6, caption = "[suara berat bergema]" },
	breath = { id = asset(9113586280), volume = 0.8, speed = 0.8, caption = "[napas di belakangmu]" },
	breathHeavy = { id = asset(9113586144), volume = 0.9, speed = 0.55, caption = "[napas berat]" },
	whisper = { id = asset(9125440130), volume = 0.6, caption = "[bisikan dari gelap]" },

	-- World events
	knock = { id = asset(9120918417), volume = 0.8, caption = "[tok... tok... tok]" },
	thudTarp = { id = asset(9126267420), volume = 0.9, caption = "[sesuatu menghantam terpal]" },
	roofCrash = { id = asset(9120957463), volume = 0.8, caption = "[sesuatu jatuh di atas terpal]" },
	creak = { id = asset(9126282474), volume = 0.8, caption = "[derit kayu]" },
	creakShort = { id = asset(9120839010), volume = 0.7, caption = "[kayu berderit]" },
	woodCrack = { id = asset(9126239755), volume = 0.9, caption = "[kayu terbelah]" },
	horn = { id = asset(139406690582387), volume = 0.2, speed = 1.1, caption = "[klakson pelan]", fallback = "rbxasset://sounds/electronicpingshort.wav" },
	busDoor = { id = asset(9114661790), volume = 0.7, caption = "[pintu bus menutup]" },
	airBrake = { id = asset(9113052763), volume = 0.5, caption = "[rem angin bus]" },
	trolley = { id = asset(9112892531), volume = 0.5, rolloff = 40, caption = "[troli rumah sakit berderit]" },
	phoneRing = { id = asset(9117305259), volume = 0.7, looped = true, caption = "[ponsel berdering]" },
	phoneBuzz = { id = asset(9119591638), volume = 0.4, caption = "[ponsel bergetar]" },
	owl = { id = asset(9117182187), volume = 0.25, caption = "[burung hantu]" },
	rooster = { id = asset(118653062220935), volume = 0.6, caption = "[ayam berkokok — subuh]", fallback = asset(9114370190) },
	chimes = { id = asset(9120750072), volume = 0.5, caption = "[lonceng angin]" },
	stinger = { id = asset(9047014318), volume = 0.8, caption = "[!!!]" },
	stingerSoft = { id = asset(9047014546), volume = 0.35, caption = "[dengung tajam]" },
	ui = { id = "rbxasset://sounds/clickfast.wav", volume = 0.4 },
	uiOpen = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.25 },
}

return Sounds
