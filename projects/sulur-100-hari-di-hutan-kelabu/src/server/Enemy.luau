-- SULUR enemies: model construction, AI, damage, loot, bosses.
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Data = require(Shared.GameData)
local Config = require(Shared.GameConfig)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local State = require(script.Parent.State)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)

local Enemy = {}
Enemy.alive = {}
Enemy.folder = nil
Enemy.onKilled = nil -- callback set by DayNight

local function ensureFolder()
	if not Enemy.folder or not Enemy.folder.Parent then
		Enemy.folder = Workspace:FindFirstChild("SulurEnemies")
		if not Enemy.folder then
			Enemy.folder = Instance.new("Folder")
			Enemy.folder.Name = "SulurEnemies"
			Enemy.folder.Parent = Workspace
		end
	end
	return Enemy.folder
end

local function visual(model, name, size, offset, color, material, shape)
	local p = Util.part(model, {
		Name = name, Size = size,
		CFrame = model.HumanoidRootPart.CFrame * offset,
		Color = color, Material = material or Enum.Material.SmoothPlastic,
		CanCollide = false, CanQuery = false, CanTouch = false,
		Shape = shape,
	})
	Util.weld(model.HumanoidRootPart, p)
	return p
end

local function buildModel(def, enemyId)
	local model = Instance.new("Model")
	model.Name = "Enemy_" .. enemyId
	model:SetAttribute("EnemyId", enemyId)
	model:SetAttribute("Tier", def.tier or 1)
	model:SetAttribute("IsBoss", (def.boss or 0) > 0)

	local root = Util.part(model, {
		Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 2),
		Color = Color3.new(1, 1, 1), Transparency = 1,
		CanCollide = true, CanQuery = false, CanTouch = false,
	})
	local head = Util.part(model, {
		Name = "Head", Size = Vector3.new(1.4, 1.4, 1.4),
		CFrame = root.CFrame * CFrame.new(0, 2.2, 0),
		Color = def.color, Transparency = 1,
		CanCollide = false, CanQuery = false, CanTouch = false,
	})
	model.PrimaryPart = root

	local hum = Instance.new("Humanoid")
	hum.MaxHealth = def.hp
	hum.Health = def.hp
	hum.WalkSpeed = def.speed
	hum.JumpPower = 40
	hum.UseJumpPower = true
	hum.HipHeight = 1.2
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.BreakJointsOnDeath = false
	hum.Parent = model

	-- body
	local s = def.scale or 1
	local torso = visual(model, "Torso", Vector3.new(2.2, 2.6, 1.4) * s, CFrame.new(0, 0.9 * s, 0), def.color, Enum.Material.Slate)
	local headV = visual(model, "HeadVisual", Vector3.new(1.5, 1.5, 1.5) * s, CFrame.new(0, 2.6 * s, 0), def.color, Enum.Material.Slate, Enum.PartType.Ball)
	visual(model, "EyeL", Vector3.new(0.3, 0.3, 0.2) * s, CFrame.new(-0.35 * s, 2.7 * s, -0.75 * s), Color3.fromRGB(255, 90, 60), Enum.Material.Neon, Enum.PartType.Ball)
	visual(model, "EyeR", Vector3.new(0.3, 0.3, 0.2) * s, CFrame.new(0.35 * s, 2.7 * s, -0.75 * s), Color3.fromRGB(255, 90, 60), Enum.Material.Neon, Enum.PartType.Ball)
	visual(model, "ArmL", Vector3.new(0.7, 2.3, 0.7) * s, CFrame.new(-1.45 * s, 1 * s, 0), def.color, Enum.Material.Slate)
	visual(model, "ArmR", Vector3.new(0.7, 2.3, 0.7) * s, CFrame.new(1.45 * s, 1 * s, 0), def.color, Enum.Material.Slate)
	visual(model, "LegL", Vector3.new(0.8, 2.2, 0.8) * s, CFrame.new(-0.55 * s, -1.9 * s, 0), def.color, Enum.Material.Slate)
	visual(model, "LegR", Vector3.new(0.8, 2.2, 0.8) * s, CFrame.new(0.55 * s, -1.9 * s, 0), def.color, Enum.Material.Slate)

	if def.armor then
		visual(model, "Armor", Vector3.new(2.5, 1.2, 1.7) * s, CFrame.new(0, 1.5 * s, 0), Color3.fromRGB(70, 66, 60), Enum.Material.CorrodedMetal)
	end
	if def.behavior == "exploder" then
		visual(model, "Sac", Vector3.new(2.4, 2.4, 2.4) * s, CFrame.new(0, 0.6 * s, -0.7 * s), Color3.fromRGB(150, 220, 90), Enum.Material.Neon, Enum.PartType.Ball)
	end
	if def.behavior == "summoner" then
		visual(model, "Halo", Vector3.new(2.6, 0.3, 2.6) * s, CFrame.new(0, 3.4 * s, 0), Color3.fromRGB(190, 120, 240), Enum.Material.Neon, Enum.PartType.Cylinder)
	end
	if (def.boss or 0) > 0 then
		visual(model, "Crown", Vector3.new(2.2, 0.5, 2.2) * s, CFrame.new(0, 3.6 * s, 0), Color3.fromRGB(255, 200, 80), Enum.Material.Neon, Enum.PartType.Cylinder)
		local tag = Instance.new("BillboardGui")
		tag.Name = "BossBar"
		tag.Size = UDim2.fromOffset(260, 46)
		tag.StudsOffset = Vector3.new(0, 4.4 * s, 0)
		tag.AlwaysOnTop = true
		tag.Parent = headV
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBold
		label.TextSize = 18
		label.TextColor3 = Color3.fromRGB(255, 120, 100)
		label.TextStrokeTransparency = 0.4
		label.Text = def.name
		label.Parent = tag
	end

	-- selection/target indicator
	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 0.88
	highlight.OutlineTransparency = 1
	highlight.FillColor = Color3.fromRGB(255, 90, 70)
	highlight.Parent = model
	highlight.Enabled = false
	model:SetAttribute("Highlight", highlight)

	model.Parent = ensureFolder()
	return model, hum
