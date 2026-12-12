-- SULUR combat: hitscan guns, melee, bows, launchers, throwables.
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").SulurShared
local Data = require(Shared.GameData)
local Config = require(Shared.GameConfig)
local Net = require(script.Parent.Net)
local Util = require(script.Parent.Util)
local PlayerData = require(script.Parent.PlayerData)
local Enemy = require(script.Parent.Enemy)
local State = require(script.Parent.State)

local Combat = {}
Combat.lastShot = {}
Combat.lastMelee = {}

local function charOf(player)
	local char = player.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or not root or hum.Health <= 0 then return nil end
	return char, hum, root
end

local function weaponDef(player)
	local w = PlayerData.equippedWeapon(player)
	if not w then return nil, nil end
	local def = Data.Weapons[w.id]
	if not def then return nil, nil end
	if (w.durability or 100) <= 0 then return nil, nil end
	return w, def
end

local function raycast(char, origin, dir, range)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char, workspace:FindFirstChild("SulurEnemies") and workspace.SulurEnemies or char }
	params.IgnoreWater = true
	local result = Workspace:Raycast(origin, dir.Unit * range, params)
	return result
end

local function enemyFromHit(result)
	if not result then return nil, nil end
	local model = result.Instance:FindFirstAncestorOfClass("Model")
	while model and not model:GetAttribute("EnemyId") do
		model = model:FindFirstAncestorOfClass("Model")
	end
	if model and model:GetAttribute("EnemyId") then
		return model, result.Instance
	end
	return nil, nil
end

function Combat.damageEnemy(model, amount, player, hitPart, isCrit)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	local def = Data.Enemies[model:GetAttribute("EnemyId")] or Data.Bosses[model:GetAttribute("EnemyId")]
	local armor = def and def.armor or 0
	local dealt = amount * (1 - armor)
	if hitPart and (hitPart.Name == "HeadVisual" or hitPart.Name == "Head") then
		dealt *= isCrit or 2
	end
	model:SetAttribute("LastAttacker", player)
	hum:TakeDamage(dealt)
	local root = model.PrimaryPart
	if player and root then
		Net.push(player, "Damage", {
			position = root.Position,
			amount = math.floor(dealt),
			crit = (hitPart and (hitPart.Name == "HeadVisual" or hitPart.Name == "Head")) and true or false,
			lethal = hum.Health <= 0,
		})
	end
	if hum.Health <= 0 then
		model:SetAttribute("LastAttacker", player)
	end
end

function Combat.fire(player, payload)
	local char, hum, root = charOf(player)
	if not char then return end
	local w, def = weaponDef(player)
	if not w or not def then return end
	if def.kind ~= "gun" and def.kind ~= "laser" then return end

	local now = os.clock()
	local cd = Combat.lastShot[player] or 0
	if now - cd < (def.rate or 0.2) then return end
	Combat.lastShot[player] = now

	if def.kind == "gun" then
		if (w.mag or 0) <= 0 then
			Net.push(player, "DryFire", {})
			return
		end
		w.mag -= 1
	elseif def.kind == "laser" then
		if State.data.genset.level < 8 then
			Net.push(player, "Notify", { text = "Laser butuh genset Lv8.", kind = "warn" })
			return
		end
		if PlayerData.count(player, "PowerCell") <= 0 then
			Net.push(player, "DryFire", {})
			return
		end
	end

	local origin = payload.origin
	local dir = payload.dir
	if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" or dir.Magnitude < 0.01 then return end
	-- sanity: origin must be near the player's head
	local headPos = root.Position + Vector3.new(0, 1.2, 0)
	if (origin - headPos).Magnitude > 12 then origin = headPos end
	dir = dir.Unit

	local range = def.range or 300
	local spread = def.spread or 0
	local shots = def.pellets or 1
	local hits = 0

	for i = 1, shots do
		local d = dir
		if spread > 0 then
			d = (CFrame.fromEulerAnglesYXZ(
				math.rad((math.random() - 0.5) * spread * 2),
				math.rad((math.random() - 0.5) * spread * 2),
				0
			) * dir)
		end
		local result = raycast(char, origin, d, range)
		local enemy, hitPart = enemyFromHit(result)
		if enemy then
			local damage = def.damage or 10
			local p = PlayerData.get(player)
			if p.class == "Penembak Jitu" then damage *= 1.1 end
			if p.class == "Prajurit Karantina" and def.kind == "gun" then damage *= 1.15 end
			if p.class == "Prajurit Karantina" and def.kind == "laser" then damage *= 0.9 end
			Combat.damageEnemy(enemy, damage, player, hitPart, def.headshot or 2)
			hits += 1
		elseif result and def.kind == "gun" then
			local impact = Instance.new("Part")
			impact.Anchored = true
			impact.Size = Vector3.new(0.2, 0.2, 0.2)
			impact.Position = result.Position
			impact.Color = Color3.fromRGB(230, 220, 190)
			impact.Material = Enum.Material.Neon
			impact.CanCollide = false
			impact.CanQuery = false
			impact.CanTouch = false
			impact.Parent = Workspace
			task.delay(0.6, function() impact:Destroy() end)
		end
	end

	-- noise attracts enemies
	if (def.noise or 0) > 0 then
		Enemy.alert(root.Position, def.noise)
	end

	PlayerData.push(player)
	Net.push(player, "Shot", { weapon = w.id, mag = w.mag, hits = hits })
