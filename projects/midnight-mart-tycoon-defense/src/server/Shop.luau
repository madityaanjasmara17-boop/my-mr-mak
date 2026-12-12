-- Customers: they walk in, browse a stocked shelf, queue, pay and leave.
-- Saving a sale is the only way cash comes in during the day.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage:WaitForChild("Shared")
local Catalogs = require(shared:WaitForChild("Catalogs"))
local Characters = require(shared:WaitForChild("Characters"))
local ClipPlayer = require(shared:WaitForChild("ClipPlayer"))

local Shop = {}

local MAX_CUSTOMERS = 6
local SPAWN_EVERY = 3

local function joints(model)
	local map = {}
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Motor6D") then map[descendant.Name] = descendant end
	end
	return map
end

local function queueSlot(plot, index)
	local start = plot.queueEnd
	return Vector3.new(start.X, 2, start.Z + (index - 1) * 2.6)
end

local function face(customer, target)
	local pos = customer.position
	local direction = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	if direction.Magnitude < 0.05 then return end
	customer.model:PivotTo(CFrame.lookAt(pos, pos + direction.Unit))
end

local function walk(customer, target, speed, dt)
	local pos = customer.position
	local flat = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	local distance = flat.Magnitude
	if distance < 0.35 then return true end
	local step = math.min(distance, speed * dt)
	local dir = flat.Unit
	customer.position = Vector3.new(pos.X + dir.X * step, 2, pos.Z + dir.Z * step)
	customer.clipTime = (customer.clipTime or 0) + dt * 1.35
	if ClipPlayer.apply(customer.model, "walk", customer.clipTime) then
		return false
	end
	customer.phase += dt * 8
	local swing = math.sin(customer.phase) * 0.45
	local body = customer.joints
	if body.LeftHip then body.LeftHip.Transform = CFrame.Angles(swing, 0, 0) end
	if body.RightHip then body.RightHip.Transform = CFrame.Angles(-swing, 0, 0) end
	if body.LeftShoulder then body.LeftShoulder.Transform = CFrame.Angles(-swing * 0.6, 0, 0) end
	if body.RightShoulder then body.RightShoulder.Transform = CFrame.Angles(swing * 0.6, 0, 0) end
	return false
end

local function leave(customer, speed)
	customer.state = "leave"
	customer.speed = speed or 9
end

function Shop.spawn(plot)
	if #plot.customers >= MAX_CUSTOMERS then return nil end
	local start = plot.doorPoint + Vector3.new(math.random(-3, 3), 0, -2)
	local model = Characters.build("customer", start + Vector3.new(0, 2, 0))
	model.Parent = plot.runtime

	local customer = {
		model = model,
		joints = joints(model),
		position = start + Vector3.new(0, 2, 0),
		state = "enter",
		shelf = nil,
		units = 0,
		sale = 0,
		phase = 0,
		wait = 0,
		scanned = false,
	}
	table.insert(plot.customers, customer)
	return customer
end

function Shop.update(plot, dt)
	local now = os.clock()
	local night = plot.phase == "night" or plot.phase == "closed"
	plot.customerTimer -= dt

	if plot.phase == "day" and not night then
		local tutorialHolds = (not plot.tutorialDone) and (plot.tutorialStep or 1) < 4
		if not tutorialHolds and plot.customerTimer <= 0 then
			plot.customerTimer = SPAWN_EVERY
			Shop.spawn(plot)
		end
	end

	for index = #plot.customers, 1, -1 do
		local customer = plot.customers[index]
		if customer.state == "leave" then
			face(customer, plot.doorPoint)
			if walk(customer, plot.doorPoint, customer.speed or 10, dt) then
				customer.model:Destroy()
				table.remove(plot.customers, index)
			end
		elseif night and customer.state ~= "leave" then
			leave(customer, 12)
		elseif customer.state == "enter" then
			if not customer.shelf then
				local best = plot:bestShelf()
				if best then
					customer.shelf = best.slot
					customer.sale = Catalogs.shelfStats(best.id, best.level).sale
					customer.plan = math.random(1, 3)
				else
					if plot.tutorialDone then plot:damageRating(1) end
					leave(customer, 11)
					customer.angry = true
				end
			end
			if customer.shelf and not customer.angry then
				local slot = Catalogs.SlotById[customer.shelf]
				local point = plot:world(slot.x, 2, slot.z)
				face(customer, point)
				if walk(customer, point, 8, dt) then
					customer.state = "browse"
					customer.wait = now + 1.2
				end
			end
		elseif customer.state == "browse" then
			if now >= customer.wait then
				local taken = plot:takeFromShelf(customer.shelf, customer.plan or 1)
				if taken then
					customer.units = taken.units
					customer.sale = taken.sale
					customer.state = "queue"
				else
					plot:damageRating(1)
					leave(customer, 11)
					customer.angry = true
				end
			end
		elseif customer.state == "queue" then
			local slotIndex = 1
			for i = 1, #plot.customers do
				if plot.customers[i].state == "queue" and plot.customers[i] ~= customer then
					slotIndex += 1
				end
			end
			local target = queueSlot(plot, slotIndex)
			face(customer, target)
			if walk(customer, target, 8, dt) then
				if slotIndex == 1 then
					customer.state = "pay"
					customer.wait = now + (customer.scanned and 1.5 or 4)
				end
			end
		elseif customer.state == "pay" then
			if now >= customer.wait then
				local cash = (customer.units or 1) * (customer.sale or 10)
				plot:addCash(cash, "sale")
				plot.lastSale = cash
				if plot.onSale then plot.onSale(cash) end
				leave(customer, 10)
			end
		end
	end
end

function Shop.scan(plot)
	local front = nil
	for _, customer in ipairs(plot.customers) do
		if customer.state == "pay" and not customer.scanned then
			if not front or customer.wait > front.wait then front = customer end
		end
	end
	if front then
		front.scanned = true
		front.wait = os.clock() + 1.5
		return true
	end
	return false
end

function Shop.clear(plot)
	for _, customer in ipairs(plot.customers) do
		if customer.model then customer.model:Destroy() end
	end
	plot.customers = {}
end

return Shop