end

local function nearestPlayer(position, maxDist)
	local best, bestDist = nil, maxDist or 400
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if root and hum and hum.Health > 0 then
			local d = (root.Position - position).Magnitude
			if d < bestDist then
				best, bestDist = player, d
			end
		end
	end
	return best, bestDist
end

function Enemy.alert(position, radius)
	for _, model in ipairs(Enemy.alive) do
		if model.Parent then
			local root = model.PrimaryPart
			if root and (root.Position - position).Magnitude <= radius then
				model:SetAttribute("AlertUntil", os.clock() + 12)
				model:SetAttribute("AlertPos", position)
			end
		end
	end
end

local function attackPlayer(model, hum, player, def)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local damage = def.damage or 8
	if def.boss == 1 then
		-- rocket
		local tracer = Util.part(Workspace, {
			Name = "BossRocket", Size = Vector3.new(0.8, 0.8, 0.8),
			CFrame = CFrame.new(hum.Parent.PrimaryPart.Position + Vector3.new(0, 3, 0)),
			Color = Color3.fromRGB(255, 140, 60), Material = Enum.Material.Neon,
			CanCollide = false, CanQuery = false, CanTouch = false, Shape = Enum.PartType.Ball,
		})
		local start = tracer.Position
		task.spawn(function()
			for i = 1, 12 do
				if not tracer.Parent then break end
				tracer.Position = start:Lerp(root.Position, i / 12)
				task.wait(0.03)
			end
			if tracer.Parent then
				tracer:Destroy()
				if root.Parent and (root.Position - start).Magnitude < 90 then
					PlayerData.damage(player, damage, def.name)
				end
				Enemy.explosion(start, 10, 10, Color3.fromRGB(255, 140, 60))
			end
		end)
	elseif def.behavior == "ranged" or def.behavior == "summoner" then
		local tracer = Util.part(Workspace, {
			Name = "Spore", Size = Vector3.new(0.7, 0.7, 0.7),
			CFrame = CFrame.new(hum.Parent.PrimaryPart.Position + Vector3.new(0, 2.4, 0)),
			Color = Color3.fromRGB(150, 230, 90), Material = Enum.Material.Neon,
			CanCollide = false, CanQuery = false, CanTouch = false, Shape = Enum.PartType.Ball,
		})
		local start = tracer.Position
		task.spawn(function()
			for i = 1, 10 do
				if not tracer.Parent then break end
				tracer.Position = start:Lerp(root.Position, i / 10)
				task.wait(0.03)
			end
			if tracer.Parent then
				tracer:Destroy()
				PlayerData.damage(player, damage, def.name)
			end
		end)
	else
		PlayerData.damage(player, damage, def.name)
		local hum2 = char:FindFirstChildOfClass("Humanoid")
		if hum2 then
			local dir = Util.unitTo(root.Position, hum.Parent.PrimaryPart.Position)
			root.AssemblyLinearVelocity = dir * 18 + Vector3.new(0, 8, 0)
		end
	end
