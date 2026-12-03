--!strict

local P = require(script.Parent.Primitives)
local Fountain = require(script.Parent.ParkAssets.Fountain)
local PondAndBridge = require(script.Parent.ParkAssets.PondAndBridge)
local Playground = require(script.Parent.ParkAssets.Playground)
local PavilionAndStage = require(script.Parent.ParkAssets.PavilionAndStage)
local Furniture = require(script.Parent.ParkAssets.FurnitureAndPlanting)

local Park = {}

local PATH = Color3.fromRGB(232, 217, 183)
local PATH_CURB = Color3.fromRGB(194, 185, 162)
local LAWN_GREEN = Color3.fromRGB(115, 192, 111)
local LAWN_ACCENT = Color3.fromRGB(104, 182, 102)

function Park.build(parent: Model): Model
	local park = P.model(parent, "Park")
	park:SetAttribute("Landmark", "CentralPark")

	-- Preserve the exact park footprint, road/sidewalk connections, and sightlines.
	P.part(park, "ParkLawn", Vector3.new(88, 0.35, 72), CFrame.new(21, 0.4, 0), LAWN_GREEN, Enum.Material.Grass)
	-- Subtle manicured lawn borders for visual warmth without changing ground elevation.
	P.part(park, "LawnInsetNW", Vector3.new(24, 0.08, 22), CFrame.new(2, 0.56, -20), LAWN_ACCENT, Enum.Material.Grass, nil, false)
	P.part(park, "LawnInsetNE", Vector3.new(30, 0.08, 22), CFrame.new(50, 0.56, -20), LAWN_ACCENT, Enum.Material.Grass, nil, false)

	-- Primary north-south and east-west walkways with subtle stone curb edging.
	P.part(park, "MainWalkCurb", Vector3.new(11.0, 0.14, 70.4), CFrame.new(21, 0.63, 0), PATH_CURB, Enum.Material.Cobblestone, nil, false)
	P.part(park, "MainWalk", Vector3.new(10, 0.16, 70), CFrame.new(21, 0.66, 0), PATH, Enum.Material.Concrete)
	P.part(park, "CrossWalkCurb", Vector3.new(78.4, 0.14, 9.0), CFrame.new(21, 0.65, 0), PATH_CURB, Enum.Material.Cobblestone, nil, false)
	P.part(park, "CrossWalk", Vector3.new(78, 0.16, 8), CFrame.new(21, 0.68, 0), PATH, Enum.Material.Concrete)

	-- Subtle decorative stone paver bands along the east-west axis (flush with walk, non-colliding).
	for x = -14, 56, 7 do
		if math.abs(x - 21) > 13 then
			P.part(park, "PaverBand", Vector3.new(0.65, 0.04, 7.6), CFrame.new(x, 0.76, 0), PATH_CURB, Enum.Material.Cobblestone, nil, false)
		end
	end

	-- 1. Centrepiece multi-tiered stone fountain and circular plaza at (21, 0, 0).
	Fountain.build(park, Vector3.new(21, 0, 0))

	-- 2. Naturalistic pond, ducks, arched timber footbridge, and level alternate bypass loop.
	PondAndBridge.build(park, Vector3.new(21, 0, 23))

	-- 3. Red-and-blue playground (slide tower, A-frame swings, seesaw, sandbox) in the SE quadrant.
	Playground.build(park, Vector3.new(58.5, 0, 21.5))

	-- 4. Timber pergola pavilion with picnic tables in the NW quadrant & curved-shell park stage in the NE quadrant.
	PavilionAndStage.buildPavilion(park, Vector3.new(2, 0, -21.5))
	PavilionAndStage.buildStage(park, Vector3.new(55, 0, -23))

	-- 5. Victorian black park lamps framing the walkways and landmarks (all clear of walkable paths).
	for _, position in {
		Vector3.new(13.5, 0, -29),
		Vector3.new(28.5, 0, -29),
		Vector3.new(10.5, 0, -10.5),
		Vector3.new(31.5, 0, -10.5),
		Vector3.new(10.5, 0, 10.5),
		Vector3.new(31.5, 0, 10.5),
		Vector3.new(-8.5, 0, -6.5),
		Vector3.new(-8.5, 0, 6.5),
		Vector3.new(43.5, 0, -6.5),
		Vector3.new(43.5, 0, 6.5),
		Vector3.new(13.5, 0, 32),
		Vector3.new(28.5, 0, 32),
	} do
		Furniture.addLamp(park, position)
	end

	-- 6. Slatted cast-iron and timber benches oriented toward the fountain, pond, and gardens.
	Furniture.addBench(park, Vector3.new(13.8, 0, -17.5), 90)
	Furniture.addBench(park, Vector3.new(28.2, 0, -17.5), -90)
	Furniture.addBench(park, Vector3.new(-6.0, 0, 20.5), 90)
	Furniture.addBench(park, Vector3.new(-6.0, 0, 28.5), 90)
	Furniture.addBench(park, Vector3.new(36.2, 0, 22.0), -90)

	-- 7. Ornamental flowerbeds in the SW garden corner and along the north/east edges.
	Furniture.addFlowerBed(park, Vector3.new(-6.5, 0, 14.5), Vector3.new(5.0, 0.5, 3.2))
	Furniture.addFlowerBed(park, Vector3.new(-6.5, 0, 33.0), Vector3.new(5.4, 0.5, 2.8))
	Furniture.addFlowerBed(park, Vector3.new(34.5, 0, -24.5), Vector3.new(6.4, 0.5, 3.0))

	-- 8. Restrained multi-canopy trees framing the perimeter while keeping sightlines and routes open.
	local treePlacements = {
		{ pos = Vector3.new(-9.5, 0, -27.5), scale = 0.88, tint = 1 },
		{ pos = Vector3.new(36.0, 0, -29.0), scale = 0.85, tint = 2 },
		{ pos = Vector3.new(71.0, 0, -24.0), scale = 0.92, tint = 3 },
		{ pos = Vector3.new(72.5, 0, -7.5), scale = 0.86, tint = 4 },
		{ pos = Vector3.new(74.5, 0, 33.5), scale = 0.9, tint = 1 },
		{ pos = Vector3.new(-9.5, 0, 33.5), scale = 0.88, tint = 2 },
	}
	for _, t in ipairs(treePlacements) do
		Furniture.addTree(park, t.pos, t.scale, t.tint)
	end

	-- 9. North entrance archway readable from ParkStreet and School.
	Furniture.addEntranceArch(park, Vector3.new(21, 0, -33.2))

	return park
end

return Park
