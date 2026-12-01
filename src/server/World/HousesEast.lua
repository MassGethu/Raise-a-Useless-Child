--!strict

-- East house set for the B1 neighbourhood packet.
--
-- This module deliberately consumes plot frames from ctx.layout rather than
-- embedding world positions.  It builds only Plot04, Plot05 and Plot06 and
-- expects PlotMarkers (or its equivalent) to have already created those
-- models under ctx.plots.

local HousesEast = {}

type BuildContext = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

type PlotSpec = {
	id: number,
	frame: CFrame,
	name: string,
	motif: string,
	colour: Color3,
}

type Palette = {
	base: Color3,
	light: Color3,
	dark: Color3,
	roof: Color3,
	trim: Color3,
	glass: Color3,
	ground: Color3,
	metal: Color3,
}

local TARGET_IDS = { 4, 5, 6 }
local FLOOR_Y = 0.65
local FRONT_Z = 6
local BACK_Z = 22
local WALL_BASE_Y = 0.8
local WALL_TOP_Y = 10
local WALL_HEIGHT = WALL_TOP_Y - WALL_BASE_Y
local HOUSE_WIDTH = 28
local HOUSE_DEPTH = 16

local TRIM = Color3.fromRGB(247, 239, 218)
local GLASS = Color3.fromRGB(151, 222, 244)
local GROUND = Color3.fromRGB(101, 165, 91)
local METAL = Color3.fromRGB(65, 72, 84)

local function getPlotSpec(layout: any, id: number): PlotSpec
	assert(layout ~= nil and layout.plots ~= nil, "HousesEast requires ctx.layout.plots")
	for _, candidate in ipairs(layout.plots) do
		if candidate.id == id then
			assert(typeof(candidate.frame) == "CFrame", string.format("layout plot %d has no CFrame", id))
			return candidate :: PlotSpec
		end
	end
	error(string.format("layout.plots is missing plot %d", id))
end

local function makePalette(colour: Color3): Palette
	return {
		base = colour,
		light = colour:Lerp(Color3.new(1, 1, 1), 0.42),
		dark = colour:Lerp(Color3.new(0, 0, 0), 0.38),
		roof = colour:Lerp(Color3.fromRGB(52, 61, 75), 0.58),
		trim = TRIM,
		glass = GLASS,
		ground = GROUND,
		metal = METAL,
	}
end

local function part(
	common: any,
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material?,
	transparency: number?,
	collide: boolean?
): Part
	return common.part(parent, name, size, frame, colour, material, transparency, collide)
end

local function wedge(
	common: any,
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material?
): WedgePart
	return common.wedge(parent, name, size, frame, colour, material)
end

local function at(plotFrame: CFrame, x: number, y: number, z: number): CFrame
	return plotFrame * CFrame.new(x, y, z)
end

local function addFloor(common: any, house: Model, frame: CFrame, palette: Palette)
	-- The floor top is 0.80, matching the frozen house contract.
	part(
		common,
		house,
		"UsableFloor",
		Vector3.new(HOUSE_WIDTH, 0.3, HOUSE_DEPTH),
		at(frame, 0, FLOOR_Y, 14),
		palette.light,
		Enum.Material.WoodPlanks
	)
end

