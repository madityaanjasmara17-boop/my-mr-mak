-- Hinged doors. Open/close fast (tap) or slowly (hold), locks, the cage door of the
-- Kamar Penunggu, salt on the threshold and doors that Juragan Tanah breaks.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Crew = require(script.Parent.Crew)

local Doors = {}

local CF = CFrame.new
local tweens: { [Instance]: Tween } = {}

local DURATION = { fast = 0.35, slow = 1.1, slam = 0.14, ghost = 0.7, instant = 0 }

local function target(door: Model, open: boolean): CFrame
	local hinge: CFrame = door:GetAttribute("Hinge")
	local sign = door:GetAttribute("OpenSign") or 1
	local w = door:GetAttribute("Width") or 3.85
	local h = door:GetAttribute("Height") or 7.5
	local angle = if open then sign * math.rad(96) else 0
	return hinge * CFrame.Angles(0, angle, 0) * CF(w / 2 + 0.05, h / 2, 0)
end

function Doors.set(door: Model, open: boolean, speed: string?)
	if door:GetAttribute("Broken") then
		return
	end
	door:SetAttribute("Open", open)
	local panel = door.PrimaryPart :: BasePart
	local goal = target(door, open)
	local old = tweens[door]
	if old then
		old:Cancel()
	end
	local dur = DURATION[speed or "fast"] or 0.35
	if dur <= 0 then
		panel.CFrame = goal
		return
	end
	local style = if speed == "slow" then Enum.EasingStyle.Sine else Enum.EasingStyle.Quad
	local tween = TweenService:Create(panel, TweenInfo.new(dur, style, Enum.EasingDirection.Out), { CFrame = goal })
	tweens[door] = tween
	tween:Play()
end

function Doors.isOpen(door: Model): boolean
	return door:GetAttribute("Open") == true or door:GetAttribute("Broken") == true
end

function Doors.lock(door: Model, locked: boolean)
	door:SetAttribute("Locked", locked)
	if locked and door:GetAttribute("Open") then
		Doors.set(door, false, "instant")
	end
end

-- Juragan Tanah: the panel flies off and the doorway stays open until the house resets.
function Doors.bash(door: Model)
	if door:GetAttribute("Broken") then
		return
	end
	door:SetAttribute("Broken", true)
	door:SetAttribute("Open", true)
	local panel = door.PrimaryPart :: BasePart
	for _, p in door:GetChildren() do
		if p:IsA("BasePart") and (p == panel or p:FindFirstChildOfClass("WeldConstraint")) then
			p.Transparency = 1
		end
	end
	panel.CanCollide = false
	panel.CanQuery = false
	Crew.cue("doorBash", panel.Position)
end

function Doors.repair(door: Model)
	door:SetAttribute("Broken", false)
	local panel = door.PrimaryPart :: BasePart
	for _, p in door:GetChildren() do
		if p:IsA("BasePart") and (p == panel or p:FindFirstChildOfClass("WeldConstraint")) then
			p.Transparency = 0
		end
	end
	panel.CanCollide = true
	panel.CanQuery = true
end

-- Closes and unlocks everything, then locks the cage and up to `lockCount` random doors.
function Doors.reset(house: any, rng: Random, lockCount: number)
	for _, d in house.doors do
		Doors.repair(d.model)
		d.model:SetAttribute("Salt", 0)
		d.model:SetAttribute("ExitClosed", false)
		Doors.set(d.model, false, "instant")
		d.model:SetAttribute("Locked", d.cage == true)
	end
	local candidates = {}
	for _, d in house.doors do
		if d.lockable then
			table.insert(candidates, d)
		end
	end
	for _ = 1, math.min(lockCount, #candidates) do
		local i = rng:NextInteger(1, #candidates)
		candidates[i].model:SetAttribute("Locked", true)
		table.remove(candidates, i)
	end
end

-- The door between a position and a room, used by ghosts to knock: the room's door whose
-- panel is nearest to `pos`.
function Doors.nearestOfRoom(room: any, pos: Vector3): any
	local best, bestD = nil, math.huge
	for _, d in room.doors do
		local dist = (d.panel.Position - pos).Magnitude
		if dist < bestD then
			best, bestD = d, dist
		end
	end
	return best
end

function Doors.salted(door: Model): boolean
	return (door:GetAttribute("Salt") or 0) > os.clock()
end

local _ = ReplicatedStorage
return Doors
