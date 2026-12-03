--!strict

local P = require(script.Parent.Parent.Primitives)

local Playground = {}

local RED = Color3.fromRGB(232, 66, 76)
local RED_DARK = Color3.fromRGB(184, 45, 56)
local BLUE = Color3.fromRGB(48, 114, 224)
local BLUE_LIGHT = Color3.fromRGB(84, 152, 245)
local YELLOW = Color3.fromRGB(248, 202, 72)
local METAL_DARK = Color3.fromRGB(44, 49, 58)
local WOOD_FRAME = Color3.fromRGB(134, 92, 58)
local WOOD_DECK = Color3.fromRGB(168, 120, 74)
local MULCH = Color3.fromRGB(238, 188, 112)
local SAND = Color3.fromRGB(246, 214, 134)

local function addSlideTower(playground: Model, origin: Vector3)
	local tower = P.model(playground, "SlideStructure")
	local deckY = 5.4
	local half = 2.6

	-- Four blue steel corner posts with bolted foot flanges.
	for _, sx in { -half, half } do
		for _, sz in { -half, half } do
			P.cylinder(tower, "PostBase", Vector3.new(0.85, 0.22, 0.85), CFrame.new(origin + Vector3.new(sx, 0.9, sz)), METAL_DARK, Enum.Material.Metal, nil, true)
			P.cylinder(tower, "TowerPost", Vector3.new(0.42, 9.6, 0.42), CFrame.new(origin + Vector3.new(sx, 5.6, sz)), BLUE, Enum.Material.Metal, nil, true)
		end
	end

	-- Elevated timber deck + blue perimeter frame.
	P.part(tower, "DeckFrame", Vector3.new(6.0, 0.45, 6.0), CFrame.new(origin + Vector3.new(0, deckY, 0)), BLUE, Enum.Material.SmoothPlastic, nil, true)
	P.part(tower, "DeckPlanks", Vector3.new(5.4, 0.2, 5.4), CFrame.new(origin + Vector3.new(0, deckY + 0.25, 0)), WOOD_DECK, Enum.Material.WoodPlanks, nil, true)

	-- Side safety guardrails (east and west) with vertical pickets.
	for _, side in { -1, 1 } do
		local gx = side * half
		P.part(tower, "GuardTop", Vector3.new(0.24, 0.24, 5.4), CFrame.new(origin + Vector3.new(gx, deckY + 2.3, 0)), RED, Enum.Material.SmoothPlastic, nil, true)
		P.part(tower, "GuardBottom", Vector3.new(0.24, 0.24, 5.4), CFrame.new(origin + Vector3.new(gx, deckY + 0.65, 0)), RED, Enum.Material.SmoothPlastic, nil, true)
		for z = -1.8, 1.8, 0.9 do
			P.cylinder(tower, "GuardBar", Vector3.new(0.14, 1.65, 0.14), CFrame.new(origin + Vector3.new(gx, deckY + 1.48, z)), YELLOW, Enum.Material.Metal, nil, true)
		end
	end

	-- Peaked red-and-blue shade canopy roof with yellow finial.
	P.part(tower, "CanopyRim", Vector3.new(6.6, 0.35, 6.6), CFrame.new(origin + Vector3.new(0, 10.35, 0)), BLUE_LIGHT, Enum.Material.SmoothPlastic, nil, true)
	P.wedge(tower, "RoofLeft", Vector3.new(6.8, 1.9, 3.5), CFrame.new(origin + Vector3.new(0, 11.45, -1.75)) * CFrame.Angles(0, math.pi, 0), RED, Enum.Material.SmoothPlastic, nil, true)
	P.wedge(tower, "RoofRight", Vector3.new(6.8, 1.9, 3.5), CFrame.new(origin + Vector3.new(0, 11.45, 1.75)), RED, Enum.Material.SmoothPlastic, nil, true)
	P.ball(tower, "RoofFinial", 0.72, CFrame.new(origin + Vector3.new(0, 12.6, 0)), YELLOW, Enum.Material.SmoothPlastic, nil, false)

	-- Back stepped climb ladder (-Z side) with angled handrails.
	for _, sx in { -1.1, 1.1 } do
		P.cylinder(tower, "LadderRail", Vector3.new(0.2, 6.4, 0.2), CFrame.new(origin + Vector3.new(sx, 3.4, -3.85)) * CFrame.Angles(math.rad(-22), 0, 0), BLUE, Enum.Material.Metal, nil, true)
	end
	for step = 1, 5 do
		local t = step / 6
		local sy = 0.85 + t * (deckY - 0.85)
		local sz = -4.95 + t * 2.15
		P.part(tower, "LadderRung", Vector3.new(2.2, 0.22, 0.55), CFrame.new(origin + Vector3.new(0, sy, sz)), YELLOW, Enum.Material.SmoothPlastic, nil, true)
	end

	-- Contoured glossy red chute slide (+Z side) with side safety lips and level run-out landing.
	local chuteAngle = math.rad(-29)
	local chuteCF = CFrame.new(origin + Vector3.new(0, 3.35, 5.75)) * CFrame.Angles(chuteAngle, 0, 0)
	P.part(tower, "SlideEntry", Vector3.new(2.6, 0.25, 1.4), CFrame.new(origin + Vector3.new(0, deckY + 0.1, 3.0)), RED, Enum.Material.SmoothPlastic, nil, true)
	P.part(tower, "SlideChute", Vector3.new(2.4, 0.24, 6.9), chuteCF, RED, Enum.Material.SmoothPlastic, nil, true)
	for _, sx in { -1.32, 1.32 } do
		P.part(tower, "SlideLip", Vector3.new(0.24, 0.85, 7.0), chuteCF * CFrame.new(sx, 0.35, 0), RED_DARK, Enum.Material.SmoothPlastic, nil, true)
	end
	-- Flat run-out landing and support leg.
	P.part(tower, "SlideRunout", Vector3.new(2.6, 0.26, 2.0), CFrame.new(origin + Vector3.new(0, 1.45, 9.25)), RED, Enum.Material.SmoothPlastic, nil, true)
	P.cylinder(tower, "SlideSupport", Vector3.new(0.32, 1.1, 0.32), CFrame.new(origin + Vector3.new(0, 1.0, 9.5)), BLUE, Enum.Material.Metal, nil, true)
