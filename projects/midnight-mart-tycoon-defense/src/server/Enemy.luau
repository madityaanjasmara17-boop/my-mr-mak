-- Enemies: spawn, walk the fixed path, steal from shelves, leak at the safe.
-- Everything is server side; the rig is anchored and posed through Motor6D.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Characters = require(shared:WaitForChild("Characters"))
local ClipPlayer = require(shared:WaitForChild("ClipPlayer"))
local Rig = require(shared:WaitForChild("Rig"))

local Enemy = {}

local EXTRA_KINDS = {
	clipboard = { name = "Papan Inspeksi", hp = 120, speed = 7, leak = 2, reward = 25, target = "safe" },
}

local function definition(kind)
	return Catalogs.EnemyKinds[kind] or EXTRA_KINDS[kind]
end

local function joints(model)
	local map = {}
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Motor6D") then
			map[descendant.Name] = descendant
		end
	end
	return map
end

function Enemy.spawn(plot, kind, options)
	options = options or {}
	local def = definition(kind)
	if not def then return nil end
	local isBoss = def.boss == true
	local start = (options.staff and plot.staffPath[1]) or plot.path[1]

	local model
	local raccoon = (kind == "raccoon" or kind == "raccoonking")
	if raccoon then
		model = Characters.buildRaccoon(start, kind == "raccoonking")
	else
		model = Characters.build(kind == "clipboard" and "inspector" or kind, start)
	end
	model.Parent = plot.runtime

	local route = {}
	if options.staff then
		for _, point in ipairs(plot.staffPath) do table.insert(route, point) end
		for index = 6, #plot.path do table.insert(route, plot.path[index]) end
	else
		for _, point in ipairs(plot.path) do table.insert(route, point) end
	end

	local height = raccoon and (kind == "raccoonking" and 1.9 or 1.2) or (2 * (Characters.Definitions[kind] and Characters.Definitions[kind].scale or 1))

	local enemy = {
		id = plot.nextEnemyId,
		kind = kind,
		name = def.name or kind,
		def = def,
		model = model,
		raccoon = raccoon,
		height = height,
		hp = Catalogs.enemyHp(kind, plot.tier),
		maxHp = Catalogs.enemyHp(kind, plot.tier),
		speed = def.speed,
		route = route,
		index = 1,
		mode = "path",
		staff = options.staff == true,
		position = start + Vector3.new(0, height, 0),
		root = model.PrimaryPart,
		joints = raccoon and nil or joints(model),
		phase = math.random() * 6,
		alive = true,
		boss = isBoss,
		isBossKind = isBoss,
		slowUntil = 0,
		stunUntil = 0,
		markUntil = 0,
		fearUntil = 0,
		buffUntil = 0,
		reviveUsed = false,
		steal = nil,
		stolenCash = 0,
		abilityAt = 0,
		shield = def.shield or 0,
		damageTaken = 0,
	}
	plot.nextEnemyId += 1
	if kind == "inspector" then enemy.shieldAdds = 0 end
	if isBoss then
		enemy.maxHp = math.floor(enemy.maxHp * 1.0)
		enemy.hp = enemy.maxHp
		plot.boss = enemy
	end
	plot.enemies[enemy.id] = enemy
	if kind == "clipboard" then
		local shield = plot.boss
		if shield then shield.shieldAdds = (shield.shieldAdds or 0) + 1 end
	end
	return enemy
end

local function remove(plot, enemy)
	enemy.alive = false
	plot.enemies[enemy.id] = nil
	if enemy.kind == "clipboard" and plot.boss then
		plot.boss.shieldAdds = math.max(0, (plot.boss.shieldAdds or 0) - 1)
	end
	if enemy.model then enemy.model:Destroy() end
	if plot.boss == enemy then plot.boss = nil end
end

function Enemy.damage(plot, enemy, amount, source)
	if not enemy or not enemy.alive then return end
	if enemy.shieldAdds and enemy.shieldAdds > 0 then
		amount *= 0.1
	end
	if os.clock() < enemy.markUntil then amount *= 1.2 end
	enemy.hp -= amount
	enemy.damageTaken += amount
	if enemy.hp <= 0 then
		if enemy.def.revive and not enemy.reviveUsed then
			enemy.reviveUsed = true
			enemy.hp = enemy.def.revive
			enemy.stunUntil = os.clock() + 1.2
			return
		end
		if enemy.stolenCash > 0 then plot:addCash(enemy.stolenCash, "recover") end
		plot:addCash(enemy.def.reward or 10, "kill")
		remove(plot, enemy)
	end