end

local function attackGenset(model, def)
	local genset = World.refs.base and World.refs.base:FindFirstChild("Genset")
	local body = genset and genset:FindFirstChild("GensetBody")
	if not body then return end
	local damage = (def.damage or 8) * 2
	State.setGenset({ hp = math.max(0, State.data.genset.hp - damage) })
	if State.data.genset.hp <= 0 and State.data.genset.on then
		State.setGenset({ on = false })
		Net.pushAll("Notify", { text = "GENSET PADAM! Perbaiki sekarang.", kind = "danger" })
	end
end

local function onDeath(model, def, enemyId, killer)
	local pos = model.PrimaryPart and model.PrimaryPart.Position or Vector3.new(0, 8, 0)
	model:SetAttribute("Dead", true)
	Enemy.alive = (function()
		local list = {}
		for _, m in ipairs(Enemy.alive) do
			if m ~= model then table.insert(list, m) end
		end
		return list
	end)()

	if killer and killer.Parent then
		local mult = 1
		local p = PlayerData.get(killer)
		if p.class == "Pemulung" then mult = 1.25 end
		PlayerData.addLoot(killer, def.loot or {}, mult)
		p.kills += 1
		PlayerData.push(killer)
		Net.push(killer, "Kill", { name = def.name, tier = def.tier or 1 })
		-- rare diamond from elites
		if (def.tier or 1) >= 5 and Util.RNG:NextNumber() < 0.25 then
			p.diamonds += 1
			Net.push(killer, "Notify", { text = "+1 Diamond", kind = "diamond" })
			PlayerData.push(killer)
		end
	end

	-- corpse fade
	local highlight = model:GetAttribute("Highlight")
	if highlight then highlight:Destroy() end
	task.spawn(function()
		task.wait(2.5)
		if model.Parent then model:Destroy() end
	end)

	if Enemy.onKilled then
		Enemy.onKilled(model, def, pos)
	end
end

