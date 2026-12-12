--!nocheck
--[[
    NPC controller — server Script (ServerScriptService).

    Usage
      1. Build an R6/R15 model with Humanoid + Animator + HumanoidRootPart.
      2. Put the model in Workspace (or a folder under it).
      3. Tag it with CollectionService tag "NPC".
      4. Optional per-model attributes:
           AggroRange, LoseRange, AttackRange, Damage, WalkSpeed, LeashRange,
           PatrolRadius, AttackCooldown, AttackWindup, FOV, LoseSightTime
      5. Optional patrol route: a folder of Parts named after the model, in
         workspace.NPCPatrol.<ModelName>; the controller walks their positions.

    Everything here runs on the server. The client never drives this NPC.
]]

local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local TICK = 0.1 -- 10 Hz AI
local PATHS_PER_SECOND = 24 -- mobile-safe global budget; raise for PC-only places
local NEAR_RADIUS = 120
local ACTIVE_RADIUS = 250
local pathTokens = PATHS_PER_SECOND
local registry = {}

local DEFAULTS = {
    aggroRange = 45,
    loseRange = 70,
    attackRange = 5,
    attackCooldown = 1.6,
    attackWindup = 0.35,
    damage = 12,
    walkSpeed = 12,
    leashRange = 90,
    patrolRadius = 25,
    agentRadius = 2,
    agentHeight = 5,
    fov = 120,
    loseSightTime = 3,
}

local function attr(model, name, fallback)
    local value = model:GetAttribute(name)
    if value == nil then
        return fallback
    end
    return value
end

local NPC = {}
NPC.__index = NPC

function NPC.new(model, humanoid, root)
    local self = setmetatable({}, NPC)

    self.model = model
    self.humanoid = humanoid
    self.root = root
    self.home = root.Position
    self.state = "Patrol"
    self.dead = false
    self.target = nil
    self.lastSeen = 0
    self.attackTimer = 0
    self.perceptionTimer = 0
    self.pathCooldown = 0
    self.stuckTime = 0
    self.lastPosition = root.Position
    self.waypoints = nil
    self.waypointIndex = 1
    self.needsPath = true
    self.pathPending = false
    self.wanderTimer = 0
    self.blockedConnection = nil
    self.tierTimer = 0
    self.tickTimer = 0
    self.nearestDistance = 0
    self.dormant = false

    self.config = {
        aggroRange = attr(model, "AggroRange", DEFAULTS.aggroRange),
        loseRange = attr(model, "LoseRange", DEFAULTS.loseRange),
        attackRange = attr(model, "AttackRange", DEFAULTS.attackRange),
        attackCooldown = attr(model, "AttackCooldown", DEFAULTS.attackCooldown),
        attackWindup = attr(model, "AttackWindup", DEFAULTS.attackWindup),
        damage = attr(model, "Damage", DEFAULTS.damage),
        walkSpeed = attr(model, "WalkSpeed", DEFAULTS.walkSpeed),
        leashRange = attr(model, "LeashRange", DEFAULTS.leashRange),
        patrolRadius = attr(model, "PatrolRadius", DEFAULTS.patrolRadius),
        agentRadius = DEFAULTS.agentRadius,
        agentHeight = DEFAULTS.agentHeight,
        fov = attr(model, "FOV", DEFAULTS.fov),
        loseSightTime = attr(model, "LoseSightTime", DEFAULTS.loseSightTime),
    }

    humanoid.WalkSpeed = self.config.walkSpeed
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Subject
    humanoid.NameDisplayDistance = 40
    humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
    humanoid.NameOcclusion = Enum.NameOcclusion.OccludeAll

    self.animator = humanoid:FindFirstChildOfClass("Animator")
        or Instance.new("Animator", humanoid)
    -- Load idle/walk/attack/death tracks on self.animator here if the rig has them.

    self.rayParams = RaycastParams.new()
    self.rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = { model }
    local effects = workspace:FindFirstChild("Effects")
    if effects then
        table.insert(ignore, effects)
    end
    self.rayParams.FilterDescendantsInstances = ignore
    self.rayParams.IgnoreWater = true

    if root.Anchored then
        warn("[NPC] HumanoidRootPart is anchored and this NPC will never move: " .. model:GetFullName())
    end

    self.patrolPoints = self:_readPatrolPoints()

    self.diedConnection = humanoid.Died:Connect(function()
        self:die()
    end)

    return self
end