end

function Enemy.applyStatus(plot, enemy, status, duration)
	local now = os.clock()
	if status == "slow" then
		enemy.slowUntil = math.max(enemy.slowUntil, now + duration)
	elseif status == "stun" then
		enemy.stunUntil = math.max(enemy.stunUntil, now + duration)
	elseif status == "mark" then
		enemy.markUntil = math.max(enemy.markUntil, now + duration)
	elseif status == "fear" and not enemy.isBossKind then
		enemy.fearUntil = math.max(enemy.fearUntil, now + duration)
	end
end

local function moveTowards(enemy, target, speed, dt)
	local pos = enemy.position
	local flat = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	local distance = flat.Magnitude
	if distance < 0.4 then return true end
	local step = math.min(distance, speed * dt)
	local dir = flat.Unit
	enemy.position = Vector3.new(pos.X + dir.X * step, enemy.height or 2, pos.Z + dir.Z * step)
	return false
end

local function face(enemy, target)
	if not enemy.root then return end
	local pos = enemy.position
	local direction = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	if direction.Magnitude < 0.05 then return end
	enemy.model:PivotTo(CFrame.lookAt(pos, pos + direction.Unit))
end

local function pose(enemy, dt)
	if enemy.raccoon then
		enemy.phase += dt * (enemy.speed * 0.9)
		local bob = math.sin(enemy.phase * 2) * 0.07
		local pos = enemy.position
		local root = enemy.root
		if root then
			enemy.model:PivotTo(CFrame.new(pos + Vector3.new(0, bob, 0)) * (root.CFrame - root.CFrame.Position))
		end
		return
	end
	local body = enemy.joints
	if not body then return end
	-- Hand-keyed clips from Blender drive the rig; the code pose is the fallback.
	enemy.clipTime = (enemy.clipTime or 0) + dt * ((enemy.moving and enemy.speed or 0) / 6 + (enemy.moving and 0.4 or 0.12))
	if ClipPlayer.apply(enemy.model, enemy.moving and "walk" or "idle", enemy.clipTime) then return end
	local moving = enemy.moving
	if moving then enemy.phase += dt * 7.5 end
	local swing = moving and math.sin(enemy.phase) or 0
	local swing2 = moving and math.sin(enemy.phase + math.pi) or 0
	if body.LeftHip then body.LeftHip.Transform = CFrame.Angles(swing * 0.5, 0, 0) end
	if body.RightHip then body.RightHip.Transform = CFrame.Angles(swing2 * 0.5, 0, 0) end
	if body.LeftKnee then body.LeftKnee.Transform = CFrame.Angles(math.max(0, -swing) * 0.6, 0, 0) end
	if body.RightKnee then body.RightKnee.Transform = CFrame.Angles(math.max(0, -swing2) * 0.6, 0, 0) end
	if body.LeftShoulder then body.LeftShoulder.Transform = CFrame.Angles(swing2 * 0.35, 0, math.rad(6)) end
	if body.RightShoulder then body.RightShoulder.Transform = CFrame.Angles(swing * 0.35, 0, math.rad(-6)) end
end

local function leak(plot, enemy)
	local def = enemy.def
	plot:damageRating(def.leak or 5)
	if def.steal and def.steal > 0 then
		local taken = math.min(plot.cash, def.steal)
		plot.cash -= taken
	end
	remove(plot, enemy)
end

local function pickShelf(plot, enemy)
	if enemy.def.target ~= "shelf" then return nil end
	local best, bestDistance = nil, math.huge
	for _, slot in ipairs(Catalogs.Data.ShelfSlots) do
		local data = plot.shelves[slot.id]
		if data and data.stock > 0 then
			local point = plot:world(slot.x, 2, slot.z)
			local distance = (point - enemy.position).Magnitude
			if distance < bestDistance then
				best, bestDistance = slot.id, distance
			end
		end
	end
	return best
end

