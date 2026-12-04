--!strict
-- East-side athletics lot. Native, static geometry only; no competition rules.
local P = require(script.Parent.Primitives)
local Athletics = {}
local WHITE = Color3.fromRGB(247, 246, 233)
local RED = Color3.fromRGB(176, 65, 58)
local GREEN = Color3.fromRGB(79, 145, 79)
local STONE = Color3.fromRGB(213, 211, 197)
local NAVY = Color3.fromRGB(36, 58, 86)
local STEEL = Color3.fromRGB(170, 183, 192)
local CX, CZ = 134, 4
local SURFACE = 0.64

local function solid(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?): Part
	local p = P.part(parent, name, size, CFrame.new(position), color, material or Enum.Material.SmoothPlastic)
	p.CanTouch = false
	return p
end

local function paint(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local p = solid(parent, name, size, position, color)
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

local function capsule(parent: Instance, name: string, radius: number, top: number, color: Color3)
	local group = P.model(parent, name)
	solid(group, "Straight", Vector3.new(radius * 2, 0.24, 14), Vector3.new(CX, top - 0.12, CZ), color)
	for _, dz in { -7, 7 } do
		local cap = P.cylinder(group, "Curve", Vector3.new(radius * 2, 0.24, radius * 2), CFrame.new(CX, top - 0.12, CZ + dz), color, Enum.Material.SmoothPlastic)
		cap.CanTouch = false
	end
end

local function walk(parent: Instance, name: string, x: number, z: number, w: number, d: number)
	return solid(parent, name, Vector3.new(w, 0.24, d), Vector3.new(x, 0.52, z), STONE, Enum.Material.Concrete)
end

local function access(site: Model)
	local route = P.model(site, "SchoolApproach")
	-- Retain the existing school/park approach. Cross the two existing roads visibly.
	walk(route, "SchoolLandingLink", 63, -48.5, 8, 7)
	walk(route, "SchoolCrossing", 63, -38, 8, 18)
	walk(route, "SouthSchoolSidewalk", 80, -25, 42, 6)
	walk(route, "EastStreetCrossing", 92, -25, 18, 6)
	walk(route, "GateApproach", 104, -25, 12, 6)
	-- Asphalt crossing surfaces preserve the road identity; stripes are non-colliding.
	for _, crossing in { { 63, -38, 8, 18 }, { 92, -25, 18, 6 } } do
		local x, z, w, d = crossing[1], crossing[2], crossing[3], crossing[4]
		solid(route, "CrossingSurface", Vector3.new(w, 0.05, d), Vector3.new(x, 0.665, z), Color3.fromRGB(67, 75, 88), Enum.Material.Asphalt)
		if d > w then
			for dz = -7, 7, 2 do paint(route, "CrosswalkPaint", Vector3.new(7, 0.02, 0.8), Vector3.new(x, 0.701, z + dz), WHITE) end
		else
			for dx = -7, 7, 2 do paint(route, "CrosswalkPaint", Vector3.new(0.8, 0.02, 5), Vector3.new(x + dx, 0.701, z), WHITE) end
		end
	end
	-- Four open pedestrian edges. No kerbs obstruct entry onto the track.
	walk(site, "PerimeterWalk", 136.5, 4, 65, 66)
	for _, z in { -29, 37 } do
		solid(site, "BoundaryRail", Vector3.new(65, 0.2, 0.2), Vector3.new(136.5, 3.4, z), NAVY, Enum.Material.Metal)
		for x = 104, 169, 13 do solid(site, "BoundaryPost", Vector3.new(0.25, 3, 0.25), Vector3.new(x, 2.14, z), NAVY, Enum.Material.Metal) end
	end
	-- West rail splits around a ten-stud entrance facing the school approach.
	solid(site, "WestRail", Vector3.new(0.2, 0.2, 57), Vector3.new(104, 3.4, 8.5), NAVY, Enum.Material.Metal)
	for _, z in { -29, -20, -7, 7, 20, 37 } do
		if z ~= -29 then solid(site, "WestPost", Vector3.new(0.25, 3, 0.25), Vector3.new(104, 2.14, z), NAVY, Enum.Material.Metal) end
	end
	for _, z in { -29, -20 } do solid(site, "GatePier", Vector3.new(0.7, 8, 0.7), Vector3.new(104, 4.64, z), NAVY, Enum.Material.Metal) end
	local gate = solid(site, "EntranceHeader", Vector3.new(0.6, 2.2, 10), Vector3.new(104, 8.7, -24.5), NAVY)
	gate:SetAttribute("AthleticsEntrance", true)
end

function Athletics.build(parent: Model): Model
	local site = P.model(parent, "SportsTrack")
	site:SetAttribute("Landmark", "EastTrack")
	site:SetAttribute("Venue", "PencilbrookAthletics")
	site:SetAttribute("StaticScenery", true)
	access(site)
	capsule(site, "RunningTrack", 25, SURFACE + 0.08, RED)
	capsule(site, "Infield", 19, SURFACE + 0.10, GREEN)
	solid(site, "SoccerPitch", Vector3.new(28, 0.08, 38), Vector3.new(CX, SURFACE + 0.10, CZ), GREEN, Enum.Material.Grass)
	return site
end

return Athletics
