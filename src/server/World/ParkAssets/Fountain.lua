--!strict

local P = require(script.Parent.Parent.Primitives)

local Fountain = {}

local STONE_LIGHT = Color3.fromRGB(232, 232, 226)
local STONE_MID = Color3.fromRGB(203, 206, 204)
local STONE_TRIM = Color3.fromRGB(172, 178, 179)
local PLAZA_PAVE = Color3.fromRGB(224, 212, 186)
local PLAZA_RING = Color3.fromRGB(196, 187, 166)
local WATER_DEEP = Color3.fromRGB(58, 162, 208)
local WATER_BRIGHT = Color3.fromRGB(116, 215, 244)
local WATER_FOAM = Color3.fromRGB(222, 248, 255)
local HEDGE_GREEN = Color3.fromRGB(72, 148, 78)
local SOIL = Color3.fromRGB(98, 71, 52)
local FLOWER_COLOURS = {
	Color3.fromRGB(242, 102, 122),
	Color3.fromRGB(252, 208, 92),
	Color3.fromRGB(184, 124, 235),
	Color3.fromRGB(255, 152, 92),
	Color3.fromRGB(250, 246, 232),
}

local function addCurvedPlanter(parent: Instance, centre: Vector3, startDeg: number, endDeg: number, radius: number)
	local steps = 5
	for i = 0, steps do
		local t = i / steps
		local angle = math.rad(startDeg + (endDeg - startDeg) * t)
		local pos = centre + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
		local rot = CFrame.new(pos) * CFrame.Angles(0, -angle, 0)
		P.part(parent, "PlanterCurb", Vector3.new(1.8, 0.7, 2.3), rot * CFrame.new(0, 0.92, 0), STONE_MID, Enum.Material.Cobblestone, nil, true)
		P.part(parent, "PlanterSoil", Vector3.new(1.3, 0.25, 1.9), rot * CFrame.new(0, 1.24, 0), SOIL, Enum.Material.Pebble, nil, false)
		P.ball(parent, "HedgeTuft", 1.35, rot * CFrame.new(0, 1.65, 0), HEDGE_GREEN, Enum.Material.Grass, nil, false)
		local flowerColour = FLOWER_COLOURS[(i % #FLOWER_COLOURS) + 1]
		P.ball(parent, "FlowerBloom", 0.55, rot * CFrame.new(0.25, 2.1, (i % 2 == 0) and 0.35 or -0.35), flowerColour, Enum.Material.SmoothPlastic, nil, false)
	end
end

function Fountain.build(parent: Instance, centre: Vector3): Model
	local fountain = P.model(parent, "Fountain")

	-- Circular stone plaza with decorative outer curb and inner radial apron.
		P.cylinder(fountain, "PlazaOuterRing", Vector3.new(25.5, 0.22, 25.5), CFrame.new(centre + Vector3.new(0, 0.65, 0)), PLAZA_RING, Enum.Material.Cobblestone, nil, true)
		P.cylinder(fountain, "PlazaDeck", Vector3.new(23.2, 0.24, 23.2), CFrame.new(centre + Vector3.new(0, 0.68, 0)), PLAZA_PAVE, Enum.Material.Concrete, nil, true)
		P.cylinder(fountain, "PlazaInnerAccent", Vector3.new(15.2, 0.26, 15.2), CFrame.new(centre + Vector3.new(0, 0.70, 0)), PLAZA_RING, Enum.Material.Cobblestone, nil, true)

	-- Stepped octagonal/circular stone plinth base.
	P.cylinder(fountain, "BaseStep", Vector3.new(13.2, 0.5, 13.2), CFrame.new(centre + Vector3.new(0, 0.98, 0)), STONE_TRIM, Enum.Material.Cobblestone, nil, true)

	-- Main outer basin built with a thick stone wall rim and recessed dark-blue water.
	P.cylinder(fountain, "BasinFloor", Vector3.new(11.8, 0.45, 11.8), CFrame.new(centre + Vector3.new(0, 1.35, 0)), STONE_MID, Enum.Material.Marble, nil, true)
	local rimSegments = 16
	local rimRadius = 5.65
	for i = 1, rimSegments do
		local angle = (i / rimSegments) * math.pi * 2
		local pos = centre + Vector3.new(math.cos(angle) * rimRadius, 1.85, math.sin(angle) * rimRadius)
		local cf = CFrame.new(pos) * CFrame.Angles(0, -angle, 0)
		P.part(fountain, "BasinWall", Vector3.new(0.85, 1.15, 2.35), cf, STONE_LIGHT, Enum.Material.Marble, nil, true)
		P.part(fountain, "BasinCoping", Vector3.new(1.15, 0.26, 2.45), cf * CFrame.new(0, 0.65, 0), STONE_LIGHT, Enum.Material.SmoothPlastic, nil, true)
	end

	-- Main basin water surface and gentle splash rings.
	P.cylinder(fountain, "Water", Vector3.new(10.6, 0.35, 10.6), CFrame.new(centre + Vector3.new(0, 2.1, 0)), WATER_DEEP, Enum.Material.Glass, 0.2, false)
	P.cylinder(fountain, "WaterShimmer", Vector3.new(9.6, 0.08, 9.6), CFrame.new(centre + Vector3.new(0, 2.28, 0)), WATER_BRIGHT, Enum.Material.Neon, 0.55, false)

	-- Lower pedestal & sculpted collar.
	P.cylinder(fountain, "PedestalFoot", Vector3.new(3.8, 0.7, 3.8), CFrame.new(centre + Vector3.new(0, 2.35, 0)), STONE_TRIM, Enum.Material.Marble, nil, true)
	P.cylinder(fountain, "Pedestal", Vector3.new(2.4, 2.2, 2.4), CFrame.new(centre + Vector3.new(0, 3.55, 0)), STONE_LIGHT, Enum.Material.Marble, nil, true)
	P.cylinder(fountain, "PedestalCollar", Vector3.new(3.1, 0.35, 3.1), CFrame.new(centre + Vector3.new(0, 4.55, 0)), STONE_TRIM, Enum.Material.Marble, nil, true)

	-- Middle tiered stone bowl with overflowing water disc.
	P.cylinder(fountain, "MidBowlUnder", Vector3.new(5.6, 0.45, 5.6), CFrame.new(centre + Vector3.new(0, 4.85, 0)), STONE_MID, Enum.Material.Marble, nil, true)
	P.cylinder(fountain, "MidBowlRim", Vector3.new(6.8, 0.55, 6.8), CFrame.new(centre + Vector3.new(0, 5.25, 0)), STONE_LIGHT, Enum.Material.Marble, nil, true)
	P.cylinder(fountain, "MidBowlWater", Vector3.new(6.0, 0.18, 6.0), CFrame.new(centre + Vector3.new(0, 5.55, 0)), WATER_BRIGHT, Enum.Material.Glass, 0.16, false)

	-- Upper column & top chalice bowl.
	P.cylinder(fountain, "UpperPedestal", Vector3.new(1.5, 1.7, 1.5), CFrame.new(centre + Vector3.new(0, 6.35, 0)), STONE_LIGHT, Enum.Material.Marble, nil, true)
	P.cylinder(fountain, "TopBowl", Vector3.new(3.6, 0.45, 3.6), CFrame.new(centre + Vector3.new(0, 7.25, 0)), STONE_LIGHT, Enum.Material.Marble, nil, true)
	P.cylinder(fountain, "TopBowlWater", Vector3.new(3.0, 0.14, 3.0), CFrame.new(centre + Vector3.new(0, 7.5, 0)), WATER_FOAM, Enum.Material.Neon, 0.3, false)
	P.cylinder(fountain, "FinialSpout", Vector3.new(0.85, 0.8, 0.85), CFrame.new(centre + Vector3.new(0, 7.85, 0)), STONE_TRIM, Enum.Material.Marble, nil, true)

	-- Vertical water jet, crown plume, and cascading water curtains around both bowls.
	P.cylinder(fountain, "FountainJet", Vector3.new(0.32, 2.4, 0.32), CFrame.new(centre + Vector3.new(0, 9.2, 0)), WATER_FOAM, Enum.Material.Neon, 0.35, false)
	P.ball(fountain, "JetPlume", 0.95, CFrame.new(centre + Vector3.new(0, 10.4, 0)), WATER_FOAM, Enum.Material.Neon, 0.48, false)
	P.ball(fountain, "JetSprayOuter", 1.45, CFrame.new(centre + Vector3.new(0, 10.15, 0)), WATER_BRIGHT, Enum.Material.Glass, 0.55, false)

	for i = 1, 8 do
		local angle = (i / 8) * math.pi * 2
		local cosA = math.cos(angle)
		local sinA = math.sin(angle)
		-- Upper cascade from top bowl to mid bowl.
		P.part(
			fountain,
			"UpperCascade",
			Vector3.new(0.14, 1.9, 0.38),
			CFrame.new(centre + Vector3.new(cosA * 1.9, 6.35, sinA * 1.9)) * CFrame.Angles(0, -angle, math.rad(14)),
			WATER_FOAM,
			Enum.Material.Neon,
			0.48,
			false
		)
		-- Lower cascade from mid bowl into main basin.
		P.part(
			fountain,
			"LowerCascade",
			Vector3.new(0.18, 3.0, 0.62),
			CFrame.new(centre + Vector3.new(cosA * 3.5, 3.75, sinA * 3.5)) * CFrame.Angles(0, -angle, math.rad(12)),
			WATER_BRIGHT,
			Enum.Material.Neon,
			0.48,
			false
		)
		-- Splash foam tuft at basin landing.
		P.ball(fountain, "SplashFoam", 0.72, CFrame.new(centre + Vector3.new(cosA * 3.85, 2.35, sinA * 3.85)), WATER_FOAM, Enum.Material.Neon, 0.35, false)
	end

	-- Four diagonal curved flowerbed planters framing the circular plaza while leaving all four cardinal walks wide open.
	addCurvedPlanter(fountain, centre, 28, 62, 12.1)
	addCurvedPlanter(fountain, centre, 118, 152, 12.1)
	addCurvedPlanter(fountain, centre, 208, 242, 12.1)
	addCurvedPlanter(fountain, centre, 298, 332, 12.1)

	return fountain
end

return Fountain
