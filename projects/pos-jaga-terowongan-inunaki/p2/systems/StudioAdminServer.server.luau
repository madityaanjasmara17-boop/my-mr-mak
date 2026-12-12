if not game:GetService("RunService"):IsStudio() then script:Destroy() return end
-- STUDIO_ONLY_ADMIN_PANEL
-- ServerScriptService/InunakiServer/StudioAdminServer.server.luau
-- Mirrored at projects/pos-jaga-terowongan-inunaki/studio-only/P2_StudioAdminServer.luau
-- Studio-Only Admin Panel Backend for "Pos Jaga: Terowongan Inunaki" Place 2.
-- Tagged "StudioOnly" via CollectionService. NEVER ships to published live servers.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

-- Double safety guard (also removes any stray StudioOnly instances outside Studio)
if not RunService:IsStudio() then
	for _, item in CollectionService:GetTagged("StudioOnly") do
		if item ~= script then
			item:Destroy()
		end
	end
	script:Destroy()
	return
end

CollectionService:AddTag(script, "StudioOnly")

local SharedFolder = ReplicatedStorage:WaitForChild("InunakiShared")
local RemotesFolder = SharedFolder:WaitForChild("Remotes")
local AdminActionRemote = RemotesFolder:WaitForChild("AdminAction") :: RemoteEvent
CollectionService:AddTag(AdminActionRemote, "StudioOnly")

local BindablesFolder = ServerStorage:WaitForChild("InunakiBindables")
local AdminBridge = BindablesFolder:WaitForChild("AdminBridge") :: BindableFunction

local ALLOWED_COMMANDS: { [string]: boolean } = {
	JumpDay = true,
	SetDay = true,
	JumpObjective = true,
	SetObjective = true,
	SkipPuzzle = true,
	TeleportRoom = true,
	ToggleEntities = true,
	TriggerCutscene = true,
	TriggerEnding = true,
	SimulateRevive = true,
	TestRevive = true,
	SimulateReturnLobby = true,
	ReturnToLobby = true,
	RestoreStats = true,
	GrantAllItems = true,
	ResetSession = true,
}

AdminActionRemote.OnServerEvent:Connect(function(player: Player, payload: any)
	if not RunService:IsStudio() then
		return
	end
	if type(payload) ~= "table" then
		return
	end

	local cmd = tostring(payload.action or payload.command or "")
	if not ALLOWED_COMMANDS[cmd] then
		AdminActionRemote:FireClient(player, {
			ok = false,
			action = cmd,
			message = `Perintah Studio Admin tidak dikenal: {cmd}`,
		})
		return
	end

	-- Mark session as Studio Admin tested so live DataStore saves are never polluted
	player:SetAttribute("StudioAdminUsed", true)

	local callOk, resultOk, resultMessage = pcall(function()
		return AdminBridge:Invoke(player, cmd, payload)
	end)

	if not callOk then
		AdminActionRemote:FireClient(player, {
			ok = false,
			action = cmd,
			message = `AdminBridge error: {tostring(resultOk)}`,
		})
		return
	end

	AdminActionRemote:FireClient(player, {
		ok = resultOk == true,
		action = cmd,
		message = tostring(resultMessage or "Selesai"),
	})
end)

print("[StudioAdminServer] Studio-Only Admin Panel Backend ready (tagged StudioOnly).")
