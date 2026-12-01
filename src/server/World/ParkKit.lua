--!strict

-- ParkKit deliberately uses Roblox primitives only.  It has no require-time
-- Instance creation and no dependency on imported meshes or runtime assets.
local ParkKit = {}

local ROUTE_WIDTH = 10
local PARK_EXTENT = 52
local PATH_LENGTH = 48
local SLIDE_RISE = 4
local SLIDE_RUN = 12
local SLIDE_SLOPE_DEGREES = math.deg(math.atan(SLIDE_RISE / SLIDE_RUN))

local LAWN_COLOR = Color3.fromRGB(100, 170, 82)
local PATH_COLOR = Color3.fromRGB(214, 193, 145)
local BORDER_COLOR = Color3.fromRGB(74, 126, 58)
local WOOD_COLOR = Color3.fromRGB(126, 79, 43)
local WOOD_DARK_COLOR = Color3.fromRGB(91, 55, 31)
local SLIDE_COLOR = Color3.fromRGB(238, 106, 67)
local SLIDE_RAIL_COLOR = Color3.fromRGB(255, 218, 84)

local function addPart(
	model: Model,
	pivot: CFrame,
	name: string,
	size: Vector3,
	localFrame: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	canTouch: boolean,
	role: string,
	className: string?
): BasePart
	local part = Instance.new(className or "Part") :: BasePart
	part.Name = name
	part.Size = size
	part.CFrame = pivot * localFrame
	part.Anchored = true
	part.CanCollide = canCollide
	part.CanTouch = canTouch
	part.CanQuery = canCollide
	part.CastShadow = true
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part:SetAttribute("CollisionRole", role)
	part.Parent = model
	return part
end

local function addDecorative(
	model: Model,
	pivot: CFrame,
	name: string,
	size: Vector3,
	localFrame: CFrame,
	color: Color3,
	material: Enum.Material
): BasePart
	return addPart(model, pivot, name, size, localFrame, color, material, false, false, "decorative")
end

local function addWalkingSurface(
	model: Model,
	pivot: CFrame,
	name: string,
	size: Vector3,
	localFrame: CFrame,
	color: Color3,
	material: Enum.Material,
	className: string?
): BasePart
	return addPart(model, pivot, name, size, localFrame, color, material, true, false, "walking_surface", className)
end

local function buildBench(model: Model, pivot: CFrame)
	-- North-west quadrant: the full bench remains at least 10 studs from both
	-- central route axes, leaving the cross-route open for player traversal.
	local x = -18
	local z = -18
	addWalkingSurface(model, pivot, "BenchSeat", Vector3.new(7, 0.5, 2), CFrame.new(x, 2.2, z), WOOD_COLOR, Enum.Material.Wood)
	addDecorative(model, pivot, "BenchBack", Vector3.new(7, 3, 0.45), CFrame.new(x, 3.6, z + 0.78), WOOD_DARK_COLOR, Enum.Material.Wood)
	addDecorative(model, pivot, "BenchLegLeft", Vector3.new(0.45, 1.8, 1.5), CFrame.new(x - 2.45, 1.15, z), WOOD_DARK_COLOR, Enum.Material.Wood)
	addDecorative(model, pivot, "BenchLegRight", Vector3.new(0.45, 1.8, 1.5), CFrame.new(x + 2.45, 1.15, z), WOOD_DARK_COLOR, Enum.Material.Wood)
	addDecorative(model, pivot, "BenchBrace", Vector3.new(5.4, 0.3, 0.3), CFrame.new(x, 1.45, z), WOOD_DARK_COLOR, Enum.Material.Wood)
end

