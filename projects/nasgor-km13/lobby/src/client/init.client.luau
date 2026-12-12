-- Nasi Goreng KM 13 lobby — client entry point: remotes, tent signs and the party panel.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared:WaitForChild("Net"))

local Lang = require(script.Lang)
local Panel = require(script.Panel)
local Tents = require(script.Tents)

local player = Players.LocalPlayer
local action = Net.event("Action")

local function send(name: string, arg: any?)
	action:FireServer(name, arg)
end

local function invite()
	local ok, can = pcall(SocialService.CanSendGameInviteAsync, SocialService, player)
	if ok and can then
		pcall(SocialService.PromptGameInvite, SocialService, player)
	else
		Panel.notice(Lang.t("Undangan tidak tersedia di sini."))
	end
end

local lobby = Workspace:WaitForChild("Lobby")
Panel.build(send, invite)

-- The cart's brand line stays Indonesian; the big sign's subtitle follows the language.
local sub = lobby:FindFirstChild("Sub", true)
if sub and sub:IsA("TextLabel") then
	sub.Text = Lang.t(sub.Text)
end

local function apply(parties: { any })
	Tents.set(parties)
	Panel.set(parties)
end

local synced = false
Net.event("Sync").OnClientEvent:Connect(function(parties)
	synced = true
	apply(parties)
end)
Net.event("Notice").OnClientEvent:Connect(function(message: string, ...)
	Panel.notice(Lang.t(message, ...))
end)

task.spawn(function()
	local ok, parties = pcall(function()
		return Net.func("State"):InvokeServer()
	end)
	-- a Sync that arrived in the meantime is newer
	if ok and type(parties) == "table" and not synced then
		apply(parties)
	end
end)

RunService.RenderStepped:Connect(function()
	Tents.step()
	Panel.step()
end)