function NPC:_readPatrolPoints()
    local folder = workspace:FindFirstChild("NPCPatrol")
    local route = folder and folder:FindFirstChild(self.model.Name)
    if not route then
        return nil
    end

    local parts = {}
    for _, part in route:GetChildren() do
        if part:IsA("BasePart") then
            table.insert(parts, part)
        end
    end
    -- Name the route parts 01, 02, 03 ... so the order is the route order.
    table.sort(parts, function(a, b)
        return a.Name < b.Name
    end)

    local points = {}
    for _, part in parts do
        table.insert(points, part.Position)
    end
    return #points > 0 and points or nil
end

function NPC:_canSee(targetRoot)
    local delta = targetRoot.Position - self.root.Position
    local hit = workspace:Raycast(self.root.Position, delta, self.rayParams)
    return hit == nil or hit.Instance:IsDescendantOf(targetRoot.Parent)
end

function NPC:_inView(targetRoot, fovDegrees)
    local delta = targetRoot.Position - self.root.Position
    if delta.Magnitude < 0.1 then
        return true
    end
    local look = self.root.CFrame.LookVector
    return look:Dot(delta.Unit) >= math.cos(math.rad(fovDegrees * 0.5))
end

function NPC:_nearestPlayerDistance()
    local nearest = math.huge
    for _, player in Players:GetPlayers() do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local distance = (root.Position - self.root.Position).Magnitude
            if distance < nearest then
                nearest = distance
            end
        end
    end
    return nearest
end

function NPC:_findTarget()
    -- Keep the current target while it is valid and inside the leash. This
    -- prevents target flicker between two players at similar distances.
    if self.target then
        local targetRoot = self.target:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = self.target:FindFirstChildOfClass("Humanoid")
        if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
            local distance = (targetRoot.Position - self.root.Position).Magnitude
            if distance <= self.config.loseRange then
                return self.target
            end
        end
        self.target = nil
    end

    local best, bestDistance = nil, self.config.aggroRange

    for _, player in Players:GetPlayers() do
        local character = player.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local root = character:FindFirstChild("HumanoidRootPart")
            if humanoid and root and humanoid.Health > 0 then
                local distance = (root.Position - self.root.Position).Magnitude
                if distance < bestDistance
                    and self:_inView(root, self.config.fov)
                    and self:_canSee(root) then
                    best, bestDistance = character, distance
                end
            end
        end
    end

    return best
end

function NPC:_computePath(goal)
    local path = PathfindingService:CreatePath({
        AgentRadius = self.config.agentRadius,
        AgentHeight = self.config.agentHeight,
        AgentCanJump = true,
        AgentCanClimb = false,
        WaypointSpacing = 6,
    })

    local ok = pcall(function()
        path:ComputeAsync(self.root.Position, goal)
    end)

    if not ok or path.Status ~= Enum.PathStatus.Success then
        return nil
    end

    return path
end

function NPC:_pathTo(goal)
    if self.pathCooldown > 0 or self.pathPending then
        return
    end
    self.pathCooldown = 0.5

    if pathTokens <= 0 then
        return
    end
    pathTokens -= 1
    self.pathPending = true

    -- ComputeAsync yields. Run it in a task so one NPC never stalls the shared
    -- scheduler for every other NPC.
    task.spawn(function()
        local ok, path = pcall(self._computePath, self, goal)
        if self.dead then
            return
        end
        self.pathPending = false

        if not ok or not path then
            self.waypoints = nil
            return
        end

        local waypoints = path:GetWaypoints()
        if #waypoints == 0 then
            self.waypoints = nil
            self.needsPath = true
            return
        end

        if self.blockedConnection then
            self.blockedConnection:Disconnect()
        end
        self.blockedConnection = path.Blocked:Connect(function(blockedIndex)
            if blockedIndex >= self.waypointIndex then
                self.needsPath = true
            end
        end)

        self.waypoints = waypoints
        self.waypointIndex = 1
        while self.waypointIndex < #waypoints do
            local nextPosition = waypoints[self.waypointIndex + 1].Position
            local delta = nextPosition - self.root.Position
            if Vector3.new(delta.X, 0, delta.Z).Magnitude >= 2 then
                break
            end
            self.waypointIndex += 1
        end
        self.needsPath = false
    end)
end

function NPC:_followPath()
    if not self.waypoints then
        return false
    end
    if self.waypointIndex > #self.waypoints then
        self.waypoints = nil
        return false
    end

    local waypoint = self.waypoints[self.waypointIndex]
    local delta = waypoint.Position - self.root.Position
    -- Path waypoints sit on the floor while HumanoidRootPart sits a few studs
    -- above it, so "reached" is measured on the XZ plane. A jump waypoint is
    -- above the NPC and must be checked in 3D, or it would be skipped.
    local flat = Vector3.new(delta.X, 0, delta.Z).Magnitude
    local reached = flat < 3.5
    if waypoint.Action == Enum.PathWaypointAction.Jump then
        reached = delta.Magnitude < 3
    end
    if reached then
        self.waypointIndex += 1
        return true
    end

    if waypoint.Action == Enum.PathWaypointAction.Jump
        and self.humanoid.FloorMaterial ~= Enum.Material.Air then
        self.humanoid.Jump = true
    end

    self.humanoid:MoveTo(waypoint.Position)
    return true
