--!strict

-- CompetitionArea and School geometry.
--
-- This slice deliberately uses Roblox-native primitives. The staged donor
-- folders are unavailable in this build environment, so Source/Provenance
-- attributes identify the reconstruction rather than claiming donor reuse.

local School = {}

export type BuildContext = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

local SCHOOL_WALL = Color3.fromRGB(230, 235, 239)
local SCHOOL_TRIM = Color3.fromRGB(37, 71, 105)
local SCHOOL_ACCENT = Color3.fromRGB(247, 184, 63)
local SCHOOL_GLASS = Color3.fromRGB(120, 213, 235)
local PLAZA = Color3.fromRGB(208, 218, 220)
local PLAZA_ACCENT = Color3.fromRGB(89, 171, 180)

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
): Part
	return common.part(parent, name, size, frame, colour, material, transparency, collide)
end

local function addWindow(common: any, parent: Instance, name: string, frame: CFrame, x: number, y: number, z: number)
	local window = addPart(
		common,
		parent,
		name,
		Vector3.new(x, y, z),
		frame,
		SCHOOL_GLASS,
		Enum.Material.Glass,
		0.22,
		false
	)
	return window
end

local function addBench(common: any, parent: Instance, frame: CFrame, name: string, x: number, z: number, yaw: number)
	local bench = addPart(
		common,
		parent,
		name,
		Vector3.new(6, 0.45, 1.6),
		at(frame, x, 1.15, z) * CFrame.Angles(0, yaw, 0),
		Color3.fromRGB(116, 79, 53),
		Enum.Material.WoodPlanks
	)
	addPart(
		common,
		parent,
		name .. "Back",
		Vector3.new(6, 1.4, 0.35),
		at(frame, x, 1.9, z + if math.abs(math.sin(yaw)) < 0.5 then 0.55 else 0),
		Color3.fromRGB(116, 79, 53),
		Enum.Material.WoodPlanks
	)
	return bench
end

local function buildGatheringPlaza(common: any, area: Model, frame: CFrame)
	local plaza = common.model(area, "GatheringPlaza")
	plaza:SetAttribute("LocalZone", "z=-18..-6")
	plaza:SetAttribute("CenterApproachWidth", 8)

	-- The floor occupies the dedicated front gathering band and leaves an
	-- unobstructed 8-stud (x=-4..4) route from the entrance approach.
	addPart(
		common,
		plaza,
		"PlazaFloor",
		Vector3.new(46, 0.2, 12),
		at(frame, 0, 0.6, -12),
		PLAZA,
		Enum.Material.Concrete
	)
	addPart(
		common,
		plaza,
		"PlazaStripeLeft",
		Vector3.new(1.2, 0.08, 10),
		at(frame, -6.5, 0.75, -12),
		PLAZA_ACCENT,
		Enum.Material.Neon,
		0.15,
		false
	)
	addPart(
		common,
		plaza,
		"PlazaStripeRight",
		Vector3.new(1.2, 0.08, 10),
		at(frame, 6.5, 0.75, -12),
		PLAZA_ACCENT,
		Enum.Material.Neon,
		0.15,
		false
	)

	-- Seating is kept to the outer bands so the entry approach remains clear.
	addBench(common, plaza, frame, "BenchLeft", -15, -12, math.rad(90))
	addBench(common, plaza, frame, "BenchRight", 15, -12, math.rad(-90))

	local bannerLeft = addPart(
		common,
		plaza,
		"GatheringBannerLeft",
		Vector3.new(0.35, 5, 0.35),
		at(frame, -21, 3.1, -12),
		SCHOOL_ACCENT,
		Enum.Material.Metal
	)
	local bannerRight = addPart(
		common,
		plaza,
		"GatheringBannerRight",
		Vector3.new(0.35, 5, 0.35),
		at(frame, 21, 3.1, -12),
		SCHOOL_ACCENT,
		Enum.Material.Metal
	)
	addPart(common, plaza, "BannerTopLeft", Vector3.new(4, 0.35, 0.35), at(frame, -19, 5.3, -12), SCHOOL_ACCENT, Enum.Material.Metal)
	addPart(common, plaza, "BannerTopRight", Vector3.new(4, 0.35, 0.35), at(frame, 19, 5.3, -12), SCHOOL_ACCENT, Enum.Material.Metal)
	common.label(bannerLeft, "GATHER", Color3.fromRGB(255, 255, 255), 80)
	common.label(bannerRight, "GATHER", Color3.fromRGB(255, 255, 255), 80)
end

