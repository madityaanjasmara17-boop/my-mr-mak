-- Hiding places and holding breath (GDD 5.1.1).
-- A hidden player's body is held inside the spot and their camera looks out of it.
-- With a Penunggu within 8 studs their breathing can be heard (radius 6) unless they hold
-- their breath (Space, at most 5 s). Letting go too early while it is close makes a gasp;
-- running out of air makes a loud cough (radius 30, Wrath +4).
-- Every spot counts its uses: one used three times is searched first.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Loot = require(script.Parent.Loot)

local Hiding = {}

local CF = CFrame.new
local ctx: any = nil

function Hiding.init(c: any)
	ctx = c
end

local function point(model: Model, name: string): CFrame?
	for _, d in model:GetDescendants() do
		if d:IsA("Attachment") and d.Name == name then
			return d.WorldCFrame
		end
	end
	return nil
end
Hiding.point = point

local function nearestGhost(pos: Vector3): number
	if ctx.Ghosts and ctx.Ghosts.nearestDistance then
		return ctx.Ghosts.nearestDistance(pos)
	end
	return math.huge
end

function Hiding.enter(s: any, model: Model): boolean
	if s.status ~= "alive" or s.hide then
		return false
	end
	if s.hands then
		Crew.toast(s.player, "Taruh barang di tanganmu dulu (tahan Q).", "warn")
		return false
	end
	if model:GetAttribute("Active") == false then
		Crew.toast(s.player, "Penuh barang, tidak muat.", "warn")
		return false
	end
	if model:GetAttribute("Occupant") then
		Crew.toast(s.player, "Sudah ada orang di dalam.", "warn")
		return false
	end
	local char = s.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hidePoint = point(model, "HidePoint")
	local cam = point(model, "CamPoint")
	if not char or not root or not hidePoint or not cam then
		return false
	end
	s.hide = model
	s.status = "hidden"
	s.holding = false
	model:SetAttribute("Occupant", s.player.UserId)
	model:SetAttribute("Uses", (model:GetAttribute("Uses") or 0) + 1)
	local cf = hidePoint
	if not model:GetAttribute("Lying") then
		cf = hidePoint * CF(0, Loot.standOffset(char), 0)
	end
	root.Anchored = true
	char:PivotTo(cf)
	char:SetAttribute("Hidden", true)
	local hideType = model:GetAttribute("HideType")
	Crew.cue(if hideType == "Gorden" then "curtain" else "wardrobe", root.Position)
	Noise.emit(root.Position, Config.NOISE.crouch, { kind = "hide", player = s.player, ring = false })
	Crew.push(s.player, "Hide", { cam = cam, type = hideType, model = model })
	Crew.pushSelf(s)
	return true
end

function Hiding.leave(s: any, quiet: boolean?)
	local model = s.hide
	if not model then
		return
	end
	s.hide = nil
	s.holding = false
	if s.status == "hidden" then
		s.status = "alive"
	end
	model:SetAttribute("Occupant", nil)
	local char = s.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if char and root then
		local exit = point(model, "ExitPoint")
		if exit then
			char:PivotTo(exit * CF(0, Loot.standOffset(char), 0))
		end
		root.Anchored = false
		char:SetAttribute("Hidden", false)
		if not quiet then
			Crew.cue("wardrobe", root.Position)
		end
	end
	Crew.push(s.player, "Unhide")
	Crew.pushSelf(s)
end

function Hiding.setBreath(s: any, holding: boolean)
	if not s.hide then
		return
	end
	if holding and s.lungs <= 0.2 then
		return
	end
	if s.holding == holding then
		return
	end
	s.holding = holding
	if not holding then
		local root = s.player.Character and s.player.Character:FindFirstChild("HumanoidRootPart")
		if root and nearestGhost(root.Position) <= Config.BREATH_NEAR then
			Crew.cue("gasp", root.Position)
			Noise.emit(root.Position, Config.NOISE.breath, { kind = "breath", player = s.player, ring = true })
		end
	end
	Crew.pushSelf(s)
end

local breathTimer: { [any]: number } = {}
local pushTimer = 0

function Hiding.update(dt: number)
	pushTimer += dt
	local doPush = pushTimer > 0.25
	if doPush then
		pushTimer = 0
	end
	for _, s in Crew.list() do
		local char = s.player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root then
			continue
		end
		local before = s.lungs
		if s.hide and s.holding then
			s.lungs -= dt
			if s.lungs <= 0 then
				s.lungs = 0
				s.holding = false
				Crew.cue("cough", root.Position)
				Noise.emit(root.Position, Config.NOISE.cough, { kind = "cough", player = s.player })
				ctx.Night.addWrath(Config.WRATH.cough, { source = "cough" })
				Crew.toast(s.player, "Napasmu habis — kamu terbatuk!", "bad")
				Crew.pushSelf(s)
			end
		else
			s.lungs = math.min(Config.BREATH_MAX, s.lungs + dt * Config.BREATH_RECOVER)
		end
		-- audible breathing: hidden with a ghost close
		local audible = s.hide and not s.holding and nearestGhost(root.Position) <= Config.BREATH_NEAR
		if audible then
			breathTimer[s] = (breathTimer[s] or 0) + dt
			local every = 1.2
			if breathTimer[s] >= every then
				breathTimer[s] = 0
				Crew.cue("breathe", root.Position)
				Noise.emit(root.Position, Config.NOISE.breath, { kind = "breath", player = s.player, ring = s.hide ~= nil })
			end
		else
			breathTimer[s] = 0
		end
		if doPush and s.hide and math.abs(before - s.lungs) > 0 then
			Crew.push(s.player, "Lungs", { lungs = s.lungs, holding = s.holding, near = nearestGhost(root.Position) <= Config.BREATH_NEAR })
		end
	end
end

-- Resets every spot for a new night and marks `activeCount` of them usable.
function Hiding.reset(house: any, rng: Random, activeRange: { number })
	local n = rng:NextInteger(activeRange[1], activeRange[2])
	local list = table.clone(house.hides)
	for _, m in list do
		m:SetAttribute("Uses", 0)
		m:SetAttribute("Occupant", nil)
		m:SetAttribute("Active", false)
	end
	for i = #list, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	for i = 1, math.min(n, #list) do
		list[i]:SetAttribute("Active", true)
	end
end

function Hiding.occupant(model: Model): any
	local uid = model:GetAttribute("Occupant")
	if not uid then
		return nil
	end
	for _, s in Crew.list() do
		if s.player.UserId == uid then
			return s
		end
	end
	return nil
end

return Hiding
