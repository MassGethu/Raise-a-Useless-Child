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
local FENCE_IRON = Color3.fromRGB(42, 48, 56)
local FENCE_POST = Color3.fromRGB(186, 182, 170)

local CX = 21
local CZ = 0

local function addPerimeterFenceSegment(parent: Instance, p0: Vector3, p1: Vector3)
	local delta = p1 - p0
	local length = delta.Magnitude
	if length < 1 then
		return
	end
	local mid = (p0 + p1) * 0.5
	local cf = CFrame.lookAt(mid, p1)
	-- Low stone curb + twin horizontal iron rails (non-colliding at edge so avatars never snag).
	P.part(parent, "ParkFenceCurb", Vector3.new(0.42, 0.35, length), cf * CFrame.new(0, 0.78, 0), FENCE_POST, Enum.Material.Cobblestone, nil, false)
	P.part(parent, "ParkFenceRailTop", Vector3.new(0.14, 0.14, length), cf * CFrame.new(0, 2.05, 0), FENCE_IRON, Enum.Material.Metal, nil, false)
	P.part(parent, "ParkFenceRailLow", Vector3.new(0.14, 0.12, length), cf * CFrame.new(0, 1.25, 0), FENCE_IRON, Enum.Material.Metal, nil, false)
	-- Stone piers at both endpoints.
	for _, endPos in { p0, p1 } do
		P.part(parent, "ParkFencePier", Vector3.new(0.72, 1.75, 0.72), CFrame.new(endPos + Vector3.new(0, 1.45, 0)), FENCE_POST, Enum.Material.Cobblestone, nil, false)
		P.part(parent, "ParkFenceCap", Vector3.new(0.88, 0.2, 0.88), CFrame.new(endPos + Vector3.new(0, 2.38, 0)), FENCE_IRON, Enum.Material.Metal, nil, false)
	end
end