end

function Combat.reload(player)
	local w, def = weaponDef(player)
	if not w or not def then return end
	if def.kind ~= "gun" then return end
	local mag = def.mag or 0
	if (w.mag or 0) >= mag then return end
	local ammoId = def.ammo
	if not ammoId then return end
	local reserve = PlayerData.count(player, ammoId)
	if reserve <= 0 then
		Net.push(player, "Notify", { text = "Amunisi habis: " .. (Data.Items[ammoId] and Data.Items[ammoId].name or ammoId), kind = "warn" })
		return
	end
	local need = mag - (w.mag or 0)
	local take = math.min(need, reserve)
	PlayerData.removeItem(player, ammoId, take)
	w.mag = (w.mag or 0) + take
	PlayerData.push(player)
	Net.push(player, "Reloaded", { mag = w.mag, ammo = PlayerData.count(player, ammoId) })
end

function Combat.melee(player, payload)
	local char, hum, root = charOf(player)
	if not char then return end
	local w, def = weaponDef(player)
	if not w or not def then return end
	if def.kind ~= "melee" then return end
	local now = os.clock()
	if now - (Combat.lastMelee[player] or 0) < (def.rate or 0.8) then return end
	Combat.lastMelee[player] = now

	local hitPos = payload and payload.position
	local origin = root.Position + Vector3.new(0, 1, 0)
	local dir = hitPos and Util.unitTo(origin, hitPos) or root.CFrame.LookVector
	local result = Workspace:Spherecast(origin, def.range * 0.55, dir * (def.range or 9), RaycastParams.new())
	local enemy, hitPart = enemyFromHit(result)
	if not enemy then
		-- fallback: nearest enemy in a forward cone
		local best, bestDist = nil, def.range or 9
		for _, model in ipairs(Enemy.alive) do
			local mroot = model.PrimaryPart
			if mroot then
				local d = (mroot.Position - origin).Magnitude
				local toward = (mroot.Position - origin).Unit
				if d < bestDist and toward:Dot(dir) > 0.35 then
					best, bestDist = model, d
					hitPart = model:FindFirstChild("Torso")
				end
			end
		end
		enemy = best
	end
	if enemy then
		local damage = def.damage or 10
		local p = PlayerData.get(player)
		if p.class == "Penebang" then damage *= 1.3 end
		Combat.damageEnemy(enemy, damage, player, hitPart, 2)
		w.durability = math.max(0, (w.durability or 100) - 1)
		if w.durability <= 0 then
			Net.push(player, "Notify", { text = "Senjata rusak! Perbaiki di Bengkel.", kind = "danger" })
		end
	end
	Net.push(player, "MeleeSwing", { weapon = w.id, hit = enemy ~= nil })
	PlayerData.push(player)
end

function Combat.bow(player, payload)
	local char, hum, root = charOf(player)
	if not char then return end
	local w, def = weaponDef(player)
	if not w or not def or def.kind ~= "bow" then return end
	local now = os.clock()
	if now - (Combat.lastShot[player] or 0) < (def.rate or 1) then return end
	Combat.lastShot[player] = now
	local ammoId = def.ammo or "Arrow"
	if PlayerData.count(player, ammoId) <= 0 then
		Net.push(player, "Notify", { text = "Amunisi habis: " .. (Data.Items[ammoId] and Data.Items[ammoId].name or ammoId), kind = "warn" })
		return
	end
	PlayerData.removeItem(player, ammoId, 1)

	local origin = root.Position + Vector3.new(0, 1.2, 0)
	local dir = payload.dir and payload.dir.Unit or root.CFrame.LookVector
	local arrow = Util.part(Workspace, {
		Name = "Arrow", Size = Vector3.new(0.2, 0.2, 2.4),
		CFrame = CFrame.lookAt(origin, origin + dir),
		Color = Color3.fromRGB(200, 180, 120), Material = Enum.Material.Wood,
		CanCollide = false, CanQuery = false, CanTouch = false,
	})
	local speed = 180
	local traveled = 0
	task.spawn(function()
		while arrow.Parent and traveled < (def.range or 250) do
			local step = speed * 0.03
			local result = raycast(char, arrow.Position, dir, step + 1)
			local enemy, hitPart = enemyFromHit(result)
			if enemy then
				Combat.damageEnemy(enemy, def.damage or 40, player, hitPart, 2)
				arrow:Destroy()
				return
			elseif result then
				arrow:Destroy()
				return
			end
			arrow.Position = arrow.Position + dir * step
			traveled += step
			task.wait(0.03)
		end
		if arrow.Parent then arrow:Destroy() end
	end)
	PlayerData.push(player)
	Net.push(player, "Shot", { weapon = w.id, mag = 0, hits = 0 })
