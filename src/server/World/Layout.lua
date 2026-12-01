--!strict

-- B1 map plan: a compact, inward-facing crescent around a central park.
-- This module is data-only. Builders consume the returned table through ctx.layout.
local Layout = {}

local GROUND_Y = 0
local ROAD_Y = 0.55
local PATH_Y = 0.62
local SURFACE_Y = 0.62

local function point(x: number, z: number, y: number?): Vector3
	return Vector3.new(x, if y == nil then GROUND_Y else y, z)
end

local function surface(value: Vector3): Vector3
	return Vector3.new(value.X, SURFACE_Y, value.Z)
end

local function inwardFrame(x: number, z: number, targetX: number, targetZ: number): CFrame
	return CFrame.lookAt(point(x, z), point(targetX, targetZ), Vector3.new(0, 1, 0))
end

local plotFrames: { CFrame } = {
	inwardFrame(-78, -64, -10, -10),
	inwardFrame(-88, 0, 0, 0),
	inwardFrame(-78, 64, -10, 10),
	inwardFrame(78, 64, 10, 10),
	inwardFrame(88, 0, 0, 0),
	inwardFrame(78, -64, 10, -10),
}

local plotNames: { string } = {
	"Crescent Corner",
	"Crescent Grove",
	"Crescent Rise",
	"Crescent Rise East",
	"Crescent Grove East",
	"Crescent Corner East",
}

local plotMotifs: { string } = {
	"sunroom-gable",
	"courtyard-flat",
	"tall-hip",
	"wide-gable",
	"steep-studio",
	"garage-gable",
}

local plotColours: { Color3 } = {
	Color3.fromRGB(244, 128, 105),
	Color3.fromRGB(245, 185, 86),
	Color3.fromRGB(113, 181, 239),
	Color3.fromRGB(164, 126, 225),
	Color3.fromRGB(103, 194, 145),
	Color3.fromRGB(239, 132, 177),
}

local plots = {}
for id = 1, 6 do
	plots[id] = {
		id = id,
		frame = plotFrames[id],
		name = plotNames[id],
		motif = plotMotifs[id],
		colour = plotColours[id],
	}
end

local parkFrame = CFrame.new(0, GROUND_Y, 0)
local schoolFrame = inwardFrame(0, 95, 0, 0)
local shopFrame = inwardFrame(0, -95, 0, 0)

local schoolEntrance = schoolFrame * Vector3.new(0, 0.5, -19)
local shopEntrance = shopFrame * Vector3.new(0, 0.5, -15)

-- The four 8-stud paths cross the loop roadway deliberately. Their outer ends
-- join the sidewalks and the two short destination lanes.
local paths = {
	-- Continuous pedestrian sidewalk loop.
	{name = "LoopSidewalkSouth", a = point(-48, -48, PATH_Y), b = point(48, -48, PATH_Y), width = 8, kind = "sidewalk"},
	{name = "LoopSidewalkEast", a = point(48, -48, PATH_Y), b = point(48, 48, PATH_Y), width = 8, kind = "sidewalk"},
	{name = "LoopSidewalkNorth", a = point(48, 48, PATH_Y), b = point(-48, 48, PATH_Y), width = 8, kind = "sidewalk"},
	{name = "LoopSidewalkWest", a = point(-48, 48, PATH_Y), b = point(-48, -48, PATH_Y), width = 8, kind = "sidewalk"},

	-- Park cross and four deliberate roadway crossings.
	{name = "ParkCrossNorth", a = point(0, 0, PATH_Y), b = point(0, 56, PATH_Y), width = 8, kind = "crossing"},
	{name = "ParkCrossSouth", a = point(0, 0, PATH_Y), b = point(0, -56, PATH_Y), width = 8, kind = "crossing"},
	{name = "ParkCrossEast", a = point(0, 0, PATH_Y), b = point(56, 0, PATH_Y), width = 8, kind = "crossing"},
	{name = "ParkCrossWest", a = point(0, 0, PATH_Y), b = point(-56, 0, PATH_Y), width = 8, kind = "crossing"},
	{name = "ParkCrossNorthArm", a = point(-4, 0, PATH_Y), b = point(-4, 28, PATH_Y), width = 8, kind = "shortcut"},
	{name = "ParkCrossSouthArm", a = point(4, 0, PATH_Y), b = point(4, -28, PATH_Y), width = 8, kind = "shortcut"},
	{name = "ParkCrossEastArm", a = point(0, -4, PATH_Y), b = point(28, -4, PATH_Y), width = 8, kind = "shortcut"},
	{name = "ParkCrossWestArm", a = point(0, 4, PATH_Y), b = point(-28, 4, PATH_Y), width = 8, kind = "shortcut"},

	-- Every plot front midpoint is an explicit, open approach endpoint.
	{name = "Plot01Approach", a = surface(plotFrames[1] * Vector3.new(0, 0, -24)), b = point(-48, -48, PATH_Y), width = 8, kind = "approach"},
	{name = "Plot02Approach", a = surface(plotFrames[2] * Vector3.new(0, 0, -24)), b = point(-48, 0, PATH_Y), width = 8, kind = "approach"},
	{name = "Plot03Approach", a = surface(plotFrames[3] * Vector3.new(0, 0, -24)), b = point(-48, 48, PATH_Y), width = 8, kind = "approach"},
	{name = "Plot04Approach", a = surface(plotFrames[4] * Vector3.new(0, 0, -24)), b = point(48, 48, PATH_Y), width = 8, kind = "approach"},
	{name = "Plot05Approach", a = surface(plotFrames[5] * Vector3.new(0, 0, -24)), b = point(48, 0, PATH_Y), width = 8, kind = "approach"},
	{name = "Plot06Approach", a = surface(plotFrames[6] * Vector3.new(0, 0, -24)), b = point(48, -48, PATH_Y), width = 8, kind = "approach"},

	-- Destination approaches continue past the loop and end at outdoor entrances.
	{name = "SchoolApproach", a = point(0, 56, PATH_Y), b = surface(schoolEntrance), width = 8, kind = "approach"},
	{name = "ShopApproach", a = point(0, -56, PATH_Y), b = surface(shopEntrance), width = 8, kind = "approach"},
}