local function addShell(common: any, house: Model, frame: CFrame, palette: Palette)
	-- Four walls are intentionally separate primitives.  The front wall is
	-- split around an 8-stud-wide, 8.2-stud-high open portal; there is no solid
	-- HouseBody behind it and no colliding door leaf in the opening.
	part(
		common,
		house,
		"WallFrontLeft",
		Vector3.new(10, WALL_HEIGHT, 0.6),
		at(frame, -9, (WALL_BASE_Y + WALL_TOP_Y) / 2, FRONT_Z),
		palette.base,
		Enum.Material.Brick
	)
	part(
		common,
		house,
		"WallFrontRight",
		Vector3.new(10, WALL_HEIGHT, 0.6),
		at(frame, 9, (WALL_BASE_Y + WALL_TOP_Y) / 2, FRONT_Z),
		palette.base,
		Enum.Material.Brick
	)
	part(
		common,
		house,
		"WallFrontHeader",
		Vector3.new(8, 1, 0.6),
		at(frame, 0, 9.5, FRONT_Z),
		palette.base,
		Enum.Material.Brick
	)
	part(
		common,
		house,
		"WallBack",
		Vector3.new(HOUSE_WIDTH, WALL_HEIGHT, 0.6),
		at(frame, 0, (WALL_BASE_Y + WALL_TOP_Y) / 2, BACK_Z),
		palette.base,
		Enum.Material.Brick
	)
	part(
		common,
		house,
		"WallLeft",
		Vector3.new(0.6, WALL_HEIGHT, HOUSE_DEPTH),
		at(frame, -13.7, (WALL_BASE_Y + WALL_TOP_Y) / 2, 14),
		palette.base,
		Enum.Material.Brick
	)
	part(
		common,
		house,
		"WallRight",
		Vector3.new(0.6, WALL_HEIGHT, HOUSE_DEPTH),
		at(frame, 13.7, (WALL_BASE_Y + WALL_TOP_Y) / 2, 14),
		palette.base,
		Enum.Material.Brick
	)

	-- Non-colliding portal trim makes the route legible without narrowing the
	-- 8-stud opening (the two posts sit outside the clear x=-4..4 span).
	part(common, house, "DoorPostLeft", Vector3.new(0.35, 8.8, 0.35), at(frame, -4.2, 5.2, 5.62), palette.trim, Enum.Material.SmoothPlastic, nil, false)
	part(common, house, "DoorPostRight", Vector3.new(0.35, 8.8, 0.35), at(frame, 4.2, 5.2, 5.62), palette.trim, Enum.Material.SmoothPlastic, nil, false)
	part(common, house, "DoorLintel", Vector3.new(8.75, 0.35, 0.35), at(frame, 0, 9.35, 5.62), palette.trim, Enum.Material.SmoothPlastic, nil, false)
	common.marker(house, "OpenPortal", Vector3.new(8, 8.2, 0.2), at(frame, 0, 4.9, 5.45))
	part(common, house, "SafeThreshold", Vector3.new(8, 0.3, 0.65), at(frame, 0, 0.65, 5.7), palette.trim, Enum.Material.SmoothPlastic)

	-- Window details are decorative and non-colliding; they do not close the
	-- front portal or create a solid front facade.
	for _, x in ipairs({ -9, 9 }) do
		part(common, house, string.format("WindowFront%02d", x), Vector3.new(4.2, 3.4, 0.22), at(frame, x, 5.2, 5.62), palette.glass, Enum.Material.Glass, 0.2, false)
		part(common, house, string.format("WindowSill%02d", x), Vector3.new(4.8, 0.35, 0.5), at(frame, x, 3.2, 5.35), palette.trim, Enum.Material.SmoothPlastic, nil, false)
	end
	for _, x in ipairs({ -8.5, 8.5 }) do
		part(common, house, string.format("WindowBack%02d", x), Vector3.new(4.2, 3.2, 0.22), at(frame, x, 5.3, 21.68), palette.glass, Enum.Material.Glass, 0.2, false)
	end
end

local function addPorch(common: any, house: Model, frame: CFrame, palette: Palette, awningColour: Color3)
	-- The porch reaches local z=1, the maximum permitted forward extension.
	-- Posts are outside the central x +/-4 approach, leaving the route open.
	part(common, house, "PorchDeck", Vector3.new(12, 0.3, 4), at(frame, 0, 0.65, 3), palette.light, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -5.2, 5.2 }) do
		part(common, house, string.format("PorchPost%02d", x), Vector3.new(0.45, 4.1, 0.45), at(frame, x, 2.8, 2.1), palette.trim, Enum.Material.Wood)
	end
	part(common, house, "PorchBeam", Vector3.new(12.2, 0.45, 0.45), at(frame, 0, 4.9, 2.1), palette.trim, Enum.Material.Wood)
	part(common, house, "PorchAwning", Vector3.new(13, 0.35, 3.4), at(frame, 0, 5.05, 2.8), awningColour, Enum.Material.SmoothPlastic, nil, false)
end

