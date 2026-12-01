--!strict

-- SchoolKit is intentionally self-contained so the frontage can be rebuilt from
-- source without requiring imported meshes, textures, packages, or descendants.
local SchoolKit = {}

local FACADE_WIDTH = 24
local FACADE_HEIGHT = 14
local FRONT_Z = -12
local ENTRANCE_WIDTH = 10
local ENTRANCE_HEADROOM = 10.5

local WALL_COLOR = Color3.fromRGB(231, 224, 208)
local ACCENT_COLOR = Color3.fromRGB(42, 91, 130)
local TRIM_COLOR = Color3.fromRGB(249, 247, 239)
local GLASS_COLOR = Color3.fromRGB(96, 190, 214)
local ROOF_COLOR = Color3.fromRGB(55, 65, 82)
local DOOR_COLOR = Color3.fromRGB(35, 58, 74)

local function addPart(
	parent: Model,
	name: string,
	size: Vector3,
	localCFrame: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	transparency: number?
): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = localCFrame
	part.Color = color
	part.Material = material
	part.CanCollide = canCollide
	part.CanQuery = canCollide
	part.CanTouch = canCollide
	part.CastShadow = canCollide
	if transparency ~= nil then
		part.Transparency = transparency
	end
	part.Parent = parent
	return part
end

local function addWindow(parent: Model, name: string, x: number, y: number): ()
	local glass = addPart(
		parent,
		name .. "Glass",
		Vector3.new(4.1, 4.3, 0.14),
		CFrame.new(x, y, FRONT_Z - 0.57),
		GLASS_COLOR,
		Enum.Material.Glass,
		false,
		0.28
	)
	glass.Reflectance = 0.08

	local frameDepth = 0.22
	local frameZ = FRONT_Z - 0.7
	addPart(parent, name .. "TrimLeft", Vector3.new(0.24, 4.8, frameDepth), CFrame.new(x - 2.2, y, frameZ), TRIM_COLOR, Enum.Material.SmoothPlastic, false)
	addPart(parent, name .. "TrimRight", Vector3.new(0.24, 4.8, frameDepth), CFrame.new(x + 2.2, y, frameZ), TRIM_COLOR, Enum.Material.SmoothPlastic, false)
	addPart(parent, name .. "TrimTop", Vector3.new(4.64, 0.24, frameDepth), CFrame.new(x, y + 2.28, frameZ), TRIM_COLOR, Enum.Material.SmoothPlastic, false)
	addPart(parent, name .. "TrimBottom", Vector3.new(4.64, 0.24, frameDepth), CFrame.new(x, y - 2.28, frameZ), TRIM_COLOR, Enum.Material.SmoothPlastic, false)
	addPart(parent, name .. "Mullion", Vector3.new(0.18, 4.3, 0.18), CFrame.new(x, y, FRONT_Z - 0.83), TRIM_COLOR, Enum.Material.SmoothPlastic, false)
end

local function addPillar(parent: Model, name: string, x: number): ()
	addPart(parent, name, Vector3.new(0.55, 11.1, 0.75), CFrame.new(x, 5.55, FRONT_Z - 0.62), ACCENT_COLOR, Enum.Material.SmoothPlastic, true)
end

