-- Weekly crew leaderboard for Mode Tanpa Akhir (GDD 10): the most endless contracts paid.
-- One OrderedDataStore per ISO week; the key is the crew's sorted user ids.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crew = require(script.Parent.Crew)

local Leaderboard = {}

local function week(): string
	local t = os.date("!*t")
	local day = math.floor(os.time() / 86400)
	return string.format("%d_w%d", t.year, math.floor((day + 3) / 7))
end

local function store(): OrderedDataStore?
	local ok, s = pcall(function()
		return DataStoreService:GetOrderedDataStore(Config.LEADERBOARD, week())
	end)
	return if ok then s else nil
end

local function crewKey(): (string, string)
	local ids, names = {}, {}
	for _, s in Crew.list() do
		table.insert(ids, s.player.UserId)
		table.insert(names, s.player.DisplayName)
	end
	table.sort(ids)
	local parts = {}
	for _, id in ids do
		table.insert(parts, tostring(id))
	end
	return table.concat(parts, "_"), table.concat(names, ", ")
end

function Leaderboard.submit(contracts: number)
	local s = store()
	if not s then
		return
	end
	local key = crewKey()
	task.spawn(function()
		pcall(function()
			s:UpdateAsync(key, function(old)
				return math.max(old or 0, contracts)
			end)
		end)
	end)
end

function Leaderboard.top(n: number): { any }
	local s = store()
	if not s then
		return {}
	end
	local out = {}
	pcall(function()
		local pages = s:GetSortedAsync(false, n)
		for rank, entry in pages:GetCurrentPage() do
			table.insert(out, { rank = rank, key = entry.key, value = entry.value })
		end
	end)
	return out
end

return Leaderboard
