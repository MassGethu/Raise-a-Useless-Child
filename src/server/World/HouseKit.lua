--!strict

-- HouseKit is intentionally built from Roblox primitives so it remains reproducible
-- without donor meshes, package links, scripts, sounds, or require-time Instances.
local HouseKit = {}

local HOUSE_WIDTH = 28
local HOUSE_DEPTH = 22
local FLOOR_THICKNESS = 0.5
local WALL_THICKNESS = 1
local WALL_HEIGHT = 10.5
local ROOF_THICKNESS = 0.75

local DEFAULT_PALETTE = Color3.fromRGB(238, 184, 116)
local ROOF_COLOR = Color3.fromRGB(69, 76, 94)
local TRIM_COLOR = Color3.fromRGB(248, 231, 184)
local GLASS_COLOR = Color3.fromRGB(152, 211, 232)

local function addPart(
	model: Model,
	pivot: CFrame,
	name: string,
	size: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	transparency: number?
): BasePart
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = pivot * CFrame.new(offset)
	part.Anchored = true
	part.CanCollide = canCollide
	part.CanTouch = false
	part.CanQuery = true
	part.CastShadow = true
	part.Color = color
	part.Material = material
	part.Transparency = transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part:SetAttribute("HouseKitRole", name)
	part.Parent = model
	return part
end

function HouseKit.build(parent: Instance, pivot: CFrame, palette: Color3?): Model
	local wallColor = palette or DEFAULT_PALETTE
	local trimColor = wallColor:Lerp(TRIM_COLOR, 0.35)
	local model = Instance.new("Model")
	model.Name = "HouseKit"
	model:SetAttribute("GeometrySource", "NativePrimitiveFallback")
	model:SetAttribute("WidthStuds", HOUSE_WIDTH)
	model:SetAttribute("DepthStuds", HOUSE_DEPTH)
	model:SetAttribute("FloorTopOffset", 0)
	model:SetAttribute("InteriorHeadroomStuds", WALL_HEIGHT)
	model:SetAttribute("OpenFrontWidthStuds", HOUSE_WIDTH - (2 * WALL_THICKNESS))
	model.Parent = parent

	-- Kit was authored with a +Z opening; turn its local geometry so the public
	-- builder convention is the park-facing -Z side used by Fixture markers.
	pivot = pivot * CFrame.Angles(0, math.pi, 0)
	-- The floor's top face is exactly pivot.Y.
	addPart(
		model,
		pivot,
		"Floor",
		Vector3.new(HOUSE_WIDTH, FLOOR_THICKNESS, HOUSE_DEPTH),
		Vector3.new(0, -FLOOR_THICKNESS / 2, 0),
		Color3.fromRGB(190, 145, 91),
		Enum.Material.WoodPlanks,
		true
	)

	-- Back and side walls form a three-sided shell; there is deliberately no front wall.
	addPart(
		model,
		pivot,
		"BackWall",
		Vector3.new(HOUSE_WIDTH, WALL_HEIGHT, WALL_THICKNESS),
		Vector3.new(0, WALL_HEIGHT / 2, -(HOUSE_DEPTH / 2 - WALL_THICKNESS / 2)),
		wallColor,
		Enum.Material.SmoothPlastic,
		true
	)
	addPart(
		model,
		pivot,
		"LeftWall",
		Vector3.new(WALL_THICKNESS, WALL_HEIGHT, HOUSE_DEPTH - 2 * WALL_THICKNESS),
		Vector3.new(-(HOUSE_WIDTH / 2 - WALL_THICKNESS / 2), WALL_HEIGHT / 2, 0),
		wallColor,
		Enum.Material.SmoothPlastic,
		true
	)
	addPart(
		model,
		pivot,
		"RightWall",
		Vector3.new(WALL_THICKNESS, WALL_HEIGHT, HOUSE_DEPTH - 2 * WALL_THICKNESS),
		Vector3.new(HOUSE_WIDTH / 2 - WALL_THICKNESS / 2, WALL_HEIGHT / 2, 0),
		wallColor,
		Enum.Material.SmoothPlastic,
		true
	)

	-- Roof and front frame keep the silhouette readable while preserving the wide approach.
	addPart(
		model,
		pivot,
		"Roof",
		Vector3.new(HOUSE_WIDTH + 2, ROOF_THICKNESS, HOUSE_DEPTH + 2),
		Vector3.new(0, WALL_HEIGHT + ROOF_THICKNESS / 2, 0),
		ROOF_COLOR,
		Enum.Material.Slate,
		true
	)
	addPart(
		model,
		pivot,
		"FrontColumnLeft",
		Vector3.new(WALL_THICKNESS, WALL_HEIGHT, WALL_THICKNESS),
		Vector3.new(-(HOUSE_WIDTH / 2 - WALL_THICKNESS / 2), WALL_HEIGHT / 2, HOUSE_DEPTH / 2 - WALL_THICKNESS / 2),
		trimColor,
		Enum.Material.Wood,
		true
	)
	addPart(
		model,
		pivot,
		"FrontColumnRight",
		Vector3.new(WALL_THICKNESS, WALL_HEIGHT, WALL_THICKNESS),
		Vector3.new(HOUSE_WIDTH / 2 - WALL_THICKNESS / 2, WALL_HEIGHT / 2, HOUSE_DEPTH / 2 - WALL_THICKNESS / 2),
		trimColor,
		Enum.Material.Wood,
		true
	)
	addPart(
		model,
		pivot,
		"FrontLintel",
		Vector3.new(HOUSE_WIDTH, 0.5, WALL_THICKNESS),
		Vector3.new(0, WALL_HEIGHT - 0.25, HOUSE_DEPTH / 2 - WALL_THICKNESS / 2),
		trimColor,
		Enum.Material.Wood,
		true
	)

	-- Thin decorative glazing is non-collidable and does not narrow the approach.
	addPart(
		model,
		pivot,
		"BackWindow",
		Vector3.new(7, 4.5, 0.08),
		Vector3.new(0, 5.5, -(HOUSE_DEPTH / 2 - WALL_THICKNESS - 0.04)),
		GLASS_COLOR,
		Enum.Material.Glass,
		false,
		0.2
	)
	addPart(
		model,
		pivot,
		"LeftWindow",
		Vector3.new(0.08, 4.5, 6),
		Vector3.new(-(HOUSE_WIDTH / 2 - WALL_THICKNESS - 0.04), 5.5, -1.5),
		GLASS_COLOR,
		Enum.Material.Glass,
		false,
		0.2
	)
	addPart(
		model,
		pivot,
		"RightWindow",
		Vector3.new(0.08, 4.5, 6),
		Vector3.new(HOUSE_WIDTH / 2 - WALL_THICKNESS - 0.04, 5.5, -1.5),
		GLASS_COLOR,
		Enum.Material.Glass,
		false,
		0.2
	)

	model.WorldPivot = pivot
	return model
end

return HouseKit
