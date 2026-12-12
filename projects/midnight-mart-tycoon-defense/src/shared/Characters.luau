-- Every humanoid in the mart is a native R15 rig built from the measured
-- template, dressed with extra parts (hair, hood, vest, mask). Raccoons are a
-- four-legged part rig with the same joint naming idea.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rig = require(script.Parent:WaitForChild("Rig"))

local Characters = {}

local C = {
	skin = Color3.fromRGB(226, 184, 145),
	skinDark = Color3.fromRGB(176, 130, 96),
	skinGreen = Color3.fromRGB(150, 176, 130),
	black = Color3.fromRGB(28, 30, 36),
	grey = Color3.fromRGB(74, 82, 96),
	dark = Color3.fromRGB(40, 46, 58),
	white = Color3.fromRGB(232, 232, 232),
	orange = Color3.fromRGB(240, 130, 40),
	blue = Color3.fromRGB(60, 100, 170),
	red = Color3.fromRGB(200, 60, 60),
	beige = Color3.fromRGB(210, 196, 170),
	purple = Color3.fromRGB(120, 80, 150),
	green = Color3.fromRGB(70, 130, 90),
}

Characters.Colors = C

local DEFINITIONS = {
	customer = {
		colors = { Skin = C.skin, Torso = C.blue, Legs = C.dark, Feet = C.black, Hands = C.skin },
		extras = {
			{ name = "Hair", size = Vector3.new(1.28, 0.35, 1.28), offset = CFrame.new(0, 0.66, 0.04), parent = "Head", color = Color3.fromRGB(52, 38, 30) },
		},
	},
	shoplifter = {
		colors = { Skin = C.skin, Torso = Color3.fromRGB(58, 62, 74), Legs = Color3.fromRGB(38, 40, 48), Feet = C.black, Hands = C.skin },
		extras = {
			{ name = "Hood", size = Vector3.new(1.34, 0.9, 1.34), offset = CFrame.new(0, 0.42, 0.1), parent = "Head", color = Color3.fromRGB(42, 46, 56) },
			{ name = "HoodiePocket", size = Vector3.new(1.6, 0.5, 0.2), offset = CFrame.new(0, -0.5, -0.55), parent = "UpperTorso", color = Color3.fromRGB(48, 52, 62) },
			{ name = "Stripe", size = Vector3.new(2.06, 0.25, 1.06), offset = CFrame.new(0, 0.1, 0), parent = "UpperTorso", color = Color3.fromRGB(220, 220, 220) },
		},
	},
	trolley = {
		colors = { Skin = C.skinDark, Torso = C.orange, Legs = Color3.fromRGB(52, 58, 70), Feet = C.black, Hands = C.skinDark },
		extras = {
			{ name = "Vest", size = Vector3.new(2.1, 1.2, 1.1), offset = CFrame.new(0, 0, 0), parent = "UpperTorso", color = Color3.fromRGB(255, 170, 40), material = Enum.Material.SmoothPlastic },
			{ name = "Helmet", size = Vector3.new(1.3, 0.55, 1.3), offset = CFrame.new(0, 0.62, 0), parent = "Head", color = Color3.fromRGB(250, 220, 60) },
		},
		scale = 1.16,
	},
	zombie = {
		colors = { Skin = C.skinGreen, Torso = Color3.fromRGB(90, 110, 80), Legs = Color3.fromRGB(60, 70, 60), Feet = Color3.fromRGB(40, 44, 40), Hands = C.skinGreen },
		extras = {
			{ name = "TornShirt", size = Vector3.new(2.05, 0.5, 1.05), offset = CFrame.new(0, 0.4, 0), parent = "UpperTorso", color = Color3.fromRGB(110, 130, 96) },
		},
		material = Enum.Material.Sand,
	},
	robber = {
		colors = { Skin = C.skin, Torso = Color3.fromRGB(34, 34, 42), Legs = Color3.fromRGB(28, 28, 34), Feet = C.black, Hands = C.black },
		extras = {
			{ name = "Mask", size = Vector3.new(1.26, 0.55, 1.26), offset = CFrame.new(0, 0.25, 0), parent = "Head", color = Color3.fromRGB(20, 20, 24) },
			{ name = "EyeSlit", size = Vector3.new(1.0, 0.18, 0.1), offset = CFrame.new(0, 0.3, -0.62), parent = "Head", color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "Bag", size = Vector3.new(1.6, 1.8, 1.0), offset = CFrame.new(0, -0.2, 0.85), parent = "UpperTorso", color = Color3.fromRGB(120, 100, 70) },
		},
		scale = 1.06,
	},
	karen = {
		colors = { Skin = C.skin, Torso = C.beige, Legs = Color3.fromRGB(60, 60, 70), Feet = C.black, Hands = C.skin },
		extras = {
			{ name = "Bob", size = Vector3.new(1.4, 1.05, 1.4), offset = CFrame.new(0, 0.3, 0.12), parent = "Head", color = Color3.fromRGB(220, 190, 120) },
			{ name = "BobFringe", size = Vector3.new(1.42, 0.3, 0.3), offset = CFrame.new(0, 0.42, -0.6), parent = "Head", color = Color3.fromRGB(230, 200, 130) },
			{ name = "Coat", size = Vector3.new(2.14, 1.5, 1.14), offset = CFrame.new(0, -0.3, 0), parent = "UpperTorso", color = Color3.fromRGB(226, 214, 190) },
			{ name = "Phone", size = Vector3.new(0.35, 0.6, 0.12), offset = CFrame.new(0, 0, -0.7), parent = "RightHand", color = Color3.fromRGB(20, 20, 24) },
		},
	},
	inspector = {
		colors = { Skin = C.skin, Torso = Color3.fromRGB(44, 52, 70), Legs = Color3.fromRGB(30, 36, 48), Feet = C.black, Hands = C.skin },
		extras = {
			{ name = "Tie", size = Vector3.new(0.3, 1.0, 0.14), offset = CFrame.new(0, 0.3, -0.56), parent = "UpperTorso", color = Color3.fromRGB(180, 40, 40) },
			{ name = "Hair", size = Vector3.new(1.26, 0.3, 1.26), offset = CFrame.new(0, 0.66, 0.02), parent = "Head", color = Color3.fromRGB(60, 60, 66) },
			{ name = "Clipboard", size = Vector3.new(0.9, 1.1, 0.12), offset = CFrame.new(0, -0.1, -0.6), parent = "LeftHand", color = Color3.fromRGB(200, 170, 110) },
			{ name = "Glasses", size = Vector3.new(1.1, 0.18, 0.1), offset = CFrame.new(0, 0.16, -0.62), parent = "Head", color = Color3.fromRGB(20, 20, 24) },
		},
		scale = 1.02,
	},
	guard = {
		colors = { Skin = C.skin, Torso = Color3.fromRGB(38, 62, 105), Legs = Color3.fromRGB(32, 40, 54), Feet = C.black, Hands = C.skin },
		extras = {
			{ name = "Cap", size = Vector3.new(1.3, 0.4, 1.3), offset = CFrame.new(0, 0.7, 0), parent = "Head", color = Color3.fromRGB(24, 32, 48) },
			{ name = "Badge", size = Vector3.new(0.35, 0.35, 0.1), offset = CFrame.new(0.5, 0.2, -0.6), parent = "UpperTorso", color = Color3.fromRGB(245, 197, 66), material = Enum.Material.Neon },
		},
	},
	stocker = {
		colors = { Skin = C.skin, Torso = Color3.fromRGB(80, 120, 90), Legs = Color3.fromRGB(50, 58, 70), Feet = C.black, Hands = C.skin },
		extras = {
			{ name = "Apron", size = Vector3.new(1.5, 1.1, 0.14), offset = CFrame.new(0, -0.15, -0.56), parent = "UpperTorso", color = Color3.fromRGB(230, 230, 220) },
			{ name = "Cap", size = Vector3.new(1.3, 0.35, 1.3), offset = CFrame.new(0, 0.68, 0), parent = "Head", color = Color3.fromRGB(60, 140, 90) },
		},
	},
}

