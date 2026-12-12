--!nonstrict
-- NPC/Rig.lua
-- Builds the child as a reproducible R15 rig and animates it procedurally.
--
-- The rig uses the standard R15 layout: HumanoidRootPart, 15 body parts, the
-- R15 Motor6D names (Root, Waist, Neck, Left/Right Shoulder, Elbow, Wrist,
-- Hip, Knee and Ankle), a Humanoid with RigType R15 and an Animator.
-- The root stays anchored. The server writes Motor6D.C0 for each pose frame.
-- C0 replicates to every client, so all players see the same reaction without
-- animation assets, Toolbox access or animation permissions. Elbows, wrists,
-- knees and ankles stay straight, so each limb moves from its shoulder or hip.
--
-- PrimaryPart is HumanoidRootPart, which Multiplayer uses for range checks.

local Rig = {}

-- Layout in root space: the feet touch y = -3 and the head top is y = 2.3,
-- so Config.groundOffset (3) still puts the feet on the ChildSpawn marker.
local ROOT_SIZE = Vector3.new(2, 2, 1)
local SIZES = {
	LowerTorso = Vector3.new(2, 0.6, 1),
	UpperTorso = Vector3.new(2, 1.4, 1),
	Head = Vector3.new(1.3, 1.3, 1.2),
	UpperArm = Vector3.new(1, 1, 1),
	LowerArm = Vector3.new(1, 0.75, 1),
	Hand = Vector3.new(1, 0.25, 1),
	UpperLeg = Vector3.new(1, 1, 1),
	LowerLeg = Vector3.new(1, 0.75, 1),
	Foot = Vector3.new(1, 0.25, 1),
}

local HIP_HEIGHT = 2 -- root bottom (y = -1) to the feet (y = -3)
local ROOT_C0 = CFrame.new(0, -0.7, 0) -- LowerTorso centre in root space
local WAIST = { c0 = CFrame.new(0, 0.3, 0), c1 = CFrame.new(0, -0.7, 0) }
local NECK = { c0 = CFrame.new(0, 0.7, 0), c1 = CFrame.new(0, -0.65, 0) }
local SHOULDER = { left = CFrame.new(-1.5, 0.7, 0), right = CFrame.new(1.5, 0.7, 0) }
local HIP = { left = CFrame.new(-0.5, -0.3, 0), right = CFrame.new(0.5, -0.3, 0) }
local LIMB_TOP = CFrame.new(0, 0.5, 0) -- top of an upper arm or an upper leg
local MIDDLE = { c0 = CFrame.new(0, -0.5, 0), c1 = CFrame.new(0, 0.375, 0) } -- elbow and knee
local END = { c0 = CFrame.new(0, -0.375, 0), c1 = CFrame.new(0, 0.125, 0) } -- wrist and ankle

-- Prop offsets in Activities are measured from the centre of a 2-stud arm.
-- The upper arm centre is 0.5 studs higher, so props move down by 0.5 studs.
local ARM_CENTRE = CFrame.new(0, -0.5, 0)

local DEFAULT_PALETTE = {
	skin = Color3.fromRGB(242, 196, 160),
	shirt = Color3.fromRGB(240, 92, 92),
	pants = Color3.fromRGB(64, 84, 140),
}

-- Body part name -> size key and palette key.
local BODY = {
	{ "LowerTorso", "LowerTorso", "pants" },
	{ "UpperTorso", "UpperTorso", "shirt" },
	{ "Head", "Head", "skin" },
	{ "LeftUpperArm", "UpperArm", "shirt" },
	{ "LeftLowerArm", "LowerArm", "skin" },
	{ "LeftHand", "Hand", "skin" },
	{ "RightUpperArm", "UpperArm", "shirt" },
	{ "RightLowerArm", "LowerArm", "skin" },
	{ "RightHand", "Hand", "skin" },
	{ "LeftUpperLeg", "UpperLeg", "pants" },
	{ "LeftLowerLeg", "LowerLeg", "pants" },
	{ "LeftFoot", "Foot", "pants" },
	{ "RightUpperLeg", "UpperLeg", "pants" },
	{ "RightLowerLeg", "LowerLeg", "pants" },
	{ "RightFoot", "Foot", "pants" },
}

