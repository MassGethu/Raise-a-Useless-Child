--!strict

-- Central park geometry for the B1 neighbourhood packet.
-- This module deliberately uses Roblox-native primitives only. It has no
-- require-time side effects; Integration calls build(ctx) synchronously.

local Park = {}

local LAWN_GREEN = Color3.fromRGB(92, 176, 93)
local LAWN_EDGE = Color3.fromRGB(63, 139, 73)
local PATH_CREAM = Color3.fromRGB(239, 226, 183)
local PATH_EDGE = Color3.fromRGB(214, 192, 143)
local METAL_BLUE = Color3.fromRGB(71, 126, 194)
local METAL_YELLOW = Color3.fromRGB(250, 195, 61)
local METAL_RED = Color3.fromRGB(226, 91, 83)
local WOOD = Color3.fromRGB(125, 82, 52)
local WOOD_LIGHT = Color3.fromRGB(214, 157, 93)
local BENCH_BLUE = Color3.fromRGB(60, 114, 163)
local FLOWER_PINK = Color3.fromRGB(245, 111, 164)
local FLOWER_GOLD = Color3.fromRGB(255, 218, 78)
local SIGN_NAVY = Color3.fromRGB(37, 66, 111)
local WHITE = Color3.fromRGB(255, 255, 255)

type Border = {
	name: string,
	x: number,
	z: number,
	size: Vector3,
}

type CrossPoint = {
	name: string,
	x: number,
	z: number,
}

local function at(frame: CFrame, x: number, y: number, z: number, rotation: CFrame?): CFrame
	return frame * CFrame.new(x, y, z) * (rotation or CFrame.new())
end

