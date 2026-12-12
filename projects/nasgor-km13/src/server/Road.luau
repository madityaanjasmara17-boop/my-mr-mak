-- Jalan tanpa ujung (Ending 3). After 02:00, walking past Patok KM 13 (or the same
-- distance west) starts a playable loop: at x = ±150 the player is moved to the other
-- side, so the stall appears ahead again. Loop 1: empty stall. Loop 2: Pak Karto's
-- silhouette cooks. Loop 3: the player's own avatar cooks and turns. Passing the stall on
-- loop 3 = Ending 3. Walking back into the tent = +1 Tanda. With several players only the
-- first one past the line walks the loop; their client hides the others meanwhile, so the
-- stall ahead looks empty.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local GhostBuilder = require(ReplicatedStorage.Shared.GhostBuilder)

local Npc = require(script.Parent.Npc)
local State = require(script.Parent.State)

local Road = {}

local ctx: any = nil
local loops = 0
local direction = 0
local activeLoop = false
local variant: Model? = nil
local cooldown = 0
local walker: Player? = nil

function Road.init(context)
	ctx = context
end

local function clearVariant()
	if variant then
		variant:Destroy()
		variant = nil
	end
end

local function setVariant(n: number)
	clearVariant()
	if n == 2 then
		local m = Npc.stored("PakKarto") or GhostBuilder.buildR6("bapak_asli")
		GhostBuilder.paint(m, Color3.fromRGB(8, 8, 10), 0.05)
		m.Name = "SiluetKarto"
		variant = m
	elseif n >= 3 then
		local ok, m = pcall(Npc.buildDimas, walker)
		if ok then
			m:SetAttribute("WatchPlayer", true)
			m:SetAttribute("Motion", "mirrorSnap")
			variant = m
		end
	end
	if variant then
		Npc.place(variant, CFrame.lookAt(Config.POS.player, Config.POS.player + Vector3.new(0, 0, -1)), Workspace:FindFirstChild("Effects") or Workspace)
		local root = Npc.root(variant)
		if root then
			root.Anchored = true
		end
		Npc.play(variant, "idle")
	end
end

function Road.reset()
	if walker then
		State.pushTo(walker, "RoadLoop", { on = false })
	end
	walker = nil
	loops = 0
	direction = 0
	activeLoop = false
	cooldown = 0
	clearVariant()
end

function Road.loops(): number
	return loops
end

function Road.update(dt: number)
	if State.phase ~= "Play" or State.paused or State.mode ~= "Story" then
		return
	end
	if State.night < 2 or State.clock < Config.STARE_HOUR then
		return
	end
	cooldown = math.max(0, cooldown - dt)
	if not activeLoop then
		for _, player in State.players do
			local p = State.playerPos(player)
			if p and (p.X > Config.LOOP_START_EAST or p.X < Config.LOOP_START_WEST) then
				activeLoop = true
				walker = player
				direction = if p.X > 0 then 1 else -1
				return
			end
		end
		return
	end
	local char = walker and walker.Parent and walker.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not char or not root then
		-- the walker left the game
		Road.reset()
		return
	end
	local p = root.Position
	if math.abs(p.X) >= Config.LOOP_EDGE and cooldown <= 0 then
		local dir = math.sign(p.X)
		char:PivotTo(char:GetPivot() - Vector3.new(dir * Config.LOOP_EDGE * 2 - dir * 2, 0, 0))
		cooldown = 1
		if loops > 0 and dir ~= direction then
			-- walked back past the stall the other way: that is turning back too
			ctx.Game.mark(1, "road", "Kamu berbalik dari jalan tanpa ujung.")
			Road.reset()
			return
		end
		direction = dir
		loops += 1
		setVariant(loops)
		if loops == 1 then
			State.caption("[jalan ini... terasa sama]")
			State.pushTo(walker, "RoadLoop", { on = true })
		end
		return
	end
	if loops >= 3 and p.X * direction >= 0 and math.abs(p.X) < 12 then
		Road.reset()
		ctx.Game.ending("E3", {})
		return
	end
	if Config.insideTent(p) then
		if loops > 0 then
			ctx.Game.mark(1, "road", "Kamu berbalik dari jalan tanpa ujung.")
		end
		Road.reset()
		return
	end
	-- walked back the other way before any loop
	if loops == 0 and ((direction == 1 and p.X < Config.LOOP_START_EAST - 4) or (direction == -1 and p.X > Config.LOOP_START_WEST + 4)) then
		activeLoop = false
		walker = nil
	end
end

return Road
