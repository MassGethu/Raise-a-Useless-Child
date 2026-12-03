--!strict

local P = require(script.Parent.Parent.Primitives)

local PondAndBridge = {}

local PATH = Color3.fromRGB(232, 217, 183)
local PATH_BORDER = Color3.fromRGB(194, 184, 160)
local WATER_SURFACE = Color3.fromRGB(76, 180, 218)
local WATER_BED = Color3.fromRGB(36, 98, 126)
local ROCK_DARK = Color3.fromRGB(116, 126, 128)
local ROCK_LIGHT = Color3.fromRGB(149, 159, 158)
local MOSS_ROCK = Color3.fromRGB(98, 134, 96)
local WOOD_DECK = Color3.fromRGB(154, 102, 62)
local WOOD_DARK = Color3.fromRGB(104, 67, 42)
local WOOD_POST = Color3.fromRGB(122, 79, 49)
local LILY_GREEN = Color3.fromRGB(82, 166, 92)
local REED_GREEN = Color3.fromRGB(74, 138, 76)
local CATTAIL_BROWN = Color3.fromRGB(108, 68, 44)
local DUCK_YELLOW = Color3.fromRGB(252, 210, 72)
local DUCK_BEAK = Color3.fromRGB(238, 126, 46)

local function addLilyPad(parent: Instance, position: Vector3, radius: number, hasFlower: boolean, flowerColour: Color3)
	P.cylinder(parent, "LilyPad", Vector3.new(radius * 2, 0.08, radius * 2), CFrame.new(position), LILY_GREEN, Enum.Material.SmoothPlastic, nil, false)
	if hasFlower then
		P.ball(parent, "WaterLily", 0.55, CFrame.new(position + Vector3.new(0, 0.22, 0)), flowerColour, Enum.Material.SmoothPlastic, nil, false)
	end
end

local function addReedCluster(parent: Instance, position: Vector3)
	for i = -1, 1 do
		local h = 2.2 + (i == 0 and 0.65 or 0)
		local offset = Vector3.new(i * 0.42, h * 0.5 + 0.65, (i % 2) * 0.28)
		local tilt = CFrame.Angles(math.rad(i * 6), 0, math.rad(i * -8))
		P.cylinder(parent, "ReedStem", Vector3.new(0.14, h, 0.14), CFrame.new(position + offset) * tilt, REED_GREEN, Enum.Material.Grass, nil, false)
		if i == 0 then
			P.cylinder(parent, "Cattail", Vector3.new(0.28, 0.65, 0.28), CFrame.new(position + Vector3.new(0, h + 0.35, 0)), CATTAIL_BROWN, Enum.Material.SmoothPlastic, nil, false)
		end
	end
end

local function addDuck(parent: Instance, position: Vector3, yawDeg: number)
	local duck = P.model(parent, "PondDuck")
	local cf = CFrame.new(position) * CFrame.Angles(0, math.rad(yawDeg), 0)
	P.part(duck, "Body", Vector3.new(0.95, 0.65, 1.35), cf * CFrame.new(0, 0.25, 0), DUCK_YELLOW, Enum.Material.SmoothPlastic, nil, false)
	P.ball(duck, "Head", 0.62, cf * CFrame.new(0, 0.72, -0.52), DUCK_YELLOW, Enum.Material.SmoothPlastic, nil, false)
	P.part(duck, "Beak", Vector3.new(0.28, 0.16, 0.34), cf * CFrame.new(0, 0.68, -0.88), DUCK_BEAK, Enum.Material.SmoothPlastic, nil, false)
	P.part(duck, "Tail", Vector3.new(0.45, 0.28, 0.35), cf * CFrame.new(0, 0.48, 0.68) * CFrame.Angles(math.rad(25), 0, 0), DUCK_YELLOW, Enum.Material.SmoothPlastic, nil, false)
end

