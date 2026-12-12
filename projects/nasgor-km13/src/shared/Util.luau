-- Small helpers shared by the server and the client.

local Util = {}

-- "Rp 15.000"
function Util.money(value: number): string
	local negative = value < 0
	local digits = tostring(math.floor(math.abs(value)))
	local out = digits:reverse():gsub("(%d%d%d)", "%1."):reverse()
	if out:sub(1, 1) == "." then
		out = out:sub(2)
	end
	return (if negative then "-Rp " else "Rp ") .. out
end

-- Game hours (22.5, 26.25 ...) to "HH:MM".
function Util.clock(hours: number): string
	local total = math.floor(hours * 60 + 0.5)
	local h = math.floor(total / 60) % 24
	local m = total % 60
	return string.format("%02d:%02d", h, m)
end

function Util.copy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value :: any do
		out[k] = Util.copy(v)
	end
	return out :: any
end

function Util.shuffle(list: { any }, rng: Random)
	for i = #list, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

function Util.pick(list: { any }, rng: Random?): any
	if #list == 0 then
		return nil
	end
	local index = if rng then rng:NextInteger(1, #list) else math.random(1, #list)
	return list[index]
end

function Util.count(set: { [any]: any }): number
	local n = 0
	for _ in set do
		n += 1
	end
	return n
end

function Util.contains(list: { any }, value: any): boolean
	return table.find(list, value) ~= nil
end

-- Flat horizontal distance.
function Util.flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

function Util.lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Calls fn(...) in a protected thread and reports errors without stopping the caller.
function Util.spawn(label: string, fn: (...any) -> (), ...: any): thread
	return task.spawn(function(...)
		local ok, err = xpcall(fn, debug.traceback, ...)
		if not ok then
			warn(`[KM13] {label}: {err}`)
		end
	end, ...)
end

return Util