function Enemy.update(plot, enemy, dt)
	if not enemy.alive then return end
	local now = os.clock()
	enemy.moving = false

	if now < enemy.stunUntil then
		pose(enemy, dt)
		return
	end

	if now < enemy.fearUntil then
		enemy.position = enemy.position + Vector3.new(0, 0, 1.2 * dt)
		face(enemy, enemy.position + Vector3.new(0, 0, 1))
		pose(enemy, dt)
		return
	end

	-- Boss abilities.
	if enemy.isBossKind then
		local def = enemy.def
		if def.buff and now >= enemy.abilityAt then
			enemy.abilityAt = now + 1
			for _, other in pairs(plot.enemies) do
				if other ~= enemy and (other.position - enemy.position).Magnitude < def.buff then
					other.buffUntil = now + 0.6
				end
			end
		end
		if def.summon and now >= enemy.abilityAt then
			enemy.abilityAt = now + def.summon
			for _ = 1, 4 do
				local raccoon = Enemy.spawn(plot, "raccoon", { staff = false })
				if raccoon then
					raccoon.position = enemy.position + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
					raccoon.route = { enemy.position + Vector3.new(math.random(-2, 2), 0, 4) }
					for index = enemy.index, #enemy.route do table.insert(raccoon.route, enemy.route[index]) end
				end
			end
		end
		if def.disable and now >= (enemy.disableAt or 0) then
			enemy.disableAt = now + def.disable
			local candidates = {}
			for _, tower in pairs(plot.towers) do
				if tower.model then table.insert(candidates, tower) end
			end
			if #candidates > 0 then
				local target = candidates[math.random(1, #candidates)]
				target.disabledUntil = now + 5
			end
		end
	end

	local speed = enemy.speed
	if now < enemy.slowUntil then speed *= 0.7 end
	if now < enemy.buffUntil then speed *= 1.3 end

	if enemy.mode == "path" then
		if not enemy.shelf and enemy.def.target == "shelf" and not enemy.raccoon then
			enemy.shelf = pickShelf(plot, enemy)
		elseif not enemy.shelf and enemy.raccoon then
			enemy.shelf = pickShelf(plot, enemy)
		end
		if enemy.shelf then
			local slot = Catalogs.SlotById[enemy.shelf]
			local shelfPoint = plot:world(slot.x, 2, slot.z)
			local current = enemy.route[enemy.index]
			if current and (shelfPoint - enemy.position).Magnitude < 9 then
				enemy.mode = "steal"
				enemy.stealAt = now
			end
		end
		local waypoint = enemy.route[enemy.index]
		if not waypoint then
			leak(plot, enemy)
			return
		end
		enemy.moving = true
		face(enemy, waypoint)
		if moveTowards(enemy, waypoint, speed, dt) then
			enemy.index += 1
			if enemy.index > #enemy.route then
				leak(plot, enemy)
				return
			end
		end
		enemy.model:PivotTo(CFrame.lookAt(enemy.position, enemy.position + CFrame.lookAt(enemy.position, waypoint).LookVector))
	elseif enemy.mode == "steal" then
		local slot = Catalogs.SlotById[enemy.shelf]
		local shelfPoint = plot:world(slot.x, 2, slot.z)
		enemy.moving = true
		face(enemy, shelfPoint)
		if moveTowards(enemy, shelfPoint, speed, dt) then
			if not enemy.took then
				enemy.took = true
				local stolen = plot:takeFromShelf(enemy.shelf, math.random(1, 3))
				if stolen then
					enemy.stolenCash = stolen.units * stolen.sale
					plot:damageRating(0.5)
				end
			end
			if now >= (enemy.grabAt or 0) then
				if not enemy.grabAt then
					enemy.grabAt = now + 0.9
				else
					enemy.mode = "flee"
					enemy.route = { plot.doorPoint + Vector3.new(0, 2, 0) }
					enemy.index = 1
				end
			end
		end
		enemy.model:PivotTo(CFrame.lookAt(enemy.position, enemy.position + CFrame.lookAt(enemy.position, shelfPoint).LookVector))
	elseif enemy.mode == "flee" then
		local waypoint = enemy.route[enemy.index] or (plot.doorPoint + Vector3.new(0, 2, 0))
		enemy.moving = true
		face(enemy, waypoint)
		if moveTowards(enemy, waypoint, speed * 1.15, dt) then
			remove(plot, enemy)
			return
		end
		enemy.model:PivotTo(CFrame.lookAt(enemy.position, enemy.position + CFrame.lookAt(enemy.position, waypoint).LookVector))
	end

	pose(enemy, dt)
end

function Enemy.clear(plot)
	for _, enemy in pairs(plot.enemies) do
		if enemy.model then enemy.model:Destroy() end
	end
	plot.enemies = {}
	plot.boss = nil
end

return Enemy
