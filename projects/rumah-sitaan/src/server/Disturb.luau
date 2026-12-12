-- Minor disturbances (GDD 6.2). Pintu Hidup (doors slamming) lives in Night.
--   Si Usil (Gelisah and up, or from the start with Ikutan): a small creature steals one
--     item from the bag of a player who stands still for more than 10 s, then runs off
--     giggling. Catch it in your flashlight beam and it drops the item; otherwise the item
--     turns up somewhere else in the house.
--   Suara Palsu (Murka and up): imitates a teammate's voice or HT ping. Real pings are in
--     the player's colour; fake ones are always white.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Items = require(ReplicatedStorage.Shared.Items)
local Crew = require(script.Parent.Crew)
local Loot = require(script.Parent.Loot)
local Noise = require(script.Parent.Noise)

local Disturb = {}

local V = Vector3.new
local CF = CFrame.new
local C = Color3.fromRGB

local ctx: any = nil
local usil: any = nil
local nextVoice = math.huge
local usilReady = 0

function Disturb.init(c: any)
	ctx = c
end

local function buildUsil(): Model
	local m = Instance.new("Model")
	m.Name = "SiUsil"
	local skin = C(150, 156, 150)
	local function p(name: string, size: Vector3, pos: Vector3, color: Color3, shape: Enum.PartType?)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = CF(pos)
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		if shape then
			part.Shape = shape
		end
		part.Parent = m
		return part
	end
	local body = p("Badan", V(1.2, 1.4, 0.9), V(0, 1.4, 0), skin)
	p("Kepala", V(1.3, 1.3, 1.3), V(0, 2.65, 0), skin, Enum.PartType.Ball)
	p("TelingaKiri", V(0.2, 0.7, 0.5), V(-0.75, 2.8, 0), skin)
	p("TelingaKanan", V(0.2, 0.7, 0.5), V(0.75, 2.8, 0), skin)
	p("MataKiri", V(0.25, 0.25, 0.05), V(-0.25, 2.75, -0.62), C(240, 220, 120)).Material = Enum.Material.Neon
	p("MataKanan", V(0.25, 0.25, 0.05), V(0.25, 2.75, -0.62), C(240, 220, 120)).Material = Enum.Material.Neon
	p("Celana", V(1.25, 0.5, 0.95), V(0, 0.75, 0), C(40, 40, 40))
	p("KakiKiri", V(0.4, 0.6, 0.4), V(-0.3, 0.3, 0), skin)
	p("KakiKanan", V(0.4, 0.6, 0.4), V(0.3, 0.3, 0), skin)
	m.PrimaryPart = body
	return m
end

local function beamHits(pos: Vector3): boolean
	for _, s in Crew.list() do
		if s.light and s.status == "alive" then
			local head = s.player.Character and s.player.Character:FindFirstChild("Head") :: BasePart?
			if head and s.look then
				local to = pos - head.Position
				if to.Magnitude < 28 and s.look:Dot(to.Unit) > 0.9 then
					return true
				end
			end
		end
	end
	return false
end

local function stealFrom(s: any)
	local char = s.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local rec = Loot.steal(s)
	if not rec then
		return
	end
	local model = buildUsil()
	local start = root.CFrame * CF(1.5, -root.Size.Y / 2 - 1, 2)
	model:PivotTo(start)
	model.Parent = ctx.Night.house.model.Ghosts
	local itemName = Items.byId[rec.id].name
	Crew.cue("giggle", model.PrimaryPart)
	Crew.toast(s.player, "Sesuatu mengambil " .. itemName .. " dari tasmu! Senter dia!", "bad")
	-- runs to the nearest doorway of the room
	local house = ctx.Night.house
	local target = start.Position + (start.Position - root.Position).Unit * 10
	local best = math.huge
	for _, d in house.doors do
		for _, name in { "SideNeg", "SidePos" } do
			local a = d.panel:FindFirstChild(name) :: Attachment?
			if a then
				local dist = (a.WorldPosition - start.Position).Magnitude
				if dist > 3 and dist < best then
					best = dist
					target = a.WorldPosition
				end
			end
		end
	end
	usil = { model = model, rec = rec, from = s, started = os.clock(), target = target }
	local look = CFrame.lookAt(start.Position, V(target.X, start.Y, target.Z))
	model:PivotTo(look)
	local tweenGoal = CFrame.lookAt(V(target.X, start.Y, target.Z), V(target.X, start.Y, target.Z) + look.LookVector)
	local value = Instance.new("CFrameValue")
	value.Value = look
	value.Changed:Connect(function(cf)
		if model.Parent then
			model:PivotTo(cf)
		end
	end)
	local tween = TweenService:Create(value, TweenInfo.new(math.clamp(best / 9, 1.2, 4), Enum.EasingStyle.Linear), { Value = tweenGoal })
	tween:Play()
	usil.value = value
	usil.tween = tween
