--!strict

-- Western homes for the B1 crescent.  This module deliberately consumes the
-- reducer-supplied Common helpers and the map-plan plot frames instead of
-- owning plot placement or marker creation.

local HousesWest = {}

type Context = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

type Palette = {
	wall: Color3,
	trim: Color3,
	roof: Color3,
	porch: Color3,
	glass: Color3,
	accent: Color3,
}

local FLOOR_TOP = 0.8
local FLOOR_THICKNESS = 0.3
local WALL_HEIGHT = 8.0
local WALL_BOTTOM = FLOOR_TOP
local WALL_TOP = WALL_BOTTOM + WALL_HEIGHT
local WALL_THICKNESS = 0.6
local HOUSE_WIDTH = 28
local HOUSE_DEPTH = 16
local FRONT_Z = 6
local BACK_Z = FRONT_Z + HOUSE_DEPTH
local BODY_CENTRE_Z = FRONT_Z + HOUSE_DEPTH / 2
local ENTRY_WIDTH = 6.4
local ENTRY_HEIGHT = 8.0
local SIDE_WALL_WIDTH = (HOUSE_WIDTH - ENTRY_WIDTH) / 2
local SIDE_WALL_CENTRE_X = ENTRY_WIDTH / 2 + SIDE_WALL_WIDTH / 2

local PALETTE_COTTAGE: Palette = {
	wall = Color3.fromRGB(226, 198, 158),
	trim = Color3.fromRGB(249, 235, 205),
	roof = Color3.fromRGB(132, 76, 53),
	porch = Color3.fromRGB(179, 135, 88),
	glass = Color3.fromRGB(154, 211, 218),
	accent = Color3.fromRGB(189, 104, 67),
}

local PALETTE_CONTEMPORARY: Palette = {
	wall = Color3.fromRGB(211, 177, 135),
	trim = Color3.fromRGB(245, 222, 187),
	roof = Color3.fromRGB(75, 71, 67),
	porch = Color3.fromRGB(164, 126, 89),
	glass = Color3.fromRGB(132, 198, 204),
	accent = Color3.fromRGB(201, 125, 72),
}

local PALETTE_DORMER: Palette = {
	wall = Color3.fromRGB(232, 190, 137),
	trim = Color3.fromRGB(255, 231, 190),
	roof = Color3.fromRGB(116, 64, 45),
	porch = Color3.fromRGB(170, 124, 77),
	glass = Color3.fromRGB(150, 207, 215),
	accent = Color3.fromRGB(181, 92, 59),
}

local function at(frame: CFrame, x: number, y: number, z: number): CFrame
	return frame * CFrame.new(x, y, z)
end

local function addPart(
	common: any,
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material?,
	transparency: number?,
	collide: boolean?
): BasePart
	return common.part(parent, name, size, frame, colour, material, transparency, collide)
end

local function addWedge(
	common: any,
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material?
): BasePart
	return common.wedge(parent, name, size, frame, colour, material)
end

local function addWindow(common: any, house: Model, name: string, frame: CFrame, size: Vector3, colour: Color3)
	addPart(common, house, name, size, frame, colour, Enum.Material.Glass, 0.2, false)
end

