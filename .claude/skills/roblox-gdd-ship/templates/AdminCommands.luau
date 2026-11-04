-- STUDIO_ONLY_ADMIN_PANEL
-- Commands of the Studio-only admin panel. Add one command for every system in the GDD:
-- money, levels, waves, enemies, items, every game pass and developer product, win, lose,
-- restart the tutorial, jump to a tutorial step.
-- Call the game's own server functions, so the panel tests the real code.
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local function humanoid(player: Player): Humanoid
	local character = player.Character
	local found = character and character:FindFirstChildOfClass("Humanoid")
	assert(found, "No character yet")
	return found
end

local function number(value: any): number
	return assert(tonumber(value), "Enter a number")
end

return {
	{
		id = "heal",
		group = "Player",
		label = "Full health",
		run = function(player)
			local h = humanoid(player)
			h.Health = h.MaxHealth
			return `Health {h.Health}`
		end,
	},
	{
		id = "god",
		group = "Player",
		label = "God mode on/off",
		run = function(player)
			local character = assert(player.Character, "No character yet")
			local shield = character:FindFirstChild("StudioAdminShield")
			if shield then
				shield:Destroy()
				return "God mode off"
			end
			shield = Instance.new("ForceField")
			shield.Name = "StudioAdminShield"
			shield.Parent = character
			return "God mode on"
		end,
	},
	{
		id = "speed",
		group = "Player",
		label = "Walk speed",
		input = "16",
		run = function(player, value)
			local h = humanoid(player)
			h.WalkSpeed = number(value)
			return `Walk speed {h.WalkSpeed}`
		end,
	},
	{
		id = "jump",
		group = "Player",
		label = "Jump height",
		input = "7.2",
		run = function(player, value)
			local h = humanoid(player)
			h.UseJumpPower = false
			h.JumpHeight = number(value)
			return `Jump height {h.JumpHeight}`
		end,
	},
	{
		id = "respawn",
		group = "Player",
		label = "Respawn",
		run = function(player)
			player:LoadCharacter()
			return "Respawned"
		end,
	},
	{
		id = "kill",
		group = "Player",
		label = "Kill me",
		run = function(player)
			humanoid(player).Health = 0
			return "Killed"
		end,
	},
	{
		id = "tospawn",
		group = "World",
		label = "Teleport to spawn",
		run = function(player)
			local character = assert(player.Character, "No character yet")
			local spawnPoint = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
			assert(spawnPoint, "No SpawnLocation in Workspace")
			character:PivotTo(spawnPoint.CFrame + Vector3.new(0, 5, 0))
			return `Moved to {spawnPoint.Name}`
		end,
	},
	{
		id = "clock",
		group = "World",
		label = "Time of day (0-24)",
		input = "14",
		run = function(_, value)
			Lighting.ClockTime = number(value)
			return `Clock {Lighting.ClockTime}`
		end,
	},
	-- Game commands go here, for example:
	-- {
	-- 	id = "money",
	-- 	group = "Economy",
	-- 	label = "Add money",
	-- 	input = "1000",
	-- 	run = function(player, value)
	-- 		Economy.add(player, number(value))
	-- 		return "Money added"
	-- 	end,
	-- },
}
