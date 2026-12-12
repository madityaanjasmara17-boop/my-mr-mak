-- Nasi Goreng KM 13 lobby — server entry point.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

Net.setup()

local Debug = require(script.Debug)
local Level = require(script.Level)
local Parties = require(script.Parties)

Level.build()
Level.applyLighting()
Parties.init()
Debug.setup(Parties)

print("[Lobby] server ready")
