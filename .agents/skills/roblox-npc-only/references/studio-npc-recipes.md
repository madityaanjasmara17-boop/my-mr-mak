# Roblox Studio NPC Recipes (Luau & Studio MCP)

All code below runs directly inside Roblox Studio via `execute_luau` (or inside a
server `Script` / `ModuleScript`). Never build or rig Roblox NPCs in Blender or
external AI 3D tools.

---

## 1. Build a Clean Default R6 NPC Rig in Luau

Creates a standard 5-stud R6 `Model` with valid `Motor6D` pivots, `Humanoid`,
`Animator`, `BodyColors`, optional `Shirt`/`Pants`/`Face`, ready for customization
or `Accessory` attachment:

```luau
local function createR6NPC(name: string, position: Vector3): Model
    local model = Instance.new("Model")
    model.Name = name

    local function makePart(partName: string, size: Vector3, cframe: CFrame, canCollide: boolean): Part
        local p = Instance.new("Part")
        p.Name = partName
        p.Size = size
        p.CFrame = cframe
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Material = Enum.Material.SmoothPlastic
        p.CanCollide = canCollide
        p.Anchored = false
        p.Parent = model
        return p
    end

    local rootCF = CFrame.new(position + Vector3.new(0, 3, 0))
    local hrp = makePart("HumanoidRootPart", Vector3.new(2, 2, 1), rootCF, false)
    hrp.Transparency = 1

    local torso = makePart("Torso", Vector3.new(2, 2, 1), rootCF, true)
    local head = makePart("Head", Vector3.new(2, 1, 1), rootCF * CFrame.new(0, 1.5, 0), true)
    local headMesh = Instance.new("SpecialMesh")
    headMesh.MeshType = Enum.MeshType.Head
    headMesh.Scale = Vector3.new(1.25, 1.25, 1.25)
    headMesh.Parent = head

    local face = Instance.new("Decal")
    face.Name = "face"
    face.Face = Enum.NormalId.Front
    face.Texture = "rbxasset://textures/face.png"
    face.Parent = head

    local leftArm = makePart("Left Arm", Vector3.new(1, 2, 1), rootCF * CFrame.new(-1.5, 0, 0), false)
    local rightArm = makePart("Right Arm", Vector3.new(1, 2, 1), rootCF * CFrame.new(1.5, 0, 0), false)
    local leftLeg = makePart("Left Leg", Vector3.new(1, 2, 1), rootCF * CFrame.new(-0.5, -2, 0), false)
    local rightLeg = makePart("Right Leg", Vector3.new(1, 2, 1), rootCF * CFrame.new(0.5, -2, 0), false)

    local function weldJoint(jName: string, p0: BasePart, p1: BasePart, c0: CFrame, c1: CFrame)
        local m = Instance.new("Motor6D")
        m.Name = jName
        m.Part0 = p0
        m.Part1 = p1
        m.C0 = c0
        m.C1 = c1
        m.Parent = p0
    end

    weldJoint("RootJoint", hrp, torso, CFrame.Angles(-math.pi / 2, math.pi, 0), CFrame.Angles(-math.pi / 2, math.pi, 0))
    weldJoint("Neck", torso, head, CFrame.new(0, 1, 0) * CFrame.Angles(-math.pi / 2, math.pi, 0), CFrame.new(0, -0.5, 0) * CFrame.Angles(-math.pi / 2, math.pi, 0))
    weldJoint("Right Shoulder", torso, rightArm, CFrame.new(1, 0.5, 0) * CFrame.Angles(0, math.pi / 2, 0), CFrame.new(-0.5, 0.5, 0) * CFrame.Angles(0, math.pi / 2, 0))
    weldJoint("Left Shoulder", torso, leftArm, CFrame.new(-1, 0.5, 0) * CFrame.Angles(0, -math.pi / 2, 0), CFrame.new(0.5, 0.5, 0) * CFrame.Angles(0, -math.pi / 2, 0))
    weldJoint("Right Hip", torso, rightLeg, CFrame.new(1, -1, 0) * CFrame.Angles(0, math.pi / 2, 0), CFrame.new(0.5, 1, 0) * CFrame.Angles(0, math.pi / 2, 0))
    weldJoint("Left Hip", torso, leftLeg, CFrame.new(-1, -1, 0) * CFrame.Angles(0, -math.pi / 2, 0), CFrame.new(-0.5, 1, 0) * CFrame.Angles(0, -math.pi / 2, 0))

    -- Standard attachments for accessories and grips
    local function addAtt(parent: BasePart, attName: string, pos: Vector3)
        local a = Instance.new("Attachment")
        a.Name = attName
        a.Position = pos
        a.Parent = parent
    end
    addAtt(head, "HairAttachment", Vector3.new(0, 0.6, 0))
    addAtt(head, "HatAttachment", Vector3.new(0, 0.6, 0))
    addAtt(head, "FaceFrontAttachment", Vector3.new(0, 0, -0.6))
    addAtt(torso, "BodyBackAttachment", Vector3.new(0, 0, 0.5))
    addAtt(torso, "BodyFrontAttachment", Vector3.new(0, 0, -0.5))
    addAtt(rightArm, "RightGripAttachment", Vector3.new(0, -1, 0))
    addAtt(leftArm, "LeftGripAttachment", Vector3.new(0, -1, 0))

    local bodyColors = Instance.new("BodyColors")
    bodyColors.Parent = model

    local humanoid = Instance.new("Humanoid")
    humanoid.RigType = Enum.HumanoidRigType.R6
    humanoid.Parent = model

    local animator = Instance.new("Animator")
    animator.Parent = humanoid

    model.PrimaryPart = hrp
    model.Parent = workspace
    return model
end
```