local function addSharedShell(common: any, house: Model, frame: CFrame, palette: Palette)
	-- The floor and four shell walls leave the centre-front portal genuinely
	-- open.  No solid HouseBody or fake closed door is used.
	addPart(
		common,
		house,
		"Floor",
		Vector3.new(HOUSE_WIDTH, FLOOR_THICKNESS, HOUSE_DEPTH),
		at(frame, 0, FLOOR_TOP - FLOOR_THICKNESS / 2, BODY_CENTRE_Z),
		palette.porch,
		Enum.Material.WoodPlanks
	)

	addPart(
		common,
		house,
		"BackShell",
		Vector3.new(HOUSE_WIDTH, WALL_HEIGHT, WALL_THICKNESS),
		at(frame, 0, WALL_BOTTOM + WALL_HEIGHT / 2, BACK_Z),
		palette.wall,
		Enum.Material.Brick
	)
	addPart(
		common,
		house,
		"LeftShell",
		Vector3.new(WALL_THICKNESS, WALL_HEIGHT, HOUSE_DEPTH),
		at(frame, -HOUSE_WIDTH / 2, WALL_BOTTOM + WALL_HEIGHT / 2, BODY_CENTRE_Z),
		palette.wall,
		Enum.Material.Brick
	)
	addPart(
		common,
		house,
		"RightShell",
		Vector3.new(WALL_THICKNESS, WALL_HEIGHT, HOUSE_DEPTH),
		at(frame, HOUSE_WIDTH / 2, WALL_BOTTOM + WALL_HEIGHT / 2, BODY_CENTRE_Z),
		palette.wall,
		Enum.Material.Brick
	)

	-- Front shell is split around a 6.4 x 8.0 stud entry.  The lintel starts
	-- exactly at the portal top, so the opening is not blocked by a body part.
	for side, x in { Left = -SIDE_WALL_CENTRE_X, Right = SIDE_WALL_CENTRE_X } do
		addPart(
			common,
			house,
			"FrontShell" .. side,
			Vector3.new(SIDE_WALL_WIDTH, WALL_HEIGHT, WALL_THICKNESS),
			at(frame, x, WALL_BOTTOM + WALL_HEIGHT / 2, FRONT_Z),
			palette.wall,
			Enum.Material.Brick
		)
	end
	addPart(
		common,
		house,
		"EntryLintel",
		Vector3.new(ENTRY_WIDTH, WALL_TOP - (WALL_BOTTOM + ENTRY_HEIGHT) + 0.6, WALL_THICKNESS),
		at(frame, 0, WALL_BOTTOM + ENTRY_HEIGHT + 0.3, FRONT_Z),
		palette.wall,
		Enum.Material.Brick
	)

	-- A marker documents the clear portal for offline geometry checks.  It is
	-- non-colliding and never becomes a physical door.
	common.marker(
		house,
		"OpenPortal",
		Vector3.new(ENTRY_WIDTH, ENTRY_HEIGHT, 0.2),
		at(frame, 0, WALL_BOTTOM + ENTRY_HEIGHT / 2, FRONT_Z - 0.35)
	)

	-- The threshold is flush with the floor/porch top (0.8), avoiding a step
	-- that can catch an R15 rig while keeping the entrance unmistakable.
	addPart(
		common,
		house,
		"SafeThreshold",
		Vector3.new(ENTRY_WIDTH, 0.3, 0.65),
		at(frame, 0, 0.65, FRONT_Z - 0.3),
		palette.trim,
		Enum.Material.SmoothPlastic
	)
	addPart(
		common,
		house,
		"EntryTrimTop",
		Vector3.new(ENTRY_WIDTH + 0.4, 0.3, 0.25),
		at(frame, 0, WALL_BOTTOM + ENTRY_HEIGHT + 0.15, FRONT_Z - 0.38),
		palette.trim,
		Enum.Material.SmoothPlastic,
		nil,
		false
	)
	for side, x in { Left = -ENTRY_WIDTH / 2, Right = ENTRY_WIDTH / 2 } do
		addPart(
			common,
			house,
			"EntryTrim" .. side,
			Vector3.new(0.25, ENTRY_HEIGHT, 0.25),
			at(frame, x, WALL_BOTTOM + ENTRY_HEIGHT / 2, FRONT_Z - 0.38),
			palette.trim,
			Enum.Material.SmoothPlastic,
			nil,
			false
		)
	end

	-- Front glazing sits only on the solid side bays; side and rear windows
	-- are decorative, non-colliding inserts in the shell surfaces.
	addWindow(common, house, "FrontWindowLeft", at(frame, -8.6, 4.8, FRONT_Z - 0.34), Vector3.new(4.2, 3.0, 0.18), palette.glass)
	addWindow(common, house, "FrontWindowRight", at(frame, 8.6, 4.8, FRONT_Z - 0.34), Vector3.new(4.2, 3.0, 0.18), palette.glass)
	addWindow(common, house, "LeftWindow", at(frame, -HOUSE_WIDTH / 2 - 0.34, 4.7, 14.0), Vector3.new(0.18, 2.8, 4.0), palette.glass)
	addWindow(common, house, "RightWindow", at(frame, HOUSE_WIDTH / 2 + 0.34, 4.7, 18.0), Vector3.new(0.18, 2.8, 4.0), palette.glass)
	addWindow(common, house, "BackWindow", at(frame, 0, 4.7, BACK_Z + 0.34), Vector3.new(5.0, 2.8, 0.18), palette.glass)

	-- All houses share a shallow porch; each roof/upper feature below changes
	-- the silhouette without consuming the reserved front child yard.
	addPart(
		common,
		house,
		"PorchDeck",
		Vector3.new(12, 0.3, 3.5),
		at(frame, 0, 0.65, 4.25),
		palette.porch,
		Enum.Material.WoodPlanks
	)
	addPart(common, house, "PorchPostLeft", Vector3.new(0.45, 3.2, 0.45), at(frame, -5.3, 2.3, 2.9), palette.trim, Enum.Material.WoodPlanks)
	addPart(common, house, "PorchPostRight", Vector3.new(0.45, 3.2, 0.45), at(frame, 5.3, 2.3, 2.9), palette.trim, Enum.Material.WoodPlanks)