function Park.build(parent: Model): Model
	local park = P.model(parent, "Park")
	park:SetAttribute("Landmark", "CentralPark")

	-- Symmetrical 88x72 park lawn centered at (21, 0, 0) (X: -23..65, Z: -36..36).
	P.part(park, "ParkLawn", Vector3.new(88, 0.35, 72), CFrame.new(CX, 0.4, CZ), LAWN_GREEN, Enum.Material.Grass)

	-- Four symmetrical manicured quadrant lawn panels around the central cross-axes.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			P.part(
				park,
				"QuadrantLawn",
				Vector3.new(33, 0.08, 25),
				CFrame.new(CX + sx * 24, 0.56, CZ + sz * 20),
				LAWN_ACCENT,
				Enum.Material.Grass,
				nil,
				false
			)
		end
	end

	-- Symmetrical perimeter promenade framing all four edges of the park.
	-- All flat walkways share exact top Y = 0.75 (center Y = 0.67, thickness = 0.16)
	-- and butt cleanly against each other with ZERO coplanar overlap / Z-fighting.
	for _, sz in { -1, 1 } do
		P.part(park, "PerimeterWalkNS", Vector3.new(87.6, 0.16, 2.8), CFrame.new(CX, 0.67, CZ + sz * 34.4), PATH, Enum.Material.Concrete, nil, true)
	end
	for _, sx in { -1, 1 } do
		-- Trimmed between Z = -33.0 and +33.0 so it butts flush against PerimeterWalkNS at all 4 corners.
		P.part(park, "PerimeterWalkEW", Vector3.new(2.8, 0.16, 66.0), CFrame.new(CX + sx * 42.4, 0.67, CZ), PATH, Enum.Material.Concrete, nil, true)
	end

	-- Symmetrical north-south and east-west axial walkways trimmed cleanly between the
	-- Fountain Plaza outer ring (radius 12.75) and the PerimeterWalk inner edge (Z = +/-33.0, X = 21 +/- 41.0).
	for _, sz in { -1, 1 } do
		P.part(park, "MainWalkCurb", Vector3.new(10.8, 0.12, 21.4), CFrame.new(CX, 0.64, CZ + sz * 22.3), PATH_CURB, Enum.Material.Cobblestone, nil, false)
		P.part(park, "MainWalk", Vector3.new(9.6, 0.16, 21.4), CFrame.new(CX, 0.67, CZ + sz * 22.3), PATH, Enum.Material.Concrete, nil, true)
	end
	for _, sx in { -1, 1 } do
		P.part(park, "CrossWalkCurb", Vector3.new(29.4, 0.12, 9.0), CFrame.new(CX + sx * 26.3, 0.64, CZ), PATH_CURB, Enum.Material.Cobblestone, nil, false)
		P.part(park, "CrossWalk", Vector3.new(29.4, 0.16, 7.8), CFrame.new(CX + sx * 26.3, 0.67, CZ), PATH, Enum.Material.Concrete, nil, true)
	end

	-- Symmetrical decorative stone paver bands along both axes (flush, non-colliding).
	for _, d in { 15, 22, 29 } do
		for _, sz in { -1, 1 } do
			P.part(park, "PaverBandNS", Vector3.new(9.2, 0.03, 0.55), CFrame.new(CX, 0.765, CZ + sz * d), PATH_CURB, Enum.Material.Cobblestone, nil, false)
		end
	end
	for _, d in { 16, 24, 32, 39 } do
		for _, sx in { -1, 1 } do
			P.part(park, "PaverBandEW", Vector3.new(0.55, 0.03, 7.4), CFrame.new(CX + sx * d, 0.765, CZ), PATH_CURB, Enum.Material.Cobblestone, nil, false)
		end
	end

	-- Low symmetrical ornamental park perimeter fence leaving wide open axial gateways.
	local fence = P.model(park, "PerimeterFence")
	for _, sz in { -1, 1 } do
		local z = CZ + sz * 35.6
		addPerimeterFenceSegment(fence, Vector3.new(CX - 43.4, 0, z), Vector3.new(CX - 7.5, 0, z))
		addPerimeterFenceSegment(fence, Vector3.new(CX + 7.5, 0, z), Vector3.new(CX + 43.4, 0, z))
	end
	for _, sx in { -1, 1 } do
		local x = CX + sx * 43.4
		addPerimeterFenceSegment(fence, Vector3.new(x, 0, CZ - 35.6), Vector3.new(x, 0, CZ - 6.8))
		addPerimeterFenceSegment(fence, Vector3.new(x, 0, CZ + 6.8), Vector3.new(x, 0, CZ + 35.6))
	end

	-- 1. Central symmetrical multi-tiered stone fountain and circular plaza at (21, 0, 0).
	Fountain.build(park, Vector3.new(CX, 0, CZ))

	-- 2. Four balanced reference-matched quadrants at (21 +/- 24, 0, +/- 20):
	--    NW: Playground | NE: Curved-shell Stage | SW: Timber Pergola | SE: Pond & Arched Bridge.
	Playground.build(park, Vector3.new(CX - 24, 0, CZ - 21))
	PavilionAndStage.buildStage(park, Vector3.new(CX + 24, 0, CZ - 22))
	PavilionAndStage.buildPavilion(park, Vector3.new(CX - 24, 0, CZ + 20))
	PondAndBridge.build(park, Vector3.new(CX + 24, 0, CZ + 20))

	-- 3. Symmetrical Victorian black park lamps: 4 around the fountain plaza + 8 flanking the 4 axial gateways.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Furniture.addLamp(park, Vector3.new(CX + sx * 10.5, 0, CZ + sz * 10.5))
		end
	end
	for _, sz in { -1, 1 } do
		for _, sx in { -1, 1 } do
			Furniture.addLamp(park, Vector3.new(CX + sx * 6.5, 0, CZ + sz * 32.8))
			Furniture.addLamp(park, Vector3.new(CX + sx * 40.5, 0, CZ + sz * 6.2))
		end
	end

	-- 4. Symmetrical slatted benches facing the central walkways & fountain plaza.
	Furniture.addBench(park, Vector3.new(CX - 7.5, 0, CZ - 16.5), 90)
	Furniture.addBench(park, Vector3.new(CX + 7.5, 0, CZ - 16.5), -90)
	Furniture.addBench(park, Vector3.new(CX - 7.5, 0, CZ + 16.5), 90)
	Furniture.addBench(park, Vector3.new(CX + 7.5, 0, CZ + 16.5), -90)

	-- 5. Four symmetrical ornamental flowerbeds framing the fountain plaza corners.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Furniture.addFlowerBed(park, Vector3.new(CX + sx * 13.8, 0, CZ + sz * 6.8), Vector3.new(4.6, 0.5, 2.4))
		end
	end

	-- 6. Symmetrical multi-canopy trees framing all four outer corners and north/south mid-edges.
	local cornerTrees = {
		{ dx = -40.0, dz = -31.0, scale = 0.88, tint = 1 },
		{ dx = 40.0, dz = -31.0, scale = 0.88, tint = 2 },
		{ dx = -40.0, dz = 31.0, scale = 0.88, tint = 3 },
		{ dx = 40.0, dz = 31.0, scale = 0.88, tint = 4 },
		{ dx = -12.0, dz = -31.5, scale = 0.82, tint = 2 },
		{ dx = 12.0, dz = -31.5, scale = 0.82, tint = 1 },
		{ dx = -12.0, dz = 31.5, scale = 0.82, tint = 4 },
		{ dx = 12.0, dz = 31.5, scale = 0.82, tint = 3 },
	}
	for _, t in ipairs(cornerTrees) do
		Furniture.addTree(park, Vector3.new(CX + t.dx, 0, CZ + t.dz), t.scale, t.tint)
	end

	return park
end

return Park