local function makePart(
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

local function makeWedge(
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

local function decorative(part: BasePart)
	-- Decorative ropes, rails, labels and pennants are visible but never act as
	-- hidden blockers or touch/query volumes.
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
end

local function makeCylinder(
	common: any,
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	collide: boolean?
): Part
	-- Roblox cylinders use their local X axis as the cylinder axis. Rotate that
	-- axis onto world/local Y so height is vertical and Y/Z are the diameter.
	local cylinder = makePart(common, parent, name, size, frame * CFrame.Angles(0, 0, math.rad(90)), colour, material, nil, collide)
	cylinder.Shape = Enum.PartType.Cylinder
	return cylinder
end

local function makeSwingSet(common: any, parent: Instance, frame: CFrame)
	local swingSet = common.model(parent, "SwingSet")
	swingSet:SetAttribute("EquipmentType", "primitive_swings")
	swingSet:SetAttribute("DecorativeRopesNonColliding", true)

	-- North-west quadrant: the complete footprint remains outside local
	-- x/z +/-4, while the seats and frame remain readable from the cross paths.
	local x = -15
	local z = -15
	makePart(common, swingSet, "PostLeft", Vector3.new(0.7, 7, 0.7), at(frame, x - 5, 4.1, z), METAL_BLUE, Enum.Material.Metal)
	makePart(common, swingSet, "PostRight", Vector3.new(0.7, 7, 0.7), at(frame, x + 5, 4.1, z), METAL_BLUE, Enum.Material.Metal)
	makePart(common, swingSet, "TopBeam", Vector3.new(11, 0.8, 0.8), at(frame, x, 7.4, z), METAL_YELLOW, Enum.Material.Metal)
	makePart(common, swingSet, "BaseFootLeft", Vector3.new(1.4, 0.3, 1.4), at(frame, x - 5, 0.8, z), METAL_BLUE, Enum.Material.Metal)
	makePart(common, swingSet, "BaseFootRight", Vector3.new(1.4, 0.3, 1.4), at(frame, x + 5, 0.8, z), METAL_BLUE, Enum.Material.Metal)

	for index, seatX in ipairs({ x - 2.4, x + 2.4 }) do
		local seatName = string.format("Seat%02d", index)
		local ropeName = string.format("Rope%02d", index)
		local seat = makePart(common, swingSet, seatName, Vector3.new(2.6, 0.35, 1), at(frame, seatX, 1.7, z), METAL_RED, Enum.Material.SmoothPlastic)
		seat:SetAttribute("PhysicalSeat", true)
		for side, offset in ipairs({ -0.9, 0.9 }) do
			local rope = makePart(
				common,
				swingSet,
				string.format("%s_%02d", ropeName, side),
				Vector3.new(0.12, 5.6, 0.12),
				at(frame, seatX + offset, 4.45, z),
				WOOD,
				Enum.Material.Wood
			)
			decorative(rope)
		end
	end
end

local function makeSlide(common: any, parent: Instance, frame: CFrame)
	local slide = common.model(parent, "Slide")
	slide:SetAttribute("EquipmentType", "primitive_slide")
	slide:SetAttribute("Access", "four_step_stair")

	-- North-east quadrant. The top platform is deliberately approached from
	-- the south by visible steps; the slide bed descends toward local -Z.
	local x = 15
	local highZ = -16
	local lowZ = -7
	makePart(common, slide, "Platform", Vector3.new(5.5, 0.7, 4), at(frame, x, 4.05, highZ), METAL_BLUE, Enum.Material.Metal)
	makePart(common, slide, "PlatformPostLeft", Vector3.new(0.5, 3.8, 0.5), at(frame, x - 2.1, 2.2, highZ), METAL_BLUE, Enum.Material.Metal)
	makePart(common, slide, "PlatformPostRight", Vector3.new(0.5, 3.8, 0.5), at(frame, x + 2.1, 2.2, highZ), METAL_BLUE, Enum.Material.Metal)

	local slope = math.rad(22)
	local bed = makePart(
		common,
		slide,
		"SlideBed",
		Vector3.new(4, 0.3, 10.2),
		at(frame, x, 2.25, (highZ + lowZ) / 2, CFrame.Angles(slope, 0, 0)),
		METAL_RED,
		Enum.Material.SmoothPlastic
	)
	bed:SetAttribute("PhysicalSlide", true)
	local railLeft = makePart(
		common,
		slide,
		"SlideRailLeft",
		Vector3.new(0.25, 0.45, 10.2),
		at(frame, x - 2.05, 2.75, (highZ + lowZ) / 2, CFrame.Angles(slope, 0, 0)),
		METAL_YELLOW,
		Enum.Material.Metal
	)
	local railRight = makePart(
		common,
		slide,
		"SlideRailRight",
		Vector3.new(0.25, 0.45, 10.2),
		at(frame, x + 2.05, 2.75, (highZ + lowZ) / 2, CFrame.Angles(slope, 0, 0)),
		METAL_YELLOW,
		Enum.Material.Metal
	)
	decorative(railLeft)
	decorative(railRight)

	-- Four chunky steps are physical, visible and fully contained in the
	-- same quadrant. They are not invisible path blockers.
	for index = 1, 4 do
		local stepZ = -21 + (index - 1) * 1.25
		local stepHeight = 0.65 + (index - 1) * 0.7
		local step = makePart(
			common,
			slide,
			string.format("Step%02d", index),
			Vector3.new(4.4, stepHeight, 1.05),
			at(frame, x, 0.5 + stepHeight / 2, stepZ),
			METAL_BLUE,
			Enum.Material.Metal
		)
		step:SetAttribute("PhysicalStep", true)
	end

	local sign = makePart(common, slide, "SlideSign", Vector3.new(5, 1.8, 0.35), at(frame, x, 6.35, highZ - 1.1), METAL_YELLOW, Enum.Material.SmoothPlastic, nil, false)
	decorative(sign)
	common.label(sign, "SLIDE", WHITE, 80)
end

local function makeBench(common: any, parent: Instance, frame: CFrame, name: string, x: number, z: number, yaw: number)
	local bench = common.model(parent, name)
	bench:SetAttribute("Furniture", "decorative_bench")
	local rotation = CFrame.Angles(0, math.rad(yaw), 0)
	makePart(common, bench, "Seat", Vector3.new(7, 0.55, 1.5), at(frame, x, 1.45, z, rotation), BENCH_BLUE, Enum.Material.WoodPlanks)
	local back = makePart(common, bench, "Back", Vector3.new(7, 2.1, 0.45), at(frame, x, 2.65, z + 0.55, rotation), WOOD_LIGHT, Enum.Material.WoodPlanks)
	back:SetAttribute("DecorativeBack", true)
	for index, legX in ipairs({ -2.5, 2.5 }) do
		makePart(common, bench, string.format("Leg%02d", index), Vector3.new(0.55, 1.2, 1), at(frame, x + legX, 0.85, z, rotation), WOOD, Enum.Material.Wood)
	end
end

local function makeGatheringSpace(common: any, parent: Instance, frame: CFrame)
	local gathering = common.model(parent, "GatheringSpace")
	gathering:SetAttribute("Purpose", "public_gathering")

	-- South-east quadrant gathering pad; its nearest edge stays beyond local
	-- x=4 and z=4 so the full cross remains open.
	makeCylinder(common, gathering, "GatheringPad", Vector3.new(0.18, 15, 15), at(frame, 14.5, 0.72, 14.5), PATH_CREAM, Enum.Material.Concrete, false)
	local tableTop = makeCylinder(common, gathering, "RoundTable", Vector3.new(0.35, 4.5, 4.5), at(frame, 14.5, 2.15, 14.5), WOOD_LIGHT, Enum.Material.WoodPlanks)
	tableTop:SetAttribute("PhysicalFurniture", true)
	makeCylinder(common, gathering, "TablePedestal", Vector3.new(2.3, 1.2, 1.2), at(frame, 14.5, 1.05, 14.5), WOOD, Enum.Material.Wood)

	makeBench(common, gathering, frame, "BenchSouth", 14.5, 21.2, 0)
	makeBench(common, gathering, frame, "BenchEast", 21.2, 14.5, 90)
end

local function makeLandmark(common: any, parent: Instance, frame: CFrame)
	local landmark = common.model(parent, "Landmark")
	landmark:SetAttribute("LandmarkType", "friendship_arch")
	landmark:SetAttribute("RecognizableFromCross", true)

	-- A colourful friendship arch anchors the south-east gathering space. The
	-- posts and crown are physical; the ribbon and pennants are decorative.
	local x = 14.5
	local z = 14.5
	makePart(common, landmark, "ArchPostLeft", Vector3.new(0.9, 7, 0.9), at(frame, x - 4.2, 4.1, z), METAL_BLUE, Enum.Material.Metal)
	makePart(common, landmark, "ArchPostRight", Vector3.new(0.9, 7, 0.9), at(frame, x + 4.2, 4.1, z), METAL_BLUE, Enum.Material.Metal)
	makePart(common, landmark, "ArchTop", Vector3.new(9.3, 0.9, 0.9), at(frame, x, 7.5, z), METAL_YELLOW, Enum.Material.Metal)
	local crown = makeCylinder(common, landmark, "LandmarkCrown", Vector3.new(0.8, 2.4, 2.4), at(frame, x, 9.2, z), FLOWER_GOLD, Enum.Material.Neon, false)
	crown:SetAttribute("Decorative", true)
	local ribbon = makePart(common, landmark, "DecorativeRibbon", Vector3.new(7.6, 0.22, 0.22), at(frame, x, 8.45, z, CFrame.Angles(0, 0, math.rad(7))), FLOWER_PINK, Enum.Material.Neon, nil, false)
	decorative(ribbon)

	for index, offset in ipairs({ -3.2, -1.6, 0, 1.6, 3.2 }) do
		local pennant = makeWedge(
			common,
			landmark,
			string.format("Pennant%02d", index),
			Vector3.new(1.1, 1.1, 0.12),
			at(frame, x + offset, 7.65, z - 0.1, CFrame.Angles(0, math.rad(90), 0)),
			if index % 2 == 0 then FLOWER_GOLD else FLOWER_PINK,
			Enum.Material.Fabric
		)
		decorative(pennant)
	end

	local sign = makePart(common, landmark, "ParkSign", Vector3.new(9, 2.2, 0.45), at(frame, x, 4.9, z - 0.65), SIGN_NAVY, Enum.Material.SmoothPlastic, nil, false)
	decorative(sign)
	common.label(sign, "CENTRAL PARK", WHITE, 150)
end

local function makeLawn(common: any, parent: Instance, frame: CFrame)
	-- The lawn exactly covers the contract's 56 x 56 park footprint. The thin
	-- border remains inside that footprint, with the surrounding ground below.
	makePart(common, parent, "Lawn", Vector3.new(56, 0.4, 56), at(frame, 0, 0.3, 0), LAWN_GREEN, Enum.Material.Grass)
	local borders: { Border } = {
		{ name = "NorthBorder", x = 0, z = -27.5, size = Vector3.new(55, 0.18, 1) },
		{ name = "SouthBorder", x = 0, z = 27.5, size = Vector3.new(55, 0.18, 1) },
		{ name = "WestBorder", x = -27.5, z = 0, size = Vector3.new(1, 0.18, 55) },
		{ name = "EastBorder", x = 27.5, z = 0, size = Vector3.new(1, 0.18, 55) },
	}
	for _, border in ipairs(borders) do
		makePart(common, parent, border.name, border.size, at(frame, border.x, 0.58, border.z), LAWN_EDGE, Enum.Material.Grass)
	end
end

local function makeCentralCross(common: any, parent: Instance, frame: CFrame)
	-- These two visible paths reserve the entire eight-stud central cross. No
	-- equipment, rail, rope, tree or hidden marker is placed in either strip.
	local eastWest = makePart(common, parent, "CentralCrossEastWest", Vector3.new(56, 0.14, 8), at(frame, 0, 0.62, 0), PATH_CREAM, Enum.Material.Concrete, nil, false)
	local northSouth = makePart(common, parent, "CentralCrossNorthSouth", Vector3.new(8, 0.16, 56), at(frame, 0, 0.64, 0), PATH_CREAM, Enum.Material.Concrete, nil, false)
	eastWest:SetAttribute("ClearanceWidth", 8)
	northSouth:SetAttribute("ClearanceWidth", 8)
	decorative(eastWest)
	decorative(northSouth)

	-- Four small corner markers make the cross readable without introducing
	-- any obstacle into its walking envelope.
	local crossPoints: { CrossPoint } = {
		{ name = "NorthWest", x = -4.7, z = -4.7 },
		{ name = "NorthEast", x = 4.7, z = -4.7 },
		{ name = "SouthWest", x = -4.7, z = 4.7 },
		{ name = "SouthEast", x = 4.7, z = 4.7 },
	}
	for _, point in ipairs(crossPoints) do
		local marker = makePart(common, parent, point.name .. "CrossMarker", Vector3.new(0.35, 0.08, 0.35), at(frame, point.x, 0.75, point.z), PATH_EDGE, Enum.Material.SmoothPlastic, nil, false)
		decorative(marker)
	end
end

function Park.build(ctx: any): Model
	local common = ctx.common
	local root = ctx.root :: Model
	local parkFrame = ctx.layout.park.frame :: CFrame
	local existing = root:FindFirstChild("CentralPark")
	if existing and existing:IsA("Model") then
		return existing
	end

	local park = common.model(root, "CentralPark")
	park:SetAttribute("WorldSlice", "B1-central-park")
	park:SetAttribute("Footprint", "56x56")
	park:SetAttribute("CentralCrossWidth", 8)
	park:SetAttribute("EquipmentPolicy", "quadrants_only")
	park:SetAttribute("PrimitiveOnly", true)

	makeLawn(common, park, parkFrame)
	makeCentralCross(common, park, parkFrame)
	makeSwingSet(common, park, parkFrame)
	makeSlide(common, park, parkFrame)
	makeGatheringSpace(common, park, parkFrame)
	makeLandmark(common, park, parkFrame)

	return park
end

return Park
