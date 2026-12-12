-- Ceiling hatches (tingkap plafon) for Anak di Plafon. A hatch opens with a fall of dust;
-- pulling its rope for 2 s shuts it. Playing alone, the child can only come down through
-- an open hatch (GDD 7.3 "aturan tingkap").

local Crew = require(script.Parent.Crew)

local Plafon = {}

Plafon.house = nil :: any

local function lid(hatch: Model): BasePart?
	for _, p in hatch:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Lid") then
			return p
		end
	end
	return nil
end

function Plafon.setOpen(hatch: Model, open: boolean)
	hatch:SetAttribute("Open", open)
	local l = lid(hatch)
	if l then
		local home: CFrame? = l:GetAttribute("Home")
		if not home then
			home = l.CFrame
			l:SetAttribute("Home", home)
		end
		local h = home :: CFrame
		l.CFrame = if open then h * CFrame.new(-1.3, -1.2, 0) * CFrame.Angles(0, 0, math.rad(80)) else h
	end
	for _, p in hatch:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Kind") == "Hatch" then
			p.Transparency = if open then 0 else 1
			p.CanQuery = open
		end
	end
	if open then
		local pos = hatch:GetPivot().Position
		Crew.cue("creak", pos)
		Crew.pushAll("Fx", { kind = "dust", pos = pos })
	end
end

function Plafon.reset(house: any)
	Plafon.house = house
	for _, h in house.hatches do
		Plafon.setOpen(h, false)
	end
end

function Plafon.closeHatch(hatch: Model, s: any)
	if not hatch:GetAttribute("Open") then
		return
	end
	Plafon.setOpen(hatch, false)
	Crew.cue("doorSoft", hatch:GetPivot().Position)
	Crew.toast(s.player, "Tingkap plafon ditutup.", "good")
end

function Plafon.openHatches(): { Model }
	local out = {}
	if Plafon.house then
		for _, h in Plafon.house.hatches do
			if h:GetAttribute("Open") then
				table.insert(out, h)
			end
		end
	end
	return out
end

return Plafon
