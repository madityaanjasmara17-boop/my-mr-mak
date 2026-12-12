-- Lobby texts. Indonesian is the source; English is shown when the Roblox locale is not
-- Indonesian (the game's "Otomatis" setting does the same). Server notices arrive as a
-- format string plus arguments and are translated here before formatting.

local LocalizationService = game:GetService("LocalizationService")

local Lang = {}

local EN: { [string]: string } = {
	-- notices from the server
	["Kamu host Party %d. Berangkat otomatis dalam %d detik."] = "You are the host of Party %d. It leaves on its own in %d seconds.",
	["Party penuh! Berangkat dalam %d detik."] = "Party full! Leaving in %d seconds.",
	["%s bergabung ke party."] = "%s joined the party.",
	["%s membuat party di tenda ini."] = "%s made a party in this tent.",
	["Party ini sedang berangkat."] = "This party is leaving.",
	["Kamu dikeluarkan dari party ini oleh host."] = "The host removed you from this party.",
	["Party %d penuh (%d/%d)."] = "Party %d is full (%d/%d).",
	["Party ini khusus teman %s."] = "This party is for %s's friends only.",
	["%s keluar. %s sekarang host."] = "%s left. %s is the host now.",
	["%s dikeluarkan dari party."] = "%s was removed from the party.",
	["%s keluar dari party."] = "%s left the party.",
	["Berangkat ke KM 13..."] = "Heading to KM 13...",
	["Studio tidak bisa teleport. Party %d siap: %d pemain ke place %d."] = "Studio can't teleport. Party %d is ready: %d players to place %d.",
	["Gagal berangkat. Dicoba lagi dalam %d detik."] = "Couldn't leave. Trying again in %d seconds.",
	["Keluarkan pemain dulu: party berisi %d orang."] = "Remove players first: the party has %d people.",
	["Kamu dikeluarkan dari party oleh host."] = "The host removed you from the party.",
	["Host membubarkan party."] = "The host disbanded the party.",
	-- tent signs
	["PARTY %d"] = "PARTY %d",
	["MASUK UNTUK BUAT PARTY"] = "WALK IN TO CREATE A PARTY",
	["1–4 pemain"] = "1–4 players",
	["Host: %s"] = "Host: %s",
	["PENUH"] = "FULL",
	["BERANGKAT %d"] = "LEAVING IN %d",
	["BERANGKAT..."] = "LEAVING...",
	["Publik"] = "Public",
	["Teman saja"] = "Friends only",
	-- tarp walls
	["KHUSUS TEMAN HOST"] = "HOST'S FRIENDS ONLY",
	["KAMU DIKELUARKAN"] = "YOU WERE REMOVED",
	["SEDANG BERANGKAT"] = "LEAVING",
	["PILIH TENDA · AJAK TEMAN · BUKA WARUNG"] = "PICK A TENT · BRING FRIENDS · OPEN THE STALL",
	-- party panel
	["Masuk ke salah satu tenda untuk membuat atau ikut party."] = "Walk into a tent to create or join a party.",
	["PEMAIN %d/%d"] = "PLAYERS %d/%d",
	["Slot kosong"] = "Empty slot",
	["HOST"] = "HOST",
	["JUMLAH PEMAIN"] = "PARTY SIZE",
	["AKSES"] = "ACCESS",
	["BUAT PARTY"] = "CREATE PARTY",
	["TENDA KOSONG"] = "EMPTY TENT",
	["UNDANG TEMAN"] = "INVITE FRIENDS",
	["BUBARKAN"] = "DISBAND",
	["KELUAR"] = "LEAVE",
	["Hanya host yang bisa mengubah pengaturan."] = "Only the host can change the settings.",
	["Berangkat otomatis: %d detik, atau %d detik saat party penuh."] = "Leaves on its own: %d seconds, or %d seconds once the party is full.",
	["Keluar dari tenda = keluar dari party."] = "Walking out of the tent leaves the party.",
	["Undangan tidak tersedia di sini."] = "Invites aren't available here.",
}

local english = false
pcall(function()
	english = string.sub(string.lower(LocalizationService.RobloxLocaleId), 1, 2) ~= "id"
end)

function Lang.english(): boolean
	return english
end

function Lang.t(source: string, ...: any): string
	local base = if english then EN[source] or source else source
	if select("#", ...) > 0 then
		local ok, result = pcall(string.format, base, ...)
		return if ok then result else base
	end
	return base
end

return Lang