-- Joint name, Part0, Part1, C0, C1. The order is parent before child.
local JOINTS = {
	{ "Root", "HumanoidRootPart", "LowerTorso", ROOT_C0, CFrame.new() },
	{ "Waist", "LowerTorso", "UpperTorso", WAIST.c0, WAIST.c1 },
	{ "Neck", "UpperTorso", "Head", NECK.c0, NECK.c1 },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm", SHOULDER.left, LIMB_TOP },
	{ "LeftElbow", "LeftUpperArm", "LeftLowerArm", MIDDLE.c0, MIDDLE.c1 },
	{ "LeftWrist", "LeftLowerArm", "LeftHand", END.c0, END.c1 },
	{ "RightShoulder", "UpperTorso", "RightUpperArm", SHOULDER.right, LIMB_TOP },
	{ "RightElbow", "RightUpperArm", "RightLowerArm", MIDDLE.c0, MIDDLE.c1 },
	{ "RightWrist", "RightLowerArm", "RightHand", END.c0, END.c1 },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg", HIP.left, LIMB_TOP },
	{ "LeftKnee", "LeftUpperLeg", "LeftLowerLeg", MIDDLE.c0, MIDDLE.c1 },
	{ "LeftAnkle", "LeftLowerLeg", "LeftFoot", END.c0, END.c1 },
	{ "RightHip", "LowerTorso", "RightUpperLeg", HIP.right, LIMB_TOP },
	{ "RightKnee", "RightUpperLeg", "RightLowerLeg", MIDDLE.c0, MIDDLE.c1 },
	{ "RightAnkle", "RightLowerLeg", "RightFoot", END.c0, END.c1 },
}

Rig.PART_NAMES = {}
for _, entry in BODY do
	table.insert(Rig.PART_NAMES, entry[1])
end
Rig.JOINT_NAMES = {}
for _, entry in JOINTS do
	table.insert(Rig.JOINT_NAMES, entry[1])
end

local function angles(a)
	if not a then
		return CFrame.new()
	end
	return CFrame.Angles(a.x or 0, a.y or 0, a.z or 0)
end