local roads = {
	{name = "MainLoopSouth", a = point(-48, -48, ROAD_Y), b = point(48, -48, ROAD_Y), width = 14},
	{name = "MainLoopEast", a = point(48, -48, ROAD_Y), b = point(48, 48, ROAD_Y), width = 14},
	{name = "MainLoopNorth", a = point(48, 48, ROAD_Y), b = point(-48, 48, ROAD_Y), width = 14},
	{name = "MainLoopWest", a = point(-48, 48, ROAD_Y), b = point(-48, -48, ROAD_Y), width = 14},
	{name = "AngledSchoolLane", a = point(48, 48, ROAD_Y), b = point(0, 68, ROAD_Y), width = 14},
	{name = "AngledShopLane", a = point(-48, -48, ROAD_Y), b = point(0, -68, ROAD_Y), width = 14},
}

local sightlines = {
	{from = point(0, 0, SURFACE_Y), to = surface(schoolEntrance), label = "park-to-school front approach"},
	{from = point(0, 0, SURFACE_Y), to = surface(shopEntrance), label = "park-to-shop front approach"},
	{from = surface(plotFrames[1] * Vector3.new(0, 0, -24)), to = point(0, 0, SURFACE_Y), label = "plot 01 sees park"},
	{from = surface(plotFrames[2] * Vector3.new(0, 0, -24)), to = point(0, 0, SURFACE_Y), label = "plot 02 sees park"},
	{from = surface(plotFrames[3] * Vector3.new(0, 0, -24)), to = point(0, 0, SURFACE_Y), label = "plot 03 sees park"},
	{from = surface(plotFrames[4] * Vector3.new(0, 0, -24)), to = point(0, 0, SURFACE_Y), label = "plot 04 sees park"},
	{from = surface(plotFrames[5] * Vector3.new(0, 0, -24)), to = point(0, 0, SURFACE_Y), label = "plot 05 sees park"},
	{from = surface(plotFrames[6] * Vector3.new(0, 0, -24)), to = point(0, 0, SURFACE_Y), label = "plot 06 sees park"},
	{from = surface(schoolEntrance), to = point(0, 0, SURFACE_Y), label = "school entry landmark"},
	{from = surface(shopEntrance), to = point(0, 0, SURFACE_Y), label = "shop entry landmark"},
}

Layout.version = "B1-park-crescent-v1"
Layout.ground = {
	center = point(0, 0),
	size = Vector3.new(300, 1, 260),
}
Layout.plots = plots
Layout.park = {
	frame = parkFrame,
	size = Vector3.new(56, 1, 56),
}
Layout.school = {
	frame = schoolFrame,
	size = Vector3.new(50, 1, 38),
}
Layout.shop = {
	frame = shopFrame,
	size = Vector3.new(34, 1, 30),
}
Layout.roads = roads
Layout.paths = paths
Layout.destinations = {
	shop = surface(shopEntrance),
	school = surface(schoolEntrance),
}
Layout.sightlines = sightlines

return Layout
