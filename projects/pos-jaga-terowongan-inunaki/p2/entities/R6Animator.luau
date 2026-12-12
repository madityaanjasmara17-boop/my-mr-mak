--!strict
-- R6Animator.luau
-- Classic R6 Anti-Gliding Procedural Motor6D Animation Driver
-- Place 2: Pos Jaga: Terowongan Inunaki
--
-- Drives standard Roblox R6 Motor6D joints (RootJoint, Neck, Left Shoulder,
-- Right Shoulder, Left Hip, Right Hip) via similarity-transformed Motor6D.C0
-- (anchored on each joint's canonical RestC0 attribute so server-driven poses
-- replicate cleanly to ALL clients — avoiding Motor6D.Transform non-replication!)
-- synchronized directly to HumanoidRootPart.AssemblyLinearVelocity and entity state.
-- Single shared RunService.Stepped loop (zero per-NPC Heartbeat spam).

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

export type EventCallback = (eventName: string, model: Model) -> ()

export type RegisterOptions = {
	onEvent: EventCallback?,
	scale: number?,
}

export type OneShotOptions = {
	phase2: boolean?,
	onComplete: (() -> ())?,
}

type JointRig = {
	RootJoint: Motor6D?,
	Neck: Motor6D?,
	LeftShoulder: Motor6D?,
	RightShoulder: Motor6D?,
	LeftHip: Motor6D?,
	RightHip: Motor6D?,
}

type JointCacheEntry = {
	baseC0: CFrame,
	r: CFrame,
	inv: CFrame,
	lastC0: CFrame?,
}

type JointRotCache = {
	RootJoint: JointCacheEntry?,
	Neck: JointCacheEntry?,
	LeftShoulder: JointCacheEntry?,
	RightShoulder: JointCacheEntry?,
	LeftHip: JointCacheEntry?,
	RightHip: JointCacheEntry?,
}

type PoseTable = {
	RootJoint: CFrame,
	Neck: CFrame,
	LeftShoulder: CFrame,
	RightShoulder: CFrame,
	LeftHip: CFrame,
	RightHip: CFrame,
}

type AnimEntry = {
	model: Model,
	archetype: string,
	humanoid: Humanoid,
	root: BasePart,
	torso: BasePart,
	joints: JointRig,
	rotCache: JointRotCache,
	state: string,
	phase: number,
	idleTime: number,
	lastStaffTapCycle: number,
	scale: number,
	phase2: boolean,
	lookTarget: Vector3?,
	onEvent: EventCallback?,
	current: PoseTable,
	c0WriteAccum: number,
	oneShot: {
		name: string,
		elapsed: number,
		duration: number,
		firedImpact: boolean,
		onComplete: (() -> ())?,
	}?,
}

local R6Animator = {}

local entries: { [Model]: AnimEntry } = {}
local steppedConn: RBXScriptConnection? = nil

local IDENTITY = CFrame.identity
local JOINT_KEYS = { "RootJoint", "Neck", "LeftShoulder", "RightShoulder", "LeftHip", "RightHip" }

local function rad(deg: number): number
	return math.rad(deg)
end

local function makeIdentityPose(): PoseTable
	return {
		RootJoint = IDENTITY,
		Neck = IDENTITY,
		LeftShoulder = IDENTITY,
		RightShoulder = IDENTITY,
		LeftHip = IDENTITY,
		RightHip = IDENTITY,
	}
end

local function findMotor(parent: Instance?, name: string): Motor6D?
	if not parent then
		return nil
	end
	local inst = parent:FindFirstChild(name)
	if inst and inst:IsA("Motor6D") then
		return inst
	end
	return nil
end

local function cacheJointRotation(motor: Motor6D?): JointCacheEntry?
	if not motor then
		return nil
	end
	local savedRest = motor:GetAttribute("RestC0")
	local baseC0: CFrame
	if typeof(savedRest) == "CFrame" then
		baseC0 = savedRest
	else
		baseC0 = motor.C0
		motor:SetAttribute("RestC0", baseC0)
	end
	motor.Transform = IDENTITY
	local r = baseC0.Rotation
	return {
		baseC0 = baseC0,
		r = r,
		inv = r:Inverse(),
		lastC0 = nil,
	}
end

-- Applies a character-space delta CFrame (+X right, +Y up, -Z forward;
-- +rx swings hanging limb forward, +ry turns left,
-- -rz swings hanging limb outward-left (-X), +rz swings hanging limb outward-right (+X))
-- onto standard Roblox R6 Motor6D.C0 (replicated server -> all clients!) via similarity transform:
-- C0 = baseC0 * (R0^-1 * delta * R0)
local function applyCharacterDelta(motor: Motor6D?, cache: JointCacheEntry?, delta: CFrame)
	if not motor or not cache then
		return
	end
	local targetC0 = cache.baseC0 * (cache.inv * delta * cache.r)
	if not cache.lastC0 or not cache.lastC0:FuzzyEq(targetC0, 0.0015) then
		motor.C0 = targetC0
		cache.lastC0 = targetC0
	end
end

local function restoreRestJoints(entry: AnimEntry)
	for _, key in ipairs(JOINT_KEYS) do
		local motor = (entry.joints :: any)[key] :: Motor6D?
		local cache = (entry.rotCache :: any)[key] :: JointCacheEntry?
		if motor and cache then
			motor.C0 = cache.baseC0
			motor.Transform = IDENTITY
			cache.lastC0 = cache.baseC0
		end
	end
	entry.current = makeIdentityPose()