---

## 2. Build a Clean Default R15 NPC Rig in Luau (`HumanoidDescription`)

Inside Roblox Studio (`execute_luau`), `Players:CreateHumanoidModelFromDescription`
creates an official, properly proportioned R15 (or R6) rig with all 15 MeshParts,
`Motor6D` joints, attachments, `Animator`, and optional catalog/body-color settings:

```luau
local Players = game:GetService("Players")

local desc = Instance.new("HumanoidDescription")
desc.HeadColor = Color3.fromRGB(245, 205, 175)
desc.TorsoColor = Color3.fromRGB(48, 86, 130)
desc.LeftArmColor = Color3.fromRGB(245, 205, 175)
desc.RightArmColor = Color3.fromRGB(245, 205, 175)
desc.LeftLegColor = Color3.fromRGB(40, 44, 52)
desc.RightLegColor = Color3.fromRGB(40, 44, 52)

-- Optional: copy outfit/scales/accessories by ID or apply custom Shirt/Pants/Accessories below
-- desc.Shirt = 0
-- desc.Pants = 0
-- desc.Face = 0

local npc = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
npc.Name = "TownGuard_R15"
npc:PivotTo(CFrame.new(0, 3, 0))
npc.Parent = workspace
```

> **Tip:** If you want a blocky R15 character (matching classic Roblox proportions
> with 15 articulated joints), keep all body part IDs at `0` on `HumanoidDescription`.
> To apply custom uploaded 2D art (`upload_image` / `roblox-upload.mjs`), attach
> `Shirt`, `Pants`, `ShirtGraphic`, or `Head.face.Texture` after creation.

---

## 3. Attach Custom Studio-Built Parts & Accessories (Zero Collision Drift)

When sculpting hair, armor, robes, hats, tails, or weapons out of `Part`,
`WedgePart`, `CornerWedgePart`, `SpecialMesh`, or CSG `UnionOperation` in Studio:

