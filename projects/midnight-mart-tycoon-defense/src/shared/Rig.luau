-- Builds a native R15 rig from the measured template (r15.obj: 2 x 1 torso,
-- 1.2 head, 1 wide limbs, 5.19 studs tall). Parts stay anchored: the rig is
-- moved by CFrame and posed by Motor6D.Transform, so 40 enemies cost no physics.
local Rig = {}

Rig.Parts = {
	HumanoidRootPart = { size = Vector3.new(2, 2, 1), y = 2.0, joint = nil, parent = nil },
	LowerTorso = { size = Vector3.new(2, 0.4, 1), y = 2.2, joint = "Root", parent = "HumanoidRootPart", pivot = Vector3.new(0, 0.2, 0) },
	UpperTorso = { size = Vector3.new(2, 1.6, 1), y = 3.2, joint = "Waist", parent = "LowerTorso", pivot = Vector3.new(0, 0.2, 0) },
	Head = { size = Vector3.new(1.2, 1.2, 1.2), y = 4.6, joint = "Neck", parent = "UpperTorso", pivot = Vector3.new(0, 0.8, 0) },
	LeftUpperArm = { size = Vector3.new(1, 1.2, 1), x = -1.5, y = 3.4, joint = "LeftShoulder", parent = "UpperTorso", pivot = Vector3.new(-1, 0.8, 0) },
	LeftLowerArm = { size = Vector3.new(1, 1, 1), x = -1.5, y = 2.8, joint = "LeftElbow", parent = "LeftUpperArm", pivot = Vector3.new(0, -0.6, 0) },
	LeftHand = { size = Vector3.new(1, 0.3, 1), x = -1.5, y = 2.15, joint = "LeftWrist", parent = "LeftLowerArm", pivot = Vector3.new(0, -0.5, 0) },
	RightUpperArm = { size = Vector3.new(1, 1.2, 1), x = 1.5, y = 3.4, joint = "RightShoulder", parent = "UpperTorso", pivot = Vector3.new(1, 0.8, 0) },
	RightLowerArm = { size = Vector3.new(1, 1, 1), x = 1.5, y = 2.8, joint = "RightElbow", parent = "RightUpperArm", pivot = Vector3.new(0, -0.6, 0) },
	RightHand = { size = Vector3.new(1, 0.3, 1), x = 1.5, y = 2.15, joint = "RightWrist", parent = "RightLowerArm", pivot = Vector3.new(0, -0.5, 0) },
	LeftUpperLeg = { size = Vector3.new(1, 1, 1), x = -0.5, y = 1.5, joint = "LeftHip", parent = "LowerTorso", pivot = Vector3.new(-0.5, -0.2, 0) },
	LeftLowerLeg = { size = Vector3.new(1, 1, 1), x = -0.5, y = 0.5, joint = "LeftKnee", parent = "LeftUpperLeg", pivot = Vector3.new(0, -0.5, 0) },
	LeftFoot = { size = Vector3.new(1, 0.3, 1), x = -0.5, y = 0.15, joint = "LeftAnkle", parent = "LeftLowerLeg", pivot = Vector3.new(0, -0.5, 0) },
	RightUpperLeg = { size = Vector3.new(1, 1, 1), x = 0.5, y = 1.5, joint = "RightHip", parent = "LowerTorso", pivot = Vector3.new(0.5, -0.2, 0) },
	RightLowerLeg = { size = Vector3.new(1, 1, 1), x = 0.5, y = 0.5, joint = "RightKnee", parent = "RightUpperLeg", pivot = Vector3.new(0, -0.5, 0) },
	RightFoot = { size = Vector3.new(1, 0.3, 1), x = 0.5, y = 0.15, joint = "RightAnkle", parent = "RightLowerLeg", pivot = Vector3.new(0, -0.5, 0) },
}

Rig.Order = {
	"HumanoidRootPart", "LowerTorso", "UpperTorso", "Head",
	"LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot",
}

