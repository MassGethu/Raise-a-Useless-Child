--!strict

local P = require(script.Parent.Primitives)

local HouseDetail = {}

type Variant = {
	porchWidth: number,
	porchDepth: number,
	porchColour: Color3,
	doorColour: Color3,
	gableColour: Color3,
	dormer: boolean,
	accentSide: number,
}

local TRIM = Color3.fromRGB(249, 246, 232)
local ROOF = Color3.fromRGB(48, 55, 67)
local ROOF_EDGE = Color3.fromRGB(35, 41, 52)
local ROOF_HIGHLIGHT = Color3.fromRGB(68, 76, 88)
local GLASS_RECESS = Color3.fromRGB(28, 39, 52)
local GLASS = Color3.fromRGB(56, 88, 110)
local GLASS_GLEAM = Color3.fromRGB(119, 157, 172)
local FOUNDATION = Color3.fromRGB(119, 111, 101)
local PATH = Color3.fromRGB(213, 202, 181)
local FENCE = Color3.fromRGB(238, 233, 216)
local FLOWER_YELLOW = Color3.fromRGB(228, 190, 90)
local FLOWER_CORAL = Color3.fromRGB(204, 111, 112)
local CAR_DARK = Color3.fromRGB(31, 37, 46)

local VARIANTS: { [number]: Variant } = {
	[1] = {
		porchWidth = 11,
		porchDepth = 4.8,
		porchColour = Color3.fromRGB(204, 184, 151),
		doorColour = Color3.fromRGB(99, 76, 63),
		gableColour = Color3.fromRGB(237, 231, 215),
		dormer = false,
		accentSide = -1,
	},
	[2] = {
		porchWidth = 13,
		porchDepth = 5.2,
		porchColour = Color3.fromRGB(189, 177, 151),
		doorColour = Color3.fromRGB(73, 92, 93),
		gableColour = Color3.fromRGB(226, 218, 199),
		dormer = false,
		accentSide = 1,
	},
	[3] = {
		porchWidth = 9.8,
		porchDepth = 4.3,
		porchColour = Color3.fromRGB(195, 171, 145),
		doorColour = Color3.fromRGB(105, 75, 62),
		gableColour = Color3.fromRGB(219, 225, 211),
		dormer = true,
		accentSide = 1,
	},
}

local function shade(colour: Color3, amount: number): Color3
	return Color3.new(
		math.clamp(colour.R + amount, 0, 1),
		math.clamp(colour.G + amount, 0, 1),
		math.clamp(colour.B + amount, 0, 1)
	)
end

