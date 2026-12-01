--!strict

-- Roads and pedestrian connectivity for the B1 neighbourhood.
--
-- This module deliberately contains no map coordinates. Layout.lua owns the
-- world plan; this builder only materialises the injected layout using the
-- reducer-provided Common helpers. In particular, paths are kept as a single
-- smooth walkable surface with no raised curbs at their endpoints.

local Roads = {}

export type BuildContext = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

local ROAD_Y = 0.55
local ROAD_THICKNESS = 0.10
local PATH_Y = 0.62
local PATH_THICKNESS = 0.14
local MIN_ROAD_WIDTH = 12
local MIN_PATH_WIDTH = 8

local ROAD_COLOUR = Color3.fromRGB(56, 64, 75)
local SIDEWALK_COLOUR = Color3.fromRGB(211, 216, 218)
local APPROACH_COLOUR = Color3.fromRGB(238, 222, 177)
local SHORTCUT_COLOUR = Color3.fromRGB(154, 208, 164)
local CROSSING_COLOUR = Color3.fromRGB(247, 242, 224)
local CROSSING_STRIPE_COLOUR = Color3.fromRGB(255, 255, 255)

local function requireVector3(value: any, label: string): Vector3
	assert(typeof(value) == "Vector3", label .. " must be a Vector3")
	return value :: Vector3
end

local function requireNumber(value: any, label: string): number
	assert(type(value) == "number", label .. " must be a number")
	return value :: number
end

local function requireName(value: any, fallback: string): string
	if value == nil then
		return fallback
	end
	assert(type(value) == "string" and value ~= "", "segment name must be a non-empty string")
	return value :: string
end

local function assertHorizontalSegment(a: Vector3, b: Vector3, label: string, expectedY: number)
	assert(math.abs(a.Y - b.Y) <= 0.001, label .. " endpoints must have equal Y")
	assert(math.abs(a.Y - expectedY) <= 0.001, label .. " must use the contract surface height")
	assert((Vector3.new(b.X - a.X, 0, b.Z - a.Z)).Magnitude > 0.01, label .. " must have non-zero XZ length")
end

local function colourForPath(kind: string): Color3
	if kind == "approach" then
		return APPROACH_COLOUR
	elseif kind == "shortcut" then
		return SHORTCUT_COLOUR
	elseif kind == "crossing" then
		return CROSSING_COLOUR
	end
	return SIDEWALK_COLOUR
end

local function addZebraMarkings(
	common: any,
	parent: Folder,
	name: string,
	a: Vector3,
	b: Vector3,
	width: number
)
	-- Stripes run across the crossing, with a small spacing along its centre
	-- line. They are visual-only and sit 0.01 studs above the path, so they
	-- cannot make an R15 route step over a curb or a raised collision block.
	local direction = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local length = direction.Magnitude
	if length <= 0.01 then
		return
	end
	direction = direction / length
	local normal = Vector3.new(-direction.Z, 0, direction.X)
	local stripeCount = math.max(3, math.min(8, math.floor(length / 1.75)))
	local stripeThickness = math.min(0.85, math.max(0.45, length / (stripeCount * 3)))
	local stripeY = PATH_Y + PATH_THICKNESS / 2 + 0.01

	for index = 1, stripeCount do
		local t = (index - 0.5) / stripeCount
		local centre = Vector3.new(
			a.X + (b.X - a.X) * t,
			stripeY,
			a.Z + (b.Z - a.Z) * t
		)
		local stripeA = centre - normal * (width / 2 - 0.2)
		local stripeB = centre + normal * (width / 2 - 0.2)
		local stripe = common.segment(
			parent,
			string.format("%s_Stripe%02d", name, index),
			stripeA,
			stripeB,
			stripeThickness,
			0.02,
			CROSSING_STRIPE_COLOUR,
			Enum.Material.SmoothPlastic
		)
		stripe.CanCollide = false
		stripe.CanTouch = false
		stripe.CanQuery = false
		stripe:SetAttribute("SurfaceKind", "zebra-marking")
		stripe:SetAttribute("Walkable", true)
	end