local function buildSchool(common: any, area: Model, frame: CFrame): Model
	local school = common.model(area, "School")
	school:SetAttribute("Source", "primitive")
	school:SetAttribute("Provenance", "native primitive reconstruction; SchoolFrontage donor unavailable")
	school:SetAttribute("LocalFootprint", "x=-20..20; z=-5..18")
	school:SetAttribute("EntranceOpeningWidth", 10)

	-- A shallow floor plate and four shell walls make the building readable while
	-- preserving the central front portal. The shell is exactly within z=-5..18.
	addPart(common, school, "BuildingFloor", Vector3.new(40, 0.2, 23), at(frame, 0, 0.6, 6.5), SCHOOL_WALL, Enum.Material.Concrete)
	addPart(common, school, "LeftWall", Vector3.new(0.8, 11.5, 23), at(frame, -19.6, 6.35, 6.5), SCHOOL_WALL, Enum.Material.Brick)
	addPart(common, school, "RightWall", Vector3.new(0.8, 11.5, 23), at(frame, 19.6, 6.35, 6.5), SCHOOL_WALL, Enum.Material.Brick)
	addPart(common, school, "RearWall", Vector3.new(39.2, 11.5, 0.8), at(frame, 0, 6.35, 17.6), SCHOOL_WALL, Enum.Material.Brick)

	-- Front wings stop at the 10-stud-wide central entrance. No solid body or
	-- door leaf occupies the portal, so an R15 character can walk through it.
	addPart(common, school, "FrontWingLeft", Vector3.new(15, 9.8, 0.8), at(frame, -12.5, 5.5, -4.6), SCHOOL_WALL, Enum.Material.Brick)
	addPart(common, school, "FrontWingRight", Vector3.new(15, 9.8, 0.8), at(frame, 12.5, 5.5, -4.6), SCHOOL_WALL, Enum.Material.Brick)
	addPart(common, school, "PortalColumnLeft", Vector3.new(1, 11.5, 1), at(frame, -5.6, 6.35, -4.6), SCHOOL_TRIM, Enum.Material.SmoothPlastic)
	addPart(common, school, "PortalColumnRight", Vector3.new(1, 11.5, 1), at(frame, 5.6, 6.35, -4.6), SCHOOL_TRIM, Enum.Material.SmoothPlastic)
	addPart(common, school, "PortalLintel", Vector3.new(12.2, 1.5, 1), at(frame, 0, 11.35, -4.6), SCHOOL_TRIM, Enum.Material.SmoothPlastic)
	addPart(common, school, "EntranceThreshold", Vector3.new(10, 0.12, 0.8), at(frame, 0, 0.78, -4.6), SCHOOL_ACCENT, Enum.Material.Concrete)

	-- Window rhythm and trim make the two front wings read as a school facade.
	for index, x in {-16, -9, 9, 16} do
		addWindow(common, school, string.format("FrontWindow%02d", index + 20), at(frame, 0, 0, -5.08), 4.6, 4.5, 0.18)
		local window = school:FindFirstChild(string.format("FrontWindow%02d", index + 20)) :: BasePart
		window.CFrame = at(frame, x, 6.2, -5.08)
		addPart(common, school, string.format("WindowTrim%02d", index + 20), Vector3.new(5.2, 0.35, 0.3), at(frame, x, 3.8, -5.25), SCHOOL_TRIM, Enum.Material.SmoothPlastic, nil, false)
	end

	for _, x in {-13, 13} do
		addWindow(common, school, string.format("SideWindow%02d", math.abs(x)), at(frame, x, 6.5, 3.5), 0.18, 4.2, 4.6)
	end

	-- A strong roof band, central crest and flag provide a recognizable silhouette.
	addPart(common, school, "RoofBand", Vector3.new(40, 1, 23), at(frame, 0, 12.6, 6.5), SCHOOL_TRIM, Enum.Material.Slate)
	addPart(common, school, "FrontCrest", Vector3.new(13, 2.2, 1.2), at(frame, 0, 14.2, -4.3), SCHOOL_ACCENT, Enum.Material.SmoothPlastic)
	local sign = addPart(common, school, "SchoolSign", Vector3.new(11, 2.6, 0.45), at(frame, 0, 14.2, -4.75), SCHOOL_ACCENT, Enum.Material.SmoothPlastic, nil, false)
	common.label(sign, "SCHOOL", Color3.fromRGB(255, 255, 255), 150)
	addPart(common, school, "FlagPole", Vector3.new(0.3, 7, 0.3), at(frame, 0, 16.5, 5), SCHOOL_TRIM, Enum.Material.Metal)
	addPart(common, school, "Flag", Vector3.new(3.5, 1.8, 0.15), at(frame, 1.7, 18.9, 5), SCHOOL_ACCENT, Enum.Material.Fabric, nil, false)

	-- Small side canopy pieces frame, but do not cover, the open entrance.
	addPart(common, school, "CanopyLeft", Vector3.new(4.5, 0.35, 2), at(frame, -7.8, 10.9, -4), SCHOOL_ACCENT, Enum.Material.SmoothPlastic)
	addPart(common, school, "CanopyRight", Vector3.new(4.5, 0.35, 2), at(frame, 7.8, 10.9, -4), SCHOOL_ACCENT, Enum.Material.SmoothPlastic)

	return school
end

function School.build(ctx: BuildContext): Model
	local common = ctx.common
	local layoutSchool = ctx.layout.school
	local frame = layoutSchool.frame :: CFrame
	local size = layoutSchool.size :: Vector3
	local area = common.model(ctx.root, "CompetitionArea")
	area:SetAttribute("Source", "primitive")
	area:SetAttribute("Provenance", "native primitive reconstruction; staged donors unavailable")
	area:SetAttribute("FootprintSize", size)
	area:SetAttribute("LocalFootprint", "x=-25..25; z=-19..19")

	buildGatheringPlaza(common, area, frame)
	buildSchool(common, area, frame)

	-- EntryBoard is intentionally east of the 8-stud approach and outside the
	-- portal. CompetitionPrompt is the only interaction entry point for UI.
	local board = addPart(
		common,
		area,
		"EntryBoard",
		Vector3.new(5, 4, 0.6),
		at(frame, 16, 2.8, -11),
		Color3.fromRGB(44, 92, 132),
		Enum.Material.SmoothPlastic
	)
	common.panelPrompt(board, "CompetitionPrompt", "Competition", "View competition", "School Showdown")
	common.label(board, "SCHOOL SHOWDOWN", Color3.fromRGB(255, 255, 255), 120)

	return area
end

return School