local function addWideLowGable(common: any, house: Model, frame: CFrame, palette: Palette)
	-- Broad, low roof with a long ridge; the roof eaves stay within z 3..23.
	local roofY = WALL_TOP_Y
	local halfDepth = 8.6
	local rise = 4.4
	wedge(common, house, "WideGableRoofFront", Vector3.new(30, rise, halfDepth), at(frame, 0, roofY + rise / 2, 14 - halfDepth / 2), palette.roof, Enum.Material.Slate)
	wedge(common, house, "WideGableRoofBack", Vector3.new(30, rise, halfDepth), at(frame, 0, roofY + rise / 2, 14 + halfDepth / 2) * CFrame.Angles(0, math.pi, 0), palette.roof, Enum.Material.Slate)
	part(common, house, "WideGableRidge", Vector3.new(30.5, 0.5, 0.7), at(frame, 0, roofY + rise + 0.15, 14), palette.dark, Enum.Material.Wood)
	part(common, house, "WideGableGableAccent", Vector3.new(18, 0.28, 0.3), at(frame, 0, roofY + 1.6, 5.58), palette.trim, Enum.Material.SmoothPlastic, nil, false)
	addPorch(common, house, frame, palette, palette.light)

	-- Back garden boxes give this silhouette a low, broad planted edge without
	-- occupying the front child yard.
	for _, x in ipairs({ -10, 10 }) do
		part(common, house, string.format("GardenBox%02d", x), Vector3.new(5, 0.8, 1.4), at(frame, x, 1.15, 23), palette.dark, Enum.Material.WoodPlanks)
		local plant = part(common, house, string.format("GardenPlant%02d", x), Vector3.new(3.6, 1.2, 0.8), at(frame, x, 2.05, 23), Color3.fromRGB(72, 156, 86), Enum.Material.Grass, nil, false)
		plant.Shape = Enum.PartType.Ball
	end
end

local function addSteepTallA(common: any, house: Model, frame: CFrame, palette: Palette)
	-- The steep pair produces a tall A-shaped profile while retaining the same
	-- 28x16 usable floor as the other east houses.
	local roofY = WALL_TOP_Y
	local halfDepth = 8.6
	local rise = 11
	wedge(common, house, "TallARoofFront", Vector3.new(30, rise, halfDepth), at(frame, 0, roofY + rise / 2, 14 - halfDepth / 2), palette.roof, Enum.Material.Slate)
	wedge(common, house, "TallARoofBack", Vector3.new(30, rise, halfDepth), at(frame, 0, roofY + rise / 2, 14 + halfDepth / 2) * CFrame.Angles(0, math.pi, 0), palette.roof, Enum.Material.Slate)
	part(common, house, "TallARidge", Vector3.new(30.5, 0.6, 0.8), at(frame, 0, roofY + rise + 0.2, 14), palette.dark, Enum.Material.Wood)

	-- A small front gable inset makes the A motif readable from the approach.
	wedge(common, house, "TallAGableAccent", Vector3.new(9, 4.2, 0.32), at(frame, 0, 11.1, 5.6), palette.light, Enum.Material.WoodPlanks)
	part(common, house, "TallAGableWindow", Vector3.new(3.4, 2.2, 0.2), at(frame, 0, 11.1, 5.38), palette.glass, Enum.Material.Glass, 0.15, false)
	addPorch(common, house, frame, palette, palette.dark)

	-- Tall-house chimney and a compact rear tree complete the vertical motif.
	part(common, house, "TallChimney", Vector3.new(2, 7, 2), at(frame, 9, 13, 18.5), palette.dark, Enum.Material.Brick)
	part(common, house, "TallChimneyCap", Vector3.new(2.7, 0.45, 2.7), at(frame, 9, 16.55, 18.5), palette.trim, Enum.Material.SmoothPlastic)
	part(common, house, "RearTreeTrunk", Vector3.new(1.2, 5, 1.2), at(frame, -12, 3.1, 20), Color3.fromRGB(105, 74, 50), Enum.Material.Wood)
	local canopy = part(common, house, "RearTreeCanopy", Vector3.new(6, 6, 6), at(frame, -12, 6.3, 20), Color3.fromRGB(67, 145, 76), Enum.Material.Grass, nil, false)
	canopy.Shape = Enum.PartType.Ball
end