end

local function buildRoads(common: any, roadsModel: Model, roads: { any })
	for index, road in ipairs(roads) do
		assert(type(road) == "table", string.format("layout.roads[%d] must be a table", index))
		local name = requireName(road.name, string.format("Road%02d", index))
		local a = requireVector3(road.a, name .. ".a")
		local b = requireVector3(road.b, name .. ".b")
		local width = requireNumber(road.width, name .. ".width")
		assert(width >= MIN_ROAD_WIDTH, name .. " must be at least 12 studs wide")
		assertHorizontalSegment(a, b, name, ROAD_Y)

		local roadPart = common.segment(
			roadsModel,
			name,
			a,
			b,
			width,
			ROAD_THICKNESS,
			ROAD_COLOUR,
			Enum.Material.Asphalt
		)
		roadPart:SetAttribute("SurfaceKind", "road")
		roadPart:SetAttribute("Walkable", false)
		roadPart:SetAttribute("Width", width)
		roadPart:SetAttribute("SurfaceTopY", ROAD_Y + ROAD_THICKNESS / 2)
	end
end

local function buildPaths(common: any, pathsFolder: Folder, paths: { any })
	for index, path in ipairs(paths) do
		assert(type(path) == "table", string.format("layout.paths[%d] must be a table", index))
		local name = requireName(path.name, string.format("Path%02d", index))
		local a = requireVector3(path.a, name .. ".a")
		local b = requireVector3(path.b, name .. ".b")
		local width = requireNumber(path.width, name .. ".width")
		local kind = path.kind
		assert(type(kind) == "string" and kind ~= "", name .. ".kind must be a non-empty string")
		assert(width >= MIN_PATH_WIDTH, name .. " must be at least 8 studs wide")
		assertHorizontalSegment(a, b, name, PATH_Y)

		local pathPart = common.segment(
			pathsFolder,
			name,
			a,
			b,
			width,
			PATH_THICKNESS,
			colourForPath(kind),
			Enum.Material.Concrete
		)
		pathPart:SetAttribute("SurfaceKind", kind)
		pathPart:SetAttribute("Walkable", true)
		pathPart:SetAttribute("Width", width)
		pathPart:SetAttribute("SurfaceTopY", PATH_Y + PATH_THICKNESS / 2)
		pathPart:SetAttribute("EndpointClearance", 0.3)

		if kind == "crossing" then
			addZebraMarkings(common, pathsFolder, name, a, b, width)
		end
	end
end

function Roads.build(ctx: BuildContext): Model
	assert(ctx ~= nil, "Roads.build requires a context")
	assert(ctx.root ~= nil, "Roads.build requires ctx.root")
	assert(ctx.layout ~= nil, "Roads.build requires ctx.layout")
	assert(ctx.common ~= nil, "Roads.build requires ctx.common")
	assert(type(ctx.layout.roads) == "table", "ctx.layout.roads must be an array")
	assert(type(ctx.layout.paths) == "table", "ctx.layout.paths must be an array")

	local roadsModel = ctx.common.model(ctx.root, "Roads") :: Model
	roadsModel:SetAttribute("SurfaceSchema", "B1-road-path-v1")
	roadsModel:SetAttribute("RoadSurfaceY", ROAD_Y)
	roadsModel:SetAttribute("PathSurfaceY", PATH_Y)
	roadsModel:SetAttribute("MinimumWalkableWidth", MIN_PATH_WIDTH)
	roadsModel:SetAttribute("MaximumStepHeight", 0.3)

	local pathsFolder = ctx.common.folder(roadsModel, "Paths") :: Folder
	pathsFolder:SetAttribute("WalkableNetwork", true)
	pathsFolder:SetAttribute("MinimumWidth", MIN_PATH_WIDTH)
	pathsFolder:SetAttribute("SurfaceTopY", PATH_Y + PATH_THICKNESS / 2)

	buildRoads(ctx.common, roadsModel, ctx.layout.roads)
	buildPaths(ctx.common, pathsFolder, ctx.layout.paths)

	return roadsModel
end

return Roads
