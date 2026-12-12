--!strict
-- Canonical Roblox Open Cloud Asset & Place ID Registry
-- Game: Pos Jaga: Terowongan Inunaki (Inunaki Tunnel: 7-Day Watch)
-- Experience UniverseId: 10782067917 (Owner: users/8242146670)
-- Every Audio and Image/Decal asset has Experience Use permission granted to Universe 10782067917.
-- NOTE: Every entry in `Images` is the resolved renderable Image asset ID (NOT Decal ID),
-- usable directly on ImageLabel.Image, ImageButton.Image, Decal.Texture, and Texture.Texture.

local AssetIds = {
	UniverseId = 10782067917,
	LobbyPlaceId = 98727808635834, -- P1 · Pos Induk Proyek Inunaki (Start Place · LOBBY)
	PlayPlaceId = 78528422610752,  -- P2 · Kompleks Terowongan Lama Inunaki (Sub-Place · PLAY ReservedServer)
	CreatorId = 8242146670,

	Audio = {
		-- BGM (2)
		bgm_place1_lobby = "rbxassetid://77491320130118",
		bgm_place2_tunnel_horror = "rbxassetid://115217136143586",

		-- NPC / Entity / Boss Voices en-US + Subtitle ID (4)
		voice_kakek_genji_warning = "rbxassetid://133712330153685",
		voice_mandor_kenji_briefing = "rbxassetid://80882439218445",
		voice_sesepuh_inunaki_boss = "rbxassetid://126947222460985",
		voice_sos_phone_whisper = "rbxassetid://81726061139935",

		-- SFX (10)
		sfx_ending_chime = "rbxassetid://91572198861747",
		sfx_flashlight_toggle = "rbxassetid://97385195265683",
		sfx_hint_ping = "rbxassetid://72393938588317",
		sfx_jumpscare_sting = "rbxassetid://88547422954496",
		sfx_lore_pickup = "rbxassetid://72432818879635",
		sfx_queue_ready = "rbxassetid://110913955727126",
		sfx_sos_phone_ring = "rbxassetid://134079364472602",
		sfx_teleport_whoosh = "rbxassetid://118546079341186",
		sfx_ui_click = "rbxassetid://98625035042170",
		sfx_walkie_static = "rbxassetid://111282137315737",
	},

	-- Resolved renderable Image asset IDs (safe for ImageLabel.Image & Decal.Texture)
	Images = {
		TeleportLoadingScreen = "rbxassetid://95652974392002", -- p1_12_ui_teleport_loading.jpg
		ThumbnailKeyArt = "rbxassetid://130102958498431",      -- p1_01_thumbnail_key_art.jpg
		MegaMasterMap = "rbxassetid://75397111936298",         -- p2_00_mega_master_map_resmi.jpg
		LobbyMasterMap = "rbxassetid://74306619081147",        -- p1_02_master_map_lobby_resmi.jpg
		ProjectBriefBoard = "rbxassetid://71968066132068",     -- p1_04_zona_z1_kedatangan.jpg
		EndingArchiveBoard = "rbxassetid://95243309676237",    -- p1_08_zona_z5_arsip_ending.jpg
		WarningTunnelEntrance = "rbxassetid://113487489657250",-- R05_mulut_terowongan.jpg
		Archive1988Evidence = "rbxassetid://86804964358073",   -- R11_ruang_arsip_1988.jpg
		EndingNormalBackdrop = "rbxassetid://117576971901905", -- R13_dinding_segel_lama.jpg
		EndingTrueBackdrop = "rbxassetid://89590284537403",    -- R19_sumur_lapangan_ritual.jpg
		EndingBadBackdrop = "rbxassetid://116891581815706",    -- R17_gerbang_desa_inunaki.jpg
		EndingSecretBackdrop = "rbxassetid://122623541954662", -- R20_jalur_keluar_tebing.jpg
		PropsLoreSheet = "rbxassetid://77689808971964",        -- p2_props_equipment_lore.jpg
	},

	-- Parent Decal asset IDs (for Creator Hub reference; prefer `Images` for rendering)
	Decals = {
		TeleportLoadingScreen = "rbxassetid://99941360008606",
		ThumbnailKeyArt = "rbxassetid://139088035176496",
		MegaMasterMap = "rbxassetid://77659056063267",
		LobbyMasterMap = "rbxassetid://109830838381483",
		ProjectBriefBoard = "rbxassetid://109569717430932",
		EndingArchiveBoard = "rbxassetid://130320870269824",
		WarningTunnelEntrance = "rbxassetid://78137701197918",
		Archive1988Evidence = "rbxassetid://128101631642047",
		EndingNormalBackdrop = "rbxassetid://94082568183098",
		EndingTrueBackdrop = "rbxassetid://85634972822159",
		EndingBadBackdrop = "rbxassetid://129864473877633",
		EndingSecretBackdrop = "rbxassetid://75767957183822",
		PropsLoreSheet = "rbxassetid://132636906500340",
	},
}

return AssetIds