local function addSteppedParapetTower(common: any, house: Model, frame: CFrame, palette: Palette)
	-- Flat deck plus two parapet steps and an open-shell narrow tower.  The
	-- tower is intentionally made from four walls rather than a solid block.
	local roofY = WALL_TOP_Y
	part(common, house, "ParapetRoofDeck", Vector3.new(29, 0.8, 17), at(frame, 0, roofY + 0.4, 14), palette.roof, Enum.Material.Concrete)
	part(common, house, "ParapetFrontStep", Vector3.new(29, 1.2, 0.8), at(frame, 0, roofY + 1.4, 5.3), palette.dark, Enum.Material.Brick)
	part(common, house, "ParapetBackStep", Vector3.new(29, 1.8, 0.8), at(frame, 0, roofY + 1.7, 22.5), palette.dark, Enum.Material.Brick)
	part(common, house, "ParapetLeftStep", Vector3.new(0.8, 1.2, 16), at(frame, -14.2, roofY + 1.4, 14), palette.dark, Enum.Material.Brick)
	part(common, house, "ParapetRightStep", Vector3.new(0.8, 1.2, 16), at(frame, 14.2, roofY + 1.4, 14), palette.dark, Enum.Material.Brick)

	local towerWidth = 8
	local towerDepth = 5
	local towerFront = 11.5
	local towerBack = towerFront + towerDepth
	local towerBase = roofY + 0.8
	local towerTop = roofY + 5.8
	local towerWallHeight = towerTop - towerBase
	part(common, house, "TowerFront", Vector3.new(towerWidth, towerWallHeight, 0.45), at(frame, 0, (towerBase + towerTop) / 2, towerFront), palette.light, Enum.Material.Brick)
	part(common, house, "TowerBack", Vector3.new(towerWidth, towerWallHeight, 0.45), at(frame, 0, (towerBase + towerTop) / 2, towerBack), palette.light, Enum.Material.Brick)
	part(common, house, "TowerLeft", Vector3.new(0.45, towerWallHeight, towerDepth), at(frame, -3.78, (towerBase + towerTop) / 2, (towerFront + towerBack) / 2), palette.light, Enum.Material.Brick)
	part(common, house, "TowerRight", Vector3.new(0.45, towerWallHeight, towerDepth), at(frame, 3.78, (towerBase + towerTop) / 2, (towerFront + towerBack) / 2), palette.light, Enum.Material.Brick)
	part(common, house, "TowerCap", Vector3.new(9.2, 0.7, 6.2), at(frame, 0, towerTop + 0.35, (towerFront + towerBack) / 2), palette.roof, Enum.Material.Slate)
	part(common, house, "TowerWindow", Vector3.new(3.4, 2.4, 0.2), at(frame, 0, roofY + 3.2, towerFront - 0.25), palette.glass, Enum.Material.Glass, 0.15, false)
	addPorch(common, house, frame, palette, palette.roof)

	-- Rear stair silhouette marks the stepped motif without blocking the yard
	-- route in front of the house.
	for index, width in ipairs({ 8, 6, 4 }) do
		part(common, house, string.format("RearStep%02d", index), Vector3.new(width, 0.35, 1.2), at(frame, 0, 0.75 + index * 0.35, 23 - index * 1.1), palette.light, Enum.Material.Concrete)
	end
end

local function buildHouse(ctx: BuildContext, plotSpec: PlotSpec, styleName: string, styleBuilder: (any, Model, CFrame, Palette) -> ()) : Model
	local plot = ctx.plots:FindFirstChild(string.format("Plot%02d", plotSpec.id))
	assert(plot ~= nil and plot:IsA("Model"), string.format("Missing existing plot model Plot%02d", plotSpec.id))
	local existing = plot:FindFirstChild("House")
	if existing ~= nil then
		if existing:IsA("Model") and existing:GetAttribute("HouseStyle") == styleName then
			return existing
		end
		existing:Destroy()
	end

	local common = ctx.common
	local house = common.model(plot, "House") :: Model
	house:SetAttribute("HouseStyle", styleName)
	house:SetAttribute("PlotId", plotSpec.id)
	house:SetAttribute("HouseSet", "East")

	local palette = makePalette(plotSpec.colour)
	addFloor(common, house, plotSpec.frame, palette)
	addShell(common, house, plotSpec.frame, palette)
	styleBuilder(common, house, plotSpec.frame, palette)
	return house
end

function HousesEast.build(ctx: BuildContext): { Model }
	local houses: { Model } = {}
	local styles = {
		[4] = { name = "East-Wide-Low-Gable", builder = addWideLowGable },
		[5] = { name = "East-Steep-Tall-A", builder = addSteepTallA },
		[6] = { name = "East-Stepped-Parapet-Tower", builder = addSteppedParapetTower },
	}

	for _, id in ipairs(TARGET_IDS) do
		local plotSpec = getPlotSpec(ctx.layout, id)
		local style = styles[id]
		assert(style ~= nil, string.format("No east style for plot %d", id))
		table.insert(houses, buildHouse(ctx, plotSpec, style.name, style.builder))
	end
	return houses
end

return HousesEast
