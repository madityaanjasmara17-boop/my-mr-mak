-- Nyonya in the glass: a haunted mirror (attribute Haunted) shows her standing behind
-- you in a dim reflection, drawn with a ViewportFrame on the mirror's face. The Fog
-- attribute (how long someone has stared) mists the glass over.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local MirrorFx = {}

local active: { [BasePart]: { gui: SurfaceGui, fog: Frame, model: Model, cam: Camera } } = {}

local function surfaceFor(part: BasePart): { gui: SurfaceGui, fog: Frame, model: Model, cam: Camera }?
	local templates = ReplicatedStorage:FindFirstChild("RSGhostTemplates")
	local template = templates and templates:FindFirstChild("Cermin") :: Model?
	if not template then
		return nil
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "RSReflection"
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.Brightness = 1.2
	gui.CanvasSize = Vector2.new(200, math.floor(200 * part.Size.Y / math.max(part.Size.X, 0.1)))
	gui.AlwaysOnTop = false
	gui.Adornee = part
	gui.Parent = part
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromScale(1, 1)
	vp.BackgroundColor3 = Color3.fromRGB(26, 30, 32)
	vp.BackgroundTransparency = 0.15
	vp.Ambient = Color3.fromRGB(90, 96, 110)
	vp.LightColor = Color3.fromRGB(150, 160, 190)
	vp.LightDirection = Vector3.new(0.2, -1, -0.4)
	vp.ImageTransparency = 0.1
	vp.Parent = gui
	local model = template:Clone()
	model:PivotTo(CFrame.new(0, 3, 0))
	model.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = 34
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 4.4, -7.5), Vector3.new(0, 3.9, 0))
	cam.Parent = vp
	vp.CurrentCamera = cam
	local fog = Instance.new("Frame")
	fog.Size = UDim2.fromScale(1, 1)
	fog.BackgroundColor3 = Color3.fromRGB(220, 226, 230)
	fog.BackgroundTransparency = 1
	fog.BorderSizePixel = 0
	fog.Parent = gui
	return { gui = gui, fog = fog, model = model, cam = cam }
end

local function clear(part: BasePart)
	local e = active[part]
	if e then
		e.gui:Destroy()
		active[part] = nil
	end
end

function MirrorFx.start()
	RunService.Heartbeat:Connect(function()
		for _, tag in { "Mirror", "Reflective" } do
			for _, part in CollectionService:GetTagged(tag) do
				if part:IsA("BasePart") then
					local haunted = part:GetAttribute("Haunted") == true
					if haunted and not active[part] then
						local e = surfaceFor(part)
						if e then
							active[part] = e
						end
					elseif not haunted and active[part] then
						clear(part)
					end
				end
			end
		end
		for part, e in active do
			if not part.Parent then
				clear(part)
			else
				local fog = part:GetAttribute("Fog") or 0
				e.fog.BackgroundTransparency = 1 - math.clamp(fog, 0, 1) * 0.7
				-- the reflection moves late: she sways a little behind the glass
				local t = os.clock()
				e.model:PivotTo(CFrame.new(math.sin(t * 0.7) * 0.25, 3, math.cos(t * 0.5) * 0.3) * CFrame.Angles(0, math.sin(t * 0.3) * 0.15, 0))
			end
		end
	end)
end

return MirrorFx
