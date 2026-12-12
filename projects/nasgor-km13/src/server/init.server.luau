-- Nasi Goreng KM 13 — server entry point.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Notes = require(ReplicatedStorage.Shared.Notes)

Players.CharacterAutoLoads = false
StarterPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
StarterPlayer.CharacterWalkSpeed = 10
StarterPlayer.CharacterUseJumpPower = true
StarterPlayer.CharacterJumpPower = 0
StarterPlayer.EnableMouseLockOption = false

Net.setup()

for _, group in { "NPC", "Player" } do
	pcall(PhysicsService.RegisterCollisionGroup, PhysicsService, group)
end
PhysicsService:CollisionGroupSetCollidable("NPC", "NPC", false)
PhysicsService:CollisionGroupSetCollidable("NPC", "Player", false)
-- players walk through each other: up to four share the space behind the cart
PhysicsService:CollisionGroupSetCollidable("Player", "Player", false)

local Level = require(script.Level)
local Actors = require(script.Actors)
local State = require(script.State)
local Game = require(script.Game)
local Director = require(script.Director)
local Stall = require(script.Stall)
local Env = require(script.Env)
local Night7 = require(script.Night7)
local Road = require(script.Road)
local Data = require(script.Data)
local Debug = require(script.Debug)
local Shop = require(script.Shop)

Level.build()
Level.applyLighting()
Actors.build()

local ctx = {
	Game = Game,
	Director = Director,
	Stall = Stall,
	Env = Env,
	Night7 = Night7,
	Road = Road,
	Actors = Actors,
	Level = Level,
	Shop = Shop,
}
for _, module in { Game, Director, Stall, Env, Night7, Road } do
	module.init(ctx)
end
Stall.reset()
Shop.init(function(player)
	State.pushTo(player, "Shop", Shop.catalog(player))
	Actors.buildForPlayer(player, Shop.owns("CelemekBatik", player))
end)

-- Notes and the secret drawer
local km13 = Workspace:WaitForChild("KM13")
for n = 1, 7 do
	local paper = km13:FindFirstChild("Catatan" .. n, true)
	local prompt = paper and paper:FindFirstChild("Prompt") :: ProximityPrompt?
	if prompt then
		prompt.Triggered:Connect(function(player)
			if State.isMember(player) then
				Game.takeNote(n, player)
			end
		end)
	end
end
local secret = km13:FindFirstChild("LaciRahasia", true)
local secretPrompt = secret and secret:FindFirstChild("Prompt") :: ProximityPrompt?
if secretPrompt then
	secretPrompt.Triggered:Connect(function(player)
		if State.isMember(player) and State.notes[7] then
			State.flags.letter = true
			State.sfx("paper")
			State.pushTo(player, "Doc", Notes.PERJANJIAN)
		end
	end)
end

Net.event("Intent").OnServerEvent:Connect(Game.intent)
Net.func("Profile").OnServerInvoke = Game.profileFor

local function onPlayer(player: Player)
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	Game.onPlayer(player)
end
Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayer, player)
end
Players.PlayerRemoving:Connect(Game.onLeave)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		Data.save(player)
	end
	task.wait(2)
end)

RunService.Heartbeat:Connect(function(dt)
	local ok, err = pcall(Game.update, dt)
	if not ok then
		warn("[KM13] update:", err)
	end
end)

Debug.setup(ctx)
print("[KM13] server ready")
