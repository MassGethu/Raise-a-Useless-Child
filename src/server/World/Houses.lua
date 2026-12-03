--!strict

local P = require(script.Parent.Primitives)

local Houses = {}

local HOUSE_COLOURS: { Color3 } = {
	Color3.fromRGB(255, 152, 137),
	Color3.fromRGB(255, 205, 112),
	Color3.fromRGB(133, 201, 255),
	Color3.fromRGB(190, 157, 241),
	Color3.fromRGB(117, 210, 164),
	Color3.fromRGB(255, 170, 207),
}
local TRIM = Color3.fromRGB(250, 248, 239)
local ROOF = Color3.fromRGB(54, 64, 82)
local GLASS = Color3.fromRGB(157, 224, 255)
local WOOD = Color3.fromRGB(132, 83, 53)
local GRASS = Color3.fromRGB(104, 181, 108)

local function localPart(plot: Model, name: string, size: Vector3, frame: CFrame, colour: Color3, material: Enum.Material, transparency: number?, canCollide: boolean?): Part
	return P.part(plot, name, size, frame, colour, material, transparency, canCollide)
end

local function addFence(plot: Model, frame: CFrame, z: number, gapCentre: number)
	for x = -15, 15, 5 do
		if math.abs(x - gapCentre) > 3 then
			local post = localPart(plot, "FencePost", Vector3.new(0.55, 2.3, 0.55), frame * CFrame.new(x, 1.25, z), TRIM, Enum.Material.Wood)
			post.CanCollide = true
		end
	end
	for _,x in {-10, 10} do
		localPart(plot, "FenceRail", Vector3.new(14, 0.35, 0.35), frame * CFrame.new(x, 1.55, z), TRIM, Enum.Material.Wood)
	end
end

local function addGarden(plot: Model, frame: CFrame, x: number, z: number, flowerColour: Color3)
	local bed = localPart(plot, "GardenBed", Vector3.new(5, 0.3, 3), frame * CFrame.new(x, 0.68, z), Color3.fromRGB(91, 70, 48), Enum.Material.Ground)
	bed.CanCollide = false
	for index = -1, 1 do
		P.ball(plot, "GardenFlower", 0.7, frame * CFrame.new(x + index * 1.25, 1.25, z), flowerColour, Enum.Material.Neon, nil, false)
	end
end

local function addCar(plot: Model, frame: CFrame, x: number, z: number, colour: Color3)
	local car = P.model(plot, "ParkedCar")
	P.part(car, "Body", Vector3.new(5.5, 1.1, 2.8), frame * CFrame.new(x, 1.35, z), colour, Enum.Material.SmoothPlastic)
	P.part(car, "Cabin", Vector3.new(2.8, 1.15, 2.3), frame * CFrame.new(x, 2.25, z + 0.1), GLASS, Enum.Material.Glass, 0.2, false)
	for wheelX = -2, 2, 4 do
		P.cylinder(car, "Wheel", Vector3.new(0.55, 0.8, 0.8), frame * CFrame.new(x + wheelX, 0.9, z - 1.35), Color3.fromRGB(31, 35, 44), Enum.Material.Rubber, nil, true)
		P.cylinder(car, "Wheel", Vector3.new(0.55, 0.8, 0.8), frame * CFrame.new(x + wheelX, 0.9, z + 1.35), Color3.fromRGB(31, 35, 44), Enum.Material.Rubber, nil, true)
	end
end

local function addWindows(plot: Model, frame: CFrame, variant: number)
	local windowY = if variant == 2 then 7.3 else 6.9
	for x = -5.2, 5.2, 10.4 do
		local window = localPart(plot, "FrontWindow", Vector3.new(3.4, 2.8, 0.24), frame * CFrame.new(x, windowY, 0.72), GLASS, Enum.Material.Glass, 0.18, false)
		P.part(plot, "WindowTrimTop", Vector3.new(3.9, 0.25, 0.35), frame * CFrame.new(x, windowY + 1.55, 0.63), TRIM, Enum.Material.SmoothPlastic, nil, false)
		P.part(plot, "WindowTrimSide", Vector3.new(0.25, 3.1, 0.35), frame * CFrame.new(x - 1.85, windowY, 0.63), TRIM, Enum.Material.SmoothPlastic, nil, false)
		P.part(plot, "WindowTrimSide", Vector3.new(0.25, 3.1, 0.35), frame * CFrame.new(x + 1.85, windowY, 0.63), TRIM, Enum.Material.SmoothPlastic, nil, false)
		window.CanQuery = false
	end
end

local function addRoof(plot: Model, frame: CFrame, variant: number)
	local roofOffset = if variant == 3 then 7.5 else 7
	P.part(plot, "GabledRoofLeft", Vector3.new(11.8, 0.6, 17), frame * CFrame.new(-5.2, 12.15, roofOffset) * CFrame.Angles(0, 0, math.rad(24)), ROOF, Enum.Material.Slate)
	P.part(plot, "GabledRoofRight", Vector3.new(11.8, 0.6, 17), frame * CFrame.new(5.2, 12.15, roofOffset) * CFrame.Angles(0, 0, math.rad(-24)), ROOF, Enum.Material.Slate)
	P.part(plot, "RoofRidge", Vector3.new(1.2, 0.8, 17), frame * CFrame.new(0, 14.35, roofOffset), Color3.fromRGB(39, 47, 62), Enum.Material.Slate)
	if variant == 2 then
		P.wedge(plot, "PorchRoof", Vector3.new(13, 1.1, 5), frame * CFrame.new(0, 8.4, -1.6), Color3.fromRGB(79, 90, 108), Enum.Material.Slate)
	elseif variant == 3 then
		P.part(plot, "Dormer", Vector3.new(5, 3, 3), frame * CFrame.new(0, 13.4, 7.3), HOUSE_COLOURS[3], Enum.Material.SmoothPlastic)
		P.wedge(plot, "DormerRoof", Vector3.new(6, 1.2, 4), frame * CFrame.new(0, 15.3, 7.3), ROOF, Enum.Material.Slate)
	end