end

local function addCottageRoof(common: any, house: Model, frame: CFrame, palette: Palette)
	-- Opposed wedges form a true ridge across the 28-stud cottage, with eaves
	-- inside the contract's +/-18 x and +3..+23 z allowances.
	local roofSize = Vector3.new(29.4, 5.0, 8.8)
	addWedge(common, house, "GableRoofFront", roofSize, at(frame, 0, 11.5, 10.4), palette.roof, Enum.Material.Slate)
	addWedge(
		common,
		house,
		"GableRoofBack",
		roofSize,
		at(frame, 0, 11.5, 17.6) * CFrame.Angles(0, math.pi, 0),
		palette.roof,
		Enum.Material.Slate
	)
	addPart(common, house, "GableEaveFront", Vector3.new(29.8, 0.35, 0.55), at(frame, 0, 9.0, FRONT_Z), palette.trim, Enum.Material.WoodPlanks)
	addPart(common, house, "GableEaveBack", Vector3.new(29.8, 0.35, 0.55), at(frame, 0, 9.0, BACK_Z), palette.trim, Enum.Material.WoodPlanks)
	addPart(common, house, "CottageChimney", Vector3.new(2.0, 4.4, 2.0), at(frame, 8.2, 12.2, 17.0), palette.accent, Enum.Material.Brick)
	addPart(common, house, "CottageGableBeam", Vector3.new(0.45, 3.6, 0.45), at(frame, 0, 11.0, FRONT_Z - 0.35), palette.trim, Enum.Material.WoodPlanks, nil, false)
end

local function addContemporaryRoof(common: any, house: Model, frame: CFrame, palette: Palette)
	-- A clipped slab and raised offset clerestory make this profile clearly
	-- contemporary rather than a recoloured cottage.
	addPart(common, house, "FlatRoofSlab", Vector3.new(29.6, 0.7, 16.8), at(frame, 0, 9.15, BODY_CENTRE_Z), palette.roof, Enum.Material.Slate)
	addPart(common, house, "ParapetFront", Vector3.new(29.8, 1.1, 0.45), at(frame, 0, 9.95, FRONT_Z + 0.25), palette.trim, Enum.Material.SmoothPlastic)
	addPart(common, house, "ParapetBack", Vector3.new(29.8, 1.1, 0.45), at(frame, 0, 9.95, BACK_Z - 0.25), palette.trim, Enum.Material.SmoothPlastic)
	addPart(common, house, "ParapetLeft", Vector3.new(0.45, 1.1, 16.2), at(frame, -14.55, 9.95, BODY_CENTRE_Z), palette.trim, Enum.Material.SmoothPlastic)
	addPart(common, house, "ParapetRight", Vector3.new(0.45, 1.1, 16.2), at(frame, 14.55, 9.95, BODY_CENTRE_Z), palette.trim, Enum.Material.SmoothPlastic)
	addPart(common, house, "RaisedClerestory", Vector3.new(10.5, 1.8, 6.0), at(frame, 4.8, 10.4, 17.0), palette.wall, Enum.Material.Concrete)
	addWindow(common, house, "ClerestoryGlass", at(frame, 4.8, 10.4, 13.92), Vector3.new(8.0, 1.1, 0.16), palette.glass)
	addPart(common, house, "ContemporaryCanopy", Vector3.new(14, 0.45, 3.0), at(frame, -3.0, 7.25, 3.3), palette.accent, Enum.Material.Metal)
	addPart(common, house, "CanopyPostLeft", Vector3.new(0.35, 5.0, 0.35), at(frame, -9.0, 4.0, 3.3), palette.trim, Enum.Material.Metal)
	addPart(common, house, "CanopyPostRight", Vector3.new(0.35, 5.0, 0.35), at(frame, 3.0, 4.0, 3.3), palette.trim, Enum.Material.Metal)