local function buildSlide(model: Model, pivot: CFrame)
	-- South-east quadrant.  The wedge is the intended walkable ramp body:
	-- 4-stud rise over a 12-stud run, or approximately 18.435 degrees.
	local x = 18
	local z = 18
	local ramp = addWalkingSurface(
		model,
		pivot,
		"SlideRamp",
		Vector3.new(8, SLIDE_RISE, SLIDE_RUN),
		CFrame.new(x, SLIDE_RISE / 2, z),
		SLIDE_COLOR,
		Enum.Material.SmoothPlastic,
		"WedgePart"
	)
	ramp:SetAttribute("SlopeRise", SLIDE_RISE)
	ramp:SetAttribute("SlopeRun", SLIDE_RUN)
	ramp:SetAttribute("SlopeDegrees", SLIDE_SLOPE_DEGREES)

	-- A small, collidable top deck and landing make the proxy usable as a
	-- traversal landmark without adding invisible blockers to the main routes.
	addWalkingSurface(
		model,
		pivot,
		"SlideTopDeck",
		Vector3.new(8, 0.25, 2),
		CFrame.new(x, SLIDE_RISE + 0.125, z + 5.2),
		SLIDE_COLOR,
		Enum.Material.SmoothPlastic
	)
	addWalkingSurface(
		model,
		pivot,
		"SlideLanding",
		Vector3.new(8, 0.2, 2),
		CFrame.new(x, 0.1, z - 6.2),
		PATH_COLOR,
		Enum.Material.Sand
	)

	-- Rails are visual only; they cannot trap or trigger characters.
	local railAngle = CFrame.Angles(math.rad(-SLIDE_SLOPE_DEGREES), 0, 0)
	addDecorative(model, pivot, "SlideRailLeft", Vector3.new(0.25, 0.35, 11), CFrame.new(x - 3.2, 2.25, z) * railAngle, SLIDE_RAIL_COLOR, Enum.Material.Metal)
	addDecorative(model, pivot, "SlideRailRight", Vector3.new(0.25, 0.35, 11), CFrame.new(x + 3.2, 2.25, z) * railAngle, SLIDE_RAIL_COLOR, Enum.Material.Metal)
	addDecorative(model, pivot, "SlideTopPostLeft", Vector3.new(0.25, 4.5, 0.25), CFrame.new(x - 3.2, 2.25, z + 5.1), SLIDE_RAIL_COLOR, Enum.Material.Metal)
	addDecorative(model, pivot, "SlideTopPostRight", Vector3.new(0.25, 4.5, 0.25), CFrame.new(x + 3.2, 2.25, z + 5.1), SLIDE_RAIL_COLOR, Enum.Material.Metal)
end

local function buildLawnBorder(model: Model, pivot: CFrame)
	-- The border is outside the 64-stud path span.  Each segment is decorative
	-- and non-colliding, so it cannot close the north/south or east/west route.
	local borderY = 0.45
	addDecorative(model, pivot, "LawnBorderNorth", Vector3.new(PATH_LENGTH, 0.9, 1.2), CFrame.new(0, borderY, 33.5), BORDER_COLOR, Enum.Material.Grass)
	addDecorative(model, pivot, "LawnBorderSouth", Vector3.new(PATH_LENGTH, 0.9, 1.2), CFrame.new(0, borderY, -33.5), BORDER_COLOR, Enum.Material.Grass)
	addDecorative(model, pivot, "LawnBorderEast", Vector3.new(1.2, 0.9, PATH_LENGTH), CFrame.new(33.5, borderY, 0), BORDER_COLOR, Enum.Material.Grass)
	addDecorative(model, pivot, "LawnBorderWest", Vector3.new(1.2, 0.9, PATH_LENGTH), CFrame.new(-33.5, borderY, 0), BORDER_COLOR, Enum.Material.Grass)

	for index, position in ipairs({
		Vector3.new(-31.5, 0.8, -31.5),
		Vector3.new(31.5, 0.8, -31.5),
		Vector3.new(-31.5, 0.8, 31.5),
		Vector3.new(31.5, 0.8, 31.5),
	}) do
		addDecorative(model, pivot, "LawnBorderCorner" .. tostring(index), Vector3.new(2, 1.6, 2), CFrame.new(position), BORDER_COLOR, Enum.Material.Grass)
	end
end

function ParkKit.build(parent: Instance, pivot: CFrame): Model
	local model = Instance.new("Model")
	model.Name = "Park"
	model:SetAttribute("GeometrySource", "Roblox native primitives")
	model:SetAttribute("UsesExternalAssets", false)
	model:SetAttribute("RouteWidth", ROUTE_WIDTH)
	model:SetAttribute("RouteAxes", "local x=0 and local z=0")
	model:SetAttribute("ParkExtent", PARK_EXTENT)
	model:SetAttribute("SlideSlopeDegrees", SLIDE_SLOPE_DEGREES)
	model:SetAttribute("SlideSlopeRise", SLIDE_RISE)
	model:SetAttribute("SlideSlopeRun", SLIDE_RUN)

	-- The lawn is a stable walkable base.  The two crossing paths sit on top
	-- and preserve a clear 10-stud north/south and east/west route.
	addWalkingSurface(
		model,
		pivot,
		"Lawn",
		Vector3.new(PARK_EXTENT, 0.4, PARK_EXTENT),
		CFrame.new(0, -0.2, 0),
		LAWN_COLOR,
		Enum.Material.Grass
	)
	addWalkingSurface(
		model,
		pivot,
		"NorthSouthPath",
		Vector3.new(ROUTE_WIDTH, 0.2, PATH_LENGTH),
		CFrame.new(0, 0.1, 0),
		PATH_COLOR,
		Enum.Material.Sand
	)
	addWalkingSurface(
		model,
		pivot,
		"EastWestPath",
		Vector3.new(PATH_LENGTH, 0.2, ROUTE_WIDTH),
		CFrame.new(0, 0.11, 0),
		PATH_COLOR,
		Enum.Material.Sand
	)

	buildBench(model, pivot)
	buildSlide(model, pivot)
	buildLawnBorder(model, pivot)

	model.Parent = parent
	return model
end

return ParkKit