local function addBridge(pond: Model, centreX: number, centreZ: number)
	local bridge = P.model(pond, "PondBridge")
	local bridgeWidth = 7.4

	-- Gentle 5-segment parabolic arch from Z = centreZ - 9.5 to Z = centreZ + 9.5.
	-- Every transition angle is <= 15 deg so R15 avatars walk over smoothly without jumping.
	local segments = {
		{ z0 = -9.5, z1 = -6.0, y0 = 0.74, y1 = 1.48 },
		{ z0 = -6.0, z1 = -2.2, y0 = 1.48, y1 = 2.08 },
		{ z0 = -2.2, z1 = 2.2, y0 = 2.08, y1 = 2.08 },
		{ z0 = 2.2, z1 = 6.0, y0 = 2.08, y1 = 1.48 },
		{ z0 = 6.0, z1 = 9.5, y0 = 1.48, y1 = 0.74 },
	}

	for idx, seg in ipairs(segments) do
		local dz = seg.z1 - seg.z0
		local dy = seg.y1 - seg.y0
		local length = math.sqrt(dz * dz + dy * dy) + 0.16
		local midZ = centreZ + (seg.z0 + seg.z1) * 0.5
		local midY = (seg.y0 + seg.y1) * 0.5
		local pitch = -math.atan2(dy, dz)
		local deckCF = CFrame.new(centreX, midY - 0.18, midZ) * CFrame.Angles(pitch, 0, 0)

		P.part(bridge, "DeckSeg" .. tostring(idx), Vector3.new(bridgeWidth, 0.38, length), deckCF, WOOD_DECK, Enum.Material.WoodPlanks, nil, true)
		-- Dark side stringer beams under the deck edges.
		for _, side in { -1, 1 } do
			P.part(
				bridge,
				"Stringer",
				Vector3.new(0.45, 0.65, length),
				deckCF * CFrame.new(side * (bridgeWidth * 0.5 - 0.15), -0.12, 0),
				WOOD_DARK,
				Enum.Material.Wood,
				nil,
				true
			)
			-- Top and mid handrails following the arch pitch.
			P.part(
				bridge,
				"TopRail",
				Vector3.new(0.28, 0.24, length + 0.12),
				deckCF * CFrame.new(side * (bridgeWidth * 0.5 - 0.22), 2.55, 0),
				WOOD_POST,
				Enum.Material.Wood,
				nil,
				true
			)
			P.part(
				bridge,
				"MidRail",
				Vector3.new(0.18, 0.16, length + 0.08),
				deckCF * CFrame.new(side * (bridgeWidth * 0.5 - 0.22), 1.45, 0),
				WOOD_DARK,
				Enum.Material.Wood,
				nil,
				false
			)
		end
	end

	-- Vertical turned posts along the bridge arch with decorative caps.
	local postOffsets = {
		{ dz = -9.2, y = 0.78 },
		{ dz = -5.8, y = 1.50 },
		{ dz = -2.2, y = 2.08 },
		{ dz = 2.2, y = 2.08 },
		{ dz = 5.8, y = 1.50 },
		{ dz = 9.2, y = 0.78 },
	}
	for _, post in ipairs(postOffsets) do
		for _, side in { -1, 1 } do
			local px = centreX + side * (bridgeWidth * 0.5 - 0.22)
			local pz = centreZ + post.dz
			P.part(bridge, "RailPost", Vector3.new(0.42, 3.0, 0.42), CFrame.new(px, post.y + 1.35, pz), WOOD_POST, Enum.Material.Wood, nil, true)
			P.part(bridge, "PostCap", Vector3.new(0.56, 0.2, 0.56), CFrame.new(px, post.y + 2.92, pz), WOOD_DARK, Enum.Material.Wood, nil, false)
		end
	end

	-- Timber bridge pilings extending down into the pond water.
	for _, dz in { -5.8, 5.8 } do
		for _, side in { -1, 1 } do
			P.cylinder(bridge, "BridgePiling", Vector3.new(0.55, 2.0, 0.55), CFrame.new(centreX + side * 3.1, 0.85, centreZ + dz), WOOD_DARK, Enum.Material.Wood, nil, true)
		end
	end
end

