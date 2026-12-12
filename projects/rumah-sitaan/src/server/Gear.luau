-- Using tools during a night (GDD 5.7). The client sends the slot it used and where the
-- camera points; the server checks charges, cooldowns and reach.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Tools = require(ReplicatedStorage.Shared.Tools)
local Crew = require(script.Parent.Crew)
local Noise = require(script.Parent.Noise)
local Haunt = require(script.Parent.Haunt)
local Loot = require(script.Parent.Loot)

local Gear = {}

local V = Vector3.new
local CF = CFrame.new

local ctx: any = nil
local cooldown: { [any]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any

function Gear.init(c: any)
	ctx = c
end

local function ready(s: any, id: string, seconds: number): boolean
	local c = cooldown[s]
	if not c then
		c = {}
		cooldown[s] = c
	end
	if (c[id] or 0) > os.clock() then
		return false
	end
	c[id] = os.clock() + seconds
	return true
end

local function headOf(s: any): Vector3?
	local char = s.player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	return head and head.Position
end

local function inReach(s: any, inst: Instance?): boolean
	local head = headOf(s)
	if not head or not inst then
		return false
	end
	local pos
	if inst:IsA("Model") then
		pos = inst:GetPivot().Position
	elseif inst:IsA("BasePart") then
		pos = inst.Position
	else
		return false
	end
	return (pos - head).Magnitude <= Config.REACH + 4
end

local function doorOf(inst: Instance?): Model?
	while inst and inst ~= workspace do
		if inst:IsA("Model") and inst:GetAttribute("Kind") == "Door" then
			return inst
		end
		inst = inst.Parent
	end
	return nil
end

-- payload: { look = Vector3, target = Instance?, held = number? (seconds the key was held) }
function Gear.use(s: any, slot: number, payload: any)
	if not ctx.Night.active then
		return
	end
	if s.status ~= "alive" and not (s.status == "hidden" and slot) then
		return
	end
	local t = s.tools[slot]
	if not t then
		return
	end
	local def = Tools.byId[t.id]
	if not def then
		return
	end
	local p = payload or {}
	local look = typeof(p.look) == "Vector3" and p.look.Magnitude > 0.1 and p.look.Unit or V(0, 0, -1)
	local head = headOf(s)
	if not head then
		return
	end
	local id = t.id
	if id == "Baterai" then
		if (p.held or 0) < Config.HOLD.battery - 0.2 then
			return
		end
		if Crew.useTool(s, id) then
			s.battery = math.min(s.batteryMax, s.battery + 180)
			Crew.cue("flashOn", head)
			Crew.toast(s.player, "Baterai diganti.", "good")
		end
	elseif id == "SenterKuat" then
		if not s.light or s.battery <= 5 or not ready(s, id, 4) then
			return
		end
		s.battery -= 5
		local n = Haunt.dazzle(head, look)
		Crew.push(s.player, "Fx", { kind = "beam" })
		if n > 0 then
			Crew.toast(s.player, "Penunggu silau!", "good")
		end
	elseif id == "Garam" then
		local door = doorOf(p.target)
		if not door or not inReach(s, door) then
			Crew.toast(s.player, "Arahkan ke pintu untuk menabur garam.", "warn")
			return
		end
		if Crew.useTool(s, id) then
			door:SetAttribute("Salt", os.clock() + 15)
			local hinge: CFrame = door:GetAttribute("Hinge")
			local w = door:GetAttribute("Width") or 3.8
			local line = Instance.new("Part")
			line.Name = "Garam"
			line.Anchored = true
			line.CanCollide = false
			line.CanQuery = false
			line.Size = V(w, 0.06, 0.5)
			line.CFrame = hinge * CF(w / 2, 0.03, 0)
			line.Color = Color3.fromRGB(240, 240, 236)
			line.Material = Enum.Material.Sand
			line.Parent = door
			task.delay(15, function()
				line:Destroy()
			end)
			Crew.cue("salt", line.Position)
			Crew.toast(s.player, "Garam ditabur: Penunggu tertahan 15 detik di pintu ini.", "good")
		end
	elseif id == "Lonceng" then
		if not ready(s, id, 2) then
			return
		end
		if Crew.useTool(s, id) then
			Crew.cue("bell", head)
			Noise.emit(head, Config.NOISE.bell, { kind = "bell", player = s.player })
			ctx.Night.addWrath(Config.WRATH.bell, { source = "bell" })
			local n = Haunt.bell(head)
			if n > 0 then
				Crew.toast(s.player, "Penunggu mundur!", "good")
			end
		end
	elseif id == "Polaroid" then
		if (p.held or 0) < 0.8 or not ready(s, id, 1.5) then
			return
		end
		if Crew.useTool(s, id) then
			Crew.cue("flash", head)
			Crew.pushAll("Fx", { kind = "flash", pos = head, from = s.player.Name })
			local n = Haunt.flash(head, look)
			if n > 0 then
				Crew.toast(s.player, "Blitz mengenai Penunggu!", "good")
			end
		end
	elseif id == "HT" then
		-- the radio shows teammates; using it sends a coloured ping through floors
		if not ready(s, id, 1) then
			return
		end
		local pos = if typeof(p.pos) == "Vector3" then p.pos else head + look * 6
		Crew.pushAll("Fx", { kind = "ping", pos = pos, slot = s.slot, color = s.color, from = s.player.DisplayName, radio = true })
		Crew.cue("radio", head)
	elseif id == "KacaPembesar" then
		local rec = Loot.byModel(p.target)
		if not rec or not inReach(s, rec.model) then
			Crew.toast(s.player, "Arahkan ke barang untuk memeriksanya.", "warn")
			return
		end
		if (p.held or 0) < Config.HOLD.magnify - 0.3 then
			return
		end
		rec.checked = rec.verdict
		if rec.model then
			rec.model:SetAttribute("Checked", rec.verdict)
		end
		local tone = if rec.verdict == "Bersih" then "good" elseif rec.verdict == "Palsu" then "bad" else "warn"
		Crew.toast(s.player, "Kaca pembesar: " .. rec.verdict .. ".", tone)
	elseif id == "KainKafan" then
		local rec = Loot.byModel(p.target)
		if not rec or not rec.model or not inReach(s, rec.model) or rec.wrapped then
			Crew.toast(s.player, "Arahkan ke barang di lantai untuk membungkusnya.", "warn")
			return
		end
		if rec.holder then
			Crew.toast(s.player, "Bungkus sebelum diangkat.", "warn")
			return
		end
		if Crew.useTool(s, id) then
			rec.wrapped = true
			rec.model:SetAttribute("Wrapped", true)
			local box = rec.model.PrimaryPart :: BasePart
			local cloth = Instance.new("Part")
			cloth.Name = "Kafan"
			cloth.Size = box.Size + V(0.2, 0.2, 0.2)
			cloth.CFrame = box.CFrame
			cloth.Color = Color3.fromRGB(236, 232, 220)
			cloth.Material = Enum.Material.Fabric
			cloth.Transparency = 0.15
			cloth.CanCollide = false
			cloth.CanQuery = false
			cloth.Massless = true
			cloth.Anchored = box.Anchored
			cloth.Parent = rec.model
			local w = Instance.new("WeldConstraint")
			w.Part0 = box
			w.Part1 = cloth
			w.Parent = cloth
			Crew.toast(s.player, "Dibungkus kain kafan: Amarah saat diangkat ÷2.", "good")
		end
	elseif id == "Troli" or id == "Jimat" then
		Crew.toast(s.player, def.name .. ": " .. def.desc, "info")
	end
	Crew.pushSelf(s)
end

local _ = CollectionService
return Gear
