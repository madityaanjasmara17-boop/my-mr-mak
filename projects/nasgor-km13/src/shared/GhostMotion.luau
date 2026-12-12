-- Procedural motion styles. Each style returns (body offset for Parts rigs, pose per group).
-- `moving` is true while the model travels, so walkers can idle at the counter.

local rad = math.rad

local function wave(t: number, speed: number, phase: number?): number
	return math.sin(t * speed + (phase or 0))
end

export type Style = (t: number, moving: boolean) -> (CFrame, { [string]: any })

local STYLES: { [string]: Style } = {}

-- Pocong: 1.5 hops per second, tilting when it lands; a slow sway when standing.
function STYLES.hop(t, moving)
	if not moving then
		return CFrame.Angles(0, 0, rad(wave(t, 1.3) * 2.5)), { head = CFrame.Angles(rad(wave(t, 0.7) * 3), 0, 0) }
	end
	local h = math.abs(wave(t, math.pi * 1.5))
	return CFrame.new(0, h, 0) * CFrame.Angles(0, 0, rad(wave(t, math.pi * 3) * 4)), {
		head = CFrame.Angles(rad(-h * 6), 0, 0),
	}
end

-- Kuntilanak: floats 0.5 stud up, bobbing, head tilted.
function STYLES.float(t)
	return CFrame.new(0, 0.5 + wave(t, 1.6) * 0.15, 0) * CFrame.Angles(0, rad(wave(t, 0.7) * 5), 0), {
		head = CFrame.Angles(0, 0, rad(12 + wave(t, 0.5) * 4)),
		hair = CFrame.Angles(rad(wave(t, 1.1) * 3), 0, 0),
		armL = CFrame.Angles(rad(wave(t, 1.3) * 6), 0, 0),
		armR = CFrame.Angles(rad(wave(t, 1.3, math.pi) * 6), 0, 0),
	}
end

-- Tuyul: quick little run.
function STYLES.scurry(t, moving)
	local speed = if moving then 14 else 3
	local amp = if moving then 40 else 8
	return CFrame.new(0, math.abs(wave(t, speed)) * (if moving then 0.15 else 0.03), 0), {
		armL = CFrame.Angles(rad(wave(t, speed) * amp), 0, 0),
		armR = CFrame.Angles(rad(-wave(t, speed) * amp), 0, 0),
		head = CFrame.Angles(0, rad(wave(t, 3) * 10), 0),
	}
end

-- Genderuwo: heavy breathing, slow arm swing, head bowed.
function STYLES.heavy(t, moving)
	local breath = wave(t, 1.2)
	local swing = if moving then 14 else 8
	return CFrame.new(0, breath * 0.05 + (if moving then math.abs(wave(t, 3)) * 0.12 else 0), 0), {
		head = CFrame.Angles(rad(8 + breath * 3), 0, 0),
		armL = CFrame.Angles(rad(wave(t, if moving then 3 else 0.9) * swing), 0, rad(-4)),
		armR = CFrame.Angles(rad(wave(t, if moving then 3 else 0.9, math.pi) * swing), 0, rad(4)),
	}
end

-- Ojol: the helmet bobs out of step with the body.
function STYLES.helmetBob(t)
	return CFrame.identity, {
		helmet = CFrame.new(0, 0.12 + wave(t, 2.1) * 0.06, 0) * CFrame.Angles(0, rad(wave(t, 0.8) * 6), rad(wave(t, 1.7) * 3)),
	}
end

-- Sari Palsu, Bapak Palsu: perfectly still, not even breathing.
function STYLES.stiffIdle()
	return CFrame.identity, {}
end

-- Kembaran: the head snaps 90 degrees for 0.4 s every 3 s.
function STYLES.mirrorSnap(t)
	return CFrame.identity, { neckYaw = if (t % 3) < 0.4 then rad(90) else 0 }
end

-- Mbah Beringin: hanging roots swing out of phase, branch arms sway.
function STYLES.treeSway(t)
	local pose: { [string]: any } = {
		head = CFrame.Angles(rad(6 + wave(t, 0.6) * 4), rad(wave(t, 0.4) * 8), 0),
		armL = CFrame.Angles(rad(wave(t, 0.8) * 10), 0, rad(-6)),
		armR = CFrame.Angles(rad(wave(t, 0.8, 1.3) * 10), 0, rad(6)),
	}
	for i = 1, 4 do
		pose["root" .. i] = CFrame.Angles(rad(wave(t, 1.2, i * 1.7) * 12), 0, rad(wave(t, 0.9, i) * 8))
	end
	return CFrame.Angles(0, 0, rad(wave(t, 0.5) * 1.5)), pose
end

-- Ucup (Parts rig): a child's walk, legs and arms swinging; small fidget when standing.
function STYLES.kidWalk(t, moving)
	if not moving then
		return CFrame.identity, { head = CFrame.Angles(rad(4 + wave(t, 0.6) * 3), rad(wave(t, 0.4) * 6), 0) }
	end
	local s = wave(t, 9)
	return CFrame.new(0, math.abs(s) * 0.08, 0), {
		legL = CFrame.Angles(rad(s * 30), 0, 0),
		legR = CFrame.Angles(rad(-s * 30), 0, 0),
		armL = CFrame.Angles(rad(-s * 25), 0, 0),
		armR = CFrame.Angles(rad(s * 25), 0, 0),
	}
end

return STYLES