function PondAndBridge.build(park: Model, centre: Vector3): Model
	local pond = P.model(park, "Pond")

	-- Multi-lobe organic pond bed and water surface (non-colliding water over recessed bed).
	local lobes = {
		{ offset = Vector3.new(0, 0, 0), size = Vector3.new(26, 0.22, 13.5) },
		{ offset = Vector3.new(-8.5, 0, 1.2), size = Vector3.new(12, 0.22, 11.5) },
		{ offset = Vector3.new(8.5, 0, -1.0), size = Vector3.new(12, 0.22, 11.5) },
	}
	for i, lobe in ipairs(lobes) do
		P.cylinder(pond, "PondBed" .. tostring(i), Vector3.new(lobe.size.X + 1.6, 0.16, lobe.size.Z + 1.6), CFrame.new(centre + lobe.offset + Vector3.new(0, 0.56, 0)), WATER_BED, Enum.Material.Slate, nil, true)
		P.cylinder(pond, "PondWater" .. tostring(i), lobe.size, CFrame.new(centre + lobe.offset + Vector3.new(0, 0.72, 0)), WATER_SURFACE, Enum.Material.Glass, 0.16, false)
	end

	-- Naturalistic shoreline boulders around the north, south, east, and west edges (leaving bridge openings clear).
	local boulders = {
		{ pos = Vector3.new(-13.8, 0.85, 0.5), d = 2.6, col = ROCK_DARK },
		{ pos = Vector3.new(-12.6, 0.9, -3.5), d = 2.1, col = ROCK_LIGHT },
		{ pos = Vector3.new(-10.2, 0.85, -6.2), d = 2.4, col = MOSS_ROCK },
		{ pos = Vector3.new(-6.6, 0.88, -7.2), d = 2.0, col = ROCK_LIGHT },
		{ pos = Vector3.new(6.8, 0.88, -7.2), d = 2.2, col = ROCK_DARK },
		{ pos = Vector3.new(10.6, 0.9, -5.8), d = 2.5, col = MOSS_ROCK },
		{ pos = Vector3.new(13.6, 0.85, -2.6), d = 2.3, col = ROCK_LIGHT },
		{ pos = Vector3.new(14.0, 0.92, 1.5), d = 2.6, col = ROCK_DARK },
		{ pos = Vector3.new(11.4, 0.88, 5.4), d = 2.2, col = ROCK_LIGHT },
		{ pos = Vector3.new(7.4, 0.85, 6.8), d = 2.1, col = MOSS_ROCK },
		{ pos = Vector3.new(-6.8, 0.85, 6.9), d = 2.3, col = ROCK_DARK },
		{ pos = Vector3.new(-10.8, 0.9, 5.6), d = 2.5, col = ROCK_LIGHT },
		{ pos = Vector3.new(-13.4, 0.85, 3.2), d = 1.9, col = MOSS_ROCK },
	}
	for _, rock in ipairs(boulders) do
		P.ball(pond, "PondRock", rock.d, CFrame.new(centre + rock.pos), rock.col, Enum.Material.Slate, nil, true)
	end

	-- Reeds, lily pads, and two cheerful pond ducks.
	for _, offset in {
		Vector3.new(-11.8, 0, -2.0),
		Vector3.new(-9.0, 0, 5.2),
		Vector3.new(11.8, 0, -4.2),
		Vector3.new(10.2, 0, 4.6),
	} do
		addReedCluster(pond, centre + offset)
	end

	addLilyPad(pond, centre + Vector3.new(-7.5, 0.85, -2.4), 1.05, true, Color3.fromRGB(255, 165, 198))
	addLilyPad(pond, centre + Vector3.new(-9.2, 0.85, -1.2), 0.78, false, Color3.new(1, 1, 1))
	addLilyPad(pond, centre + Vector3.new(8.2, 0.85, 2.2), 1.1, true, Color3.fromRGB(255, 248, 224))
	addLilyPad(pond, centre + Vector3.new(6.8, 0.85, 3.4), 0.75, false, Color3.new(1, 1, 1))
	addLilyPad(pond, centre + Vector3.new(7.5, 0.85, -3.4), 0.9, true, Color3.fromRGB(255, 165, 198))

	addDuck(pond, centre + Vector3.new(-6.4, 0.76, 2.3), 38)
	addDuck(pond, centre + Vector3.new(-8.1, 0.76, 3.5), 18)

	-- Arched timber footbridge along MainWalk (X = 21).
		addBridge(pond, centre.X, centre.Z)

		-- Clean stone approach spurs connecting the arched footbridge north to CrossWalk (Z=4)
		-- and south to the park PerimeterWalk (Z=34.4), while MainWalk (X=21) remains an open bypass.
		-- Trimmed cleanly to CrossWalk south edge (Z = 3.9) and PerimeterWalkNS north edge (Z = 33.0) with zero overlap.
		local northZ0, northZ1 = 3.9, centre.Z - 9.4
		if northZ1 > northZ0 then
			P.part(park, "PondBridgeNorthSpur", Vector3.new(6.8, 0.16, northZ1 - northZ0), CFrame.new(centre.X, 0.67, (northZ0 + northZ1) * 0.5), PATH, Enum.Material.Concrete, nil, true)
			P.part(park, "PondBridgeSpurBorder", Vector3.new(7.4, 0.12, northZ1 - northZ0), CFrame.new(centre.X, 0.64, (northZ0 + northZ1) * 0.5), PATH_BORDER, Enum.Material.Cobblestone, nil, false)
		end
		local southZ0, southZ1 = centre.Z + 9.4, 33.0
		if southZ1 > southZ0 then
			P.part(park, "PondBridgeSouthSpur", Vector3.new(6.8, 0.16, southZ1 - southZ0), CFrame.new(centre.X, 0.67, (southZ0 + southZ1) * 0.5), PATH, Enum.Material.Concrete, nil, true)
		end

		return pond
end

return PondAndBridge