local function localPart(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	local part = P.part(parent, name, size, frame, colour, material, transparency, canCollide)
	if canCollide ~= true then
		part.CanTouch = false
		part.CanQuery = false
	end
	return part
end

local function addCollisionShell(plot: Model, frame: CFrame, colour: Color3)
	-- The shell is the only house geometry that participates in avatar collision.
	-- It stays identical for every paint/porch variant so all gameplay spaces match.
	localPart(plot, "CollisionBackWall", Vector3.new(20, 10, 0.8), frame * CFrame.new(0, 5.5, 14), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionLeftWall", Vector3.new(0.8, 10, 14), frame * CFrame.new(-9.6, 5.5, 7), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionRightWall", Vector3.new(0.8, 10, 14), frame * CFrame.new(9.6, 5.5, 7), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionFrontWallLeft", Vector3.new(7.6, 10, 0.8), frame * CFrame.new(-5.8, 5.5, 0), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionFrontWallRight", Vector3.new(7.6, 10, 0.8), frame * CFrame.new(5.8, 5.5, 0), colour, Enum.Material.Wood, nil, true)
end

local function addSiding(plot: Model, frame: CFrame, colour: Color3)
	for row = 0, 8 do
		local y = 1.15 + row * 1.07
		local stripeColour = shade(colour, if row % 2 == 0 then 0.015 else -0.012)
		if row <= 6 then
			localPart(plot, "FrontSiding", Vector3.new(7.35, 0.66, 0.18), frame * CFrame.new(-5.8, y, -0.48), stripeColour, Enum.Material.Wood, nil, false)
			localPart(plot, "FrontSiding", Vector3.new(7.35, 0.66, 0.18), frame * CFrame.new(5.8, y, -0.48), stripeColour, Enum.Material.Wood, nil, false)
		else
			localPart(plot, "FrontSiding", Vector3.new(19.8, 0.66, 0.18), frame * CFrame.new(0, y, -0.48), stripeColour, Enum.Material.Wood, nil, false)
		end
		localPart(plot, "SideSiding", Vector3.new(0.18, 0.66, 13.8), frame * CFrame.new(-10.02, y, 7), stripeColour, Enum.Material.Wood, nil, false)
		localPart(plot, "SideSiding", Vector3.new(0.18, 0.66, 13.8), frame * CFrame.new(10.02, y, 7), stripeColour, Enum.Material.Wood, nil, false)
		localPart(plot, "BackSiding", Vector3.new(19.8, 0.66, 0.18), frame * CFrame.new(0, y, 14.48), stripeColour, Enum.Material.Wood, nil, false)
	end

	-- A solid triangular gable backs the courses; no sky shows through siding gaps.
	for _, z in {-0.55, 14.55} do
		for _, side in {-1, 1} do
			P.wedge(plot, "GableBacking", Vector3.new(0.3, 7.5, 10.7), frame * CFrame.new(side * 5.35, 14.25, z) * CFrame.Angles(0, -side * math.pi / 2, 0), colour, Enum.Material.Wood, nil, false)
		end
		for row = 0, 8 do
			local y = 10.8 + row * 0.76
			local width = 21.4 * (1 - (y - 10.5) / 7.5)
			localPart(plot, "GableSiding", Vector3.new(width, 0.63, 0.15), frame * CFrame.new(0, y, z + (if z < 0 then -0.2 else 0.2)), shade(colour, 0.025), Enum.Material.Wood, nil, false)
		end
	end
	for _, x in {-10.08, 10.08} do
		for _, z in {-0.4, 14.4} do
			localPart(plot, "WhiteCornerTrim", Vector3.new(0.48, 9.9, 0.52), frame * CFrame.new(x, 5.5, z), TRIM, Enum.Material.SmoothPlastic, nil, false)
		end
	end
end

local function addWindow(plot: Model, frame: CFrame, name: string, windowFrame: CFrame, sideWindow: boolean)
	local recessSize = if sideWindow then Vector3.new(0.18, 3.3, 3.9) else Vector3.new(4, 3.3, 0.18)
	local glassSize = if sideWindow then Vector3.new(0.09, 2.55, 3.05) else Vector3.new(3.05, 2.55, 0.09)
	localPart(plot, name .. "Recess", recessSize, windowFrame, GLASS_RECESS, Enum.Material.SmoothPlastic, nil, false)
	local outward = if sideWindow then (if frame:PointToObjectSpace(windowFrame.Position).X < 0 then -1 else 1) else 0
	local glassFrame = windowFrame * CFrame.new(outward * 0.12, 0, if sideWindow then 0 else -0.12)
	localPart(plot, name .. "Glass", glassSize, glassFrame, GLASS, Enum.Material.Glass, 0.16, false)

	if sideWindow then
		local x = windowFrame * CFrame.new(0, 0, 0)
		localPart(plot, name .. "FrameTop", Vector3.new(0.27, 0.22, 4.15), x * CFrame.new(0, 1.72, 0), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "FrameBottom", Vector3.new(0.27, 0.22, 4.15), x * CFrame.new(0, -1.72, 0), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "FrameLeft", Vector3.new(0.27, 3.65, 0.22), x * CFrame.new(0, 0, -2.02), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "FrameRight", Vector3.new(0.27, 3.65, 0.22), x * CFrame.new(0, 0, 2.02), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "Mullion", Vector3.new(0.31, 2.75, 0.15), x, TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "Crossbar", Vector3.new(0.31, 0.15, 3.1), x, TRIM, Enum.Material.SmoothPlastic, nil, false)
	else
		localPart(plot, name .. "FrameTop", Vector3.new(4.15, 0.22, 0.27), windowFrame * CFrame.new(0, 1.72, 0), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "FrameBottom", Vector3.new(4.15, 0.22, 0.27), windowFrame * CFrame.new(0, -1.72, 0), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "FrameLeft", Vector3.new(0.22, 3.65, 0.27), windowFrame * CFrame.new(-2.02, 0, 0), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "FrameRight", Vector3.new(0.22, 3.65, 0.27), windowFrame * CFrame.new(2.02, 0, 0), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "Mullion", Vector3.new(0.15, 2.75, 0.31), windowFrame, TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, name .. "Crossbar", Vector3.new(3.1, 0.15, 0.31), windowFrame, TRIM, Enum.Material.SmoothPlastic, nil, false)
	end
	local gleamFrame = windowFrame * CFrame.new(if sideWindow then -0.07 else 0, 0.48, if sideWindow then 0 else -0.07)
	localPart(plot, name .. "GlassGleam", if sideWindow then Vector3.new(0.03, 0.34, 2.7) else Vector3.new(2.7, 0.34, 0.03), gleamFrame, GLASS_GLEAM, Enum.Material.Glass, 0.35, false)
end

local function addWindows(plot: Model, frame: CFrame, variant: number)
	local y = if variant == 3 then 7.15 else 7.0
	for index, x in {-5.2, 5.2} do
		addWindow(plot, frame, "FrontWindow" .. tostring(index), frame * CFrame.new(x, y, -0.62), false)
	end
	addWindow(plot, frame, "SideWindowA", frame * CFrame.new(10.12, 7.0, 5.0), true)
	addWindow(plot, frame, "SideWindowB", frame * CFrame.new(-10.12, 7.0, 10.0), true)
end

local function addRoof(plot: Model, frame: CFrame, colour: Color3, variant: Variant)
	-- Exact eave/ridge endpoints, with overlap and a ridge cap sealing the join.
	local pitch = math.atan(7.5 / 10.7)
	local slopeLength = math.sqrt(10.7 ^ 2 + 7.5 ^ 2)
	for _, side in {-1, 1} do
		local roofFrame = frame * CFrame.new(side * 5.35, 14.25, 7) * CFrame.Angles(0, 0, -side * pitch)
		localPart(plot, "RoofSlope", Vector3.new(slopeLength + 0.3, 0.48, 18.4), roofFrame, ROOF, Enum.Material.Slate, nil, false)
		-- Courses descend across the slope (not along the ridge). Staggered small
		-- relief tiles give native shingle silhouettes without textured imports.
		for course = 0, 10 do
			local u = -slopeLength / 2 + 0.5 + course * (slopeLength - 1) / 10
			localPart(plot, "ShingleCourse", Vector3.new(0.13, 0.16, 18.35), roofFrame * CFrame.new(u, 0.3, 0), ROOF_EDGE, Enum.Material.Slate, nil, false)
			for tile = 0, 8 do
				local z = -8.1 + tile * 2.0 + (if course % 2 == 0 then 0 else 0.5)
				localPart(plot, "ShingleTile", Vector3.new(0.84, 0.07, 1.72), roofFrame * CFrame.new(u + 0.45, 0.29, z), if (course + tile) % 3 == 0 then ROOF_HIGHLIGHT else ROOF, Enum.Material.Slate, nil, false)
			end
		end
		for _, z in {-9.2, 9.2} do
			localPart(plot, "GableRake", Vector3.new(slopeLength + 0.5, 0.58, 0.45), roofFrame * CFrame.new(0, 0, z), ROOF_EDGE, Enum.Material.Slate, nil, false)
		end
	end
	localPart(plot, "RoofRidge", Vector3.new(0.9, 0.6, 18.8), frame * CFrame.new(0, 18.03, 7), ROOF_EDGE, Enum.Material.Slate, nil, false)
	for _, x in {-10.75, 10.75} do
		localPart(plot, "WhiteEaveFascia", Vector3.new(0.4, 0.52, 18.6), frame * CFrame.new(x, 10.45, 7), TRIM, Enum.Material.SmoothPlastic, nil, false)
	end
	if variant.dormer then
			local x = variant.accentSide * 3.15
			localPart(plot, "DormerFace", Vector3.new(4.35, 3.65, 0.35), frame * CFrame.new(x, 16.15, 2.55), colour, Enum.Material.SmoothPlastic, nil, false)
			localPart(plot, "DormerSide", Vector3.new(0.35, 3.65, 3.25), frame * CFrame.new(x - 2.05, 16.15, 3.5), shade(colour, -0.02), Enum.Material.SmoothPlastic, nil, false)
			localPart(plot, "DormerSide", Vector3.new(0.35, 3.65, 3.25), frame * CFrame.new(x + 2.05, 16.15, 3.5), shade(colour, -0.02), Enum.Material.SmoothPlastic, nil, false)
			addWindow(plot, frame, "DormerWindow", frame * CFrame.new(x, 16.2, 2.34), false)
			for side, angle in { [-1] = math.rad(24), [1] = math.rad(-24) } do
				localPart(plot, "DormerRoof", Vector3.new(2.75, 0.38, 3.85), frame * CFrame.new(x + side * 1.1, 18.18, 3.5) * CFrame.Angles(0, 0, angle), ROOF, Enum.Material.Slate, nil, false)
			end
		end
	end

	local function addDoorAndPorch(plot: Model, frame: CFrame, colour: Color3, variant: Variant)
		localPart(plot, "DoorHeader", Vector3.new(4.56, 0.36, 0.34), frame * CFrame.new(0, 6.75, -0.57), TRIM, Enum.Material.SmoothPlastic, nil, false)
		localPart(plot, "DoorTrimLeft", Vector3.new(0.32, 6.45, 0.34), frame * CFrame.new(-2.12, 3.45, -0.57), TRIM, Enum.Material.SmoothPlastic, nil, false)
	localPart(plot, "DoorTrimRight", Vector3.new(0.32, 6.45, 0.34), frame * CFrame.new(2.12, 3.45, -0.57), TRIM, Enum.Material.SmoothPlastic, nil, false)
	localPart(plot, "FrontDoor", Vector3.new(3.75, 6.2, 0.12), frame * CFrame.new(0, 3.35, -0.65), variant.doorColour, Enum.Material.WoodPlanks, nil, false)
	for y = 1.4, 5.2, 1.25 do
		localPart(plot, "DoorPlank", Vector3.new(3.4, 0.09, 0.05), frame * CFrame.new(0, y, -0.73), shade(variant.doorColour, -0.08), Enum.Material.Wood, nil, false)
	end
	localPart(plot, "DoorKnob", Vector3.new(0.22, 0.22, 0.22), frame * CFrame.new(1.15, 3.35, -0.82), Color3.fromRGB(216, 177, 89), Enum.Material.Metal, nil, false)

	local porchZ = -1.75
	local frontEdge = porchZ - variant.porchDepth * 0.5
	localPart(plot, "PorchFloor", Vector3.new(variant.porchWidth, 0.45, variant.porchDepth), frame * CFrame.new(0, 1.0, porchZ), variant.porchColour, Enum.Material.WoodPlanks, nil, true)
	localPart(plot, "PorchFront", Vector3.new(variant.porchWidth, 0.28, 0.32), frame * CFrame.new(0, 1.27, frontEdge), shade(variant.porchColour, -0.08), Enum.Material.Wood, nil, false)
	for _, x in {-variant.porchWidth * 0.5 + 0.5, variant.porchWidth * 0.5 - 0.5} do
		localPart(plot, "PorchPost", Vector3.new(0.52, 6.9, 0.52), frame * CFrame.new(x, 4.45, frontEdge + 0.35), TRIM, Enum.Material.SmoothPlastic, nil, false)
	end
	localPart(plot, "PorchBeam", Vector3.new(variant.porchWidth + 0.5, 0.42, 0.55), frame * CFrame.new(0, 7.78, frontEdge + 0.35), TRIM, Enum.Material.SmoothPlastic, nil, false)
	localPart(plot, "PorchCanopy", Vector3.new(variant.porchWidth + 0.8, 0.46, variant.porchDepth + 0.45), frame * CFrame.new(0, 8.0, porchZ), ROOF, Enum.Material.Slate, nil, false)
	localPart(plot, "PorchCanopyEdge", Vector3.new(variant.porchWidth + 0.8, 0.24, 0.34), frame * CFrame.new(0, 7.72, frontEdge - 0.12), ROOF_EDGE, Enum.Material.Slate, nil, false)

	localPart(plot, "StepUpper", Vector3.new(math.min(variant.porchWidth, 9.5), 0.34, 1.15), frame * CFrame.new(0, 0.66, -4.35), PATH, Enum.Material.Concrete, nil, true)
	localPart(plot, "StepLower", Vector3.new(math.min(variant.porchWidth + 1.2, 10.5), 0.32, 1.05), frame * CFrame.new(0, 0.32, -5.35), shade(PATH, -0.04), Enum.Material.Concrete, nil, true)
end

local function addFrontYard(plot: Model, frame: CFrame, id: number)
	for x = -15, 15, 5 do
		if math.abs(x) > 3 then
			localPart(plot, "FencePost", Vector3.new(0.55, 2.3, 0.55), frame * CFrame.new(x, 1.25, -15), FENCE, Enum.Material.Wood, nil, false)
		end
	end
	for _, x in {-10, 10} do
		localPart(plot, "FenceRail", Vector3.new(14, 0.32, 0.32), frame * CFrame.new(x, 1.55, -15), FENCE, Enum.Material.Wood, nil, false)
	end

	local flowerColour = if id % 2 == 0 then FLOWER_YELLOW else FLOWER_CORAL
	localPart(plot, "GardenBed", Vector3.new(5, 0.3, 3), frame * CFrame.new(-12, 0.68, -8), Color3.fromRGB(78, 63, 49), Enum.Material.Ground, nil, false)
	for index = -1, 1 do
		local x = -12 + index * 1.25
		P.ball(plot, "GardenFlower", 0.7, frame * CFrame.new(x, 1.25, -8), flowerColour, Enum.Material.SmoothPlastic, nil, false).CanQuery = false
	end
	localPart(plot, "GardenBed", Vector3.new(5, 0.3, 3), frame * CFrame.new(12, 0.68, -8), Color3.fromRGB(78, 63, 49), Enum.Material.Ground, nil, false)
	for index = -1, 1 do
		local x = 12 + index * 1.25
		P.ball(plot, "GardenFlower", 0.7, frame * CFrame.new(x, 1.25, -8), if index == 0 then FLOWER_CORAL else FLOWER_YELLOW, Enum.Material.SmoothPlastic, nil, false).CanQuery = false
	end

	local carX = if id % 2 == 0 then -11 else 11
	local carColour = if id % 2 == 0 then Color3.fromRGB(98, 142, 177) else Color3.fromRGB(178, 103, 94)
	local car = P.model(plot, "ParkedCar")
	localPart(car, "Body", Vector3.new(5.5, 1.1, 2.8), frame * CFrame.new(carX, 1.35, -12), carColour, Enum.Material.SmoothPlastic, nil, false)
	localPart(car, "Cabin", Vector3.new(2.8, 1.15, 2.3), frame * CFrame.new(carX, 2.25, -11.9), GLASS, Enum.Material.Glass, 0.22, false)
	for wheelX = -2, 2, 4 do
		P.cylinder(car, "Wheel", Vector3.new(0.55, 0.8, 0.8), frame * CFrame.new(carX + wheelX, 0.9, -13.35), CAR_DARK, Enum.Material.Rubber, nil, false).CanQuery = false
		P.cylinder(car, "Wheel", Vector3.new(0.55, 0.8, 0.8), frame * CFrame.new(carX + wheelX, 0.9, -10.65), CAR_DARK, Enum.Material.Rubber, nil, false).CanQuery = false
	end
end

function HouseDetail.build(plot: Model, frame: CFrame, id: number, colour: Color3, variantNumber: number)
	local variant = VARIANTS[variantNumber] or VARIANTS[1]
	addCollisionShell(plot, frame, colour)
	addSiding(plot, frame, colour)
	addWindows(plot, frame, variantNumber)
	addRoof(plot, frame, colour, variant)
	addDoorAndPorch(plot, frame, colour, variant)
	addFrontYard(plot, frame, id)

	local foundation = localPart(plot, "HouseFoundation", Vector3.new(21.2, 0.45, 15.4), frame * CFrame.new(0, 0.32, 7), FOUNDATION, Enum.Material.Concrete, nil, true)
	foundation.CanQuery = true
	localPart(plot, "FoundationTrim", Vector3.new(21.5, 0.28, 0.35), frame * CFrame.new(0, 0.62, -0.2), TRIM, Enum.Material.SmoothPlastic, nil, false)
end

return HouseDetail