end

function Combat.launch(player, payload)
	local char, hum, root = charOf(player)
	if not char then return end
	local w, def = weaponDef(player)
	if not w or not def or def.kind ~= "launcher" then return end
	local now = os.clock()
	if now - (Combat.lastShot[player] or 0) < (def.rate or 1) then return end
	Combat.lastShot[player] = now
	local ammoId = def.ammo or "RocketHE"
	if (w.mag or 0) <= 0 then
		Net.push(player, "DryFire", {})
		return
	end
	w.mag -= 1

	local origin = root.Position + Vector3.new(0, 1.2, 0)
	local dir = payload.dir and payload.dir.Unit or root.CFrame.LookVector
	local rocket = Util.part(Workspace, {
		Name = "Rocket", Size = Vector3.new(0.6, 0.6, 2.2),
		CFrame = CFrame.lookAt(origin, origin + dir),
		Color = Color3.fromRGB(200, 90, 60), Material = Enum.Material.Metal,
		CanCollide = false, CanQuery = false, CanTouch = false,
	})
	local speed = 150
	local traveled = 0
	task.spawn(function()
		while rocket.Parent and traveled < (def.range or 400) do
			local step = speed * 0.03
			local result = raycast(char, rocket.Position, dir, step + 1)
			if result then
				local pos = result.Position
				rocket:Destroy()
				Enemy.explosion(pos, def.radius or 10, def.damage or 120, Color3.fromRGB(255, 150, 70))
				Enemy.alert(pos, 160)
				return
			end
			rocket.Position = rocket.Position + dir * step
			traveled += step
			task.wait(0.03)
		end
		if rocket.Parent then
			local pos = rocket.Position
			rocket:Destroy()
			Enemy.explosion(pos, def.radius or 10, def.damage or 120, Color3.fromRGB(255, 150, 70))
		end
	end)
	PlayerData.push(player)
	Net.push(player, "Shot", { weapon = w.id, mag = w.mag, hits = 0 })
end

function Combat.throw(player, itemId, payload)
	local char, hum, root = charOf(player)
	if not char then return end
	if itemId ~= "Molotov" and itemId ~= "Grenade" then return end
	if not PlayerData.removeItem(player, itemId, 1) then return end
	local origin = root.Position + Vector3.new(0, 1.4, 0)
	local dir = payload.dir and payload.dir.Unit or root.CFrame.LookVector
	local projectile = Util.part(Workspace, {
		Name = itemId, Size = Vector3.new(0.8, 0.8, 0.8),
		CFrame = CFrame.new(origin),
		Color = itemId == "Molotov" and Color3.fromRGB(230, 140, 60) or Color3.fromRGB(90, 110, 80),
		Material = Enum.Material.Glass, CanCollide = false, CanQuery = false, CanTouch = false,
		Shape = Enum.PartType.Ball,
	})
	local vel = dir * 90 + Vector3.new(0, 30, 0)
	task.spawn(function()
		for i = 1, 60 do
			if not projectile.Parent then break end
			vel += Vector3.new(0, -196.2 * 0.03, 0)
			local nextPos = projectile.Position + vel * 0.03
			local result = Workspace:Raycast(projectile.Position, nextPos - projectile.Position, (function()
				local rp = RaycastParams.new()
				rp.FilterDescendantsInstances = { char, projectile }
				rp.FilterType = Enum.RaycastFilterType.Exclude
				return rp
			end)())
			if result then
				local pos = result.Position
				projectile:Destroy()
				Enemy.explosion(pos, 9, itemId == "Molotov" and 45 or 110, itemId == "Molotov" and Color3.fromRGB(255, 130, 40) or Color3.fromRGB(200, 180, 90))
				return
			end
			projectile.Position = nextPos
			task.wait(0.03)
		end
		if projectile.Parent then projectile:Destroy() end
	end)
end

function Combat.hitscanOnly(player, payload)
	Combat.fire(player, payload)
end

return Combat