end

local function computeLookAngles(root: BasePart, targetPos: Vector3?): (number, number)
	if not targetPos then
		return 0, 0
	end
	local localOffset = root.CFrame:PointToObjectSpace(targetPos)
	-- In Roblox character space, forward is -Z, right is +X, up is +Y
	local horizDist = math.sqrt(localOffset.X * localOffset.X + localOffset.Z * localOffset.Z)
	if horizDist < 0.05 then
		return 0, 0
	end
	-- Positive yaw turns head LEFT (toward -X when facing -Z)
	local yaw = math.atan2(-localOffset.X, -localOffset.Z)
	local pitch = math.atan2(localOffset.Y, horizDist)
	yaw = math.clamp(yaw, rad(-58), rad(58))
	pitch = math.clamp(pitch, rad(-22), rad(24))
	return pitch, yaw
end

-- Computes target character-space pose per archetype + state
local function evaluatePose(entry: AnimEntry, effectiveState: string, flatSpeed: number, oneShotAlpha: number?): (PoseTable, boolean)
	local pose = makeIdentityPose()
	local instantSnap = false
	local t = entry.idleTime
	local p = entry.phase
	local s = entry.scale
	local arch = entry.archetype

	-- =========================================================================
	-- 1. NPC_KakekGenji — Friendly Veteran Guard (R02)
	-- Idle: torso breath + oil-rag wiping loop (2.6s cycle)
	-- Interact: head turns to player, serious nod, right arm points toward tunnel
	-- =========================================================================
	if arch == "NPC_KakekGenji" then
		if effectiveState == "Interact" then
			local lookPitch, lookYaw = computeLookAngles(entry.root, entry.lookTarget)
			local nod = math.sin(t * 5.0) * rad(7)
			local pointWave = math.sin(t * 2.5) * rad(4)
			pose.RootJoint = CFrame.new(0, math.sin(t * 2.4) * 0.025 * s, 0) * CFrame.Angles(rad(-3), rad(-6), 0)
			pose.Neck = CFrame.Angles(lookPitch + nod, lookYaw, 0)
			-- Right arm raised pointing solemnly toward the tunnel ahead
			pose.RightShoulder = CFrame.Angles(rad(72) + pointWave, rad(-8), rad(8))
			-- Left arm relaxed holding oil rag at hip
			pose.LeftShoulder = CFrame.Angles(rad(14), 0, rad(-8))
			pose.LeftHip = CFrame.Angles(rad(-2), 0, rad(-2))
			pose.RightHip = CFrame.Angles(rad(2), 0, rad(2))
		elseif effectiveState == "Walk" or effectiveState == "Run" or effectiveState == "Chase" then
			local amp = if effectiveState == "Walk" then 0.55 else 0.85
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * 0.08 * s
			pose.RootJoint = CFrame.new(0, bob, 0) * CFrame.Angles(rad(-5 * amp), sw * rad(4), 0)
			pose.Neck = CFrame.Angles(rad(3), -sw * rad(4), 0)
			pose.LeftHip = CFrame.Angles(sw * rad(36 * amp), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(36 * amp), 0, 0)
			pose.LeftShoulder = CFrame.Angles(-sw * rad(26 * amp) + rad(10), 0, rad(-6))
			pose.RightShoulder = CFrame.Angles(sw * rad(30 * amp), 0, rad(6))
		else
			-- Idle: 2.6s breath + circular oil-rag wipe with left arm
			local cycle = (t / 2.6) * math.pi * 2
			local breath = math.sin(cycle)
			local wipeX = math.sin(cycle * 2) * rad(14)
			local wipeZ = math.cos(cycle * 2) * rad(9)
			local lookPitch, lookYaw = computeLookAngles(entry.root, entry.lookTarget)
			local ambientYaw = if entry.lookTarget then lookYaw * 0.7 else math.sin(t * 0.7) * rad(12)
			local ambientPitch = if entry.lookTarget then lookPitch * 0.5 else math.sin(t * 1.1) * rad(4) - rad(4)

			pose.RootJoint = CFrame.new(0, breath * 0.03 * s, 0) * CFrame.Angles(rad(-2) + breath * rad(1.5), math.sin(cycle) * rad(3), 0)
			pose.Neck = CFrame.Angles(ambientPitch, ambientYaw, 0)
			-- Left hand holds dirty oil rag (KainOli), wiping in front of torso (+rz angles slightly inward in front of chest)
			pose.LeftShoulder = CFrame.Angles(rad(42) + wipeX, rad(-12), rad(12) + wipeZ)
			-- Right arm steadies/rests cleanly at side
			pose.RightShoulder = CFrame.Angles(rad(22) - wipeX * 0.35, rad(10), rad(6))
			pose.LeftHip = CFrame.Angles(rad(-1), 0, rad(-1.5))
			pose.RightHip = CFrame.Angles(rad(1), 0, rad(1.5))
		end

	-- =========================================================================
	-- 2. NPC_TurisRina — Lost Tourist Survivor (R02 on H2, R12->R02 Escort H6)
	-- Idle: hugging chest camera + nervous head glances
	-- Walk/Run: lively natural R6 stride holding folded map
	-- =========================================================================
	elseif arch == "NPC_TurisRina" then
		if effectiveState == "Walk" or effectiveState == "Run" or effectiveState == "Chase" then
			local runBlend = math.clamp((flatSpeed - 8) / 8, 0, 1)
			local legMax = rad(34 + 18 * runBlend)
			local armMax = rad(28 + 18 * runBlend)
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * (0.07 + 0.05 * runBlend) * s

			pose.RootJoint = CFrame.new(0, bob, 0) * CFrame.Angles(rad(-6 - 6 * runBlend), sw * rad(5), math.cos(p) * rad(2.5))
			pose.Neck = CFrame.Angles(rad(4 + 3 * runBlend), -sw * rad(5) + math.sin(t * 2.1) * rad(6), 0)
			pose.LeftHip = CFrame.Angles(sw * legMax, 0, 0)
			pose.RightHip = CFrame.Angles(-sw * legMax, 0, 0)
			-- Left hand clutches folded tourist map slightly forward while running
			pose.LeftShoulder = CFrame.Angles(rad(22) - sw * armMax * 0.65, 0, rad(-6))
			-- Right arm swings naturally clear of coat
			pose.RightShoulder = CFrame.Angles(rad(10) + sw * armMax, 0, rad(6))
		elseif effectiveState == "Interact" then
			local lookPitch, lookYaw = computeLookAngles(entry.root, entry.lookTarget)
			local nod = math.sin(t * 5.5) * rad(6)
			pose.RootJoint = CFrame.new(0, math.sin(t * 3.0) * 0.025 * s, 0) * CFrame.Angles(rad(-2), 0, 0)
			pose.Neck = CFrame.Angles(lookPitch + nod, lookYaw, 0)
			pose.LeftShoulder = CFrame.Angles(rad(48) + math.sin(t * 3.2) * rad(6), 0, rad(8))
			pose.RightShoulder = CFrame.Angles(rad(34), 0, rad(-10))
		else
			-- Idle: hugging vintage camera nervously + darting head glances
			local breath = math.sin(t * 2.8)
			local glancePhase = math.sin(t * 1.15)
			local nervousYaw = math.clamp(glancePhase * 1.6, -1, 1) * rad(24)
			if entry.lookTarget then
				local _, ly = computeLookAngles(entry.root, entry.lookTarget)
				nervousYaw = ly * 0.75 + math.sin(t * 2.2) * rad(5)
			end
			pose.RootJoint = CFrame.new(0, breath * 0.025 * s, 0) * CFrame.Angles(rad(-3), 0, math.sin(t * 1.3) * rad(2))
			pose.Neck = CFrame.Angles(rad(-4) + math.sin(t * 2.3) * rad(4), nervousYaw, math.sin(t * 1.5) * rad(3))
			-- Both arms pitched forward & slightly inward hugging chest camera & folded map
			pose.LeftShoulder = CFrame.Angles(rad(44) + breath * rad(3), 0, rad(16))
			pose.RightShoulder = CFrame.Angles(rad(46) + breath * rad(3), 0, rad(-16))
			pose.LeftHip = CFrame.Angles(rad(1), 0, rad(-2))
			pose.RightHip = CFrame.Angles(rad(-1), 0, rad(2))
		end

	-- =========================================================================
	-- 3. Ent_PenjagaBayangan — Shadow Guard Stalker (H4–H7)
	-- Idle: hunched sway + twitching head
	-- Walk: heavy limping gait
	-- Run/Chase: aggressive forward lean + fast arm swing
	-- Attack: 2-hand slash
	-- Stunned: recoiled crouch (8s R14 Bell / Ofuda)
	-- =========================================================================
	elseif arch == "Ent_PenjagaBayangan" then
		if effectiveState == "Attack" then
			local a = oneShotAlpha or 0.5
			local slashAngle: number
			local torsoPitch: number
			if a < 0.35 then
				-- Wind-up overhead
				local u = a / 0.35
				slashAngle = rad(30 + 100 * u)
				torsoPitch = rad(-8 + 16 * u)
			elseif a < 0.65 then
				-- Fierce 2-hand downward slash
				local u = (a - 0.35) / 0.30
				slashAngle = rad(130 - 165 * u)
				torsoPitch = rad(8 - 34 * u)
			else
				-- Recovery
				local u = (a - 0.65) / 0.35
				slashAngle = rad(-35 + 55 * u)
				torsoPitch = rad(-26 + 14 * u)
			end
			pose.RootJoint = CFrame.new(0, -0.1 * s, 0) * CFrame.Angles(torsoPitch, math.sin(a * math.pi) * rad(10), 0)
			pose.Neck = CFrame.Angles(rad(-10), 0, rad(8))
			pose.LeftShoulder = CFrame.Angles(slashAngle, 0, rad(-12))
			pose.RightShoulder = CFrame.Angles(slashAngle, 0, rad(12))
			pose.LeftHip = CFrame.Angles(rad(16), 0, rad(-4))
			pose.RightHip = CFrame.Angles(rad(-18), 0, rad(4))
		elseif effectiveState == "Stunned" then
			local shiver = math.sin(t * 36) * rad(5)
			pose.RootJoint = CFrame.new(0, -0.35 * s, 0) * CFrame.Angles(rad(-26), shiver, math.cos(t * 28) * rad(4))
			pose.Neck = CFrame.Angles(rad(-22) + shiver, math.sin(t * 24) * rad(14), rad(12))
			-- Arms raised shielding head in recoil (angled inward in front of face)
			pose.LeftShoulder = CFrame.Angles(rad(105), 0, rad(18))
			pose.RightShoulder = CFrame.Angles(rad(105), 0, rad(-18))
			pose.LeftHip = CFrame.Angles(rad(22), 0, rad(-6))
			pose.RightHip = CFrame.Angles(rad(14), 0, rad(6))
		elseif effectiveState == "Run" or effectiveState == "Chase" then
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * 0.14 * s
			pose.RootJoint = CFrame.new(0, bob - 0.08 * s, 0) * CFrame.Angles(rad(-19), sw * rad(10), math.cos(p) * rad(4))
			pose.Neck = CFrame.Angles(rad(15), -sw * rad(8), math.sin(t * 17) * rad(4))
			pose.LeftHip = CFrame.Angles(sw * rad(56), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(56), 0, 0)
			pose.LeftShoulder = CFrame.Angles(-sw * rad(62) + rad(22), 0, rad(-10))
			pose.RightShoulder = CFrame.Angles(sw * rad(62) + rad(22), 0, rad(10))
		elseif effectiveState == "Walk" then
			-- Heavy limping R6 gait (asymmetric right leg drag)
			local sw = math.sin(p)
			local limpDip = math.max(0, -sw) * 0.16 * s
			pose.RootJoint = CFrame.new(0, -limpDip - 0.05 * s, 0) * CFrame.Angles(rad(-11), sw * rad(6), -math.max(0, -sw) * rad(8))
			pose.Neck = CFrame.Angles(rad(6), math.sin(t * 3.1) * rad(6), rad(5))
			pose.LeftHip = CFrame.Angles(sw * rad(40), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(24) - rad(6), 0, rad(4))
			pose.LeftShoulder = CFrame.Angles(-sw * rad(32) + rad(14), 0, rad(-8))
			pose.RightShoulder = CFrame.Angles(sw * rad(20) + rad(22), 0, rad(10))
		else
			-- Idle: hunched sway + eerie periodic head twitch
			local sway = math.sin(t * 1.4)
			local twitchWindow = math.sin(t * 2.9) > 0.88
			local twitchYaw = if twitchWindow then math.sin(t * 48) * rad(20) else 0
			local twitchRoll = if twitchWindow then math.cos(t * 42) * rad(14) else rad(4)
			pose.RootJoint = CFrame.new(0, -0.08 * s + math.sin(t * 2.2) * 0.03 * s, 0) * CFrame.Angles(rad(-11), sway * rad(4), sway * rad(4))
			pose.Neck = CFrame.Angles(rad(4) + math.sin(t * 1.7) * rad(4), twitchYaw, twitchRoll)
			pose.LeftShoulder = CFrame.Angles(rad(18) + sway * rad(5), 0, rad(-10))
			pose.RightShoulder = CFrame.Angles(rad(16) - sway * rad(5), 0, rad(10))
			pose.LeftHip = CFrame.Angles(rad(4), 0, rad(-3))
			pose.RightHip = CFrame.Angles(rad(-3), 0, rad(3))
		end

	-- =========================================================================
	-- 4. Ent_WargaBerkabut — Misty Villager Sound-Hunter (H5–H7)
	-- Idle: eerie slow side-to-side body sway
	-- Walk: dragging shuffle
	-- Run/Chase: aggressive lunge sprint with both arms outstretched forward
	-- Attack: rapid claw grab/swipe
	-- =========================================================================
	elseif arch == "Ent_WargaBerkabut" then
		if effectiveState == "Attack" then
			local a = oneShotAlpha or 0.5
			local swipe = math.sin(a * math.pi * 2) * rad(45)
			pose.RootJoint = CFrame.new(0, -0.06 * s, 0) * CFrame.Angles(rad(-22), math.sin(a * math.pi) * rad(14), 0)
			pose.Neck = CFrame.Angles(rad(10), -math.sin(a * math.pi) * rad(12), rad(-10))
			pose.LeftShoulder = CFrame.Angles(rad(86) + swipe, 0, rad(-14))
			pose.RightShoulder = CFrame.Angles(rad(86) - swipe, 0, rad(14))
			pose.LeftHip = CFrame.Angles(rad(20), 0, 0)
			pose.RightHip = CFrame.Angles(rad(-20), 0, 0)
		elseif effectiveState == "Stunned" then
			local tremor = math.sin(t * 32) * rad(6)
			pose.RootJoint = CFrame.new(0, -0.22 * s, 0) * CFrame.Angles(rad(10), tremor, math.sin(t * 12) * rad(8))
			pose.Neck = CFrame.Angles(rad(16), -tremor, rad(14))
			pose.LeftShoulder = CFrame.Angles(rad(40), 0, rad(-28))
			pose.RightShoulder = CFrame.Angles(rad(40), 0, rad(28))
		elseif effectiveState == "Run" or effectiveState == "Chase" then
			-- Aggressive lunge sprint with both arms outstretched forward
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * 0.13 * s
			local reachJitter = math.sin(p * 2) * rad(8)
			pose.RootJoint = CFrame.new(0, bob - 0.06 * s, 0) * CFrame.Angles(rad(-21), sw * rad(8), math.cos(p) * rad(5))
			pose.Neck = CFrame.Angles(rad(18), -sw * rad(6), math.sin(p) * rad(8))
			pose.LeftHip = CFrame.Angles(sw * rad(58), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(58), 0, 0)
			pose.LeftShoulder = CFrame.Angles(rad(84) + reachJitter, 0, rad(-10))
			pose.RightShoulder = CFrame.Angles(rad(84) - reachJitter, 0, rad(10))
		elseif effectiveState == "Walk" then
			-- Dragging eerie shuffle
			local sw = math.sin(p)
			local shuffleBob = math.abs(math.sin(p)) * 0.05 * s
			pose.RootJoint = CFrame.new(0, -0.06 * s + shuffleBob, 0) * CFrame.Angles(rad(-14), sw * rad(7), math.cos(p) * rad(6))
			pose.Neck = CFrame.Angles(rad(8), math.sin(t * 1.4) * rad(10), -math.cos(p) * rad(10))
			pose.LeftHip = CFrame.Angles(sw * rad(26), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(22) - rad(4), 0, 0)
			pose.LeftShoulder = CFrame.Angles(rad(24) - sw * rad(14), 0, rad(-10))
			pose.RightShoulder = CFrame.Angles(rad(24) + sw * rad(14), 0, rad(10))
		else
			-- Idle: eerie slow lateral sway
			local sway = math.sin(t * 1.25)
			pose.RootJoint = CFrame.new(0, math.sin(t * 2.5) * 0.025 * s, 0) * CFrame.Angles(rad(-9), sway * rad(5), sway * rad(9))
			pose.Neck = CFrame.Angles(rad(-8), sway * rad(8), -sway * rad(13))
			pose.LeftShoulder = CFrame.Angles(rad(20) + sway * rad(6), 0, rad(-10) + sway * rad(4))
			pose.RightShoulder = CFrame.Angles(rad(20) - sway * rad(6), 0, rad(10) + sway * rad(4))
			pose.LeftHip = CFrame.Angles(rad(2), 0, rad(-3))
			pose.RightHip = CFrame.Angles(rad(-2), 0, rad(3))
		end

	-- =========================================================================
	-- 5. Ent_ManifestasiSOS — SOS Phone Booth Glitch Trap (H4–H7, R07)
	-- SoftScare: 1.2s emergence through glass, 180-deg head spin, arms/cords flare
	-- =========================================================================
	elseif arch == "Ent_ManifestasiSOS" then
		if effectiveState == "SoftScare" or effectiveState == "Attack" then
			local a = oneShotAlpha or 0.5
			-- Rapid quantized glitch steps for VHS static horror feel
			local qTick = math.floor(t * 24)
			local jitterX = math.sin(qTick * 17.3) * rad(7)
			local jitterZ = math.cos(qTick * 23.7) * rad(9)
			-- Head violently spins 180 degrees during first 35% of the 1.2s scare
			local spinAlpha = math.clamp(a / 0.35, 0, 1)
			local headSpin = spinAlpha * rad(180)
			local lungeForward = math.sin(math.min(a * 1.4, 1) * math.pi * 0.5) * 0.45 * s

			instantSnap = true
			pose.RootJoint = CFrame.new(0, 0.1 * s, -lungeForward) * CFrame.Angles(rad(-16) + jitterX * 0.5, 0, jitterZ * 0.6)
			pose.Neck = CFrame.Angles(jitterX, headSpin, jitterZ)
			pose.LeftShoulder = CFrame.Angles(rad(88) + jitterX, 0, rad(-26) + jitterZ)
			pose.RightShoulder = CFrame.Angles(rad(88) - jitterX, 0, rad(26) - jitterZ)
			pose.LeftHip = CFrame.Angles(rad(-10), 0, rad(-8))
			pose.RightHip = CFrame.Angles(rad(10), 0, rad(8))
		else
			-- Idle: subtle CRT static twitching
			local qTick = math.floor(t * 10)
			local micro = math.sin(qTick * 13.1) * rad(3)
			pose.RootJoint = CFrame.new(0, math.sin(t * 3.0) * 0.04 * s, 0) * CFrame.Angles(rad(-3), 0, micro)
			pose.Neck = CFrame.Angles(micro, math.cos(qTick * 9.7) * rad(8), -micro * 1.5)
			pose.LeftShoulder = CFrame.Angles(rad(16) + micro, 0, rad(-10))
			pose.RightShoulder = CFrame.Angles(rad(16) - micro, 0, rad(10))
		end

	-- =========================================================================
	-- 6. Boss_SesepuhInunaki — Inunaki Village Elder Boss (H6–H7, R17->R19)
	-- Idle: dignified towering stance, iron Shakujo staff tap every 3.0s
	-- Walk: slow authoritative stride
	-- Run/Chase: rapid pursuit stride with Shakujo raised (Phase 2 intensified)
	-- Attack: vertical overhead staff slam (emits StaffSlam at impact peak)
	-- Phase2: enraged escalation roar
	-- Defeat: solemn kneel + sinking pull into R19 well mist
	-- =========================================================================
	elseif arch == "Boss_SesepuhInunaki" then
		local p2Boost = if entry.phase2 then 1.2 else 1.0

		if effectiveState == "Defeat" then
			local a = math.clamp(oneShotAlpha or 1.0, 0, 1)
			local sink = a * 1.35 * s
			pose.RootJoint = CFrame.new(0, -sink, 0) * CFrame.Angles(rad(-28 * a), 0, math.sin(t * 6) * rad(3) * (1 - a))
			pose.Neck = CFrame.Angles(rad(-24 * a), 0, 0)
			pose.LeftShoulder = CFrame.Angles(rad(35 * a), 0, rad(-14 * a))
			pose.RightShoulder = CFrame.Angles(rad(22 * a), 0, rad(18 * a))
			pose.LeftHip = CFrame.Angles(rad(52 * a), 0, rad(-8 * a))
			pose.RightHip = CFrame.Angles(rad(-30 * a), 0, rad(8 * a))
		elseif effectiveState == "Phase2" then
			local a = oneShotAlpha or 0.5
			local surge = math.sin(a * math.pi)
			local tremor = math.sin(t * 42) * rad(3)
			pose.RootJoint = CFrame.new(0, 0.14 * surge * s, 0) * CFrame.Angles(rad(14 * surge), tremor, 0)
			pose.Neck = CFrame.Angles(rad(22 * surge), -tremor, 0)
			-- Thrusts Shakujo staff skyward in crimson fury; left Haori sleeve flares dramatically outward
			pose.RightShoulder = CFrame.Angles(rad(138 * surge + 25), 0, rad(18 * surge))
			pose.LeftShoulder = CFrame.Angles(rad(50 * surge), 0, rad(-38 * surge))
			pose.LeftHip = CFrame.Angles(rad(-10 * surge), 0, rad(-6 * surge))
			pose.RightHip = CFrame.Angles(rad(10 * surge), 0, rad(6 * surge))
		elseif effectiveState == "Attack" then
			-- Vertical overhead Shakujo staff slam
			local a = oneShotAlpha or 0.5
			local rightPitch: number
			local torsoPitch: number
			if a < 0.40 then
				local u = a / 0.40
				rightPitch = rad(30 + 115 * u) -- raise staff high overhead
				torsoPitch = rad(12 * u)
			elseif a < 0.60 then
				local u = (a - 0.40) / 0.20
				rightPitch = rad(145 - 125 * u) -- crushing slam down to ground
				torsoPitch = rad(12 - 34 * u)
			else
				local u = (a - 0.60) / 0.40
				rightPitch = rad(20 + 18 * u) -- authoritative recovery
				torsoPitch = rad(-22 + 20 * u)
			end
			pose.RootJoint = CFrame.new(0, -0.08 * s * math.sin(a * math.pi), 0) * CFrame.Angles(torsoPitch, rad(-8), 0)
			pose.Neck = CFrame.Angles(-torsoPitch * 0.6, rad(6), 0)
			pose.RightShoulder = CFrame.Angles(rightPitch, 0, rad(8))
			pose.LeftShoulder = CFrame.Angles(rad(26) - torsoPitch * 0.5, 0, rad(-16))
			pose.LeftHip = CFrame.Angles(rad(16), 0, rad(-3))
			pose.RightHip = CFrame.Angles(rad(-18), 0, rad(3))
		elseif effectiveState == "Stunned" then
			local tremor = math.sin(t * 28) * rad(4)
			pose.RootJoint = CFrame.new(0, -0.15 * s, 0) * CFrame.Angles(rad(12), tremor, 0)
			pose.Neck = CFrame.Angles(rad(8), -tremor * 2, rad(10))
			-- Left hand raised shielding Noh mask; right staff arm forced outward
			pose.LeftShoulder = CFrame.Angles(rad(82), 0, rad(16))
			pose.RightShoulder = CFrame.Angles(rad(20), 0, rad(18))
		elseif effectiveState == "Run" or effectiveState == "Chase" then
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * 0.13 * s
			local legAmp = rad(46 * p2Boost)
			pose.RootJoint = CFrame.new(0, bob - 0.04 * s, 0) * CFrame.Angles(rad(-13 * p2Boost), sw * rad(8), math.cos(p) * rad(3))
			pose.Neck = CFrame.Angles(rad(10 * p2Boost), -sw * rad(6), 0)
			pose.LeftHip = CFrame.Angles(sw * legAmp, 0, 0)
			pose.RightHip = CFrame.Angles(-sw * legAmp, 0, 0)
			-- Right arm holds iron Shakujo raised ready to strike
			pose.RightShoulder = CFrame.Angles(rad(68) + sw * rad(14), 0, rad(10))
			pose.LeftShoulder = CFrame.Angles(-sw * rad(48 * p2Boost) + rad(12), 0, rad(-12))
		elseif effectiveState == "Walk" then
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * 0.08 * s
			pose.RootJoint = CFrame.new(0, bob, 0) * CFrame.Angles(rad(-4), sw * rad(5), 0)
			pose.Neck = CFrame.Angles(rad(2), -sw * rad(4), 0)
			pose.LeftHip = CFrame.Angles(sw * rad(30), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(30), 0, 0)
			pose.RightShoulder = CFrame.Angles(rad(28) + math.max(0, sw) * rad(18), 0, rad(8))
			pose.LeftShoulder = CFrame.Angles(-sw * rad(24), 0, rad(-8))
		else
			-- Idle: upright commanding stance, tapping iron Shakujo staff every 3.0s
			local cycleTime = t % 3.0
			local cycleIndex = math.floor(t / 3.0)
			local tapLift = 0
			if cycleTime < 0.35 then
				tapLift = (cycleTime / 0.35) * rad(26)
			elseif cycleTime < 0.50 then
				tapLift = (1 - (cycleTime - 0.35) / 0.15) * rad(26)
			elseif cycleTime >= 0.50 and cycleIndex > entry.lastStaffTapCycle then
				entry.lastStaffTapCycle = cycleIndex
				if entry.onEvent then
					task.spawn(entry.onEvent, "StaffTap", entry.model)
				end
			end

			local breath = math.sin(t * 1.8)
			local lookPitch, lookYaw = computeLookAngles(entry.root, entry.lookTarget)
			pose.RootJoint = CFrame.new(0, breath * 0.03 * s, 0) * CFrame.Angles(breath * rad(1.5), 0, 0)
			pose.Neck = CFrame.Angles(lookPitch * 0.6, lookYaw * 0.7, 0)
			pose.RightShoulder = CFrame.Angles(rad(24) + tapLift, 0, rad(8))
			pose.LeftShoulder = CFrame.Angles(rad(8) + breath * rad(2), 0, rad(-9))
			pose.LeftHip = CFrame.Angles(0, 0, rad(-2))
			pose.RightHip = CFrame.Angles(0, 0, rad(2))
		end
	else
		-- Generic Classic R6 fallback
		if flatSpeed > 0.6 then
			local sw = math.sin(p)
			local bob = math.abs(math.cos(p)) * 0.08 * s
			pose.RootJoint = CFrame.new(0, bob, 0) * CFrame.Angles(rad(-6), sw * rad(4), 0)
			pose.LeftHip = CFrame.Angles(sw * rad(40), 0, 0)
			pose.RightHip = CFrame.Angles(-sw * rad(40), 0, 0)
			pose.LeftShoulder = CFrame.Angles(-sw * rad(36), 0, rad(-5))
			pose.RightShoulder = CFrame.Angles(sw * rad(36), 0, rad(5))
		else
			pose.RootJoint = CFrame.new(0, math.sin(t * 2.2) * 0.03 * s, 0)
		end
	end

	return pose, instantSnap