function Enemy.spawn(enemyId, position, opts)
	opts = opts or {}
	local def = Data.Enemies[enemyId] or Data.Bosses[enemyId]
	if not def then return nil end
	if #Enemy.alive >= Config.World.MaxEnemies then return nil end

	local model, hum = buildModel(def, enemyId)
	local y = World.surfaceY(position.X, position.Z)
	model:PivotTo(CFrame.new(Vector3.new(position.X, y + 4, position.Z)))
	hum.Health = def.hp

	table.insert(Enemy.alive, model)
	model:SetAttribute("SpawnedAt", os.clock())
	model:SetAttribute("LastPos", model.PrimaryPart.Position)
	model:SetAttribute("StuckTime", 0)

	local lastAttack = 0
	local lastSummon = 0
	local baseSpeed = def.speed

	task.spawn(function()
		local stuckCheck = os.clock()
		while model.Parent and hum.Health > 0 do
			local root = model.PrimaryPart
			if not root then break end
			local myPos = root.Position

			-- target selection
			local targetPlayer, targetDist = nearestPlayer(myPos, def.boss and 300 or 200)
			local genset = World.refs.base and World.refs.base:FindFirstChild("Genset")
			local gensetBody = genset and genset:FindFirstChild("GensetBody")
			local gensetPos = gensetBody and gensetBody.Position
			local gensetDist = gensetPos and (gensetPos - myPos).Magnitude or 9999

			local alertPos = model:GetAttribute("AlertPos")
			local alertUntil = model:GetAttribute("AlertUntil") or 0

			local goal
			if alertPos and os.clock() < alertUntil then
				goal = alertPos
			elseif targetPlayer and targetDist < (def.boss and 300 or 120) then
				goal = targetPlayer.Character.HumanoidRootPart.Position
			elseif gensetPos and State.data.phase == "Night" then
				goal = gensetPos
			elseif targetPlayer then
				goal = targetPlayer.Character.HumanoidRootPart.Position
			else
				goal = Vector3.new(0, myPos.Y, 0)
			end

			local flatDist = Util.dist(myPos, goal)
			local range = def.range or 5

			-- attack
			if targetPlayer and targetDist <= range then
				if os.clock() - lastAttack >= (def.cooldown or 1) then
					lastAttack = os.clock()
					attackPlayer(model, hum, targetPlayer, def)
				end
			elseif gensetPos and State.data.phase == "Night" and gensetDist <= range + 6 then
				if os.clock() - lastAttack >= (def.cooldown or 1) then
					lastAttack = os.clock()
					attackGenset(model, def)
				end
			end

			-- movement
			if flatDist > range * 0.85 then
				hum.WalkSpeed = baseSpeed
				local target = Vector3.new(goal.X, World.surfaceY(goal.X, goal.Z) + 3, goal.Z)
				hum:MoveTo(target)
			else
				hum.WalkSpeed = 0
			end

			-- summoner behaviour
			if def.behavior == "summoner" and os.clock() - lastSummon > 9 and targetPlayer then
				lastSummon = os.clock()
				for i = 1, (def.boss and 3 or 1) do
					local ang = math.random() * math.pi * 2
					Enemy.spawn(def.boss == 2 and "Spitter" or "Walker", myPos + Vector3.new(math.cos(ang) * 8, 0, math.sin(ang) * 8))
				end
				Net.pushAll("Notify", { text = def.name .. " memanggil bantuan!", kind = "warn" })
			end

			-- boss phase heal/summon
			if def.boss == 1 then
				local pct = hum.Health / hum.MaxHealth
				if pct < 0.7 and not model:GetAttribute("Phase2") then
					model:SetAttribute("Phase2", true)
					hum.WalkSpeed = baseSpeed + 3
					for i = 1, 3 do
						local ang = math.random() * math.pi * 2
						Enemy.spawn("Runner", myPos + Vector3.new(math.cos(ang) * 10, 0, math.sin(ang) * 10))
					end
					Net.pushAll("Notify", { text = "Komandan Karantina mengamuk!", kind = "danger" })
				end
			elseif def.boss == 2 then
				local pct = hum.Health / hum.MaxHealth
				if pct < 0.5 and not model:GetAttribute("Phase2") then
					model:SetAttribute("Phase2", true)
					for i = 1, 4 do
						local ang = math.random() * math.pi * 2
						Enemy.spawn("VineAdept", myPos + Vector3.new(math.cos(ang) * 12, 0, math.sin(ang) * 12))
					end
					Net.pushAll("Notify", { text = "Induk Sulur memanggil Ahli Sulur!", kind = "danger" })
				end
			end

			-- stuck recovery
			if os.clock() - stuckCheck > 8 then
				local last = model:GetAttribute("LastPos")
				if last and (myPos - last).Magnitude < 4 then
					local ring = World.ringPositions(1, 90, 140)[1]
					if ring then model:PivotTo(CFrame.new(ring)) end
				end
				model:SetAttribute("LastPos", myPos)
				stuckCheck = os.clock()
			end

			task.wait(0.35)
		end
		if hum.Health <= 0 then
			local killer = model:GetAttribute("LastAttacker")
			onDeath(model, def, enemyId, killer and killer.Parent and killer or nil)
		end
	end)

	hum.Died:Connect(function()
		local killer = model:GetAttribute("LastAttacker")
		onDeath(model, def, enemyId, killer and killer.Parent and killer or nil)
	end)

	return model
end

function Enemy.explosion(position, radius, damage, color)
	local blast = Util.part(Workspace, {
		Name = "Blast", Size = Vector3.new(1, 1, 1),
		CFrame = CFrame.new(position),
		Color = color or Color3.fromRGB(255, 160, 70), Material = Enum.Material.Neon,
		CanCollide = false, CanQuery = false, CanTouch = false, Shape = Enum.PartType.Ball,
	})
	local light = Instance.new("PointLight")
	light.Color = color or Color3.fromRGB(255, 160, 70)
	light.Brightness = 6
	light.Range = radius * 3
	light.Parent = blast
	task.spawn(function()
		for i = 1, 10 do
			if not blast.Parent then break end
			blast.Size = Vector3.new(1, 1, 1) * (radius * 2 * (i / 10))
			blast.Transparency = i / 12
			task.wait(0.03)
		end
		blast:Destroy()
	end)
	-- damage enemies
	for _, model in ipairs(Enemy.alive) do
		local root = model.PrimaryPart
		if root and (root.Position - position).Magnitude <= radius then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:TakeDamage(damage)
				if hum.Health <= 0 then
					model:SetAttribute("LastAttacker", Players:GetPlayers()[1])
				end
			end
		end
	end
	-- damage players
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and (root.Position - position).Magnitude <= radius then
			PlayerData.damage(player, damage * 0.6, "ledakan")
		end
	end
end

function Enemy.count()
	local n = 0
	for _, m in ipairs(Enemy.alive) do
		if m.Parent and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChildOfClass("Humanoid").Health > 0 then
			n += 1
		end
	end
	return n
end

return Enemy