local function makePart(name, size, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Transparency = 0
	part.Parent = nil
	return part
end

-- colors: { Head=Color3, Torso=Color3, LeftArm=Color3, ... } or a single Color3
-- extras: { {name, size, offset (CFrame relative to parent part), parent="Head", color, mesh? } }
function Rig.build(options)
	local model = Instance.new("Model")
	model.Name = options.name or "Rig"
	local colors = options.colors or {}
	local base = options.color or Color3.fromRGB(255, 204, 153)
	local material = options.material or Enum.Material.SmoothPlastic
	local scale = options.scale or 1

	local function colorFor(partName)
		local c = colors[partName]
		if c then return c end
		if partName == "Head" and colors.Skin then return colors.Skin end
		if partName == "HumanoidRootPart" then return Color3.new(0, 0, 0) end
		if colors.Torso and (partName == "UpperTorso" or partName == "LowerTorso") then return colors.Torso end
		if colors.Legs and string.find(partName, "Leg") then return colors.Legs end
		if colors.Feet and string.find(partName, "Foot") then return colors.Feet end
		if colors.LeftArm and string.find(partName, "^Left.*Arm") then return colors.LeftArm end
		if colors.RightArm and string.find(partName, "^Right.*Arm") then return colors.RightArm end
		if colors.Hands and string.find(partName, "Hand") then return colors.Hands end
		if colors.Skin and (string.find(partName, "Arm") or string.find(partName, "Hand") or string.find(partName, "Leg") or string.find(partName, "Foot")) then return colors.Skin end
		return base
	end

	local parts = {}
	for _, name in ipairs(Rig.Order) do
		local def = Rig.Parts[name]
		local part = makePart(name, def.size * scale, colorFor(name), material)
		part.CFrame = CFrame.new((def.x or 0) * scale, def.y * scale, 0)
		if name == "HumanoidRootPart" then
			part.Transparency = 1
			part.CanCollide = false
		end
		part.Parent = model
		parts[name] = part
	end
	model.PrimaryPart = parts.HumanoidRootPart

	-- Joints, built from the rest pose so the pivot is the real joint.
	for _, name in ipairs(Rig.Order) do
		local def = Rig.Parts[name]
		if def.joint then
			local parentPart = parts[def.parent]
			local child = parts[name]
			local pivot = (def.pivot or Vector3.new(0, 0, 0)) * scale
			local worldPivot = parentPart.CFrame * CFrame.new(pivot)
			local motor = Instance.new("Motor6D")
			motor.Name = def.joint
			motor.Part0 = parentPart
			motor.Part1 = child
			motor.C0 = parentPart.CFrame:ToObjectSpace(worldPivot)
			motor.C1 = child.CFrame:ToObjectSpace(worldPivot)
			motor.Parent = parentPart
		end
	end

	local controller = Instance.new("AnimationController")
	controller.Name = "AnimationController"
	controller.Parent = model
	local animator = Instance.new("Animator")
	animator.Parent = controller

	if options.extras then
		for _, extra in ipairs(options.extras) do
			local host = parts[extra.parent or "Head"]
			local piece = makePart(extra.name, extra.size * scale, extra.color or base, extra.material)
			piece.CFrame = host.CFrame * (extra.offset or CFrame.new())
			piece.Parent = model
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = host
			weld.Part1 = piece
			weld.Parent = piece
		end
	end

	model:PivotTo(CFrame.new(options.position or Vector3.new(0, 0, 0)) * (options.rotation or CFrame.new()))
	return model
end

-- Moves the whole rig to a world position, facing `look` (a Vector3 direction).
function Rig.place(model, position, look)
	local root = model.PrimaryPart
	if not root then return end
	local target = CFrame.new(position)
	if look and look.Magnitude > 0.001 then
		target = CFrame.lookAt(position, position + Vector3.new(look.X, 0, look.Z).Unit)
	end
	model:PivotTo(target * CFrame.new(0, 0, 0))
end

function Rig.rootCFrame(model)
	local root = model.PrimaryPart
	return root and root.CFrame or CFrame.new()
end

-- Clips: { walk = {KeyframeSequence or Animation}, ... }
function Rig.loadClips(model, clips)
	local controller = model:FindFirstChildOfClass("AnimationController")
	local animator = controller and controller:FindFirstChildOfClass("Animator")
	if not animator then return {} end
	local tracks = {}
	for name, source in pairs(clips) do
		if source then
			local animation = source
			if source:IsA("KeyframeSequence") then
				animation = Instance.new("Animation")
				animation.Name = name
				animation.AnimationId = ""
				-- A KeyframeSequence in the place is loaded through an Animation object
				-- only when it is published; keep it as the source instead.
			end
			local ok, track = pcall(function()
				return animator:LoadAnimation(source)
			end)
			if ok and track then
				tracks[name] = track
			end
		end
	end
	return tracks
end

return Rig