end

function R6Animator.register(model: Model, archetype: string, opts: RegisterOptions?): boolean
	if not model or not model:IsA("Model") then
		return false
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	local torso = model:FindFirstChild("Torso")
	if not humanoid or not root or not root:IsA("BasePart") or not torso or not torso:IsA("BasePart") then
		warn("[R6Animator] Missing R6 Humanoid/HumanoidRootPart/Torso on", model:GetFullName())
		return false
	end

	local joints: JointRig = {
		RootJoint = findMotor(root, "RootJoint"),
		Neck = findMotor(torso, "Neck"),
		LeftShoulder = findMotor(torso, "Left Shoulder"),
		RightShoulder = findMotor(torso, "Right Shoulder"),
		LeftHip = findMotor(torso, "Left Hip"),
		RightHip = findMotor(torso, "Right Hip"),
	}

	local rotCache: JointRotCache = {
		RootJoint = cacheJointRotation(joints.RootJoint),
		Neck = cacheJointRotation(joints.Neck),
		LeftShoulder = cacheJointRotation(joints.LeftShoulder),
		RightShoulder = cacheJointRotation(joints.RightShoulder),
		LeftHip = cacheJointRotation(joints.LeftHip),
		RightHip = cacheJointRotation(joints.RightHip),
	}

	local startIdle = math.random() * 2
	local entry: AnimEntry = {
		model = model,
		archetype = archetype,
		humanoid = humanoid,
		root = root,
		torso = torso,
		joints = joints,
		rotCache = rotCache,
		state = "Idle",
		phase = 0,
		idleTime = startIdle,
		lastStaffTapCycle = math.floor(startIdle / 3.0),
		scale = if opts and opts.scale then opts.scale else 1.0,
		phase2 = false,
		lookTarget = nil,
		onEvent = if opts then opts.onEvent else nil,
		current = makeIdentityPose(),
		c0WriteAccum = 1,
		oneShot = nil,
	}

	entries[model] = entry
	model:SetAttribute("AnimState", "Idle")
	return true