end

local function addSwingSet(playground: Model, origin: Vector3)
	local swings = P.model(playground, "SwingSet")
	local halfSpan = 5.4
	local topY = 7.4

	-- Authentic angled A-frame tubular legs at both ends with cross-braces.
	for _, sideX in { -halfSpan, halfSpan } do
		for _, legZ in { -1, 1 } do
			local legCF = CFrame.new(origin + Vector3.new(sideX, topY * 0.5 + 0.4, legZ * 1.45)) * CFrame.Angles(math.rad(legZ * -21), 0, 0)
			P.cylinder(swings, "AFrameLeg", Vector3.new(0.34, 7.6, 0.34), legCF, BLUE, Enum.Material.Metal, nil, true)
		end
		-- Horizontal A-frame side brace.
		P.cylinder(swings, "AFrameBrace", Vector3.new(0.24, 3.6, 0.24), CFrame.new(origin + Vector3.new(sideX, 3.8, 0)) * CFrame.Angles(math.rad(90), 0, 0), RED, Enum.Material.Metal, nil, true)
		-- Apex joint bracket.
		P.ball(swings, "ApexCap", 0.65, CFrame.new(origin + Vector3.new(sideX, topY, 0)), YELLOW, Enum.Material.Metal, nil, true)
	end

	-- Top horizontal steel beam.
	P.cylinder(swings, "TopBeam", Vector3.new(0.42, halfSpan * 2 + 0.6, 0.42), CFrame.new(origin + Vector3.new(0, topY, 0)) * CFrame.Angles(0, 0, math.rad(90)), RED, Enum.Material.Metal, nil, true)

	-- Two swings with dual chains and curved seats.
	for _, seatX in { -2.4, 2.4 } do
		local seatY = 2.45
		for _, chainDx in { -0.88, 0.88 } do
			P.cylinder(swings, "ChainBracket", Vector3.new(0.24, 0.35, 0.24), CFrame.new(origin + Vector3.new(seatX + chainDx, topY - 0.15, 0)), METAL_DARK, Enum.Material.Metal, nil, false)
			P.cylinder(swings, "SwingChain", Vector3.new(0.1, topY - seatY, 0.1), CFrame.new(origin + Vector3.new(seatX + chainDx, (topY + seatY) * 0.5, 0)), METAL_DARK, Enum.Material.Metal, nil, false)
		end
		P.part(swings, "SwingSeat", Vector3.new(2.0, 0.22, 0.78), CFrame.new(origin + Vector3.new(seatX, seatY, 0)), RED, Enum.Material.SmoothPlastic, nil, true)
	end
end

local function addSeesaw(playground: Model, origin: Vector3)
	local seesaw = P.model(playground, "Seesaw")
	P.part(seesaw, "PivotBase", Vector3.new(0.8, 1.3, 1.0), CFrame.new(origin + Vector3.new(0, 1.45, 0)), BLUE, Enum.Material.Metal, nil, true)
	local beamCF = CFrame.new(origin + Vector3.new(0, 2.15, 0)) * CFrame.Angles(0, 0, math.rad(9))
	P.part(seesaw, "SeesawBeam", Vector3.new(7.4, 0.28, 0.85), beamCF, YELLOW, Enum.Material.SmoothPlastic, nil, true)
	for _, side in { -1, 1 } do
		P.part(seesaw, "SeesawSeat", Vector3.new(1.1, 0.22, 0.95), beamCF * CFrame.new(side * 3.0, 0.22, 0), RED, Enum.Material.SmoothPlastic, nil, true)
		P.cylinder(seesaw, "HandlePost", Vector3.new(0.14, 0.85, 0.14), beamCF * CFrame.new(side * 2.1, 0.55, 0), BLUE, Enum.Material.Metal, nil, false)
	end