Characters.Definitions = DEFINITIONS

function Characters.build(kind, position, rotation)
	local def = DEFINITIONS[kind] or DEFINITIONS.customer
	local scale = def.scale or 1
	local feet = position + Vector3.new(0, 2 * scale, 0)
	local model = Rig.build({
		name = kind .. "_" .. tostring(math.random(1000, 9999)),
		position = feet,
		rotation = rotation,
		colors = def.colors,
		extras = def.extras,
		scale = scale,
		material = def.material,
	})
	model:SetAttribute("Kind", kind)
	return model
end

-- Four-legged raccoon, same part+joint idea so it can be posed in code.
function Characters.buildRaccoon(position, big)
	local model = Instance.new("Model")
	model.Name = big and "RaccoonKing" or "Raccoon"
	local scale = big and 1.6 or 1
	local fur = Color3.fromRGB(96, 100, 108)
	local dark = Color3.fromRGB(46, 48, 56)
	local light = Color3.fromRGB(190, 190, 196)

	local function piece(name, size, offset, color)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size * scale
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = color
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = CFrame.new(position + offset * scale)
		p.Parent = model
		return p
	end

	local body = piece("Body", Vector3.new(1.5, 1.1, 2.6), Vector3.new(0, 1.2, 0), fur)
	model.PrimaryPart = body
	piece("Head", Vector3.new(1.2, 1.0, 1.1), Vector3.new(0, 1.6, -1.6), fur)
	piece("Mask", Vector3.new(1.24, 0.34, 0.5), Vector3.new(0, 1.72, -2.0), dark)
	piece("Snout", Vector3.new(0.5, 0.4, 0.5), Vector3.new(0, 1.42, -2.2), light)
	piece("Tail", Vector3.new(0.45, 0.45, 1.7), Vector3.new(0, 1.5, 1.9), dark)
	piece("TailTip", Vector3.new(0.5, 0.5, 0.5), Vector3.new(0, 1.5, 2.7), light)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			piece("Leg", Vector3.new(0.38, 0.9, 0.38), Vector3.new(sx * 0.55, 0.45, sz * 0.9), dark)
		end
	end
	if big then
		piece("Crown", Vector3.new(1.0, 0.5, 1.0), Vector3.new(0, 2.2, -1.6), Color3.fromRGB(245, 197, 66))
		piece("Cape", Vector3.new(1.8, 1.6, 0.2), Vector3.new(0, 1.4, 1.3), Color3.fromRGB(140, 40, 60))
	end
	return model
end

return Characters