end

function Houses.buildPlot(plotsFolder: Folder, id: number, centre: Vector3): Model
	local plot = P.model(plotsFolder, string.format("Plot%02d", id))
	plot:SetAttribute("PlotId", id)
	local horizontalCentre = Vector3.new(centre.X, 0, centre.Z)
	local frame = CFrame.new(horizontalCentre) * CFrame.Angles(0, if id <= 4 then math.pi else 0, 0)
	local colour = HOUSE_COLOURS[id]
	local variant = ((id - 1) % 3) + 1

	P.part(plot, "Lot", Vector3.new(38, 1, 34), CFrame.new(centre.X, 0, centre.Z), GRASS, Enum.Material.Grass)
	-- Four wall pieces leave a genuine 4.5-stud opening for an R15 avatar.
	localPart(plot, "BackWall", Vector3.new(20, 10, 0.8), frame * CFrame.new(0, 5.5, 14), colour, Enum.Material.SmoothPlastic)
	localPart(plot, "LeftWall", Vector3.new(0.8, 10, 14), frame * CFrame.new(-9.6, 5.5, 7), colour, Enum.Material.SmoothPlastic)
	localPart(plot, "RightWall", Vector3.new(0.8, 10, 14), frame * CFrame.new(9.6, 5.5, 7), colour, Enum.Material.SmoothPlastic)
	localPart(plot, "FrontWallLeft", Vector3.new(7.6, 10, 0.8), frame * CFrame.new(-5.8, 5.5, 0), colour, Enum.Material.SmoothPlastic)
	localPart(plot, "FrontWallRight", Vector3.new(7.6, 10, 0.8), frame * CFrame.new(5.8, 5.5, 0), colour, Enum.Material.SmoothPlastic)
	localPart(plot, "DoorLintel", Vector3.new(4.4, 1.2, 0.8), frame * CFrame.new(0, 9.9, 0), colour, Enum.Material.SmoothPlastic)
	localPart(plot, "DoorFrameLeft", Vector3.new(0.35, 6.2, 0.95), frame * CFrame.new(-2.1, 3.5, -0.1), TRIM, Enum.Material.SmoothPlastic)
	localPart(plot, "DoorFrameRight", Vector3.new(0.35, 6.2, 0.95), frame * CFrame.new(2.1, 3.5, -0.1), TRIM, Enum.Material.SmoothPlastic)
	localPart(plot, "FrontDoor", Vector3.new(3.7, 6.1, 0.12), frame * CFrame.new(0, 3.4, -0.48), WOOD, Enum.Material.WoodPlanks, 0.12, false)
	addWindows(plot, frame, variant)
	addRoof(plot, frame, variant)

	P.part(plot, "Porch", Vector3.new(11, 0.5, 4.8), frame * CFrame.new(0, 1.05, -1.6), Color3.fromRGB(231, 210, 174), Enum.Material.WoodPlanks)
	P.part(plot, "StepHigh", Vector3.new(7, 0.45, 1.2), frame * CFrame.new(0, 0.65, -4.3), Color3.fromRGB(213, 193, 161), Enum.Material.Concrete)
	P.wedge(plot, "PorchRamp", Vector3.new(6, 0.75, 4), frame * CFrame.new(-5.1, 0.4, -2.2) * CFrame.Angles(0, 0, math.rad(180)), Color3.fromRGB(213, 193, 161), Enum.Material.Concrete)
	addFence(plot, frame, -15, 0)
	addGarden(plot, frame, -12, -8, Color3.fromRGB(250, 104, 145))
	addGarden(plot, frame, 12, -8, Color3.fromRGB(255, 214, 79))
	addCar(plot, frame, if id % 2 == 0 then -11 else 11, -12, if id % 2 == 0 then Color3.fromRGB(89, 160, 255) else Color3.fromRGB(255, 110, 102))

	local sign = P.part(plot, "PlotSign", Vector3.new(9, 2.5, 0.6), frame * CFrame.new(0, 16, 8), colour, Enum.Material.SmoothPlastic)
	P.label(sign, string.format("HOME %02d\nAVAILABLE", id), Color3.fromRGB(255, 255, 255), 190, 50)
	P.part(plot, "PlotAccent", Vector3.new(13, 0.3, 0.7), frame * CFrame.new(0, 1.35, -16.2), colour, Enum.Material.Neon, nil, false)
	-- Markers are floor-near and bounds are deliberately world-axis aligned for NPC X/Z clamps.
	-- WorldService pivots complete character models directly to these markers;
	-- retain the baseline's root-height convention for R15/NPC floor clearance.
	P.marker(plot, "PlayerSpawn", Vector3.new(2, 1, 2), frame * CFrame.new(-4, 3.8, -8))
	P.marker(plot, "ChildSpawn", Vector3.new(2, 1, 2), frame * CFrame.new(4, 3, -8))
	P.marker(plot, "Bounds", Vector3.new(16, 12, 10), CFrame.new((frame * CFrame.new(0, 6, -8)).Position))
	return plot
end

return Houses
