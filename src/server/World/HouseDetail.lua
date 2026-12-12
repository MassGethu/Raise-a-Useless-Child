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
	-- Keep the entry and center aisle clear of furniture collision.
	-- It stays identical for every paint/porch variant so all gameplay spaces match.
	localPart(plot, "CollisionBackWall", Vector3.new(20, 10, 0.8), frame * CFrame.new(0, 5.5, 14), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionLeftWall", Vector3.new(0.8, 10, 14), frame * CFrame.new(-9.6, 5.5, 7), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionRightWall", Vector3.new(0.8, 10, 14), frame * CFrame.new(9.6, 5.5, 7), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionFrontWallLeft", Vector3.new(7.6, 10, 0.8), frame * CFrame.new(-5.8, 5.5, 0), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "CollisionFrontWallRight", Vector3.new(7.6, 10, 0.8), frame * CFrame.new(5.8, 5.5, 0), colour, Enum.Material.Wood, nil, true)
	localPart(plot, "FrontHeaderBacking", Vector3.new(4.4, 3.7, 0.8), frame * CFrame.new(0, 8.65, 0), colour, Enum.Material.Wood, nil, false)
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
			-- The dormer faces out across the roof slope, not into the main gable.
			-- Its back intersects the roof while the small front window stays above it.
			local d = frame * CFrame.new(8.8, 13.9, 7) * CFrame.Angles(0, -math.pi / 2, 0)
			localPart(plot, "DormerFace", Vector3.new(3.8, 4.8, 0.3), d, colour, Enum.Material.Wood, nil, false)
			for _, x in {-1.9, 1.9} do
				localPart(plot, "DormerSide", Vector3.new(0.25, 4.8, 4.3), d * CFrame.new(x, 0, 2), shade(colour, -0.02), Enum.Material.Wood, nil, false)
			end
			localPart(plot, "DormerBack", Vector3.new(3.8, 4.8, 0.25), d * CFrame.new(0, 0, 4.1), colour, Enum.Material.Wood, nil, false)
			localPart(plot, "DormerWindowRecess", Vector3.new(2.9, 2.9, 0.18), d * CFrame.new(0, 0.6, -0.2), GLASS_RECESS, Enum.Material.SmoothPlastic, nil, false)
			localPart(plot, "DormerWindowGlass", Vector3.new(2.65, 2.65, 0.08), d * CFrame.new(0, 0.6, -0.32), GLASS, Enum.Material.Glass, 0.18, false)
			for _, x in {-1.5, 1.5} do
				localPart(plot, "DormerWindowTrim", Vector3.new(0.18, 3.15, 0.2), d * CFrame.new(x, 0.6, -0.4), TRIM, Enum.Material.SmoothPlastic, nil, false)
			end
			for _, y in {-0.9, 2.1} do
				localPart(plot, "DormerWindowTrim", Vector3.new(3.15, 0.18, 0.2), d * CFrame.new(0, y, -0.4), TRIM, Enum.Material.SmoothPlastic, nil, false)
			end
			localPart(plot, "DormerMullion", Vector3.new(0.13, 2.9, 0.12), d * CFrame.new(0, 0.6, -0.45), TRIM, Enum.Material.SmoothPlastic, nil, false)
			localPart(plot, "DormerTransom", Vector3.new(2.9, 0.13, 0.12), d * CFrame.new(0, 0.6, -0.45), TRIM, Enum.Material.SmoothPlastic, nil, false)
			local half, rise = 2.1, 1.25
			local length, pitch = math.sqrt(half ^ 2 + rise ^ 2), math.atan(rise / half)
			for _, side in {-1, 1} do
				local r = d * CFrame.new(side * half / 2, 2.4 + rise / 2, 2) * CFrame.Angles(0, 0, -side * pitch)
				localPart(plot, "DormerRoof", Vector3.new(length + 0.18, 0.3, 4.8), r, ROOF, Enum.Material.Slate, nil, false)
				localPart(plot, "DormerRake", Vector3.new(length + 0.2, 0.24, 0.25), r * CFrame.new(0, 0, -2.4), TRIM, Enum.Material.SmoothPlastic, nil, false)
				for _, z in {-0.2, 4.2} do
					P.wedge(plot, "DormerGableBacking", Vector3.new(0.2, rise, half), d * CFrame.new(side * half / 2, 2.4 + rise / 2, z) * CFrame.Angles(0, -side * math.pi / 2, 0), colour, Enum.Material.Wood, nil, false)
				end
			end
			localPart(plot, "DormerRidge", Vector3.new(0.45, 0.32, 4.9), d * CFrame.new(0, 3.65, 2), ROOF_EDGE, Enum.Material.Slate, nil, false)
		end
end

local function addDoorAndPorch(plot: Model, frame: CFrame, colour: Color3, variant: Variant)
	localPart(plot, "DoorHeader", Vector3.new(4.56, 0.36, 0.34), frame * CFrame.new(0, 6.75, -0.57), TRIM, Enum.Material.SmoothPlastic, nil, false)
	localPart(plot, "DoorTrimLeft", Vector3.new(0.32, 6.45, 0.34), frame * CFrame.new(-2.12, 3.45, -0.57), TRIM, Enum.Material.SmoothPlastic, nil, false)
	localPart(plot, "DoorTrimRight", Vector3.new(0.32, 6.45, 0.34), frame * CFrame.new(2.12, 3.45, -0.57), TRIM, Enum.Material.SmoothPlastic, nil, false)
	local door = frame * CFrame.new(-1.9, 0, .46) * CFrame.Angles(0, -math.pi/2, 0) * CFrame.new(1.875, 0, 0)
	localPart(plot, "FrontDoor", Vector3.new(3.75, 6.2, 0.12), door * CFrame.new(0, 3.66, 0), variant.doorColour, Enum.Material.WoodPlanks, nil, false)
	for y = 1.4, 5.2, 1.25 do
		localPart(plot, "DoorPlank", Vector3.new(3.4, 0.09, 0.05), door * CFrame.new(0, y, -.08), shade(variant.doorColour, -0.08), Enum.Material.Wood, nil, false)
	end
	localPart(plot, "DoorKnob", Vector3.new(0.22, 0.22, 0.22), door * CFrame.new(1.15, 3.35, -.17), Color3.fromRGB(216, 177, 89), Enum.Material.Metal, nil, false)

	local porchZ = -1.75
	local frontEdge = porchZ - variant.porchDepth * 0.5
	localPart(plot, "PorchFloor", Vector3.new(variant.porchWidth, 0.45, variant.porchDepth), frame * CFrame.new(0, 1.0, porchZ), variant.porchColour, Enum.Material.WoodPlanks, nil, true)
	localPart(plot, "PorchFront", Vector3.new(variant.porchWidth, 0.28, 0.32), frame * CFrame.new(0, 1.27, frontEdge), shade(variant.porchColour, -0.08), Enum.Material.Wood, nil, false)
	for _, x in {-variant.porchWidth * 0.5 + 0.5, variant.porchWidth * 0.5 - 0.5} do
		localPart(plot, "PorchPost", Vector3.new(0.52, 6.9, 0.52), frame * CFrame.new(x, 4.45, frontEdge + 0.35), TRIM, Enum.Material.SmoothPlastic, nil, false)
	end
	localPart(plot, "PorchBeam", Vector3.new(variant.porchWidth + 0.5, 0.42, 0.55), frame * CFrame.new(0, 7.78, frontEdge + 0.35), TRIM, Enum.Material.SmoothPlastic, nil, false)
	local halfWidth = (variant.porchWidth + 0.8) / 2
	local rise = if variant.dormer then 2.4 else 3.0
	local slope = math.sqrt(halfWidth ^ 2 + rise ^ 2)
	local pitch = math.atan(rise / halfWidth)
	for _, side in {-1, 1} do
		local roofFrame = frame * CFrame.new(side * halfWidth / 2, 8 + rise / 2, porchZ) * CFrame.Angles(0, 0, -side * pitch)
		localPart(plot, "PorchGableRoof", Vector3.new(slope + 0.15, 0.36, variant.porchDepth + 0.6), roofFrame, ROOF, Enum.Material.Slate, nil, false)
		localPart(plot, "PorchRakeTrim", Vector3.new(slope + 0.2, 0.28, 0.34), roofFrame * CFrame.new(0, -0.05, -variant.porchDepth / 2 - 0.3), TRIM, Enum.Material.SmoothPlastic, nil, false)
		P.wedge(plot, "PorchGableBacking", Vector3.new(0.18, rise, halfWidth), frame * CFrame.new(side * halfWidth / 2, 8 + rise / 2, frontEdge - 0.1) * CFrame.Angles(0, -side * math.pi / 2, 0), variant.gableColour, Enum.Material.Wood, nil, false)
	end
	localPart(plot, "PorchRidge", Vector3.new(0.5, 0.4, variant.porchDepth + 0.8), frame * CFrame.new(0, 8 + rise, porchZ), ROOF_EDGE, Enum.Material.Slate, nil, false)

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

local function addStarterRoom(house: Model, frame: CFrame, colour: Color3)
	local room = P.model(house, "StarterRoom")
	local wood = Color3.fromRGB(154, 104, 77)
	local function furnishing(name: string, size: Vector3, at: Vector3, paint: Color3, material: Enum.Material, solid: boolean?)
		localPart(room, name, size, frame*CFrame.new(at), paint, material, nil, solid == true)
	end
	local v = Vector3.new
	furnishing("Floor", v(18.4,.1,13.2), v(0,.57,7), PATH, Enum.Material.WoodPlanks)
	furnishing("Rug", v(6,.07,8), v(0,.66,7.5), GLASS, Enum.Material.Fabric)
	for _,z in {4,11} do
		furnishing("Stripe", v(6,.04,.2), v(0,.705,z), TRIM, Enum.Material.Fabric)
	end
	furnishing("Bed", v(4.6,1.2,7.8), v(-6.6,1.2,9), wood, Enum.Material.Wood, true)
	furnishing("Headboard", v(4.6,3.5,.4), v(-6.6,2.35,13), wood, Enum.Material.Wood)
	furnishing("Mattress", v(4.5,.5,7.6), v(-6.6,2.05,9), TRIM, Enum.Material.Fabric, true)
	furnishing("Quilt", v(4.6,.25,5.4), v(-6.6,2.43,7.88), shade(colour,-.15), Enum.Material.Fabric)
	furnishing("Pillow", v(3,.45,1.45), v(-6.6,2.53,11.7), TRIM, Enum.Material.Fabric)
	furnishing("Desk", v(5.6,.35,3), v(5.9,3.5,11.9), wood, Enum.Material.Wood, true)
	for _,x in {3.55,8.25} do
		furnishing("DeskLeg", v(.4,2.8,2.7), v(x,1.97,11.9), TRIM, Enum.Material.Wood)
	end
	for i,paint in {GLASS,FLOWER_CORAL,FLOWER_YELLOW} do
		furnishing("Book", v(1.9,.28,1.5), v(7.3,3.54+i*.28,12), paint, Enum.Material.Fabric)
	end
	furnishing("Stool", v(2,1.6,2), v(5.9,1.4,8.9), wood, Enum.Material.Wood, true)
	furnishing("Cushion", v(2.1,.32,2.1), v(5.9,2.36,8.9), GLASS, Enum.Material.Fabric)
	furnishing("Pinboard", v(5.9,3.1,.25), v(5.9,6.2,13.41), wood, Enum.Material.Wood)
	for i=1,3 do
		furnishing("Note", v(1.3,1.7,.06), v(2.5+i*1.7,6+i%2*.4,13.25), if i==2 then FLOWER_YELLOW else TRIM, Enum.Material.SmoothPlastic)
	end
end

function HouseDetail.build(plot: Model, frame: CFrame, id: number, colour: Color3, variantNumber: number)
	local variant = VARIANTS[variantNumber] or VARIANTS[1]
	local house = P.model(plot, "HouseGeometry")
	house:SetAttribute("HouseLevel", 1)
	house.WorldPivot = frame
	addCollisionShell(house, frame, colour)
	addSiding(house, frame, colour)
	addWindows(house, frame, variantNumber)
	addRoof(house, frame, colour, variant)
	addDoorAndPorch(house, frame, colour, variant)
	addStarterRoom(house, frame, colour)
	addFrontYard(plot, frame, id)

	local foundation = localPart(house, "HouseFoundation", Vector3.new(21.2, 0.45, 15.4), frame * CFrame.new(0, 0.32, 7), FOUNDATION, Enum.Material.Concrete, nil, true)
	foundation.CanQuery = true
	localPart(house, "FoundationTrim", Vector3.new(21.5, 0.28, 0.35), frame * CFrame.new(0, 0.62, -0.2), TRIM, Enum.Material.SmoothPlastic, nil, false)
end

return HouseDetail
