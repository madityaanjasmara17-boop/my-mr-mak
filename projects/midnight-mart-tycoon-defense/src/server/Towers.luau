-- Towers: targeting, firing, status effects, barricade damage.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Enemy = require(script.Parent:WaitForChild("Enemy"))

local Towers = {}

local function statFor(tower)
	return Catalogs.towerStats(tower.id, tower.level)
end

local function enemyList(plot)
	local list = {}
	for _, enemy in pairs(plot.enemies) do
		if enemy.alive then table.insert(list, enemy) end
	end
	return list
end

local function pickTarget(plot, tower, range)
	local best, bestScore = nil, math.huge
	for _, enemy in pairs(plot.enemies) do
		if enemy.alive then
			local distance = (enemy.position - tower.position).Magnitude
			if distance <= range then
				local score = distance - (os.clock() < enemy.markUntil and 40 or 0)
				if score < bestScore then
					best, bestScore = enemy, score
				end
			end
		end
	end
	return best
end

local function tracer(plot, from, to, color)
	local distance = (to - from).Magnitude
	local p = Instance.new("Part")
	p.Name = "Tracer"
	p.Size = Vector3.new(0.18, 0.18, distance)
	p.CFrame = CFrame.lookAt((from + to) / 2, to)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.15
	p.Parent = plot.runtime
	task.delay(0.09, function()
		if p then p:Destroy() end
	end)
end

function Towers.place(plot, padId, towerId)
	local pad = Catalogs.PadById[padId]
	if not pad then return false, "Pad tidak ada" end
	if plot.towers[padId] then return false, "Pad sudah dipakai" end
	local model = plot:buildTowerModel(padId, towerId, 1)
	if not model then return false, "Menara tidak dikenal" end
	local def = Catalogs.TowerById[towerId]
	plot.towers[padId] = {
		pad = padId,
		id = towerId,
		level = 1,
		model = model,
		position = plot:world(pad.x, 1, pad.z),
		hp = def.hp or 0,
		maxHp = def.hp or 0,
		nextShot = 0,
		armedAt = 0,
		disabledUntil = 0,
	}
	return true
end

function Towers.upgrade(plot, padId)
	local tower = plot.towers[padId]
	if not tower then return false, "Tidak ada menara" end
	if tower.level >= 3 then return false, "Sudah level 3" end
	local cost = Catalogs.towerUpgradeCost(tower.id, tower.level)
	if not cost or not plot:spend(cost) then return false, "Uang tidak cukup" end
	tower.level += 1
	tower.model:Destroy()
	tower.model = plot:buildTowerModel(padId, tower.id, tower.level)
	local def = Catalogs.TowerById[tower.id]
	tower.maxHp = (def.hp or 0) * (1 + 0.4 * (tower.level - 1))
	tower.hp = tower.maxHp
	return true, tower.level
end

function Towers.sell(plot, padId)
	local tower = plot.towers[padId]
	if not tower then return false, "Tidak ada menara" end
	local value = Catalogs.towerSellValue(tower.id, tower.level)
	if tower.model then tower.model:Destroy() end
	plot.towers[padId] = nil
	plot:addCash(value, "sell")
	return true, value
end

function Towers.update(plot, dt)
	local now = os.clock()
	for _, enemy in pairs(plot.enemies) do
		if enemy.alive and not enemy.raccoon then
			for _, tower in pairs(plot.towers) do
				if tower.id == "barricade" and tower.hp > 0 then
					if (enemy.position - tower.position).Magnitude < 5 then
						tower.hp -= 30 * dt
						enemy.stunUntil = math.max(enemy.stunUntil, now + 0.2)
						if tower.hp <= 0 then
							if tower.model then tower.model:Destroy() end
							plot.towers[tower.pad] = nil
						end
					end
				end
			end
		end
	end

	for _, tower in pairs(plot.towers) do
		if tower.disabledUntil and now < tower.disabledUntil then
			-- Inspector disabled this tower.
		elseif tower.id ~= "barricade" then
			local stats = statFor(tower)
			if stats then
				if tower.id == "fan" then
					if now >= tower.nextShot then
						tower.nextShot = now + 0.25
						for _, enemy in pairs(plot.enemies) do
							if enemy.alive and (enemy.position - tower.position).Magnitude <= stats.range then
								Enemy.applyStatus(plot, enemy, "slow", 1)
								Enemy.damage(plot, enemy, stats.damage * 0.25, tower)
							end
						end
					end
				elseif tower.id == "scanner" then
					if now >= tower.nextShot then
						tower.nextShot = now + 1
						local target = pickTarget(plot, tower, stats.range)
						if target then
							Enemy.applyStatus(plot, target, "mark", stats.mark or 6)
							tracer(plot, tower.position + Vector3.new(0, 3, 0), target.position, Color3.fromRGB(123, 255, 176))
						end
					end
				elseif tower.id == "mop" then
					if now >= (tower.armedAt or 0) then
						local target = pickTarget(plot, tower, stats.range)
						if target then
							Enemy.damage(plot, target, stats.damage, tower)
							Enemy.applyStatus(plot, target, "stun", stats.stun or 2)
							tower.armedAt = now + (stats.rate or 8)
						end
					end
				elseif tower.id == "speaker" then
					if now >= tower.nextShot then
						tower.nextShot = now + (stats.rate or 3)
						for _, enemy in pairs(plot.enemies) do
							if enemy.alive and (enemy.position - tower.position).Magnitude <= stats.range then
								Enemy.damage(plot, enemy, stats.damage, tower)
								if not enemy.isBossKind then
									Enemy.applyStatus(plot, enemy, "fear", 0.8)
								end
							end
						end
					end
				elseif tower.id == "guard" then
					if now >= tower.nextShot then
						tower.nextShot = now + (1 / math.max(0.1, stats.rate or 1))
						local best, bestDistance = nil, 6
						for _, enemy in pairs(plot.enemies) do
							local distance = (enemy.position - tower.position).Magnitude
							if enemy.alive and distance < bestDistance then
								best, bestDistance = enemy, distance
							end
						end
						if best then
							Enemy.damage(plot, best, stats.damage, tower)
							tracer(plot, tower.position + Vector3.new(0, 3, 0), best.position, Color3.fromRGB(255, 220, 120))
						end
					end
				else -- soda turret and anything else with a single target
					if now >= tower.nextShot then
						tower.nextShot = now + (1 / math.max(0.1, stats.rate or 1))
						local target = pickTarget(plot, tower, stats.range)
						if target then
							Enemy.damage(plot, target, stats.damage, tower)
							tracer(plot, tower.position + Vector3.new(0, 4, 0), target.position, Color3.fromRGB(255, 120, 110))
						end
					end
				end
			end
		end
	end
end

function Towers.clear(plot)
	for padId, tower in pairs(plot.towers) do
		if tower.model then tower.model:Destroy() end
		plot.towers[padId] = nil
	end
end

return Towers