end

function NPC:_face(targetRoot)
    local flat = Vector3.new(targetRoot.Position.X, self.root.Position.Y, targetRoot.Position.Z)
    if (flat - self.root.Position).Magnitude > 0.1 then
        self.root.CFrame = CFrame.lookAt(self.root.Position, flat)
    end
end

function NPC:_attack(target)
    local targetRoot = target:FindFirstChild("HumanoidRootPart")
    if not targetRoot then
        return
    end

    self.humanoid:MoveTo(self.root.Position) -- stop
    self:_face(targetRoot)
    self.attackTimer = self.config.attackCooldown

    task.delay(self.config.attackWindup, function()
        if self.dead or not target.Parent then
            return
        end

        local liveRoot = target:FindFirstChild("HumanoidRootPart")
        local liveHumanoid = target:FindFirstChildOfClass("Humanoid")
        if not liveRoot or not liveHumanoid or liveHumanoid.Health <= 0 then
            return
        end
        if (liveRoot.Position - self.root.Position).Magnitude > self.config.attackRange + 2 then
            return
        end
        if not self:_canSee(liveRoot) then
            return
        end

        liveHumanoid:TakeDamage(self.config.damage)
    end)
end

function NPC:_pickWanderPoint()
    local angle = math.random() * math.pi * 2
    local radius = math.random() * self.config.patrolRadius
    local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
    return self.home + offset
end

function NPC:_patrol(dt)
    self.wanderTimer -= dt
    if self.wanderTimer > 0 then
        if self.waypoints then
            self:_followPath()
        end
        return
    end

    self.wanderTimer = 4 + math.random() * 4

    local goal
    if self.patrolPoints then
        self.patrolIndex = (self.patrolIndex or 0) % #self.patrolPoints + 1
        goal = self.patrolPoints[self.patrolIndex]
    else
        goal = self:_pickWanderPoint()
    end

    -- Mid tier: nobody is close enough to notice a perfect route, so skip the
    -- path computation and walk straight there. Saves the whole path budget.
    if self.nearestDistance > NEAR_RADIUS then
        self.humanoid:MoveTo(goal)
        return
    end

    self:_pathTo(goal)
    if not self.waypoints and not self.pathPending then
        self.humanoid:MoveTo(goal) -- open ground fallback
    end
end

function NPC:_chase(target)
    local targetRoot = target:FindFirstChild("HumanoidRootPart")
    if not targetRoot then
        return
    end

    local distance = (targetRoot.Position - self.root.Position).Magnitude
    local canSee = self:_canSee(targetRoot)

    if canSee and distance < 25 then
        self.humanoid:MoveTo(targetRoot.Position)
        self.waypoints = nil
        return
    end

    if self.needsPath or not self.waypoints then
        self:_pathTo(targetRoot.Position)
    end

    if self.waypoints then
        self:_followPath()
    elseif canSee and not self.pathPending then
        self.humanoid:MoveTo(targetRoot.Position)
    end
end

function NPC:_returnHome()
    local distance = (self.root.Position - self.home).Magnitude
    if distance < 6 then
        self.state = "Patrol"
        self.waypoints = nil
        self.humanoid:MoveTo(self.home)
        return
    end

    if self.nearestDistance > NEAR_RADIUS then
        -- Mid tier: walk home in a straight line, no path request.
        self.humanoid:MoveTo(self.home)
        return
    end

    if self.needsPath or not self.waypoints then
        self:_pathTo(self.home)
    end

    if self.waypoints then
        self:_followPath()
    elseif not self.pathPending then
        self.humanoid:MoveTo(self.home)
    end
end