end

local function addDormerRoof(common: any, house: Model, frame: CFrame, palette: Palette)
	-- Two parallel roof ridges create the twin-roof bungalow silhouette.
	local roofSize = Vector3.new(13.9, 4.4, 8.8)
	for side, x in { Left = -6.9, Right = 6.9 } do
		addWedge(common, house, "TwinRoof" .. side .. "Front", roofSize, at(frame, x, 11.2, 10.4), palette.roof, Enum.Material.Slate)
		addWedge(
			common,
			house,
			"TwinRoof" .. side .. "Back",
			roofSize,
			at(frame, x, 11.2, 17.6) * CFrame.Angles(0, math.pi, 0),
			palette.roof,
			Enum.Material.Slate
		)
	end
	addPart(common, house, "TwinEaveFront", Vector3.new(29.6, 0.35, 0.55), at(frame, 0, 9.0, FRONT_Z), palette.trim, Enum.Material.WoodPlanks)
	addPart(common, house, "TwinEaveBack", Vector3.new(29.6, 0.35, 0.55), at(frame, 0, 9.0, BACK_Z), palette.trim, Enum.Material.WoodPlanks)

	-- A shallow front dormer bridges the two roof peaks and supplies a second
	-- readable upper-storey cue without closing the ground-level portal.
	local dormer = common.model(house, "FrontDormer")
	addPart(common, dormer, "DormerWall", Vector3.new(7.2, 3.3, 3.2), at(frame, 0, 11.0, 7.5), palette.wall, Enum.Material.WoodPlanks)
	addWindow(common, dormer, "DormerWindow", at(frame, 0, 11.0, 5.82), Vector3.new(4.6, 2.0, 0.16), palette.glass)
	addPart(common, dormer, "DormerCap", Vector3.new(8.0, 0.5, 3.8), at(frame, 0, 12.9, 7.5), palette.accent, Enum.Material.Slate)
	addPart(common, house, "DormerBungalowChimney", Vector3.new(1.8, 3.8, 1.8), at(frame, -8.5, 11.5, 17.0), palette.accent, Enum.Material.Brick)
end

local function plotSpec(layout: any, id: number): any
	if layout == nil or layout.plots == nil then
		error("HousesWest requires ctx.layout.plots")
	end
	for _, spec in ipairs(layout.plots) do
		if spec.id == id then
			return spec
		end
	end
	error(string.format("HousesWest is missing layout plot %d", id))
end

local function buildHouse(ctx: Context, id: number, styleName: string, palette: Palette, roofBuilder: (any, Model, CFrame, Palette) -> ())
	local plotName = string.format("Plot%02d", id)
	local plot = ctx.plots:FindFirstChild(plotName)
	if plot == nil or not plot:IsA("Model") then
		error(string.format("HousesWest requires existing model %s", plotName))
	end
	local spec = plotSpec(ctx.layout, id)
	if typeof(spec.frame) ~= "CFrame" then
		error(string.format("HousesWest layout plot %d has no CFrame frame", id))
	end
	local existing = plot:FindFirstChild("House")
	if existing ~= nil then
		if existing:IsA("Model") and existing:GetAttribute("HouseStyle") == styleName then
			return
		end
		error(string.format("%s already contains a different House", plotName))
	end

	local common = ctx.common
	local house = common.model(plot, "House") :: Model
	house:SetAttribute("HouseStyle", styleName)
	house:SetAttribute("HouseSet", "West")
	addSharedShell(common, house, spec.frame, palette)
	roofBuilder(common, house, spec.frame, palette)
end

function HousesWest.build(ctx: Context)
	buildHouse(ctx, 1, "West-Gable-Cottage", PALETTE_COTTAGE, addCottageRoof)
	buildHouse(ctx, 2, "West-Clipped-Contemporary", PALETTE_CONTEMPORARY, addContemporaryRoof)
	buildHouse(ctx, 3, "West-TwinRoof-Dormer-Bungalow", PALETTE_DORMER, addDormerRoof)
end

return HousesWest
