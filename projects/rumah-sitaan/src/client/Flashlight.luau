-- Flashlights. Your own beam hangs from the camera with a little sway; other players'
-- beams follow their head and look direction. The beam flickers when a Penunggu is close
-- (a warning, not a jumpscare), fades as the battery runs out and is shorter in fog.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)

local Flashlight = {}

local player = Players.LocalPlayer
local beamPart: Part? = nil
local spot: SpotLight? = nil
local glow: PointLight? = nil
local sway = CFrame.identity
local others: { [Model]: { part: Part, light: SpotLight } } = {}
Flashlight.flickering = false

local function ensure()
	if beamPart and beamPart.Parent then
		return
	end
	local p = Instance.new("Part")
	p.Name = "RSFlashlight"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Parent = Workspace.CurrentCamera
	local s = Instance.new("SpotLight")
	s.Face = Enum.NormalId.Front
	s.Angle = 46
	s.Range = 46
	s.Brightness = 2.2
	s.Color = Color3.fromRGB(255, 240, 214)
	s.Shadows = true
	s.Enabled = false
	s.Parent = p
	-- a faint spill so nearby walls are not pitch black
	local g = Instance.new("PointLight")
	g.Range = 7
	g.Brightness = 0.35
	g.Color = Color3.fromRGB(255, 236, 200)
	g.Shadows = false
	g.Enabled = false
	g.Parent = p
	beamPart, spot, glow = p, s, g
end

local function otherLight(char: Model): { part: Part, light: SpotLight }
	local entry = others[char]
	if entry and entry.part.Parent then
		return entry
	end
	local p = Instance.new("Part")
	p.Name = "RSOtherLight"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.Parent = Workspace.CurrentCamera
	local s = Instance.new("SpotLight")
	s.Face = Enum.NormalId.Front
	s.Angle = 46
	s.Range = 40
	s.Brightness = 1.8
	s.Color = Color3.fromRGB(255, 240, 214)
	s.Shadows = true
	s.Parent = p
	entry = { part = p, light = s }
	others[char] = entry
	return entry
end

function Flashlight.start()
	RunService.RenderStepped:Connect(function(dt)
		ensure()
		local cam = Workspace.CurrentCamera
		local me = State.self or {}
		local on = me.light == true and (State.mode == "Night")
		local s = spot :: SpotLight
		local g = glow :: PointLight
		local p = beamPart :: Part
		if cam then
			-- the beam lags the camera a little, like a hand
			local target = cam.CFrame * CFrame.new(0.35, -0.35, -1.5)
			sway = sway:Lerp(target, math.clamp(dt * 14, 0, 1))
			p.CFrame = sway
		end
		local battery = me.battery or 180
		local max = me.batteryMax or 180
		local strong = me.strong == true
		local fog = State.night and State.night.fog
		local frac = math.clamp(battery / math.max(max, 1), 0, 1)
		local brightness = (if strong then 3.2 else 2.2) * (if frac < 0.2 then 0.4 + frac * 3 else 1)
		local range = (if strong then 62 else 46) * (if fog then 0.6 else 1)
		-- flicker when a ghost is near
		local near = Audio.ghostNear()
		local flicker = false
		if on and near < 18 then
			local chance = (18 - near) / 18
			flicker = math.random() < chance * 0.35
		end
		Flashlight.flickering = flicker
		s.Enabled = on and not flicker
		g.Enabled = on and not flicker
		s.Brightness = brightness
		s.Range = range
		-- your own body casts no shadow for you (the beam starts beside it)
		local myChar = player.Character
		if myChar and myChar:GetAttribute("RSNoShadow") ~= true then
			myChar:SetAttribute("RSNoShadow", true)
			for _, d in myChar:GetDescendants() do
				if d:IsA("BasePart") then
					d.CastShadow = false
				end
			end
			myChar.DescendantAdded:Connect(function(d)
				if d:IsA("BasePart") then
					d.CastShadow = false
				end
			end)
		end
		-- other players
		for _, other in Players:GetPlayers() do
			if other ~= player then
				local char = other.Character
				local head = char and char:FindFirstChild("Head") :: BasePart?
				if char and head then
					local lit = char:GetAttribute("Light") == true and State.mode == "Night"
					if lit or others[char] then
						local entry = otherLight(char)
						local look: Vector3 = char:GetAttribute("Look") or head.CFrame.LookVector
						entry.part.CFrame = CFrame.lookAt(head.Position + Vector3.new(0, -0.3, 0), head.Position + look * 10)
						entry.light.Enabled = lit and not (near < 18 and math.random() < 0.2)
						entry.light.Range = if fog then 26 else 40
					end
				end
			end
		end
		for char, entry in others do
			if not char.Parent then
				entry.part:Destroy()
				others[char] = nil
			end
		end
	end)
end

local _ = CollectionService
return Flashlight