local function makePart(name, size, color, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function makeMotor(name, part0, part1, c0, c1)
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = part0
	motor.Part1 = part1
	motor.C0 = c0
	motor.C1 = c1
	-- Parented under Part1, which is where R15 tools expect to find joints.
	motor.Parent = part1
	-- Place Part1 now, so props welded before the first physics step line up.
	part1.CFrame = part0.CFrame * c0 * c1:Inverse()
	return motor
end

local function makeFace(head)
	local eyes = Instance.new("Folder")
	eyes.Name = "Face"
	eyes.Parent = head

	local front = -(head.Size.Z / 2) - 0.02
	for _, side in { -1, 1 } do
		local eye = makePart("Eye", Vector3.new(0.22, 0.28, 0.08), Color3.fromRGB(28, 28, 32), eyes)
		eye.CFrame = head.CFrame * CFrame.new(side * 0.36, 0.16, front)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = head
		weld.Part1 = eye
		weld.Parent = eye
	end

	local mouth = makePart("Mouth", Vector3.new(0.5, 0.1, 0.08), Color3.fromRGB(96, 44, 44), eyes)
	mouth.CFrame = head.CFrame * CFrame.new(0, -0.26, front)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = head
	weld.Part1 = mouth
	weld.Parent = mouth
end

local function makeHumanoid(model)
	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = HIP_HEIGHT
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	-- The root is anchored and the server scripts every pose, so the
	-- Humanoid state machine has nothing to do.
	pcall(function()
		humanoid.EvaluateStateMachine = false
	end)
	humanoid.Parent = model

	local animator = Instance.new("Animator")
	animator.Parent = humanoid
	return humanoid, animator
end

-- Builds the child at `position` (the root CFrame, already raised off the ground).
function Rig.build(position, palette)
	-- Palette entries are immutable Color3 values; the mutable table is per rig.
	palette = table.clone(palette or DEFAULT_PALETTE)

	local model = Instance.new("Model")
	-- Rig.build owns partial allocations until it successfully returns a rig.
	-- The caller cannot clean up a model it never received.
	local ok, result = xpcall(function()
	model.Name = "UselessChild"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local root = makePart("HumanoidRootPart", ROOT_SIZE, palette.skin, model)
	root.Transparency = 1
	root.Anchored = true
	root.CanQuery = true
	root.CFrame = position

	local parts = { HumanoidRootPart = root }
	local tintParts = {}
	for _, entry in BODY do
		local part = makePart(entry[1], SIZES[entry[2]], palette[entry[3]], model)
		part.CFrame = position
		parts[entry[1]] = part
		table.insert(tintParts, { part = part, key = entry[3] })
	end

	local motors = {}
	for _, entry in JOINTS do
		motors[entry[1]] = makeMotor(entry[1], parts[entry[2]], parts[entry[3]], entry[4], entry[5])
	end

	local humanoid, animator = makeHumanoid(model)

	makeFace(parts.Head)

	local propFolder = Instance.new("Folder")
	propFolder.Name = "Props"
	propFolder.Parent = model

	local rig = {
		model = model,
		root = root,
		humanoid = humanoid,
		animator = animator,
		parts = parts,
		tintParts = tintParts,
		torso = parts.UpperTorso,
		lowerTorso = parts.LowerTorso,
		head = parts.Head,
		leftArm = parts.LeftUpperArm,
		rightArm = parts.RightUpperArm,
		rightHand = parts.RightHand,
		leftLeg = parts.LeftUpperLeg,
		rightLeg = parts.RightUpperLeg,
		propFolder = propFolder,
		prop = nil,
		palette = palette,
		motors = motors,
		joints = {
			root = motors.Root,
			neck = motors.Neck,
			leftShoulder = motors.LeftShoulder,
			rightShoulder = motors.RightShoulder,
			leftHip = motors.LeftHip,
			rightHip = motors.RightHip,
		},
	}

	model.PrimaryPart = root
	return rig
	end, function(message) return tostring(message) end)
	if not ok then
		pcall(function() model:Destroy() end)
		error(result, 0)
	end
	return result
end

--------------------------------------------------------------------------
-- Poses
--
-- Each pose returns joint angles for one frame. `t` is seconds since the
-- activity started, `speed` scales locomotion (0 = standing).
--------------------------------------------------------------------------

local POSES = {}

function POSES.idle(t, speed)
	local breath = math.sin(t * 1.6) * 0.05
	local sway = math.sin(t * 0.8) * 0.06
	return {
		leftArm = { x = breath, z = 0.05 },
		rightArm = { x = -breath, z = -0.05 },
		head = { y = sway },
	}
end

function POSES.walk(t, speed)
	local swing = math.sin(t * 9) * (0.35 + 0.5 * math.clamp(speed, 0, 1))
	return {
		leftArm = { x = swing },
		rightArm = { x = -swing },
		leftLeg = { x = -swing },
		rightLeg = { x = swing },
		head = { y = math.sin(t * 4.5) * 0.1 },
	}
end

function POSES.chew(t)
	local bite = math.abs(math.sin(t * 5))
	return {
		rightArm = { x = -2.2 + bite * 0.3 },
		leftArm = { x = -0.4, z = 0.2 },
		head = { x = 0.15 + bite * 0.1 },
	}
end

function POSES.phone(t)
	return {
		rightArm = { x = -1.3, z = -0.25 },
		leftArm = { x = -0.3, z = 0.15 },
		head = { x = 0.35, y = math.sin(t * 1.5) * 0.2 },
	}
end

function POSES.gaming(t)
	local tap = math.sin(t * 14) * 0.08
	return {
		leftArm = { x = -1.5, z = 0.2 },
		rightArm = { x = -1.5, z = -0.2 },
		leftLeg = { x = tap },
		rightLeg = { x = -tap },
		head = { x = 0.25 },
	}
end

function POSES.drive(t, speed)
	local steer = math.sin(t * 3) * 0.3
	return {
		leftArm = { x = -1.2, z = 0.1 },
		rightArm = { x = -1.2, z = steer },
		leftLeg = { x = -1.2 },
		rightLeg = { x = -1.2 },
		head = { y = steer },
	}
end

function POSES.cook(t)
	local stir = math.sin(t * 7) * 0.5
	return {
		rightArm = { x = -1.4, y = stir },
		leftArm = { x = -1.0, z = 0.25 },
		head = { x = 0.2 },
	}
end

function POSES.mic(t)
	return {
		rightArm = { x = -2.4, z = -0.2 },
		leftArm = { x = -0.6, z = 0.6 },
		head = { x = -0.1, y = math.sin(t * 2) * 0.15 },
	}
end

function POSES.count(t)
	local tap = math.abs(math.sin(t * 6)) * 0.3
	return {
		leftArm = { x = -1.2 },
		rightArm = { x = -1.2 + tap },
		head = { x = 0.3 },
	}
end

function POSES.paint(t)
	local sweep = math.sin(t * 2.2)
	return {
		rightArm = { x = -1.6, y = sweep * 0.8 },
		leftArm = { x = -0.5, z = 0.2 },
		head = { y = sweep * 0.3 },
	}
end

function POSES.lift(t)
	local pump = (math.sin(t * 3) + 1) / 2
	return {
		leftArm = { x = -1.0 - pump * 1.2, z = 0.4 },
		rightArm = { x = -1.0 - pump * 1.2, z = -0.4 },
		leftLeg = { x = 0.15 },
		rightLeg = { x = 0.15 },
		head = { x = -0.2 },
	}
end

function POSES.look(t)
	return {
		rightArm = { x = -2.7, z = -0.3 },
		leftArm = { x = -2.5, z = 0.3 },
		head = { x = -0.4, y = math.sin(t * 0.9) * 0.4 },
	}
end

function POSES.flail(t)
	local fast = math.sin(t * 18)
	return {
		leftArm = { x = fast * 2.4, z = 1.1 },
		rightArm = { x = -fast * 2.4, z = -1.1 },
		leftLeg = { x = fast * 0.7 },
		rightLeg = { x = -fast * 0.7 },
		head = { x = fast * 0.3, y = -fast * 0.5 },
	}
end

function POSES.shake(t)
	return {
		leftArm = { x = -0.4, z = 0.3 },
		rightArm = { x = -0.4, z = -0.3 },
		head = { y = math.sin(t * 16) * 0.5, x = 0.1 },
	}
end

function POSES.drum(t)
	local beat = math.sin(t * 12)
	return {
		leftArm = { x = -1.6 - beat * 0.6 },
		rightArm = { x = -1.6 + beat * 0.6 },
		head = { x = beat * 0.15 },
	}
end

function POSES.scribble(t)
	local write = math.sin(t * 11) * 0.25
	return {
		rightArm = { x = -1.4, y = write },
		leftArm = { x = -1.2 },
		head = { x = 0.45 },
	}
end

function POSES.spin(t)
	local spin = t * 6
	return {
		leftArm = { x = -1.2, z = 0.6 },
		rightArm = { x = -1.2, z = -0.6 },
		head = { y = spin },
		spinBody = true,
	}
end

function POSES.cheer(t)
	local jump = math.abs(math.sin(t * 5))
	return {
		leftArm = { x = -2.9, z = 0.5 },
		rightArm = { x = -2.9, z = -0.5 },
		leftLeg = { x = jump * 0.3 },
		rightLeg = { x = jump * 0.3 },
		head = { x = -0.2 },
		hop = jump * 0.5,
	}
end

function POSES.flex(t)
	local squeeze = math.sin(t * 4) * 0.15
	return {
		leftArm = { x = -1.1, z = 1.5 + squeeze },
		rightArm = { x = -1.1, z = -1.5 - squeeze },
		head = { y = math.sin(t * 2) * 0.2 },
	}
end

function POSES.dance(t)
	local bounce = math.sin(t * 8)
	return {
		leftArm = { x = -1.8 + bounce * 0.8, z = 0.8 },
		rightArm = { x = -1.8 - bounce * 0.8, z = -0.8 },
		leftLeg = { x = bounce * 0.4 },
		rightLeg = { x = -bounce * 0.4 },
		head = { y = bounce * 0.4 },
		hop = math.abs(bounce) * 0.4,
	}
end

Rig.POSES = POSES

function Rig.hasPose(name)
	return POSES[name] ~= nil
end

-- Applies one pose frame. `t` is activity-local seconds.
-- `hop` lifts the body and `spinBody` turns it through the Root joint, so the
-- anchored HumanoidRootPart (used for range checks) never drifts.
function Rig.setPose(rig, name, t, speed)
	local poseFn = POSES[name] or POSES.idle
	local pose = poseFn(t or 0, speed or 0)
	local joints = rig.joints

	joints.leftShoulder.C0 = SHOULDER.left * angles(pose.leftArm)
	joints.rightShoulder.C0 = SHOULDER.right * angles(pose.rightArm)
	joints.leftHip.C0 = HIP.left * angles(pose.leftLeg)
	joints.rightHip.C0 = HIP.right * angles(pose.rightLeg)
	joints.neck.C0 = NECK.c0 * angles(pose.head)

	local lift = tonumber(pose.hop) or 0
	local turn = if pose.spinBody then (t or 0) * 6 else 0
	joints.root.C0 = ROOT_C0 * CFrame.new(0, lift, 0) * CFrame.Angles(0, turn, 0)

	return pose
end

--------------------------------------------------------------------------
-- Props, tint and label
--------------------------------------------------------------------------

function Rig.clearProp(rig)
	if rig.prop then
		rig.prop:Destroy()
		rig.prop = nil
	end
end

function Rig.setProp(rig, spec)
	Rig.clearProp(rig)
	if not spec then
		return
	end

	local part = Instance.new("Part")
	part.Name = spec.name
	part.Size = spec.size
	part.Color = spec.color
	part.Material = spec.material or Enum.Material.SmoothPlastic
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = rig.rightArm.CFrame * ARM_CENTRE * spec.offset
	part.Parent = rig.propFolder

	-- The arm is rigid, so a weld to the hand keeps the prop in the grip.
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = rig.rightHand or rig.rightArm
	weld.Part1 = part
	weld.Parent = part

	rig.prop = part
end

-- Blends the whole body toward a colour. alpha 0 restores the palette.
function Rig.tint(rig, color, alpha)
	local palette = rig.palette
	local colours = {
		skin = palette.skin:Lerp(color, alpha),
		shirt = palette.shirt:Lerp(color, alpha),
		pants = palette.pants:Lerp(color, alpha),
	}
	for _, entry in rig.tintParts do
		entry.part.Color = colours[entry.key]
	end
end

function Rig.setLabel(rig, text)
	if not rig.label then
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "ActivityLabel"
		billboard.Size = UDim2.fromScale(6, 1.4)
		billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = 80
		billboard.Parent = rig.head

		local label = Instance.new("TextLabel")
		label.Name = "Text"
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextStrokeTransparency = 0.4
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.Text = ""
		label.Parent = billboard

		rig.label = billboard
		rig.labelText = label
	end

	local textLabel = rig.labelText or rig.label:FindFirstChild("Text")
	if textLabel then
		textLabel.Text = text or ""
	end
end

function Rig.destroy(rig)
	if rig and rig.model then
		rig.model:Destroy()
	end
end

return Rig