end

function R6Animator.resetPose(model: Model)
	local entry = entries[model]
	if entry then
		entry.oneShot = nil
		entry.phase = 0
		entry.c0WriteAccum = 1
		restoreRestJoints(entry)
	end
end

function R6Animator.unregister(model: Model)
	local entry = entries[model]
	if entry then
		restoreRestJoints(entry)
		entries[model] = nil
	end
end

function R6Animator.setState(model: Model, state: string, phase2: boolean?)
	local entry = entries[model]
	if not entry then
		return
	end
	entry.state = state
	if phase2 ~= nil then
		entry.phase2 = phase2
	end
	model:SetAttribute("AnimState", state)
end

function R6Animator.setPhase2(model: Model, enabled: boolean)
	local entry = entries[model]
	if entry then
		entry.phase2 = enabled
	end
end

function R6Animator.setLookTarget(model: Model, worldPos: Vector3?)
	local entry = entries[model]
	if entry then
		entry.lookTarget = worldPos
	end
end

function R6Animator.triggerOneShot(model: Model, animName: string, duration: number?, opts: OneShotOptions?)
	local entry = entries[model]
	if not entry then
		return
	end
	if opts and opts.phase2 ~= nil then
		entry.phase2 = opts.phase2
	end
	entry.oneShot = {
		name = animName,
		elapsed = 0,
		duration = duration or 0.75,
		firedImpact = false,
		onComplete = if opts then opts.onComplete else nil,
	}
	model:SetAttribute("AnimState", animName)