end

local function addSandbox(playground: Model, origin: Vector3)
	local box = P.model(playground, "Sandbox")
	local w = 8.4
	local d = 5.8
	P.part(box, "SandFill", Vector3.new(w - 0.8, 0.42, d - 0.8), CFrame.new(origin + Vector3.new(0, 1.02, 0)), SAND, Enum.Material.Sand, nil, true)
	P.part(box, "FrameNorth", Vector3.new(w, 0.65, 0.55), CFrame.new(origin + Vector3.new(0, 1.15, -d * 0.5)), WOOD_FRAME, Enum.Material.Wood, nil, true)
	P.part(box, "FrameSouth", Vector3.new(w, 0.65, 0.55), CFrame.new(origin + Vector3.new(0, 1.15, d * 0.5)), WOOD_FRAME, Enum.Material.Wood, nil, true)
	P.part(box, "FrameWest", Vector3.new(0.55, 0.65, d), CFrame.new(origin + Vector3.new(-w * 0.5, 1.15, 0)), WOOD_FRAME, Enum.Material.Wood, nil, true)
	P.part(box, "FrameEast", Vector3.new(0.55, 0.65, d), CFrame.new(origin + Vector3.new(w * 0.5, 1.15, 0)), WOOD_FRAME, Enum.Material.Wood, nil, true)
	-- Corner seat boards.
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			P.part(box, "CornerSeat", Vector3.new(1.3, 0.18, 1.3), CFrame.new(origin + Vector3.new(sx * (w * 0.5 - 0.55), 1.52, sz * (d * 0.5 - 0.55))), WOOD_DECK, Enum.Material.WoodPlanks, nil, true)
		end
	end
	-- Playful toy bucket & sand castle mound.
	P.cylinder(box, "ToyBucket", Vector3.new(0.75, 0.8, 0.75), CFrame.new(origin + Vector3.new(-1.5, 1.62, 0.4)), RED, Enum.Material.SmoothPlastic, nil, false)
	P.cylinder(box, "SandMound", Vector3.new(1.5, 0.55, 1.5), CFrame.new(origin + Vector3.new(1.2, 1.48, -0.3)), SAND, Enum.Material.Sand, nil, false)
end

function Playground.build(park: Model, centre: Vector3): Model
		local playground = P.model(park, "Playground")
		local matW = 27
		local matD = 18

		-- Warm mulch/sand safety surfacing framed by low rounded timber borders (with east entry opening toward MainWalk).
		P.part(playground, "SafetyMat", Vector3.new(matW, 0.24, matD), CFrame.new(centre + Vector3.new(0, 0.72, 0)), MULCH, Enum.Material.Sand, nil, true)
		P.part(playground, "BorderNorth", Vector3.new(matW + 0.8, 0.45, 0.55), CFrame.new(centre + Vector3.new(0, 0.9, -matD * 0.5)), WOOD_FRAME, Enum.Material.Wood, nil, true)
		P.part(playground, "BorderSouth", Vector3.new(matW + 0.8, 0.45, 0.55), CFrame.new(centre + Vector3.new(0, 0.9, matD * 0.5)), WOOD_FRAME, Enum.Material.Wood, nil, true)
		P.part(playground, "BorderWest", Vector3.new(0.55, 0.45, matD + 0.8), CFrame.new(centre + Vector3.new(-matW * 0.5, 0.9, 0)), WOOD_FRAME, Enum.Material.Wood, nil, true)
		-- East border leaves a 7-stud clear entrance gap facing MainWalk for easy R15 access.
		P.part(playground, "BorderEastNorth", Vector3.new(0.55, 0.45, 5.6), CFrame.new(centre + Vector3.new(matW * 0.5, 0.9, -6.2)), WOOD_FRAME, Enum.Material.Wood, nil, true)
		P.part(playground, "BorderEastSouth", Vector3.new(0.55, 0.45, 5.6), CFrame.new(centre + Vector3.new(matW * 0.5, 0.9, 6.2)), WOOD_FRAME, Enum.Material.Wood, nil, true)
		P.part(playground, "EntrySpur", Vector3.new(6.2, 0.16, 4.4), CFrame.new(centre + Vector3.new(matW * 0.5 + 2.9, 0.69, 0)), Color3.fromRGB(232, 217, 183), Enum.Material.Concrete, nil, true)

		addSlideTower(playground, centre + Vector3.new(-7.2, 0, -3.2))
		addSwingSet(playground, centre + Vector3.new(6.0, 0, 2.2))
		addSeesaw(playground, centre + Vector3.new(5.8, 0, -5.6))
		addSandbox(playground, centre + Vector3.new(-1.0, 0, 5.4))

		return playground
end

return Playground