function NPC:update(dt)
    if self.dead then
        return
    end

    local humanoid = self.humanoid
    if humanoid.Health <= 0 then
        self:die()
        return
    end

    -- Distance tiers: the closest player decides how often this NPC thinks.
    -- Every NPC still runs on the same shared 10 Hz scheduler; sleeping ones
    -- simply return before any raycast, path or MoveTo is spent on them.
    self.tierTimer -= dt
    if self.tierTimer <= 0 then
        self.tierTimer = 0.5
        self.nearestDistance = self:_nearestPlayerDistance()
    end

    if self.nearestDistance > ACTIVE_RADIUS then
        if not self.dormant then
            self.dormant = true
            self.waypoints = nil
            self.humanoid:MoveTo(self.root.Position)
        end
        self.needsPath = true
        return
    end

    if self.dormant then
        self.dormant = false
        self.needsPath = true
        self.tickTimer = 0
    end

    local interval = self.nearestDistance <= NEAR_RADIUS and TICK or 0.3
    self.tickTimer += dt
    if self.tickTimer < interval then
        return
    end
    dt = self.tickTimer
    self.tickTimer = 0

    self.attackTimer = math.max(0, self.attackTimer - dt)
    self.perceptionTimer -= dt
    self.pathCooldown = math.max(0, self.pathCooldown - dt)

    if self.perceptionTimer <= 0 then
        self.perceptionTimer = 0.3
        self.target = self:_findTarget()
    end

    if self.target then
        local targetRoot = self.target:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = self.target:FindFirstChildOfClass("Humanoid")
        if not targetRoot or not targetHumanoid or targetHumanoid.Health <= 0 then
            self.target = nil
            self.lastSeen = 0
        elseif self:_canSee(targetRoot) then
            self.lastSeen = 0
        else
            self.lastSeen += dt
        end
    end

    local distanceToHome = (self.root.Position - self.home).Magnitude

    if self.target then
        local targetRoot = self.target.HumanoidRootPart
        local distance = (targetRoot.Position - self.root.Position).Magnitude

        if distance > self.config.loseRange
            or distanceToHome > self.config.leashRange
            or self.lastSeen > self.config.loseSightTime then
            self.target = nil
            self.lastSeen = 0
            self.state = "Return"
            self.needsPath = true
        elseif distance <= self.config.attackRange and self:_canSee(targetRoot) then
            self.state = "Attack"
        else
            self.state = "Chase"
        end
    elseif self.state ~= "Return" then
        self.state = "Patrol"
    end

    if self.state == "Attack" then
        if self.attackTimer <= 0 and self.target then
            self:_attack(self.target)
        end
    elseif self.state == "Chase" then
        if self.target then
            self:_chase(self.target)
        end
    elseif self.state == "Return" then
        self:_returnHome()
    else
        self:_patrol(dt)
    end

    -- Stuck recovery: no progress for 2 s -> re-path and try a jump.
    -- Attack deliberately stands still, so it must never look like a stall.
    if self.state == "Attack" then
        self.stuckTime = 0
        self.lastPosition = self.root.Position
    elseif (self.root.Position - self.lastPosition).Magnitude < 0.5 then
        self.stuckTime += dt
    else
        self.stuckTime = 0
        self.lastPosition = self.root.Position
    end

    if self.stuckTime > 2 then
        self.stuckTime = 0
        self.needsPath = true
        self.waypoints = nil
        if humanoid.FloorMaterial ~= Enum.Material.Air then
            humanoid.Jump = true
        end
    end
end

function NPC:die()
    if self.dead then
        return
    end
    self.dead = true

    if self.diedConnection then
        self.diedConnection:Disconnect()
    end
    if self.blockedConnection then
        self.blockedConnection:Disconnect()
    end

    self.humanoid.WalkSpeed = 0
    self.humanoid:MoveTo(self.root.Position)
    registry[self.model] = nil

    task.delay(5, function()
        if self.model.Parent then
            self.model:Destroy()
        end
    end)
end

local function attach(model)
    if registry[model] or not model:IsA("Model") then
        return
    end

    task.spawn(function()
        local humanoid = model:WaitForChild("Humanoid", 10)
        local root = model:WaitForChild("HumanoidRootPart", 10)
        if not humanoid or not root then
            warn("[NPC] missing Humanoid or HumanoidRootPart: " .. model:GetFullName())
            return
        end
        registry[model] = NPC.new(model, humanoid, root)
    end)
end

for _, model in CollectionService:GetTagged("NPC") do
    attach(model)
end
CollectionService:GetInstanceAddedSignal("NPC"):Connect(attach)
CollectionService:GetInstanceRemovedSignal("NPC"):Connect(function(model)
    local npc = registry[model]
    if npc then
        npc:die()
    end
end)

-- Refill the global path budget once per second.
task.spawn(function()
    while true do
        task.wait(1)
        pathTokens = PATHS_PER_SECOND
    end
end)

-- One scheduler for every NPC: never one Heartbeat connection per NPC.
local accumulator = 0
RunService.Heartbeat:Connect(function(dt)
    accumulator += dt
    if accumulator < TICK then
        return
    end

    local step = accumulator
    accumulator = 0

    for model, npc in pairs(registry) do
        if not model.Parent then
            registry[model] = nil
        else
            local ok, err = pcall(npc.update, npc, step)
            if not ok then
                warn("[NPC] update failed for " .. model:GetFullName() .. ": " .. tostring(err))
            end
        end
    end
end)
