-- Rumah Sitaan: Setoran Tengah Malam — server entry point.

local CollectionService = game:GetService("CollectionService")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)

Players.CharacterAutoLoads = false
StarterPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
StarterPlayer.CharacterWalkSpeed = Config.SPEED.walk
StarterPlayer.CharacterUseJumpPower = true
StarterPlayer.CharacterJumpPower = 0
StarterPlayer.EnableMouseLockOption = false

Net.setup()

-- Collision groups: players pass through each other (four in a corridor or a cab), ghosts
-- pass through players (the grab is scripted) and the cage door, an Arwah through doors.
for _, group in { "Player", "Ghost", "Arwah", "Door", "Cage" } do
	pcall(PhysicsService.RegisterCollisionGroup, PhysicsService, group)
end
PhysicsService:CollisionGroupSetCollidable("Player", "Player", false)
PhysicsService:CollisionGroupSetCollidable("Ghost", "Player", false)
PhysicsService:CollisionGroupSetCollidable("Ghost", "Ghost", false)
PhysicsService:CollisionGroupSetCollidable("Ghost", "Cage", false)
PhysicsService:CollisionGroupSetCollidable("Ghost", "Arwah", false)
PhysicsService:CollisionGroupSetCollidable("Arwah", "Door", false)
PhysicsService:CollisionGroupSetCollidable("Arwah", "Player", false)
PhysicsService:CollisionGroupSetCollidable("Arwah", "Arwah", false)

local Level = require(script.Level)
local Crew = require(script.Crew)
local Profile = require(script.Profile)
local Night = require(script.Night)
local Run = require(script.Run)
local Loot = require(script.Loot)
local Hiding = require(script.Hiding)
local Haunt = require(script.Haunt)
local Interact = require(script.Interact)
local Gear = require(script.Gear)
local GhostModels = require(script.GhostModels)
local Leaderboard = require(script.Leaderboard)
local Debug = require(script.Debug)

local Mirrors = require(script.Mirrors)
local Plafon = require(script.Plafon)
local Final = require(script.Final)
local Lobby = require(script.Lobby)
local Tutorial = require(script.Tutorial)
local Cosmetics = require(script.Cosmetics)
local Analytics = require(script.Analytics)
local Disturb = require(script.Disturb)

local GHOSTS = {
	BuKos = require(script.GhostBuKos),
	Penjahit = require(script.GhostPenjahit),
	Cermin = require(script.GhostCermin),
	Hitam = require(script.GhostHitam),
	Plafon = require(script.GhostPlafon),
	Juragan = require(script.GhostJuragan),
	Sentosa = require(script.GhostSentosa),
}

Level.build()
Level.applyLighting()
local houses = Level.index()

for _, house in houses do
	for _, d in house.doors do
		d.panel.CollisionGroup = if d.cage then "Cage" else "Door"
	end
end

local ctx = {
	Houses = houses,
	Night = Night,
	Run = Run,
	Loot = Loot,
	Hiding = Hiding,
	Haunt = Haunt,
	Ghosts = Haunt,
	Crew = Crew,
	Profile = Profile,
	Leaderboard = Leaderboard,
	GhostModules = GHOSTS,
	Mirrors = Mirrors,
	Disturb = Disturb,
	Plafon = Plafon,
	Final = Final,
	Lobby = Lobby,
	Tutorial = Tutorial,
	Cosmetics = Cosmetics,
	Analytics = Analytics,
}
for id, module in GHOSTS do
	Haunt.register(id, module)
end
for _, module in { Night, Run, Loot, Hiding, Gear, Disturb, Final, Lobby, Tutorial } do
	module.init(ctx)
end
Interact.init(ctx)
Debug.init(ctx)

task.spawn(GhostModels.prebuild)

-- The pick-up seats: getting out (jump) puts the player back on the street.
for _, seat in CollectionService:GetTagged("CabSeat") do
	if seat:IsA("Seat") then
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			if seat.Occupant then
				return
			end
			for _, s in Crew.list() do
				if s.seat == seat then
					s.seat = nil
					seat.Disabled = true
					if s.status == "cab" then
						s.status = "alive"
					end
					Crew.pushSelf(s)
					Crew.push(s.player, "Fx", { kind = "cab", on = false })
				end
			end
		end)
	end
end

-------------------------------------------------------------------------------------------
-- Players and characters
-------------------------------------------------------------------------------------------
local started = false

local function setupCharacter(player: Player, char: Model)
	local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
	if not hum then
		return
	end
	hum.BreakJointsOnDeath = false
	hum.RequiresNeck = false
	hum.JumpPower = 0
	hum.UseJumpPower = true
	hum.WalkSpeed = Config.SPEED.walk
	hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
	hum.NameDisplayDistance = 0
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") then
			p.CollisionGroup = "Player"
		end
	end
	char.DescendantAdded:Connect(function(p)
		if p:IsA("BasePart") then
			p.CollisionGroup = if char:GetAttribute("Arwah") then "Arwah" else "Player"
		end
	end)
	local s = Crew.get(player)
	if not s then
		return
	end
	task.defer(function()
		if Lobby.active then
			Lobby.playerAdded(player)
		elseif Night.active and Crew.inNight(s) then
			char:PivotTo(Night.house.points.Arrive * CFrame.new(0, 3, 0))
		else
			Run.placeInGudang(s)
		end
	end)
end

local function onPlayer(player: Player)
	Analytics.joined(player)
	Profile.load(player)
	local s = Crew.add(player)
	player.CharacterAdded:Connect(function(char)
		setupCharacter(player, char)
	end)
	player:LoadCharacter()
	if Night.active then
		-- joins mid-night: waits in the warehouse for the next night
		s.status = "away"
		Crew.push(player, "Mode", { mode = "Waiting" })
	elseif not started then
		started = true
		if Lobby.isLobby() then
			Lobby.start()
		else
			Run.enterGudang()
		end
	elseif Lobby.active then
		Lobby.playerAdded(player)
	else
		Crew.push(player, "Mode", { mode = Run.state.phase })
		Run.push()
		if Run.state.phase == "Taksir" then
			Run.pushTaksir()
		end
	end
	Crew.pushSelf(s)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	task.spawn(onPlayer, p)
end

Players.PlayerRemoving:Connect(function(player)
	Lobby.playerRemoving(player)
	local s = Crew.get(player)
	if s then
		if Night.active then
			local char = player.Character
			if char then
				Loot.dropAll(s, char:GetPivot().Position)
			end
			if s.hide then
				s.hide:SetAttribute("Occupant", nil)
			end
		end
		Crew.remove(player)
	end
	Profile.release(player)
	Analytics.left(player)
	if Run.state.phase == "Gudang" then
		Run.push()
		Run.checkDepart()
	elseif Run.state.phase == "Taksir" and Run.state.taksir then
		Run.state.taksir.done[player] = nil
	end
end)

game:BindToClose(function()
	Profile.releaseAll(Players:GetPlayers())
end)

local _ = Workspace