end

local function endUsil(caught: boolean)
	local u = usil
	if not u then
		return
	end
	usil = nil
	local pos = u.model:GetPivot().Position
	if u.tween then
		u.tween:Cancel()
	end
	u.value:Destroy()
	u.model:Destroy()
	if caught then
		Loot.placeRecord(u.rec, CF(pos.X, pos.Y - 0.6, pos.Z))
		Crew.cue("thud", pos)
		Crew.toast(nil, "Si Usil menjatuhkan barangnya!", "good")
	else
		-- it turns up somewhere else in the house
		local spots = ctx.Night.house.lootSpots
		local spot = spots[math.random(1, #spots)]
		Loot.placeRecord(u.rec, CF(spot.pos))
		Crew.cue("giggle", pos)
	end
	usilReady = os.clock() + 25
end

local function fakeVoice()
	local list = Crew.living()
	if #list == 0 then
		return
	end
	local s = list[math.random(1, #list)]
	local char = s.player.Character
	if not char then
		return
	end
	local house = ctx.Night.house
	local rooms = {}
	for _, r in house.rooms do
		table.insert(rooms, r)
	end
	local room = rooms[math.random(1, #rooms)]
	local pos = room.center + V(0, 3, 0)
	Crew.push(s.player, "Cue", { n = "fakeVoice", p = pos })
	-- a white ping in another room, named after a teammate
	local others = {}
	for _, o in Crew.list() do
		if o ~= s then
			table.insert(others, o)
		end
	end
	local name = if #others > 0 then others[math.random(1, #others)].player.DisplayName else "Mandor"
	Crew.push(s.player, "Fx", { kind = "ping", pos = pos, color = Color3.new(1, 1, 1), from = name, fake = true })
	Noise.emit(pos, 6, { kind = "fake" })
end

function Disturb.reset(opts: any)
	if usil then
		endUsil(false)
	end
	usil = nil
	nextVoice = math.huge
	usilReady = os.clock() + (if (opts and opts.ikutan or 0) > 0 then 20 else 60)
	Disturb.ikutan = opts and opts.ikutan or 0
end

function Disturb.update(dt: number)
	local night = ctx.Night
	if not night.active then
		return
	end
	local phase = night.phase or 1
	-- Si Usil
	if usil then
		local pos = usil.model:GetPivot().Position
		if beamHits(pos) then
			endUsil(true)
		elseif os.clock() - usil.started > 5 then
			endUsil(false)
		end
	elseif (phase >= 2 or (Disturb.ikutan or 0) > 0) and os.clock() > usilReady then
		for _, s in Crew.list() do
			if s.status == "alive" and #s.bag > 0 and os.clock() - (s.stillSince or os.clock()) > 10 then
				local char = s.player.Character
				if char and night.insideHouse(char:GetPivot().Position) then
					stealFrom(s)
					break
				end
			end
		end
	end
	-- Suara Palsu
	if phase >= 3 then
		if nextVoice == math.huge then
			nextVoice = os.clock() + math.random(25, 45)
		elseif os.clock() > nextVoice then
			nextVoice = os.clock() + math.random(40, 70)
			fakeVoice()
		end
	end
	local _ = dt
end

return Disturb