```luau
local function attachDecorModel(targetLimb: BasePart, decorModel: Model, localOffset: CFrame)
    decorModel:PivotTo(targetLimb.CFrame * localOffset)
    for _, inst in decorModel:GetDescendants() do
        if inst:IsA("BasePart") then
            inst.Anchored = false
            inst.CanCollide = false
            inst.CanTouch = false
            inst.CanQuery = false
            inst.Massless = true
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = targetLimb
            weld.Part1 = inst
            weld.Parent = inst
        end
    end
    decorModel.Parent = targetLimb.Parent
end
```

Always set `Massless = true` and `CanCollide = false` on attached parts so heavy
shoulder armor, hats, or skirts do not alter the `Humanoid` center of mass or
cause physics jitter.

---

## 4. CSG Sculpting in Studio (`GeometryService`)

To carve curved collars, visors, hoods, helmets, or sleek armor silhouettes
inside Studio without Blender, combine/subtract primitives via `GeometryService`:

```luau
local GeometryService = game:GetService("GeometryService")

local success, results = pcall(function()
    return GeometryService:SubtractAsync(basePart, { cutterPart }, {
        CollisionFidelity = Enum.CollisionFidelity.Box,
        RenderFidelity = Enum.RenderFidelity.Automatic,
    })
end)
if success and results and results[1] then
    local union = results[1]
    union.CanCollide = false
    union.Massless = true
    union.Parent = targetModel
    basePart:Destroy()
    cutterPart:Destroy()
end
```

---

## 5. Image-Matched NPC Workflow with Studio MCP Tools

When matching a supplied reference image (`visuals/<npc>/<npc>-front.png`):

1. **Convert local image to Studio URI (when using Studio's image-guided tools):**
   - `store_image(filePath="<repo>/workspace/<card>/visuals/<npc>/<npc>-front.png", studio_id=...)`
     → returns `IMAGEID_<id>`.
   - `upload_image(imagePaths=[...], studio_id=...)` (or `node scripts/roblox-upload.mjs --type Decal`)
     → returns `rbxassetid://...` for `Decal` / `Shirt` / `Pants` / `SurfaceAppearance`.
2. **Choose Studio build route:**
   - **Blocky R6/R15 + Part Kitbash:** build R6 or R15 base in `execute_luau`,
     set `BodyColors` sampled from the reference, apply `Shirt`/`Pants`/`Face`,
     and sculpt custom hair/headgear/outfit layers from Parts + `GeometryService`
     Unions.
   - **Part-model directly from image:** call `generate_procedural_model` with
     `attachedImageUri: "IMAGEID_<id>"`, `segmentation: "explicit"`,
     `partNames: "Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg, Hair, Weapon"`,
     then inspect, refine colors/scales via `execute_luau`, and rig with
     `Motor6D` joints or `auto_setup_avatar(setup_type="Development")`.
   - **Custom organic creature / detailed NPC:** call `generate_avatar`
     (`pipelineName: "npc"`, `dynamicHead: true`) for humanoids OR
     `generate_mesh` (`maxTriangles: 15000`, `segmentation: "explicit"`) +
     `generate_texture(hintImage=...)` + `segment_mesh` +
     `auto_setup_avatar(setup_type="Development")`.
3. **Animate inside Studio:**
   - Attach Roblox default `Animate` / R6-R15 animation IDs, OR
   - Call `generate_animation(instance_path="Workspace.<NPC>", textPrompt="...")`, OR
   - Author procedural `Motor6D.Transform` cycles in Luau (breathing, walk swing,
     melee windup) or publish a `KeyframeSequence` via Studio's Animation Editor.
4. **Verify side-by-side (`screen_capture`) + Playtest (`start_stop_play`):**
   - Place a 5-stud R6/R15 reference rig beside the NPC.
   - Capture front, side, back, and face close-up with `screen_capture`.
   - Compare every visible detail against the reference image, fix in Studio
     until matched, verify `start_stop_play` + `get_console_output`, move
     template to `ServerStorage.NPCs`, and call `save_place`.
