-- Plays the clips baked in Blender on a native R15 rig by setting Motor6D
-- transforms, so no animation asset has to be published.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Clips = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Clips"))

local ClipPlayer = {}

local function quatToCFrame(q)
	local w, x, y, z = q[1], q[2], q[3], q[4]
	local xx, yy, zz = x * x, y * y, z * z
	local xy, xz, yz = x * y, x * z, y * z
	local wx, wy, wz = w * x, w * y, w * z
	return CFrame.new(
		0, 0, 0,
		1 - 2 * (yy + zz), 2 * (xy - wz), 2 * (xz + wy),
		2 * (xy + wz), 1 - 2 * (xx + zz), 2 * (yz - wx),
		2 * (xz - wy), 2 * (yz + wx), 1 - 2 * (xx + yy)
	)
end

local function nlerp(a, b, t)
	local x = a[2] + (b[2] - a[2]) * t
	local y = a[3] + (b[3] - a[3]) * t
	local z = a[4] + (b[4] - a[4]) * t
	local w = a[1] + (b[1] - a[1]) * t
	local length = math.sqrt(x * x + y * y + z * z + w * w)
	if length < 0.0001 then return { 1, 0, 0, 0 } end
	return { w / length, x / length, y / length, z / length }
end

local CACHE = setmetatable({}, { __mode = "k" })

local function jointsOf(model)
	local map = CACHE[model]
	if map then return map end
	map = {}
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Motor6D") then map[descendant.Name] = descendant end
	end
	CACHE[model] = map
	return map
end

function ClipPlayer.has(name)
	return Clips[name] ~= nil
end

-- phase is seconds; the clip loops.
function ClipPlayer.apply(model, name, phase)
	local clip = Clips[name]
	if not clip then return false end
	local joints = jointsOf(model)
	local frames = clip.frames
	local count = #frames
	if count == 0 then return false end
	local total = clip.length > 0 and clip.length or (count / clip.fps)
	local time = phase % total
	local position = time * clip.fps + 1
	local index = math.clamp(math.floor(position), 1, count)
	local nextIndex = index % count + 1
	local t = position - math.floor(position)
	local a = frames[index]
	local b = frames[nextIndex]
	for joint, motor in pairs(joints) do
		local qa = a[joint]
		local qb = b[joint]
		if qa or qb then
			local value = qa and qb and nlerp(qa, qb, t) or (qa or qb)
			motor.Transform = quatToCFrame(value)
		else
			motor.Transform = CFrame.new()
		end
	end
	return true
end

function ClipPlayer.reset(model)
	local joints = jointsOf(model)
	for _, motor in pairs(joints) do
		motor.Transform = CFrame.new()
	end
end

return ClipPlayer