function SchoolKit.build(parent: Instance, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "SchoolFrontage"
	-- Prevent PivotTo from choosing the geometry's bounding-box center as origin.
	model.WorldPivot = CFrame.identity
	model:SetAttribute("GeometrySource", "native_primitive_fallback")
	model:SetAttribute("DonorSourcePath", "build/manus-staging/SchoolFrontage.rbxm")
	model:SetAttribute("DonorMeshNames", "Bldg_A_Bot_7.5_Wall_a;topTrim;Gtrima;oglass#a")
	model:SetAttribute("EntranceLocalZ", FRONT_Z)
	model:SetAttribute("EntranceWidth", ENTRANCE_WIDTH)
	model:SetAttribute("EntranceHeadroom", ENTRANCE_HEADROOM)
	model:SetAttribute("FacadeWidth", FACADE_WIDTH)
	model:SetAttribute("FacadeHeight", FACADE_HEIGHT)

	-- The two front wings leave a real, unobstructed entrance opening. Their
	-- bottoms sit at local Y=0, so PivotTo(pivot) makes pivot.Position.Y the floor.
	addPart(model, "FacadeLeft", Vector3.new(7, 10.5, 1), CFrame.new(-8.5, 5.25, FRONT_Z), WALL_COLOR, Enum.Material.Concrete, true)
	addPart(model, "FacadeRight", Vector3.new(7, 10.5, 1), CFrame.new(8.5, 5.25, FRONT_Z), WALL_COLOR, Enum.Material.Concrete, true)
	addPart(model, "EntranceLintel", Vector3.new(FACADE_WIDTH, 3.5, 1), CFrame.new(0, 12.25, FRONT_Z), WALL_COLOR, Enum.Material.Concrete, true)

	-- Side shells and a shallow roof make the frontage readable from the park
	-- while keeping the footprint compact for the six-plot neighbourhood.
	addPart(model, "SideWallLeft", Vector3.new(1, FACADE_HEIGHT, 16), CFrame.new(-11.5, 7, -4), WALL_COLOR, Enum.Material.Concrete, true)
	addPart(model, "SideWallRight", Vector3.new(1, FACADE_HEIGHT, 16), CFrame.new(11.5, 7, -4), WALL_COLOR, Enum.Material.Concrete, true)
	addPart(model, "Roof", Vector3.new(FACADE_WIDTH + 1, 0.75, 17), CFrame.new(0, 14.1, -4), ROOF_COLOR, Enum.Material.Slate, true)
	addPart(model, "RoofCornice", Vector3.new(FACADE_WIDTH + 0.4, 0.45, 0.8), CFrame.new(0, 13.8, FRONT_Z - 0.5), TRIM_COLOR, Enum.Material.SmoothPlastic, false)

	-- Decorative glazing and trim never block child or player traversal.
	addWindow(model, "WindowLeft", -7.5, 6.4)
	addWindow(model, "WindowRight", 7.5, 6.4)

	-- Entrance framing is decorative; the opening itself is intentionally empty.
	addPillar(model, "EntranceTrimLeft", -(ENTRANCE_WIDTH / 2 + 0.48))
	addPillar(model, "EntranceTrimRight", ENTRANCE_WIDTH / 2 + 0.48)
	addPart(model, "EntranceTrimTop", Vector3.new(ENTRANCE_WIDTH + 1.1, 0.55, 0.75), CFrame.new(0, ENTRANCE_HEADROOM, FRONT_Z - 0.62), TRIM_COLOR, Enum.Material.SmoothPlastic, false)
	addPart(model, "EntranceCanopy", Vector3.new(9, 0.45, 3.2), CFrame.new(0, 11.2, FRONT_Z - 1.35), ACCENT_COLOR, Enum.Material.SmoothPlastic, true)
	addPart(model, "EntranceCanopyEdge", Vector3.new(9.2, 0.28, 0.28), CFrame.new(0, 10.95, FRONT_Z - 2.9), TRIM_COLOR, Enum.Material.SmoothPlastic, false)

	-- These are visual sign/door surfaces, not blockers. The transparent
	-- Entrance marker gives integration a stable local-space approach point.
	addPart(model, "DoorPanelLeft", Vector3.new(3.05, 9.5, 0.12), CFrame.new(-1.6, 4.75, FRONT_Z - 0.64), DOOR_COLOR, Enum.Material.Glass, false, 0.42)
	addPart(model, "DoorPanelRight", Vector3.new(3.05, 9.5, 0.12), CFrame.new(1.6, 4.75, FRONT_Z - 0.64), DOOR_COLOR, Enum.Material.Glass, false, 0.42)
	addPart(model, "SchoolSign", Vector3.new(12, 1.65, 0.3), CFrame.new(0, 12.75, FRONT_Z - 0.7), ACCENT_COLOR, Enum.Material.SmoothPlastic, false)
	addPart(model, "Entrance", Vector3.new(ENTRANCE_WIDTH, ENTRANCE_HEADROOM, 0.4), CFrame.new(0, ENTRANCE_HEADROOM / 2, FRONT_Z), TRIM_COLOR, Enum.Material.SmoothPlastic, false, 1)
	addPart(model, "EntranceClearance", Vector3.new(ENTRANCE_WIDTH, ENTRANCE_HEADROOM, 6), CFrame.new(0, ENTRANCE_HEADROOM / 2, FRONT_Z - 2.5), TRIM_COLOR, Enum.Material.SmoothPlastic, false, 1)

	-- A shallow step is the only geometry in front of the threshold; it sits
	-- below the clearance volume and remains traversable by an R15 character.
	addPart(model, "EntranceStep", Vector3.new(ENTRANCE_WIDTH + 1.2, 0.35, 2.2), CFrame.new(0, 0.175, FRONT_Z - 1.05), ACCENT_COLOR, Enum.Material.Concrete, true)
	model.Parent = parent
	model:PivotTo(pivot)
	return model
end

return SchoolKit
