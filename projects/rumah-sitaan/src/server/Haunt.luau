-- The Penunggu of the current night: spawning, one update loop per ghost (pathfinding
-- yields, so each ghost runs in its own thread), and the effects tools and events have
-- on all of them (hunts, the bell, strong light, the flash, the horn, an Arwah's knock).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Noise = require(script.Parent.Noise)

local Haunt = {}

Haunt.ghosts = {} :: { any }
Haunt.running = false

local MODULES: { [string]: any } = {}

function Haunt.register(id: string, module: any)
	MODULES[id] = module
end

local function setGroup(model: Model)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CollisionGroup = "Ghost"
		end
	end
end

function Haunt.spawn(house: any, ids: { string }, ctx: any)
	Haunt.clear()
	Haunt.running = true
	for _, id in ids do
		local module = MODULES[id]
		if not module then
			warn("[RumahSitaan] no ghost module for", id)
			continue
		end
		local ok, g = pcall(module.new, house, ctx)
		if not ok then
			warn("[RumahSitaan] ghost", id, "failed:", g)
			continue
		end
		table.insert(Haunt.ghosts, g)
		Noise.addListener(g)
		setGroup(g.model)
		if g.root then
			pcall(function()
				g.root:SetNetworkOwner(nil)
			end)
		end
		task.spawn(function()
			local last = os.clock()
			while Haunt.running and g.model and g.model.Parent do
				local now = os.clock()
				local dt = now - last
				last = now
				local okUpdate, err = pcall(g.update, g, dt)
				if not okUpdate then
					warn("[RumahSitaan] ghost", id, "update:", err)
					task.wait(1)
				end
				task.wait(0.1)
			end
		end)
	end
end

function Haunt.clear()
	Haunt.running = false
	for _, g in Haunt.ghosts do
		pcall(function()
			g:destroy()
		end)
	end
	Haunt.ghosts = {}
end

function Haunt.nearestDistance(pos: Vector3): number
	local best = math.huge
	for _, g in Haunt.ghosts do
		if g.active and g.root and not g.dormant then
			best = math.min(best, (g.root.Position - pos).Magnitude)
		end
	end
	return best
end

function Haunt.nearest(pos: Vector3): any
	local best, bestD = nil, math.huge
	for _, g in Haunt.ghosts do
		if g.active and g.root then
			local d = (g.root.Position - pos).Magnitude
			if d < bestD then
				best, bestD = g, d
			end
		end
	end
	return best, bestD
end

function Haunt.setHunting(on: boolean)
	for _, g in Haunt.ghosts do
		g.hunting = on
		if g.onHunt then
			g:onHunt(on)
		end
	end
end

function Haunt.onPhase(phase: number)
	for _, g in Haunt.ghosts do
		if g.onPhase then
			g:onPhase(phase)
		end
	end
end

-- An Arwah's knock: each ghost has an even chance to go and look.
function Haunt.distract(pos: Vector3)
	for _, g in Haunt.ghosts do
		if g.active and g.state ~= "Chase" and math.random() < Config.KNOCK_DISTRACT and not g.ignoresBait then
			g:investigate(pos, { kind = "knock" })
		end
	end
end

-- Lonceng: ghosts within 12 studs back away for 3 seconds.
function Haunt.bell(pos: Vector3): number
	local n = 0
	for _, g in Haunt.ghosts do
		if g.active and g.root and (g.root.Position - pos).Magnitude <= 12 then
			g:retreat(pos, 3)
			n += 1
		end
	end
	return n
end

local function inCone(g: any, origin: Vector3, dir: Vector3, range: number, cos: number): boolean
	if not g.root then
		return false
	end
	local to = g.root.Position + Vector3.new(0, 1.5, 0) - origin
	if to.Magnitude > range then
		return false
	end
	return dir.Unit:Dot(to.Unit) >= cos
end
Haunt.inCone = inCone

-- Senter Kuat: dazzles ghosts in the beam for 2 s (Si Hitam freezes, handled by it).
function Haunt.dazzle(origin: Vector3, dir: Vector3): number
	local n = 0
	for _, g in Haunt.ghosts do
		if g.active and inCone(g, origin, dir, 30, 0.93) then
			if g.onDazzle then
				g:onDazzle()
			else
				g:stun(2)
			end
			n += 1
		end
	end
	return n
end

-- Kamera Polaroid: the flash reveals ghosts and sends Nyonya back into her mirror.
function Haunt.flash(origin: Vector3, dir: Vector3): number
	local n = 0
	for _, g in Haunt.ghosts do
		if g.active and inCone(g, origin, dir, 40, 0.8) then
			if g.onFlash then
				g:onFlash()
			else
				g:stun(1)
			end
			n += 1
		end
	end
	return n
end

-- The pick-up's horn calls every ghost to the front door (5.1).
function Haunt.horn(insideDoorPos: Vector3)
	for _, g in Haunt.ghosts do
		if g.active and g.state ~= "Chase" and not g.ignoresBait then
			g:investigate(insideDoorPos, { kind = "horn" })
		end
	end
end

-- Pusaka events (Juragan Tanah reacts).
function Haunt.pusaka(rec: any, s: any)
	for _, g in Haunt.ghosts do
		if g.onPusaka then
			g:onPusaka(rec, s)
		end
	end
end

return Haunt
