-- Small helpers shared by server and client.

local Util = {}

local V = Vector3.new

function Util.flat(a: Vector3, b: Vector3): number
	return V(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- "Rp 450 rb" (values are in thousands of rupiah, as in the GDD tables)
function Util.money(thousands: number): string
	local n = math.floor(thousands + 0.5)
	local s = tostring(math.abs(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
	if out:sub(1, 1) == "." then
		out = out:sub(2)
	end
	return (if n < 0 then "-" else "") .. "Rp " .. out .. " rb"
end

function Util.clock(hourFloat: number): string
	local h = math.floor(hourFloat) % 24
	local m = math.floor((hourFloat - math.floor(hourFloat)) * 60)
	return string.format("%02d:%02d", h, m)
end

function Util.shuffle<T>(list: { T }, rng: Random): { T }
	local out = table.clone(list)
	for i = #out, 2, -1 do
		local j = rng:NextInteger(1, i)
		out[i], out[j] = out[j], out[i]
	end
	return out
end

function Util.pick<T>(list: { T }, rng: Random): T
	return list[rng:NextInteger(1, #list)]
end

-- Creates an anchored part. `props` may hold any Part property plus `Parent` (set last).
function Util.part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	local parent = props.Parent
	for k, v in props do
		if k ~= "Parent" then
			(p :: any)[k] = v
		end
	end
	if parent then
		p.Parent = parent
	end
	return p
end

function Util.weld(a: BasePart, b: BasePart): WeldConstraint
	local w = Instance.new("WeldConstraint")
	w.Part0 = a
	w.Part1 = b
	w.Parent = b
	return w
end

function Util.label(parent: Instance, text: string, props: { [string]: any }?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.GothamMedium
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = text
	if props then
		for k, v in props do
			(t :: any)[k] = v
		end
	end
	t.Parent = parent
	return t
end

function Util.character(player: Player): (Model?, Humanoid?, BasePart?)
	local char = player.Character
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hum or not root or hum.Health <= 0 then
		return nil, nil, nil
	end
	return char, hum, root
end

function Util.head(player: Player): Vector3?
	local char = player.Character
	local head = char and char:FindFirstChild("Head") :: BasePart?
	return head and head.Position
end

-- Direction words for subtitles: "[ketukan, kiri]"
function Util.side(camera: CFrame, pos: Vector3): string
	local rel = camera:PointToObjectSpace(pos)
	local flat = V(rel.X, 0, rel.Z)
	if flat.Magnitude < 3 then
		if rel.Y > 3 then
			return "atas"
		end
		return "dekat"
	end
	if rel.Y > 6 and math.abs(rel.Y) > flat.Magnitude then
		return "atas"
	end
	if rel.Y < -6 and math.abs(rel.Y) > flat.Magnitude then
		return "bawah"
	end
	local angle = math.deg(math.atan2(rel.X, -rel.Z))
	if angle > -35 and angle < 35 then
		return "depan"
	elseif angle >= 35 and angle <= 145 then
		return "kanan"
	elseif angle <= -35 and angle >= -145 then
		return "kiri"
	end
	return "belakang"
end

function Util.copy(t: any): any
	if type(t) ~= "table" then
		return t
	end
	local out = {}
	for k, v in t do
		out[k] = Util.copy(v)
	end
	return out
end

function Util.phaseOf(wrath: number, phases: { any }): number
	local index = 1
	for i, p in phases do
		if wrath >= p.min then
			index = i
		end
	end
	return index
end

return Util