end

function R6Animator.clearOneShot(model: Model)
	local entry = entries[model]
	if entry then
		entry.oneShot = nil
		model:SetAttribute("AnimState", entry.state)
	end
end

local C0_COMMIT_INTERVAL = 1 / 30 -- 30 Hz replicated Motor6D.C0 cadence (smooth above 20 Hz net tick, low bandwidth)

function R6Animator.step(dt: number)
	local clampedDt = math.min(dt, 0.1)
	local lerpAlpha = 1 - math.exp(-15 * clampedDt)

	for model, entry in pairs(entries) do
		if not model.Parent or not entry.root.Parent then
			entries[model] = nil
			continue
		end

		-- Parked templates/entities in ServerStorage skip simulation without losing registration
		if not model:IsDescendantOf(Workspace) then
			continue
		end

		entry.idleTime += clampedDt
		entry.c0WriteAccum += clampedDt

		-- Read actual horizontal speed to guarantee zero gliding
		local vel = entry.root.AssemblyLinearVelocity
		local flatSpeed = math.sqrt(vel.X * vel.X + vel.Z * vel.Z)
		if entry.root.Anchored then
			flatSpeed = 0
		end

		-- Advance continuous gait cycle proportionally to horizontal speed / scale
		if flatSpeed > 0.35 then
			local strideRate = (flatSpeed / (2.05 * entry.scale))
			entry.phase = (entry.phase + strideRate * clampedDt * 2.1) % (math.pi * 200)
		end

		-- Determine effective animation state
		local effectiveState = entry.state
		local oneShotAlpha: number? = nil
		local isOneShot = entry.oneShot ~= nil

		if entry.oneShot then
			local shot = entry.oneShot
			shot.elapsed += clampedDt
			oneShotAlpha = math.clamp(shot.elapsed / math.max(shot.duration, 0.05), 0, 1)
			effectiveState = shot.name

			-- Fire Boss staff slam impact cue right at 52% of Attack one-shot
			if not shot.firedImpact and shot.name == "Attack" and entry.archetype == "Boss_SesepuhInunaki" and (oneShotAlpha :: number) >= 0.52 then
				shot.firedImpact = true
				if entry.onEvent then
					task.spawn(entry.onEvent, "StaffSlam", model)
				end
			end

			if shot.elapsed >= shot.duration then
				local cb = shot.onComplete
				-- Hold Defeat pose permanently if it's a defeat one-shot
				if shot.name ~= "Defeat" then
					entry.oneShot = nil
					model:SetAttribute("AnimState", entry.state)
				end
				if cb then
					task.spawn(cb)
				end
			end
		else
			-- Auto-sync locomotion from real velocity so even direct MoveTo never glides
			if effectiveState ~= "Stunned" and effectiveState ~= "Defeat" and effectiveState ~= "SoftScare" then
				if flatSpeed >= 14.2 then
					effectiveState = "Run"
				elseif flatSpeed >= 0.65 then
					if effectiveState == "Idle" or effectiveState == "Interact" then
						effectiveState = "Walk"
					end
				elseif effectiveState == "Walk" or effectiveState == "Run" or effectiveState == "Chase" then
					-- Stopped moving physically; settle into Idle smoothly
					effectiveState = "Idle"
				end
			end
		end

		local targetPose, instantSnap = evaluatePose(entry, effectiveState, flatSpeed, oneShotAlpha)
		local alpha = if instantSnap then 1 else lerpAlpha
		local shouldCommitC0 = instantSnap or isOneShot or entry.c0WriteAccum >= C0_COMMIT_INTERVAL
		if shouldCommitC0 then
			entry.c0WriteAccum = 0
		end

		for _, key in ipairs(JOINT_KEYS) do
			local targetCf = (targetPose :: any)[key] :: CFrame
			local prevCf = (entry.current :: any)[key] :: CFrame
			local blended = if alpha >= 0.999 then targetCf else prevCf:Lerp(targetCf, alpha)
			;(entry.current :: any)[key] = blended
			if shouldCommitC0 then
				applyCharacterDelta((entry.joints :: any)[key], (entry.rotCache :: any)[key], blended)
			end
		end
	end
end

function R6Animator.start()
	if steppedConn then
		return
	end
	steppedConn = RunService.Stepped:Connect(function(_elapsed: number, dt: number)
		R6Animator.step(dt)
	end)
end

function R6Animator.stop()
	if steppedConn then
		steppedConn:Disconnect()
		steppedConn = nil
	end
end

function R6Animator.getActiveCount(): number
	local n = 0
	for _ in pairs(entries) do
		n += 1
	end
	return n
end

return R6Animator
