--!strict
-- Grand 2-story Pencilbrook School exterior, forecourt, clock tower, and walkable 8-room interior.
-- Preserves the maths_exam TownDestination attribute and single TownPrompt binding.

local Workspace = game:GetService("Workspace")
local P = require(script.Parent.Primitives)

local School = {}

-- Warm brick, cream trim, terracotta roof, and bright interior palette
local BRICK = Color3.fromRGB(178, 82, 68)
local BRICK_DARK = Color3.fromRGB(145, 62, 52)
local BRICK_ACCENT = Color3.fromRGB(162, 72, 60)
local CREAM = Color3.fromRGB(246, 236, 212)
local CREAM_WARM = Color3.fromRGB(234, 220, 190)
local STONE = Color3.fromRGB(218, 212, 198)
local STONE_DARK = Color3.fromRGB(186, 179, 165)
local ROOF_RED = Color3.fromRGB(162, 62, 52)
local ROOF_RIDGE = Color3.fromRGB(128, 46, 39)
local WHITE = Color3.fromRGB(252, 249, 240)
local INK = Color3.fromRGB(36, 42, 54)
local GLASS_EXT = Color3.fromRGB(148, 206, 230)
local WOOD = Color3.fromRGB(146, 98, 60)
local WOOD_DARK = Color3.fromRGB(108, 68, 40)
local WOOD_LIGHT = Color3.fromRGB(186, 138, 92)
local GOLD = Color3.fromRGB(236, 190, 68)
local US_RED = Color3.fromRGB(196, 36, 46)
local US_NAVY = Color3.fromRGB(26, 52, 114)
local FLAG_BLUE = Color3.fromRGB(46, 118, 214)
local IRON = Color3.fromRGB(40, 46, 56)
local LAWN = Color3.fromRGB(112, 188, 108)
local SHRUB = Color3.fromRGB(76, 152, 78)
local SHRUB_LIGHT = Color3.fromRGB(96, 174, 88)
local CHALKBOARD_GREEN = Color3.fromRGB(42, 88, 62)
local TECH_BLUE = Color3.fromRGB(34, 68, 112)
local LOCKER_BLUE = Color3.fromRGB(68, 122, 186)
local LOCKER_YELLOW = Color3.fromRGB(236, 188, 66)
local FLOOR_LIGHT = Color3.fromRGB(238, 236, 230)
local FLOOR_TAN = Color3.fromRGB(204, 206, 212)
local TERRAZZO_INLAY = Color3.fromRGB(168, 174, 184)
local WALL_INT = Color3.fromRGB(246, 244, 240)
local CEILING_LIGHT = Color3.fromRGB(232, 234, 238)
local WOOD_FRAME = Color3.fromRGB(168, 122, 74)
local LOCKER_STEEL = Color3.fromRGB(48, 78, 118)
local LOCKER_DARK = Color3.fromRGB(34, 56, 86)
local COVE_BASE = Color3.fromRGB(46, 52, 62)
local CHROME = Color3.fromRGB(196, 202, 210)
local WHITEBOARD = Color3.fromRGB(246, 248, 250)
local SCREEN_BLUE = Color3.fromRGB(108, 216, 244)
local CHARCOAL_RUG = Color3.fromRGB(72, 78, 88)
local YELLOW_CHAIR = Color3.fromRGB(244, 206, 54)
local WAINSCOT = Color3.fromRGB(214, 198, 168)
local RUG_BLUE = Color3.fromRGB(72, 118, 168)
local RUG_RED = Color3.fromRGB(168, 76, 68)
local RUG_BORDER = Color3.fromRGB(224, 182, 78)

-- Grand 2-story footprint: X = 20..108 (width 88, centered at 64), Z = -89..-58 (depth 31)
-- Clear of Plot04 (X <= 7), Arcade (X >= 114.5), ParkStreet (Z >= -47.0), and Lake (Z <= -98).
local CX = 64
local FLOOR1_Y = 2.0
local FLOOR2_Y = 14.5
local ROOF_WING_Y = 25.5
local ROOF_MAIN_Y = 27.0

local function box(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	return P.part(parent, name, size, cf, colour, material, transparency, canCollide)
end

local function trim(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material?,
	transparency: number?
): Part
	return P.part(parent, name, size, cf, colour, material or Enum.Material.SmoothPlastic, transparency, false)
end

local function addSurfaceText(
	part: BasePart,
	face: Enum.NormalId,
	text: string,
	textColor: Color3,
	pixelsPerStud: number,
	strokeColor: Color3?,
	alignment: Enum.TextXAlignment?
): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SchoolSurfaceText"
	gui.Face = face
	gui.LightInfluence = 0
	gui.AlwaysOnTop = false
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.86)
	label.Position = UDim2.fromScale(0.04, 0.07)
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.TextWrapped = true
	if alignment then
		label.TextXAlignment = alignment
	end
	if strokeColor then
		label.TextStrokeColor3 = strokeColor
		label.TextStrokeTransparency = 0.45
	end
	label.Parent = gui
	return gui
end

-- Recessed divided-light window (transparent glass on both walkable floors).
local function addWindow(parent: Instance, name: string, cf: CFrame, width: number, height: number, isSeeThrough: boolean)
	local w = P.model(parent, name)
	local frameThick = 0.3
	trim(w, "FrameTop", Vector3.new(width + 0.6, frameThick, 0.38), cf * CFrame.new(0, height * 0.5 + 0.15, 0.08), WHITE)
	trim(w, "FrameBottom", Vector3.new(width + 0.78, 0.36, 0.56), cf * CFrame.new(0, -height * 0.5 - 0.18, 0.15), CREAM)
	trim(w, "Lintel", Vector3.new(width + 0.92, 0.44, 0.48), cf * CFrame.new(0, height * 0.5 + 0.4, 0.12), CREAM)
	trim(w, "FrameLeft", Vector3.new(frameThick, height + 0.2, 0.36), cf * CFrame.new(-width * 0.5 - 0.15, 0, 0.07), WHITE)
	trim(w, "FrameRight", Vector3.new(frameThick, height + 0.2, 0.36), cf * CFrame.new(width * 0.5 + 0.15, 0, 0.07), WHITE)

	if isSeeThrough then
		local glass = trim(w, "Glass", Vector3.new(width, height, 0.14), cf * CFrame.new(0, 0, -0.06), GLASS_EXT, Enum.Material.Glass, 0.54)
		glass.CanQuery = false
	else
		trim(w, "Backing", Vector3.new(width, height, 0.12), cf * CFrame.new(0, 0, -0.16), Color3.fromRGB(46, 68, 90), Enum.Material.SmoothPlastic)
		local glass = trim(w, "Glass", Vector3.new(width, height, 0.1), cf * CFrame.new(0, 0, -0.04), GLASS_EXT, Enum.Material.Glass, 0.62)
		glass.CanQuery = false
	end

	trim(w, "MullionV", Vector3.new(0.15, height, 0.18), cf * CFrame.new(0, 0, 0.04), WHITE)
	trim(w, "MullionH", Vector3.new(width, 0.15, 0.18), cf * CFrame.new(0, 0.15, 0.04), WHITE)
end

-- Build a 2-story front wall with real cut-out transparent window openings on BOTH Floor 1 and Floor 2.
local function buildTwoStoryWindowedWall(
	parent: Instance,
	name: string,
	x0: number,
	x1: number,
	z: number,
	yBottom: number,
	yTop: number,
	windowXs: { number },
	winW: number
)
	local wall = P.model(parent, name)
	local thick = 1.15
	local totalW = x1 - x0
	local midX = (x0 + x1) * 0.5

	local w1Y, w1H = FLOOR1_Y + 5.2, 5.0
	local w2Y, w2H = FLOOR2_Y + 5.2, 5.0
	local w1Bot, w1Top = w1Y - w1H * 0.5, w1Y + w1H * 0.5
	local w2Bot, w2Top = w2Y - w2H * 0.5, w2Y + w2H * 0.5

	-- Horizontal continuous spandrels: below floor-1 windows, between floor-1 & floor-2 windows, above floor-2 windows
	box(wall, "SpandrelLow", Vector3.new(totalW, w1Bot - yBottom, thick), CFrame.new(midX, (yBottom + w1Bot) * 0.5, z), BRICK, Enum.Material.Brick)
	box(wall, "SpandrelMid", Vector3.new(totalW, w2Bot - w1Top, thick), CFrame.new(midX, (w1Top + w2Bot) * 0.5, z), BRICK, Enum.Material.Brick)
	if yTop > w2Top + 0.05 then
		box(wall, "SpandrelTop", Vector3.new(totalW, yTop - w2Top, thick), CFrame.new(midX, (w2Top + yTop) * 0.5, z), BRICK, Enum.Material.Brick)
	end

	-- Vertical piers between windows on BOTH floors
	local function addPiersForBand(bandName: string, winY: number, winH: number)
		local cursor = x0
		for i, wx in windowXs do
			local wLeft = wx - winW * 0.5
			local wRight = wx + winW * 0.5
			if wLeft > cursor + 0.05 then
				box(wall, bandName .. "Pier" .. tostring(i), Vector3.new(wLeft - cursor, winH, thick), CFrame.new((cursor + wLeft) * 0.5, winY, z), BRICK, Enum.Material.Brick)
			end
			addWindow(wall, bandName .. "Win" .. tostring(i), CFrame.new(wx, winY, z + thick * 0.5 - 0.12), winW, winH, true)
			cursor = wRight
		end
		if x1 > cursor + 0.05 then
			box(wall, bandName .. "PierEnd", Vector3.new(x1 - cursor, winH, thick), CFrame.new((cursor + x1) * 0.5, winY, z), BRICK, Enum.Material.Brick)
		end
	end

	addPiersForBand("F1", w1Y, w1H)
	addPiersForBand("F2", w2Y, w2H)
end

-- Build a smooth pitched roof using clean WedgeParts, cornice eaves, and ridge cap.
local function buildPitchedRoof(parent: Instance, name: string, center: Vector3, width: number, depth: number, height: number)
	local roof = P.model(parent, name)
	local halfD = depth * 0.5
	trim(roof, "Cornice", Vector3.new(width + 0.9, 0.62, depth + 0.9), CFrame.new(center.X, center.Y - 0.3, center.Z), CREAM)
	box(roof, "RoofDeck", Vector3.new(width, 0.36, depth), CFrame.new(center.X, center.Y + 0.18, center.Z), ROOF_RED, Enum.Material.Slate)

	local slopeY = center.Y + 0.36 + height * 0.5
	P.wedge(roof, "FrontSlope", Vector3.new(width, height, halfD), CFrame.new(center.X, slopeY, center.Z + halfD * 0.5) * CFrame.Angles(0, math.pi, 0), ROOF_RED, Enum.Material.Slate, nil, false)
	P.wedge(roof, "BackSlope", Vector3.new(width, height, halfD), CFrame.new(center.X, slopeY, center.Z - halfD * 0.5), ROOF_RED, Enum.Material.Slate, nil, false)
	trim(roof, "RidgeCap", Vector3.new(width + 0.4, 0.48, 0.8), CFrame.new(center.X, center.Y + 0.38 + height, center.Z), ROOF_RIDGE, Enum.Material.Slate)
end

-- Build a decorative Victorian lamp matching the park style.
local function addForecourtLamp(parent: Instance, pos: Vector3)
	local lamp = P.model(parent, "ForecourtLamp")
	P.cylinder(lamp, "Base", Vector3.new(0.9, 0.7, 0.9), CFrame.new(pos + Vector3.new(0, 0.35, 0)), IRON, Enum.Material.Metal, nil, false)
	P.cylinder(lamp, "Post", Vector3.new(0.3, 8.2, 0.3), CFrame.new(pos + Vector3.new(0, 4.5, 0)), IRON, Enum.Material.Metal, nil, false)
	trim(lamp, "Collar", Vector3.new(0.65, 0.25, 0.65), CFrame.new(pos + Vector3.new(0, 8.45, 0)), IRON, Enum.Material.Metal)
	local globe = trim(lamp, "Lantern", Vector3.new(1.0, 1.2, 1.0), CFrame.new(pos + Vector3.new(0, 9.2, 0)), Color3.fromRGB(255, 232, 162), Enum.Material.Neon)
	trim(lamp, "Cap", Vector3.new(1.3, 0.26, 1.3), CFrame.new(pos + Vector3.new(0, 9.9, 0)), IRON, Enum.Material.Metal)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 232, 178)
	light.Brightness = 0.75
	light.Range = 18
	light.Parent = globe
end

-- Build a slatted wooden bench with iron legs.
local function addBench(parent: Instance, pos: Vector3, yawDeg: number)
	local bench = P.model(parent, "ForecourtBench")
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	box(bench, "Seat", Vector3.new(6.0, 0.28, 1.65), cf * CFrame.new(0, 1.45, 0), WOOD, Enum.Material.WoodPlanks, nil, true)
	trim(bench, "BackSlat1", Vector3.new(6.0, 0.5, 0.2), cf * CFrame.new(0, 2.25, -0.72), WOOD, Enum.Material.WoodPlanks)
	trim(bench, "BackSlat2", Vector3.new(6.0, 0.5, 0.2), cf * CFrame.new(0, 2.88, -0.78), WOOD, Enum.Material.WoodPlanks)
	for _, dx in { -2.4, 2.4 } do
		trim(bench, "LegFront", Vector3.new(0.24, 1.4, 0.24), cf * CFrame.new(dx, 0.7, 0.58), IRON, Enum.Material.Metal)
		trim(bench, "LegBack", Vector3.new(0.24, 2.9, 0.24), cf * CFrame.new(dx, 1.45, -0.66), IRON, Enum.Material.Metal)
		trim(bench, "Arm", Vector3.new(0.24, 0.2, 1.4), cf * CFrame.new(dx, 2.05, -0.05), IRON, Enum.Material.Metal)
	end
end

-- Build a low manicured shrub cluster with optional blossoms.
local function addShrub(parent: Instance, pos: Vector3, scale: number, hasFlowers: boolean)
	local m = P.model(parent, "Shrub")
	P.ball(m, "BushA", 2.3 * scale, CFrame.new(pos + Vector3.new(0, 0.9 * scale, 0)), SHRUB, Enum.Material.Grass, nil, false)
	P.ball(m, "BushB", 1.8 * scale, CFrame.new(pos + Vector3.new(0.9 * scale, 0.72 * scale, 0.25 * scale)), SHRUB_LIGHT, Enum.Material.Grass, nil, false)
	P.ball(m, "BushC", 1.7 * scale, CFrame.new(pos + Vector3.new(-0.85 * scale, 0.7 * scale, -0.2 * scale)), SHRUB, Enum.Material.Grass, nil, false)
	if hasFlowers then
		for i, offset in {
			Vector3.new(-0.5, 1.55, 0.5),
			Vector3.new(0.55, 1.5, 0.45),
			Vector3.new(0.05, 1.8, -0.2),
		} do
			local flowerColor = if i == 2 then Color3.fromRGB(252, 214, 86) else Color3.fromRGB(242, 118, 134)
			P.ball(m, "Flower", 0.4 * scale, CFrame.new(pos + offset * scale), flowerColor, Enum.Material.SmoothPlastic, nil, false)
		end
	end
end

-- Build a small multi-canopy ornamental tree for the outer forecourt corners.
local function addOrnamentalTree(parent: Instance, pos: Vector3, scale: number)
	local tree = P.model(parent, "ForecourtTree")
	P.cylinder(tree, "Trunk", Vector3.new(1.2 * scale, 5.2 * scale, 1.2 * scale), CFrame.new(pos + Vector3.new(0, 2.6 * scale, 0)), WOOD_DARK, Enum.Material.Wood, nil, true)
	P.ball(tree, "CanopyMain", 5.6 * scale, CFrame.new(pos + Vector3.new(0, 6.4 * scale, 0)), SHRUB, Enum.Material.Grass, nil, false)
	P.ball(tree, "CanopyTop", 4.1 * scale, CFrame.new(pos + Vector3.new(1.0 * scale, 8.0 * scale, 0.6 * scale)), SHRUB_LIGHT, Enum.Material.Grass, nil, false)
	P.ball(tree, "CanopySide", 3.9 * scale, CFrame.new(pos + Vector3.new(-1.1 * scale, 6.8 * scale, -0.7 * scale)), SHRUB, Enum.Material.Grass, nil, false)
end

-- Build the tall American flagpole on the left forecourt lawn (13 stripes + navy canton + white stars on both faces).
local function buildAmericanFlagpole(parent: Instance, pos: Vector3)
	local m = P.model(parent, "Flagpole")
	box(m, "PedestalBase", Vector3.new(3.0, 0.6, 3.0), CFrame.new(pos + Vector3.new(0, 0.3, 0)), STONE, Enum.Material.Concrete, nil, true)
	trim(m, "PedestalCap", Vector3.new(2.2, 0.42, 2.2), CFrame.new(pos + Vector3.new(0, 0.8, 0)), CREAM)
	P.cylinder(m, "Pole", Vector3.new(0.36, 25.0, 0.36), CFrame.new(pos + Vector3.new(0, 13.4, 0)), WHITE, Enum.Material.Metal, nil, false)
	P.ball(m, "Finial", 0.85, CFrame.new(pos + Vector3.new(0, 26.2, 0)), GOLD, Enum.Material.Metal, nil, false)

	-- American flag geometry: width = 6.2, 13 horizontal stripes (each 0.26 tall -> total height 3.38)
	local flagW = 6.2
	local stripeH = 0.26
	local totalH = stripeH * 13
	local flagTopY = pos.Y + 25.0
	local flagStartX = pos.X + 0.22
	local cantonW = flagW * 0.42
	local cantonH = stripeH * 7

	-- 13 alternating red (1,3,5,7,9,11,13) and white (2,4,6,8,10,12) stripes
	for i = 1, 13 do
		local isRed = (i % 2 == 1)
		local sy = flagTopY - (i - 0.5) * stripeH
		local isShort = (i <= 7)
		local sw = if isShort then (flagW - cantonW) else flagW
		local sx = if isShort then (flagStartX + cantonW + sw * 0.5) else (flagStartX + flagW * 0.5)
		trim(m, "FlagStripe" .. tostring(i), Vector3.new(sw, stripeH, 0.14), CFrame.new(sx, sy, pos.Z), if isRed then US_RED else WHITE)
	end

	-- Navy blue canton covering upper-left 7 stripes
	local cantonCX = flagStartX + cantonW * 0.5
	local cantonCY = flagTopY - cantonH * 0.5
	local canton = trim(m, "FlagCanton", Vector3.new(cantonW, cantonH, 0.16), CFrame.new(cantonCX, cantonCY, pos.Z), US_NAVY)

	-- Crisp white stars on BOTH front (+Z) and back (-Z) faces of the canton via SurfaceGui
	for _, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
		addSurfaceText(canton, face, "★ ★ ★ ★ ★\n ★ ★ ★ ★ \n★ ★ ★ ★ ★\n ★ ★ ★ ★ ", WHITE, 60)
	end
end

-- Build the wide forecourt between Z = -58.0 and Z = -47.2 (clear of ParkStreet at Z = -47.0).
local function buildForecourt(parent: Model)
	local fc = P.model(parent, "Forecourt")

	-- Central forecourt promenade (top Y = 0.62)
	box(fc, "ForecourtPlaza", Vector3.new(24.0, 0.28, 9.2), CFrame.new(CX, 0.48, -51.8), STONE, Enum.Material.Concrete, nil, true)
	-- Full-width front sidewalk apron along north edge of ParkStreet (X: 18..110, Z: -49.4..-47.2)
	box(fc, "FrontSidewalk", Vector3.new(92.0, 0.26, 2.2), CFrame.new(CX, 0.49, -48.3), STONE, Enum.Material.Concrete, nil, true)
	for _, z in { -48.4, -50.2, -52.0 } do
		trim(fc, "PaverBand", Vector3.new(22.6, 0.04, 0.42), CFrame.new(CX, 0.635, z), STONE_DARK, Enum.Material.Cobblestone)
	end

	-- Left & right manicured forecourt lawn panels
	for _, side in { -1, 1 } do
		local lx = CX + side * 29.0
		box(fc, "ForecourtLawn", Vector3.new(34.0, 0.24, 8.4), CFrame.new(lx, 0.46, -53.6), LAWN, Enum.Material.Grass, nil, true)
		trim(fc, "LawnCurbFront", Vector3.new(34.2, 0.22, 0.35), CFrame.new(lx, 0.62, -49.4), CREAM_WARM, Enum.Material.Concrete)
		trim(fc, "LawnCurbInner", Vector3.new(0.35, 0.22, 8.4), CFrame.new(CX + side * 12.1, 0.62, -53.6), CREAM_WARM, Enum.Material.Concrete)
	end

	-- Grand 3-step entrance staircase rising from Y = 0.62 to porch Y = 2.00
	box(fc, "Step1", Vector3.new(18.0, 0.46, 1.35), CFrame.new(CX, 0.85, -52.7), CREAM, Enum.Material.Concrete, nil, true)
	box(fc, "Step2", Vector3.new(18.0, 0.92, 1.35), CFrame.new(CX, 1.08, -53.95), CREAM, Enum.Material.Concrete, nil, true)
	box(fc, "PorchLanding", Vector3.new(20.0, 1.4, 3.8), CFrame.new(CX, 1.3, -56.2), CREAM, Enum.Material.Concrete, nil, true)

	-- Stepped cream cheek walls flanking the steps
	for _, side in { -1, 1 } do
		local sx = CX + side * 9.5
		box(fc, "StepCheekLow", Vector3.new(1.0, 1.55, 3.0), CFrame.new(sx, 1.38, -53.4), CREAM_WARM, Enum.Material.Concrete, nil, true)
		trim(fc, "StepCheekCapLow", Vector3.new(1.2, 0.22, 3.2), CFrame.new(sx, 2.22, -53.4), WHITE)
		box(fc, "StepCheekHigh", Vector3.new(1.0, 2.3, 2.6), CFrame.new(sx, 1.75, -55.8), CREAM_WARM, Enum.Material.Concrete, nil, true)
		trim(fc, "StepCheekCapHigh", Vector3.new(1.2, 0.22, 2.8), CFrame.new(sx, 2.98, -55.8), WHITE)
	end

	-- American flagpole on the left forecourt lawn
	buildAmericanFlagpole(fc, Vector3.new(40.0, 0.58, -52.5))

	-- Symmetrical forecourt benches facing the central promenade
	addBench(fc, Vector3.new(50.2, 0.58, -51.8), 90)
	addBench(fc, Vector3.new(77.8, 0.58, -51.8), -90)

	-- Symmetrical Victorian lamps framing the forecourt approach
	addForecourtLamp(fc, Vector3.new(52.4, 0.58, -48.6))
	addForecourtLamp(fc, Vector3.new(75.6, 0.58, -48.6))
	addForecourtLamp(fc, Vector3.new(53.4, 0.58, -55.0))
	addForecourtLamp(fc, Vector3.new(74.6, 0.58, -55.0))

	-- Manicured shrubs along the front facade
	for _, x in { 24.0, 30.5, 36.5, 46.5, 81.5, 91.5, 97.5, 104.0 } do
		addShrub(fc, Vector3.new(x, 0.58, -56.2), 1.0, x == 30.5 or x == 97.5)
	end

	-- Outer corner ornamental trees (well clear of Plot04 and Arcade)
	addOrnamentalTree(fc, Vector3.new(20.5, 0.58, -52.0), 0.9)
	addOrnamentalTree(fc, Vector3.new(107.5, 0.58, -52.0), 0.9)
end

-- Build the grand clock tower with ClockFace set to exact 9:00 (matching the gable clock).
local function buildClockTower(school: Model): (Model, BasePart, CFrame, Vector3)
	local tower = P.model(school, "ClockTower")
	local tx, tz = CX, -66.5
	local baseY = 29.0
	local topY = 44.0

	box(tower, "TowerShaft", Vector3.new(13.5, topY - baseY, 13.5), CFrame.new(tx, (baseY + topY) * 0.5, tz), BRICK, Enum.Material.Brick)
	trim(tower, "TowerBaseTrim", Vector3.new(14.4, 0.85, 14.4), CFrame.new(tx, baseY + 0.45, tz), CREAM)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			trim(tower, "TowerCorner", Vector3.new(1.0, topY - baseY, 1.0), CFrame.new(tx + sx * 6.45, (baseY + topY) * 0.5, tz + sz * 6.45), CREAM)
		end
	end
	trim(tower, "TowerFrieze", Vector3.new(14.0, 0.5, 14.0), CFrame.new(tx, topY - 1.3, tz), CREAM_WARM)
	trim(tower, "TowerCornice", Vector3.new(15.2, 0.8, 15.2), CFrame.new(tx, topY + 0.2, tz), CREAM)

	-- Large circular clock face set to exact 9:00
	local clockY = 39.2
	local clockZ = tz + 6.9
	local clockCF = CFrame.new(tx, clockY, clockZ) * CFrame.Angles(0, math.rad(90), 0)
	local clockSize = Vector3.new(0.4, 7.0, 7.0)

	P.cylinder(tower, "ClockRim", Vector3.new(7.8, 0.5, 7.8), CFrame.new(tx, clockY, clockZ - 0.14) * CFrame.Angles(math.rad(90), 0, 0), CREAM, Enum.Material.SmoothPlastic, nil, false)
	local clockFace = P.part(tower, "ClockFace", clockSize, clockCF, WHITE, Enum.Material.SmoothPlastic, nil, false)
	clockFace.Shape = Enum.PartType.Cylinder

	local dial = P.model(tower, "ClockDialDetail")
	for _, tick in {
		{ x = 0, y = 2.8, w = 0.28, h = 0.7 },
		{ x = 0, y = -2.8, w = 0.28, h = 0.7 },
		{ x = 2.8, y = 0, w = 0.7, h = 0.28 },
		{ x = -2.8, y = 0, w = 0.7, h = 0.28 },
	} do
		trim(dial, "HourTick", Vector3.new(tick.w, tick.h, 0.16), CFrame.new(tx + tick.x, clockY + tick.y, clockZ + 0.24), INK)
	end
	-- Exact 9:00 (Minute hand UP at 12, Hour hand LEFT at 9)
	trim(dial, "HandMinute", Vector3.new(0.28, 2.45, 0.18), CFrame.new(tx, clockY + 1.05, clockZ + 0.28), INK)
	trim(dial, "HandHour", Vector3.new(1.85, 0.3, 0.18), CFrame.new(tx - 0.78, clockY, clockZ + 0.28), INK)
	P.ball(dial, "CenterPin", 0.52, CFrame.new(tx, clockY, clockZ + 0.3), GOLD, Enum.Material.Metal, nil, false)

	-- Smooth pitched terracotta roof atop the clock tower + gold finial
	local roofBase = topY + 0.6
	local roofH = 6.8
	local halfW = 7.4
	local slopeY = roofBase + roofH * 0.5
	P.wedge(tower, "TowerSlopeFront", Vector3.new(14.8, roofH, halfW), CFrame.new(tx, slopeY, tz + halfW * 0.5) * CFrame.Angles(0, math.pi, 0), ROOF_RED, Enum.Material.Slate, nil, false)
	P.wedge(tower, "TowerSlopeBack", Vector3.new(14.8, roofH, halfW), CFrame.new(tx, slopeY, tz - halfW * 0.5), ROOF_RED, Enum.Material.Slate, nil, false)
	trim(tower, "TowerRidgeCap", Vector3.new(15.2, 0.48, 0.8), CFrame.new(tx, roofBase + roofH + 0.08, tz), ROOF_RIDGE, Enum.Material.Slate)
	P.cylinder(tower, "FinialStem", Vector3.new(0.36, 2.2, 0.36), CFrame.new(tx, roofBase + roofH + 1.0, tz), CREAM, Enum.Material.Metal, nil, false)
	P.ball(tower, "FinialOrb", 0.8, CFrame.new(tx, roofBase + roofH + 2.25, tz), GOLD, Enum.Material.Metal, nil, false)

	return tower, clockFace, clockCF, clockSize
end

-- Build the grand 2-story entrance pavilion, open double doors, gable pediment (clock synced to 9:00), and SCHOOL sign.
local function buildEntrancePavilion(school: Model): (BasePart, CFrame)
	local ent = P.model(school, "EntrancePavilion")
	local frontZ = -57.2

	-- Flanking brick piers framing the 12-stud clear entrance opening (X: 58..70)
	box(ent, "PorticoWallLeft", Vector3.new(5.2, 25.0, 1.4), CFrame.new(55.4, 14.5, frontZ), BRICK_ACCENT, Enum.Material.Brick)
	box(ent, "PorticoWallRight", Vector3.new(5.2, 25.0, 1.4), CFrame.new(72.6, 14.5, frontZ), BRICK_ACCENT, Enum.Material.Brick)
	-- Solid brick wall above doorway/transom (Y: 13.5..27.0) with upper atrium window
	box(ent, "PorticoHeaderLow", Vector3.new(12.4, 4.5, 1.4), CFrame.new(CX, 15.75, frontZ), BRICK_ACCENT, Enum.Material.Brick)
	box(ent, "PorticoHeaderHigh", Vector3.new(12.4, 9.0, 1.4), CFrame.new(CX, 22.5, frontZ), BRICK_ACCENT, Enum.Material.Brick)

	-- Classical cream columns flanking the entrance portico
	for _, dx in { -9.5, -6.5, 6.5, 9.5 } do
		local colX = CX + dx
		trim(ent, "ColumnBase", Vector3.new(1.4, 0.7, 1.4), CFrame.new(colX, FLOOR1_Y + 0.35, frontZ + 1.5), CREAM)
		P.cylinder(ent, "ColumnShaft", Vector3.new(0.96, 11.4, 0.96), CFrame.new(colX, FLOOR1_Y + 6.4, frontZ + 1.5), WHITE, Enum.Material.SmoothPlastic, nil, true)
		trim(ent, "ColumnCap", Vector3.new(1.45, 0.6, 1.45), CFrame.new(colX, FLOOR1_Y + 12.35, frontZ + 1.5), CREAM)
	end

	-- Entrance portico canopy slab
	box(ent, "PorticoCanopy", Vector3.new(21.4, 0.95, 3.6), CFrame.new(CX, 14.85, frontZ + 1.0), CREAM, Enum.Material.SmoothPlastic, nil, false)
	trim(ent, "CanopyTrim", Vector3.new(21.8, 0.3, 3.9), CFrame.new(CX, 15.42, frontZ + 1.05), WHITE)

	-- Wide 12-stud doorway cream casing + transom glazing
	trim(ent, "DoorFrameLeft", Vector3.new(0.48, 11.2, 0.48), CFrame.new(58.0, 7.6, frontZ + 0.55), WHITE)
	trim(ent, "DoorFrameRight", Vector3.new(0.48, 11.2, 0.48), CFrame.new(70.0, 7.6, frontZ + 0.55), WHITE)
	trim(ent, "DoorTransomBar", Vector3.new(12.4, 0.4, 0.48), CFrame.new(CX, 11.2, frontZ + 0.55), WHITE)
	trim(ent, "DoorHeaderBar", Vector3.new(12.6, 0.44, 0.5), CFrame.new(CX, 13.3, frontZ + 0.55), WHITE)
	local transom = trim(ent, "TransomGlass", Vector3.new(11.6, 1.8, 0.14), CFrame.new(CX, 12.25, frontZ + 0.4), GLASS_EXT, Enum.Material.Glass, 0.42)
	transom.CanQuery = false
	for _, mx in { 61.0, 64.0, 67.0 } do
		trim(ent, "TransomMullion", Vector3.new(0.15, 1.8, 0.18), CFrame.new(mx, 12.25, frontZ + 0.46), WHITE)
	end

	-- Swung-open double glass & wood doors (non-colliding, clear R15 walk-in opening)
	for _, side in { -1, 1 } do
		local hingeX = CX + side * 5.8
		local doorCF = CFrame.new(hingeX, 6.4, frontZ + 0.35)
			* CFrame.Angles(0, math.rad(side * 68), 0)
			* CFrame.new(-side * 2.1, 0, 0)
		trim(ent, "OpenDoorFrame", Vector3.new(4.1, 8.6, 0.26), doorCF, WOOD_DARK, Enum.Material.Wood)
		trim(ent, "OpenDoorGlass", Vector3.new(3.2, 5.6, 0.3), doorCF * CFrame.new(0, 0.9, 0), GLASS_EXT, Enum.Material.Glass, 0.45)
		trim(ent, "OpenDoorHandle", Vector3.new(0.2, 0.9, 0.38), doorCF * CFrame.new(-side * 1.6, -0.2, 0), GOLD, Enum.Material.Metal)
	end

	-- Grand triangular front gable pediment above the 2nd floor (Y: 27.0..34.2)
	local gableBaseY = ROOF_MAIN_Y
	local gableH = 6.8
	local gableW = 24.4
	local gableZ = frontZ + 0.15
	for i = 1, 8 do
		local t = (i - 0.5) / 8
		local w = gableW * (1 - t * 0.92)
		local layerH = gableH / 8
		local y = gableBaseY + t * gableH
		trim(ent, "GableFill" .. tostring(i), Vector3.new(w, layerH + 0.06, 1.4), CFrame.new(CX, y, gableZ), BRICK_ACCENT, Enum.Material.Brick)
	end
	local slopeLen = math.sqrt((gableW * 0.5 + 0.9) ^ 2 + (gableH + 0.4) ^ 2)
	local slopeAngle = math.atan2(gableH + 0.3, gableW * 0.5 + 0.7)
	for _, side in { -1, 1 } do
		local midX = CX + side * (gableW * 0.26)
		local midY = gableBaseY + gableH * 0.52
		trim(ent, "GableTrim" .. tostring(side), Vector3.new(slopeLen, 0.55, 2.4), CFrame.new(midX, midY, gableZ + 0.2) * CFrame.Angles(0, 0, -side * slopeAngle), WHITE)
		box(ent, "GableRoof" .. tostring(side), Vector3.new(slopeLen + 0.4, 0.5, 11.0), CFrame.new(midX, midY + 0.42, gableZ - 4.2) * CFrame.Angles(0, 0, -side * slopeAngle), ROOF_RED, Enum.Material.Slate, nil, false)
	end
	trim(ent, "GableBaseCornice", Vector3.new(gableW + 1.4, 0.58, 2.2), CFrame.new(CX, gableBaseY, gableZ + 0.25), CREAM)

	-- Circular gable clock synchronized to EXACT SAME TIME (9:00 — minute UP, hour LEFT)
	local gClockY = gableBaseY + 2.95
	P.cylinder(ent, "GableMedallionRim", Vector3.new(3.4, 0.38, 3.4), CFrame.new(CX, gClockY, gableZ + 0.72) * CFrame.Angles(math.rad(90), 0, 0), CREAM, Enum.Material.SmoothPlastic, nil, false)
	P.cylinder(ent, "GableMedallionFace", Vector3.new(2.8, 0.42, 2.8), CFrame.new(CX, gClockY, gableZ + 0.76) * CFrame.Angles(math.rad(90), 0, 0), WHITE, Enum.Material.SmoothPlastic, nil, false)
	trim(ent, "GableHandMinute", Vector3.new(0.16, 1.0, 0.12), CFrame.new(CX, gClockY + 0.42, gableZ + 0.98), INK)
	trim(ent, "GableHandHour", Vector3.new(0.78, 0.18, 0.12), CFrame.new(CX - 0.32, gClockY, gableZ + 0.98), INK)
	P.ball(ent, "GableCenterPin", 0.26, CFrame.new(CX, gClockY, gableZ + 1.0), GOLD, Enum.Material.Metal, nil, false)

	-- Bold SCHOOL sign plaque centered on the 2nd-story frieze (Y = 23.8)
	local signCF = CFrame.new(CX, 23.6, frontZ + 0.92)
	trim(ent, "SchoolSignFrame", Vector3.new(18.6, 3.6, 0.4), CFrame.new(CX, 23.6, frontZ + 0.76), CREAM)
	local signBoard = box(school, "SchoolSign", Vector3.new(17.8, 2.95, 0.46), signCF, BRICK_DARK, Enum.Material.SmoothPlastic, nil, false)
	addSurfaceText(signBoard, Enum.NormalId.Back, "SCHOOL", WHITE, 42, INK)

	-- Single preserved maths_exam TownPrompt anchored at avatar height on the entrance steps
	local prompt = P.prompt(signBoard, "maths_exam", "Maths Exam", "Enter")
	prompt.MaxActivationDistance = 14
	local anchor = signBoard:FindFirstChild("TownPromptAnchor") :: Attachment?
	if anchor then
		anchor.Position = signBoard.CFrame:PointToObjectSpace(Vector3.new(CX, 4.2, -53.8))
	end

	return signBoard, signCF
end

-- Build the 2-story hollow exterior shell: X = 20..108, Z = -89..-58, Y = 2.0..27.0.
local function buildExteriorShell(school: Model)
	local ext = P.model(school, "ExteriorShell")

	-- Solid ground foundation plinth (top = FLOOR1_Y = 2.0)
	box(ext, "FoundationMain", Vector3.new(88.8, 1.85, 31.6), CFrame.new(CX, 1.075, -73.5), CREAM_WARM, Enum.Material.Concrete, nil, true)

	-- 2-story front walls with real transparent windows on BOTH Floor 1 & Floor 2
	-- Left wing front: X = 20..42, Z = -58.0, Y = 2.0..25.5
	buildTwoStoryWindowedWall(ext, "LeftWingFront", 20.0, 42.0, -58.0, FLOOR1_Y, ROOF_WING_Y, { 25.5, 31.0, 36.5 }, 3.4)
	-- Center front left of portico: X = 42..53, Z = -58.0, Y = 2.0..27.0
	buildTwoStoryWindowedWall(ext, "CenterFrontLeft", 42.0, 53.0, -58.0, FLOOR1_Y, ROOF_MAIN_Y, { 47.5 }, 3.8)
	-- Center front right of portico: X = 75..86, Z = -58.0, Y = 2.0..27.0
	buildTwoStoryWindowedWall(ext, "CenterFrontRight", 75.0, 86.0, -58.0, FLOOR1_Y, ROOF_MAIN_Y, { 80.5 }, 3.8)
	-- Right wing front: X = 86..108, Z = -58.0, Y = 2.0..25.5
	buildTwoStoryWindowedWall(ext, "RightWingFront", 86.0, 108.0, -58.0, FLOOR1_Y, ROOF_WING_Y, { 91.5, 97.0, 102.5 }, 3.4)

	-- Rear walls (Z = -89.0) with 2 stories of decorative windows for 360-degree polish
	box(ext, "MainBackWall", Vector3.new(44.0, 25.0, 1.15), CFrame.new(CX, 14.5, -89.0), BRICK, Enum.Material.Brick)
	box(ext, "LeftWingBackWall", Vector3.new(22.0, 23.5, 1.15), CFrame.new(31.0, 13.75, -89.0), BRICK, Enum.Material.Brick)
	box(ext, "RightWingBackWall", Vector3.new(22.0, 23.5, 1.15), CFrame.new(97.0, 13.75, -89.0), BRICK, Enum.Material.Brick)
	for _, wx in { 26.0, 35.0, 48.0, 64.0, 80.0, 93.0, 102.0 } do
		addWindow(ext, "BackWinF1", CFrame.new(wx, FLOOR1_Y + 5.2, -89.65) * CFrame.Angles(0, math.pi, 0), 3.6, 4.6, false)
		addWindow(ext, "BackWinF2", CFrame.new(wx, FLOOR2_Y + 5.2, -89.65) * CFrame.Angles(0, math.pi, 0), 3.6, 4.6, false)
	end

	-- Outer side walls (X = 20.0 and X = 108.0) with 2 stories of windows
	box(ext, "LeftOuterWall", Vector3.new(1.15, 23.5, 31.2), CFrame.new(20.0, 13.75, -73.5), BRICK, Enum.Material.Brick)
	box(ext, "RightOuterWall", Vector3.new(1.15, 23.5, 31.2), CFrame.new(108.0, 13.75, -73.5), BRICK, Enum.Material.Brick)
	for _, wz in { -65.5, -73.5, -81.5 } do
		addWindow(ext, "LeftSideF1", CFrame.new(19.35, FLOOR1_Y + 5.2, wz) * CFrame.Angles(0, -math.pi * 0.5, 0), 3.6, 4.6, false)
		addWindow(ext, "LeftSideF2", CFrame.new(19.35, FLOOR2_Y + 5.2, wz) * CFrame.Angles(0, -math.pi * 0.5, 0), 3.6, 4.6, false)
		addWindow(ext, "RightSideF1", CFrame.new(108.65, FLOOR1_Y + 5.2, wz) * CFrame.Angles(0, math.pi * 0.5, 0), 3.6, 4.6, false)
		addWindow(ext, "RightSideF2", CFrame.new(108.65, FLOOR2_Y + 5.2, wz) * CFrame.Angles(0, math.pi * 0.5, 0), 3.6, 4.6, false)
	end

	-- Upper gable side cheeks where central block rises 1.5 studs above wings
	box(ext, "CenterUpperLeft", Vector3.new(1.1, 2.5, 31.2), CFrame.new(42.0, 26.2, -73.5), BRICK, Enum.Material.Brick)
	box(ext, "CenterUpperRight", Vector3.new(1.1, 2.5, 31.2), CFrame.new(86.0, 26.2, -73.5), BRICK, Enum.Material.Brick)

	-- Cream belt courses dividing Floor 1 and Floor 2 around the entire facade
	trim(ext, "BeltFrontLeft", Vector3.new(33.2, 0.5, 0.45), CFrame.new(36.5, FLOOR2_Y - 0.1, -57.36), CREAM)
	trim(ext, "BeltFrontRight", Vector3.new(33.2, 0.5, 0.45), CFrame.new(91.5, FLOOR2_Y - 0.1, -57.36), CREAM)
	trim(ext, "BeltSideLeft", Vector3.new(0.45, 0.5, 31.4), CFrame.new(19.36, FLOOR2_Y - 0.1, -73.5), CREAM)
	trim(ext, "BeltSideRight", Vector3.new(0.45, 0.5, 31.4), CFrame.new(108.64, FLOOR2_Y - 0.1, -73.5), CREAM)

	-- Cream corner pilasters framing the grand silhouette
	for _, corner in {
		{ x = 19.8, z = -57.8, h = 23.5 },
		{ x = 19.8, z = -89.2, h = 23.5 },
		{ x = 42.0, z = -57.8, h = 25.0 },
		{ x = 86.0, z = -57.8, h = 25.0 },
		{ x = 108.2, z = -57.8, h = 23.5 },
		{ x = 108.2, z = -89.2, h = 23.5 },
	} do
		trim(ext, "CornerPilaster", Vector3.new(0.95, corner.h, 0.95), CFrame.new(corner.x, FLOOR1_Y + corner.h * 0.5, corner.z), CREAM)
	end

	-- Smooth pitched terracotta roofs over central block and both wings
	local roofs = P.model(school, "Roofs")
	buildPitchedRoof(roofs, "MainRoof", Vector3.new(CX, ROOF_MAIN_Y, -73.5), 45.6, 32.8, 6.6)
	buildPitchedRoof(roofs, "LeftWingRoof", Vector3.new(30.8, ROOF_WING_Y, -73.5), 23.2, 32.2, 5.4)
	buildPitchedRoof(roofs, "RightWingRoof", Vector3.new(97.2, ROOF_WING_Y, -73.5), 23.2, 32.2, 5.4)
end

-- === INTERIOR FURNITURE HELPERS ===

local function addStudentDesk(parent: Instance, pos: Vector3, yawDeg: number)
	local m = P.model(parent, "StudentDesk")
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	-- Dougherty Valley birch desktop + steel under-desk bookbox + dark metal legs
	box(m, "DeskTop", Vector3.new(2.85, 0.2, 1.85), cf * CFrame.new(0, 2.38, 0), WOOD_LIGHT, Enum.Material.Wood, nil, true)
	trim(m, "BookBox", Vector3.new(2.3, 0.42, 1.4), cf * CFrame.new(0, 2.08, 0), CHROME, Enum.Material.Metal)
	for _, dx in { -1.15, 1.15 } do
		for _, dz in { -0.7, 0.7 } do
			trim(m, "DeskLeg", Vector3.new(0.15, 2.28, 0.15), cf * CFrame.new(dx, 1.14, dz), IRON, Enum.Material.Metal)
		end
	end
	trim(m, "ExamSheet", Vector3.new(0.95, 0.05, 0.72), cf * CFrame.new(-0.15, 2.51, 0.05), WHITE)
	-- Navy student chair with brushed chrome legs tucked neatly behind desk (+Z in local space)
	trim(m, "ChairSeat", Vector3.new(1.5, 0.18, 1.4), cf * CFrame.new(0, 1.38, 1.25), LOCKER_STEEL, Enum.Material.SmoothPlastic)
	trim(m, "ChairBack", Vector3.new(1.5, 1.25, 0.18), cf * CFrame.new(0, 2.1, 1.88), LOCKER_STEEL, Enum.Material.SmoothPlastic)
	for _, dx in { -0.62, 0.62 } do
		trim(m, "ChairLegF", Vector3.new(0.13, 1.35, 0.13), cf * CFrame.new(dx, 0.68, 0.68), CHROME, Enum.Material.Metal)
		trim(m, "ChairLegB", Vector3.new(0.13, 2.58, 0.13), cf * CFrame.new(dx, 1.29, 1.85), CHROME, Enum.Material.Metal)
	end
end

local function addYellowChair(parent: Instance, pos: Vector3, yawDeg: number)
	local m = P.model(parent, "YellowStudyChair")
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	trim(m, "Seat", Vector3.new(1.55, 0.2, 1.45), cf * CFrame.new(0, 1.4, 0), YELLOW_CHAIR, Enum.Material.SmoothPlastic)
	trim(m, "Back", Vector3.new(1.55, 1.35, 0.2), cf * CFrame.new(0, 2.15, 0.65), YELLOW_CHAIR, Enum.Material.SmoothPlastic)
	for _, dx in { -0.62, 0.62 } do
		for _, dz in { -0.56, 0.56 } do
			trim(m, "Leg", Vector3.new(0.13, 1.38, 0.13), cf * CFrame.new(dx, 0.69, dz), CHROME, Enum.Material.Metal)
		end
	end
end

local function addWoodDoorFrame(parent: Instance, x: number, zCenter: number, floorY: number, openWidth: number, openHeight: number, plaqueText: string, plaqueFace: Enum.NormalId)
	local m = P.model(parent, "WoodDoorFrame")
	local jambThick = 0.34
	local depth = 0.96
	trim(m, "JambSouth", Vector3.new(depth, openHeight, jambThick), CFrame.new(x, floorY + openHeight * 0.5, zCenter + openWidth * 0.5), WOOD_FRAME, Enum.Material.Wood)
	trim(m, "JambNorth", Vector3.new(depth, openHeight, jambThick), CFrame.new(x, floorY + openHeight * 0.5, zCenter - openWidth * 0.5), WOOD_FRAME, Enum.Material.Wood)
	trim(m, "Header", Vector3.new(depth, 0.38, openWidth + jambThick * 2), CFrame.new(x, floorY + openHeight + 0.19, zCenter), WOOD_FRAME, Enum.Material.Wood)
	local offsetX = if plaqueFace == Enum.NormalId.Right then 0.52 else -0.52
	local plaque = trim(m, "RoomPlaque", Vector3.new(0.14, 1.05, 4.8), CFrame.new(x + offsetX, floorY + openHeight + 1.05, zCenter), LOCKER_STEEL)
	addSurfaceText(plaque, plaqueFace, plaqueText, WHITE, 46, INK)
end

local function addLockerBank(parent: Instance, bankName: string, startX: number, floorY: number, zPos: number, count: number, startNum: number)
	local bank = P.model(parent, bankName)
	local lockerW = 1.48
	local totalW = count * lockerW
	local midX = startX + totalW * 0.5
	box(bank, "LockerBase", Vector3.new(totalW + 0.2, 0.45, 1.48), CFrame.new(midX, floorY + 0.225, zPos), COVE_BASE, Enum.Material.SmoothPlastic, nil, true)
	box(bank, "LockerBody", Vector3.new(totalW, 6.4, 1.42), CFrame.new(midX, floorY + 3.65, zPos), LOCKER_STEEL, Enum.Material.Metal, nil, true)
	trim(bank, "LockerTopTrim", Vector3.new(totalW + 0.3, 0.32, 1.56), CFrame.new(midX, floorY + 7.0, zPos), WOOD_FRAME, Enum.Material.Wood)
	for i = 0, count - 1 do
		local lx = startX + (i + 0.5) * lockerW
		trim(bank, "Seam", Vector3.new(0.05, 6.3, 0.06), CFrame.new(lx - lockerW * 0.5, floorY + 3.65, zPos + 0.72), LOCKER_DARK)
		trim(bank, "VentTop", Vector3.new(0.88, 0.36, 0.06), CFrame.new(lx, floorY + 5.95, zPos + 0.72), LOCKER_DARK)
		trim(bank, "VentLow", Vector3.new(0.88, 0.32, 0.06), CFrame.new(lx, floorY + 1.35, zPos + 0.72), LOCKER_DARK)
		trim(bank, "Handle", Vector3.new(0.14, 0.52, 0.12), CFrame.new(lx + 0.46, floorY + 3.8, zPos + 0.75), CHROME, Enum.Material.Metal)
		local plate = trim(bank, "NumPlate", Vector3.new(0.46, 0.24, 0.05), CFrame.new(lx, floorY + 6.42, zPos + 0.72), WHITE)
		if i % 2 == 0 then
			addSurfaceText(plate, Enum.NormalId.Back, tostring(startNum + i), INK, 64)
		end
	end
end

local function addBookshelf(parent: Instance, cf: CFrame, width: number, height: number)
	local m = P.model(parent, "Bookshelf")
	box(m, "BackPanel", Vector3.new(width, height, 0.25), cf * CFrame.new(0, height * 0.5, -0.52), WOOD_DARK, Enum.Material.Wood, nil, true)
	box(m, "SideLeft", Vector3.new(0.28, height, 1.3), cf * CFrame.new(-width * 0.5 + 0.14, height * 0.5, 0), WOOD_DARK, Enum.Material.Wood, nil, true)
	box(m, "SideRight", Vector3.new(0.28, height, 1.3), cf * CFrame.new(width * 0.5 - 0.14, height * 0.5, 0), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(m, "TopCap", Vector3.new(width + 0.2, 0.28, 1.45), cf * CFrame.new(0, height + 0.1, 0.04), WOOD_DARK, Enum.Material.Wood)
	trim(m, "BasePlinth", Vector3.new(width, 0.55, 1.3), cf * CFrame.new(0, 0.28, 0), WOOD_DARK, Enum.Material.Wood)
	local bookPalette = {
		Color3.fromRGB(214, 78, 72),
		Color3.fromRGB(68, 134, 198),
		Color3.fromRGB(238, 188, 62),
		Color3.fromRGB(88, 168, 98),
		Color3.fromRGB(154, 96, 186),
	}
	for s = 1, 3 do
		local sy = 1.15 + (s - 1) * ((height - 1.75) / 3)
		trim(m, "Shelf", Vector3.new(width - 0.52, 0.18, 1.18), cf * CFrame.new(0, sy, 0.05), WOOD_LIGHT, Enum.Material.Wood)
		local cols = math.max(4, math.floor((width - 0.9) / 1.15))
		for b = 1, cols do
			local bx = -width * 0.5 + 0.55 + (b - 0.5) * ((width - 1.1) / cols)
			local bh = 0.95 + ((s + b) % 3) * 0.18
			local col = bookPalette[((s * 3 + b) % #bookPalette) + 1]
			trim(m, "Book", Vector3.new(0.84, bh, 0.88), cf * CFrame.new(bx, sy + 0.1 + bh * 0.5, 0.12), col)
		end
	end
end

local function addCeilingLight(parent: Instance, pos: Vector3)
	trim(parent, "LightHousing", Vector3.new(6.8, 0.18, 1.65), CFrame.new(pos + Vector3.new(0, 0.06, 0)), CHROME, Enum.Material.Metal)
	local panel = trim(parent, "CeilingLight", Vector3.new(6.5, 0.14, 1.35), CFrame.new(pos), Color3.fromRGB(255, 250, 238), Enum.Material.Neon)
	local pt = Instance.new("PointLight")
	pt.Color = Color3.fromRGB(255, 248, 234)
	pt.Brightness = 0.85
	pt.Range = 24
	pt.Shadows = true
	pt.Parent = panel
end

local function addStandardClassroom(
	parent: Instance,
	name: string,
	originX: number,
	centerZ: number,
	floorY: number,
	boardTitle: string,
	_boardColor: Color3,
	faceEast: boolean
)
	local room = P.model(parent, name)
	local dir = if faceEast then 1 else -1
	local boardX = originX - dir * 9.8
	local boardFace = if faceEast then Enum.NormalId.Right else Enum.NormalId.Left

	-- Dougherty Valley broad aluminum-framed whiteboard with marker tray & dry-erase markers
	trim(room, "WhiteboardFrame", Vector3.new(0.28, 4.9, 11.4), CFrame.new(boardX, floorY + 5.6, centerZ), CHROME, Enum.Material.Metal)
	local board = trim(room, "Whiteboard", Vector3.new(0.22, 4.4, 10.9), CFrame.new(boardX + dir * 0.1, floorY + 5.6, centerZ), WHITEBOARD, Enum.Material.SmoothPlastic)
	addSurfaceText(board, boardFace, boardTitle, INK, 30, nil, Enum.TextXAlignment.Center)
	trim(room, "MarkerTray", Vector3.new(0.42, 0.16, 10.9), CFrame.new(boardX + dir * 0.28, floorY + 3.32, centerZ), CHROME, Enum.Material.Metal)
	trim(room, "MarkerRed", Vector3.new(0.14, 0.14, 0.65), CFrame.new(boardX + dir * 0.36, floorY + 3.45, centerZ - 1.2), US_RED)
	trim(room, "MarkerBlue", Vector3.new(0.14, 0.14, 0.65), CFrame.new(boardX + dir * 0.36, floorY + 3.45, centerZ - 0.3), LOCKER_STEEL)
	trim(room, "MarkerBlack", Vector3.new(0.14, 0.14, 0.65), CFrame.new(boardX + dir * 0.36, floorY + 3.45, centerZ + 0.6), INK)

	-- Warm wood teacher desk with desktop workstation monitor & exam binder
	local tDeskX = boardX + dir * 3.4
	box(room, "TeacherDesk", Vector3.new(2.5, 2.7, 5.0), CFrame.new(tDeskX, floorY + 1.35, centerZ), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(room, "TeacherDeskTop", Vector3.new(2.85, 0.22, 5.3), CFrame.new(tDeskX, floorY + 2.78, centerZ), WOOD_FRAME, Enum.Material.Wood)
	trim(room, "TeacherMonitor", Vector3.new(0.16, 1.2, 1.85), CFrame.new(tDeskX - dir * 0.4, floorY + 3.65, centerZ - 1.1), INK)
	trim(room, "TeacherScreen", Vector3.new(0.18, 1.0, 1.65), CFrame.new(tDeskX - dir * 0.36, floorY + 3.65, centerZ - 1.1), SCREEN_BLUE, Enum.Material.Neon)
	trim(room, "ExamBinder", Vector3.new(1.05, 0.48, 1.35), CFrame.new(tDeskX + dir * 0.2, floorY + 3.12, centerZ + 1.35), LOCKER_STEEL)

	-- 6 Student desks (2 rows × 3 columns, ~1.2x spacious room layout with clear central aisle)
	local deskYaw = if faceEast then 90 else -90
	for _, r in { 1, 2 } do
		local dx = boardX + dir * (7.8 + (r - 1) * 4.8)
		for _, dz in { -4.4, 0, 4.4 } do
			addStudentDesk(room, Vector3.new(dx, floorY, centerZ + dz), deskYaw)
		end
	end
end

-- Build the grand 2-story interior: Floor 1 (Atrium + Staircase + 4 rooms) & Floor 2 (Balcony + 4 rooms).
local function buildInterior(school: Model)
	local interior = P.model(school, "Interior")

	-- === FLOOR SLABS & CEILINGS ===
	-- Ground floor marble finish strip (solid foundation sits at FLOOR1_Y = 2.0)
	trim(interior, "Floor1Finish", Vector3.new(86.8, 0.06, 29.8), CFrame.new(CX, FLOOR1_Y + 0.03, -73.5), FLOOR_LIGHT, Enum.Material.Marble)
	-- St. Bede terrazzo corridor runner bands with crisp twin inlay lines (Floor 1 & Floor 2)
	trim(interior, "Floor1CorridorBand", Vector3.new(85.0, 0.07, 4.2), CFrame.new(CX, FLOOR1_Y + 0.04, -73.5), FLOOR_TAN, Enum.Material.Marble)
	trim(interior, "Floor1InlayN", Vector3.new(85.0, 0.075, 0.22), CFrame.new(CX, FLOOR1_Y + 0.045, -75.65), TERRAZZO_INLAY, Enum.Material.Marble)
	trim(interior, "Floor1InlayS", Vector3.new(85.0, 0.075, 0.22), CFrame.new(CX, FLOOR1_Y + 0.045, -71.35), TERRAZZO_INLAY, Enum.Material.Marble)

	-- Second Floor structural slab (top = FLOOR2_Y = 14.5) leaving a grand open atrium stairwell opening at X: 54..74, Z: -85..-69
	-- Left wing Floor 2 slab (X: 20.5..54.0, Z: -88.5..-58.5)
	box(interior, "Floor2Left", Vector3.new(33.5, 0.55, 30.0), CFrame.new(37.25, FLOOR2_Y - 0.275, -73.5), FLOOR_LIGHT, Enum.Material.Marble, nil, true)
	-- Right wing Floor 2 slab (X: 74.0..107.5, Z: -88.5..-58.5)
	box(interior, "Floor2Right", Vector3.new(33.5, 0.55, 30.0), CFrame.new(90.75, FLOOR2_Y - 0.275, -73.5), FLOOR_LIGHT, Enum.Material.Marble, nil, true)
	-- Front balcony bridge (X: 54.0..74.0, Z: -69.0..-58.5)
	box(interior, "Floor2FrontBridge", Vector3.new(20.0, 0.55, 10.5), CFrame.new(CX, FLOOR2_Y - 0.275, -63.75), FLOOR_LIGHT, Enum.Material.Marble, nil, true)
	-- Rear upper landing at top of grand staircase (X: 54.0..74.0, Z: -88.5..-84.5)
	box(interior, "Floor2RearLanding", Vector3.new(20.0, 0.55, 4.0), CFrame.new(CX, FLOOR2_Y - 0.275, -86.5), FLOOR_LIGHT, Enum.Material.Marble, nil, true)

	-- Top ceilings above Floor 2
	box(interior, "CeilingMain", Vector3.new(43.2, 0.45, 30.0), CFrame.new(CX, 26.2, -73.5), CEILING_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	box(interior, "CeilingLeft", Vector3.new(21.6, 0.45, 30.0), CFrame.new(31.2, 24.8, -73.5), CEILING_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	box(interior, "CeilingRight", Vector3.new(21.6, 0.45, 30.0), CFrame.new(96.8, 24.8, -73.5), CEILING_LIGHT, Enum.Material.SmoothPlastic, nil, false)

	-- Interior lighting across both floors
	for _, fy in { FLOOR2_Y - 0.7, 24.5 } do
		for _, lx in { 31.0, 50.0, 78.0, 97.0 } do
			for _, lz in { -65.5, -81.5 } do
				addCeilingLight(interior, Vector3.new(lx, fy, lz))
			end
		end
	end
	addCeilingLight(interior, Vector3.new(CX, 25.8, -74.0))

	-- === GRAND CENTRAL STAIRCASE (Floor 1 Y=2.0 -> Floor 2 Y=14.5, 24 gentle 0.52-stud steps) ===
	local stairs = P.model(interior, "GrandStaircase")
	local stepCount = 24
	local totalRise = FLOOR2_Y - FLOOR1_Y -- 12.5 studs
	local stepH = totalRise / stepCount -- ~0.52 studs (smooth R15 auto-step, zero jumping!)
	local stepD = 0.65
	local startZ = -69.6
	for i = 1, stepCount do
		local sy = FLOOR1_Y + (i - 0.5) * stepH
		local sz = startZ - (i - 0.5) * stepD
		box(stairs, "Step" .. tostring(i), Vector3.new(10.0, stepH + 0.08, stepD + 0.08), CFrame.new(CX, sy, sz), CREAM, Enum.Material.Concrete, nil, true)
	end
	-- Sloped cream stair stringers / handrails flanking the staircase
	local stairLen = math.sqrt((stepCount * stepD) ^ 2 + totalRise ^ 2)
	local stairPitch = math.atan2(totalRise, stepCount * stepD)
	local stairMidZ = startZ - (stepCount * stepD) * 0.5
	local stairMidY = FLOOR1_Y + totalRise * 0.5
	for _, side in { -1, 1 } do
		local rx = CX + side * 5.2
		box(stairs, "StairWall", Vector3.new(0.45, 2.6, stairLen), CFrame.new(rx, stairMidY + 0.9, stairMidZ) * CFrame.Angles(stairPitch, 0, 0), CREAM_WARM, Enum.Material.SmoothPlastic, nil, true)
		trim(stairs, "StairRail", Vector3.new(0.62, 0.28, stairLen + 0.4), CFrame.new(rx, stairMidY + 2.3, stairMidZ) * CFrame.Angles(stairPitch, 0, 0), WOOD_DARK, Enum.Material.Wood)
	end

	-- Floor 2 Atrium Balcony Guardrails (around the stairwell opening X: 54..74, Z: -84.5..-69.0)
	local rails = P.model(interior, "Floor2Railings")
	-- Front balcony rail overlooking stairs/lobby
	box(rails, "RailFront", Vector3.new(20.0, 2.8, 0.35), CFrame.new(CX, FLOOR2_Y + 1.4, -69.1), CREAM_WARM, Enum.Material.SmoothPlastic, nil, true)
	trim(rails, "RailFrontCap", Vector3.new(20.4, 0.25, 0.55), CFrame.new(CX, FLOOR2_Y + 2.9, -69.1), WOOD_DARK, Enum.Material.Wood)
	-- Left & right stairwell side rails
	for _, rx in { 54.1, 73.9 } do
		box(rails, "RailSide", Vector3.new(0.35, 2.8, 15.6), CFrame.new(rx, FLOOR2_Y + 1.4, -76.8), CREAM_WARM, Enum.Material.SmoothPlastic, nil, true)
		trim(rails, "RailSideCap", Vector3.new(0.55, 0.25, 16.0), CFrame.new(rx, FLOOR2_Y + 2.9, -76.8), WOOD_DARK, Enum.Material.Wood)
	end

	-- === INTERIOR PARTITION WALLS WITH WIDE 7-STUD OPEN DOORWAYS (BOTH FLOORS) ===
	local function buildWingPartitions(floorY: number, height: number, tag: string, plaques: { leftFront: string, leftBack: string, rightFront: string, rightBack: string })
		local p = P.model(interior, "Partitions_" .. tag)
		-- East-west divider between front wing room (Z:-73..-58.5) and back wing room (Z:-88.5..-74)
		for _, wx in { 31.0, 97.0 } do
			box(p, "MidDivider", Vector3.new(21.2, height, 0.7), CFrame.new(wx, floorY + height * 0.5, -73.5), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
		end
		-- North-south hallway walls at X = 42.0 and X = 86.0 with wide open doorways into front (-65.5) & back (-81.5) rooms
		for _, hx in { 42.0, 86.0 } do
			box(p, "HallWallFront", Vector3.new(0.75, height, 3.8), CFrame.new(hx, floorY + height * 0.5, -60.4), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
			box(p, "HallWallMid", Vector3.new(0.75, height, 8.6), CFrame.new(hx, floorY + height * 0.5, -73.5), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
			box(p, "HallWallBack", Vector3.new(0.75, height, 3.8), CFrame.new(hx, floorY + height * 0.5, -86.6), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
			for _, dz in { -65.7, -81.3 } do
				box(p, "DoorHeader", Vector3.new(0.82, height - 8.4, 7.2), CFrame.new(hx, floorY + 8.4 + (height - 8.4) * 0.5, dz), WALL_INT, Enum.Material.SmoothPlastic, nil, false)
				local face = if hx == 42.0 then Enum.NormalId.Right else Enum.NormalId.Left
				local text = if hx == 42.0
					then (if dz > -73.5 then plaques.leftFront else plaques.leftBack)
					else (if dz > -73.5 then plaques.rightFront else plaques.rightBack)
				addWoodDoorFrame(p, hx, dz, floorY, 7.0, 8.2, text, face)
			end
		end
	end
	buildWingPartitions(FLOOR1_Y, 12.0, "F1", {
		leftFront = "ROOM 101 · MATHS",
		leftBack = "ROOM 102 · SCIENCE",
		rightFront = "SCHOOL LIBRARY",
		rightBack = "ART & MUSIC",
	})
	buildWingPartitions(FLOOR2_Y, 10.5, "F2", {
		leftFront = "ROOM 201 · ENGLISH",
		leftBack = "COMPUTER LAB",
		rightFront = "ROOM 203 · HISTORY",
		rightBack = "PRINCIPAL'S OFFICE",
	})

	-- === FLOOR 1: BURGES-INSPIRED GRAND RECEPTION LOBBY ===
	local lobby = P.model(interior, "Floor1_Lobby")
	-- Terrazzo entrance inlay + dark welcome mat leading straight to the grand staircase
	trim(lobby, "ReceptionInlay", Vector3.new(13.2, 0.05, 9.8), CFrame.new(CX, FLOOR1_Y + 0.05, -63.8), FLOOR_TAN, Enum.Material.Marble)
	trim(lobby, "ReceptionBorder", Vector3.new(13.6, 0.04, 10.2), CFrame.new(CX, FLOOR1_Y + 0.04, -63.8), TERRAZZO_INLAY, Enum.Material.Marble)
	trim(lobby, "WelcomeMat", Vector3.new(8.8, 0.07, 2.8), CFrame.new(CX, FLOOR1_Y + 0.07, -59.8), LOCKER_DARK, Enum.Material.Fabric)

	-- Burges-style staffed reception desk on left side of lobby (leaving wide clear path to grand staircase)
	local rDesk = P.model(lobby, "ReceptionDesk")
	local rx0, rz0 = 50.5, -66.8
	box(rDesk, "DeskBase", Vector3.new(9.0, 3.1, 2.4), CFrame.new(rx0, FLOOR1_Y + 1.55, rz0), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(rDesk, "DeskToeKick", Vector3.new(8.8, 0.35, 2.52), CFrame.new(rx0, FLOOR1_Y + 0.18, rz0), COVE_BASE)
	for i = -4, 4 do
		trim(rDesk, "WoodSlat", Vector3.new(0.72, 2.5, 0.16), CFrame.new(rx0 + i * 0.94, FLOOR1_Y + 1.65, rz0 + 1.24), WOOD_FRAME, Enum.Material.WoodPlanks)
	end
	trim(rDesk, "CounterTop", Vector3.new(9.4, 0.24, 2.8), CFrame.new(rx0, FLOOR1_Y + 3.18, rz0), WHITE, Enum.Material.Marble)
	trim(rDesk, "TransactionLedge", Vector3.new(6.2, 0.22, 0.92), CFrame.new(rx0, FLOOR1_Y + 3.85, rz0 + 0.95), WOOD_LIGHT, Enum.Material.Wood)
	trim(rDesk, "LedgeSupportL", Vector3.new(0.22, 0.58, 0.55), CFrame.new(rx0 - 2.8, FLOOR1_Y + 3.5, rz0 + 0.95), CHROME, Enum.Material.Metal)
	trim(rDesk, "LedgeSupportR", Vector3.new(0.22, 0.58, 0.55), CFrame.new(rx0 + 2.8, FLOOR1_Y + 3.5, rz0 + 0.95), CHROME, Enum.Material.Metal)
	-- Desktop workstation on reception desk
	trim(rDesk, "MonitorStand", Vector3.new(0.85, 0.55, 0.45), CFrame.new(rx0 - 1.8, FLOOR1_Y + 3.52, rz0 - 0.1), INK)
	trim(rDesk, "MonitorFrame", Vector3.new(2.2, 1.35, 0.16), CFrame.new(rx0 - 1.8, FLOOR1_Y + 4.35, rz0 - 0.1), INK)
	trim(rDesk, "MonitorScreen", Vector3.new(2.0, 1.15, 0.18), CFrame.new(rx0 - 1.8, FLOOR1_Y + 4.35, rz0 - 0.18), SCREEN_BLUE, Enum.Material.Neon)
	trim(rDesk, "Keyboard", Vector3.new(1.5, 0.08, 0.55), CFrame.new(rx0 - 1.8, FLOOR1_Y + 3.34, rz0 - 0.7), INK)
	trim(rDesk, "DeskPhone", Vector3.new(0.65, 0.28, 0.72), CFrame.new(rx0 + 1.4, FLOOR1_Y + 3.42, rz0 - 0.35), INK)
	trim(rDesk, "SignInBinder", Vector3.new(1.1, 0.14, 0.85), CFrame.new(rx0 + 1.8, FLOOR1_Y + 4.02, rz0 + 0.95), LOCKER_STEEL)
	trim(rDesk, "StaffChairBase", Vector3.new(1.4, 0.16, 1.4), CFrame.new(rx0 - 0.5, FLOOR1_Y + 0.18, rz0 - 1.8), INK)
	P.cylinder(rDesk, "StaffChairStem", Vector3.new(0.22, 1.3, 0.22), CFrame.new(rx0 - 0.5, FLOOR1_Y + 0.85, rz0 - 1.8), CHROME, Enum.Material.Metal, nil, false)
	trim(rDesk, "StaffChairSeat", Vector3.new(1.65, 0.24, 1.55), CFrame.new(rx0 - 0.5, FLOOR1_Y + 1.55, rz0 - 1.8), LOCKER_STEEL, Enum.Material.Fabric)
	trim(rDesk, "StaffChairBack", Vector3.new(1.6, 1.75, 0.24), CFrame.new(rx0 - 0.5, FLOOR1_Y + 2.55, rz0 - 2.48), LOCKER_STEEL, Enum.Material.Fabric)

	-- PENCILBROOK SCHOOL · RECEPTION navy & warm-wood framed bulkhead on the Floor 2 Front Balcony facing the entrance
	local crest = trim(lobby, "SchoolCrestBoard", Vector3.new(14.4, 2.7, 0.26), CFrame.new(CX, FLOOR2_Y + 1.4, -68.8), LOCKER_STEEL)
	trim(lobby, "SchoolCrestFrame", Vector3.new(14.9, 3.1, 0.2), CFrame.new(CX, FLOOR2_Y + 1.4, -68.88), WOOD_FRAME, Enum.Material.WoodPlanks)
	addSurfaceText(crest, Enum.NormalId.Back, "PENCILBROOK SCHOOL · RECEPTION", WHITE, 42, INK)

	-- Potted lobby plants framing the front entrance interior
	for _, px in { 56.2, 71.8 } do
		P.cylinder(lobby, "PlanterPot", Vector3.new(1.5, 1.7, 1.5), CFrame.new(px, FLOOR1_Y + 0.85, -59.5), FLOOR_TAN, Enum.Material.Concrete, nil, true)
		P.ball(lobby, "PlantFoliage", 2.1, CFrame.new(px, FLOOR1_Y + 2.5, -59.5), SHRUB, Enum.Material.Grass, nil, false)
	end

	-- Glass Trophy Display Case on right side of lobby
	box(lobby, "TrophyBase", Vector3.new(5.8, 2.4, 1.8), CFrame.new(77.5, FLOOR1_Y + 1.2, -67.5), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(lobby, "TrophyGlass", Vector3.new(5.6, 4.2, 1.5), CFrame.new(77.5, FLOOR1_Y + 4.5, -67.5), GLASS_EXT, Enum.Material.Glass, 0.6)
	trim(lobby, "TrophyTop", Vector3.new(6.0, 0.35, 1.9), CFrame.new(77.5, FLOOR1_Y + 6.7, -67.5), WOOD_DARK, Enum.Material.Wood)
	P.cylinder(lobby, "TrophyCup", Vector3.new(1.3, 1.5, 1.3), CFrame.new(77.5, FLOOR1_Y + 4.1, -67.5), GOLD, Enum.Material.Metal, nil, false)
	P.cylinder(lobby, "TrophyStem", Vector3.new(0.36, 0.85, 0.36), CFrame.new(77.5, FLOOR1_Y + 3.0, -67.5), GOLD, Enum.Material.Metal, nil, false)
	trim(lobby, "TrophyPlinth", Vector3.new(1.15, 0.45, 1.15), CFrame.new(77.5, FLOOR1_Y + 2.6, -67.5), INK)

	-- School Lockers along both Ground & Upper Hallway walls
	-- St. Bede recessed navy steel locker banks on Ground & Upper Corridor back walls + Notice Board
	addLockerBank(lobby, "F1_LockerBankWest", 43.2, FLOOR1_Y, -87.6, 6, 101)
	addLockerBank(lobby, "F1_LockerBankEast", 75.8, FLOOR1_Y, -87.6, 6, 107)
	addLockerBank(lobby, "F2_LockerBankWest", 43.2, FLOOR2_Y, -87.6, 6, 201)
	addLockerBank(lobby, "F2_LockerBankEast", 75.8, FLOOR2_Y, -87.6, 6, 207)
	-- Central Notice Board on the Floor 2 upper landing wall
	trim(lobby, "NoticeFrame", Vector3.new(7.4, 4.2, 0.24), CFrame.new(CX, FLOOR2_Y + 4.8, -88.25), WOOD_FRAME, Enum.Material.Wood)
	local notice = trim(lobby, "NoticeBoard", Vector3.new(6.8, 3.6, 0.2), CFrame.new(CX, FLOOR2_Y + 4.8, -88.15), Color3.fromRGB(186, 148, 102), Enum.Material.Fabric)
	addSurfaceText(notice, Enum.NormalId.Back, "PENCILBROOK NOTICE BOARD\nMATHS EXAM · ROOM 101\nLIBRARY · ROOM 103", WHITE, 32, INK)

	-- === FLOOR 1 ROOMS (4 rooms, ~1.2x previous classroom size) ===
	-- Room 101 (Front-Left): Dougherty Valley Maths Classroom
	addStandardClassroom(interior, "F1_MathsClassroom", 31.0, -65.8, FLOOR1_Y, "MATHS EXAM  •  ROOM 101\n2x + 6 = 14   |   A² + B² = C²\nEXAM FEEDBACK & SCORE BOARD", WHITEBOARD, true)

	-- Room 102 (Back-Left): Science Lab
	local sci = P.model(interior, "F1_ScienceLab")
	trim(sci, "LabBoardFrame", Vector3.new(0.32, 4.6, 10.2), CFrame.new(21.2, FLOOR1_Y + 5.6, -81.2), WOOD, Enum.Material.Wood)
	local sBoard = trim(sci, "LabBoard", Vector3.new(0.24, 4.0, 9.6), CFrame.new(21.32, FLOOR1_Y + 5.6, -81.2), CHALKBOARD_GREEN, Enum.Material.Slate)
	addSurfaceText(sBoard, Enum.NormalId.Right, "SCIENCE LAB\nH₂O  |  E = MC²\nSAFETY FIRST", WHITE, 30)
	for _, bx in { 26.5, 34.5 } do
		for _, bz in { -78.0, -84.2 } do
			box(sci, "LabBench", Vector3.new(5.2, 2.9, 2.6), CFrame.new(bx, FLOOR1_Y + 1.45, bz), INK, Enum.Material.SmoothPlastic, nil, true)
			trim(sci, "LabTop", Vector3.new(5.4, 0.2, 2.8), CFrame.new(bx, FLOOR1_Y + 2.95, bz), STONE)
			P.cylinder(sci, "BeakerA", Vector3.new(0.45, 0.8, 0.45), CFrame.new(bx - 1.2, FLOOR1_Y + 3.45, bz), Color3.fromRGB(78, 224, 242), Enum.Material.Neon, 0.2, false)
			P.cylinder(sci, "BeakerB", Vector3.new(0.42, 0.7, 0.42), CFrame.new(bx + 0.8, FLOOR1_Y + 3.4, bz + 0.3), Color3.fromRGB(122, 236, 98), Enum.Material.Neon, 0.2, false)
		end
	end

	-- Room 103 (Front-Right): Library & Study Hall
	-- Room 103 (Front-Right): Roosevelt High School Library & Study Hall
	local lib = P.model(interior, "F1_Library")
	trim(lib, "LibraryRug", Vector3.new(11.4, 0.07, 10.2), CFrame.new(96.2, FLOOR1_Y + 0.07, -65.8), CHARCOAL_RUG, Enum.Material.Fabric)
	addBookshelf(lib, CFrame.new(106.5, FLOOR1_Y, -62.2) * CFrame.Angles(0, -math.pi * 0.5, 0), 5.6, 7.4)
	addBookshelf(lib, CFrame.new(106.5, FLOOR1_Y, -69.2) * CFrame.Angles(0, -math.pi * 0.5, 0), 5.6, 7.4)
	addBookshelf(lib, CFrame.new(96.5, FLOOR1_Y, -72.2), 10.6, 7.4)
	local libSign = trim(lib, "LibraryBanner", Vector3.new(7.4, 1.35, 0.16), CFrame.new(96.5, FLOOR1_Y + 8.6, -72.9), LOCKER_STEEL)
	addSurfaceText(libSign, Enum.NormalId.Back, "PENCILBROOK LIBRARY", WHITE, 42, INK)
	for _, tx in { 92.2, 100.2 } do
		box(lib, "StudyTable", Vector3.new(4.8, 0.22, 3.0), CFrame.new(tx, FLOOR1_Y + 2.35, -65.8), WOOD_LIGHT, Enum.Material.Wood, nil, true)
		for _, lx in { -2.0, 2.0 } do
			for _, lz in { -1.2, 1.2 } do
				trim(lib, "TableLeg", Vector3.new(0.2, 2.3, 0.2), CFrame.new(tx + lx, FLOOR1_Y + 1.15, -65.8 + lz), WOOD_DARK, Enum.Material.Wood)
			end
		end
		trim(lib, "OpenBook", Vector3.new(1.05, 0.08, 0.78), CFrame.new(tx - 0.6, FLOOR1_Y + 2.5, -65.8), WHITE)
		addYellowChair(lib, Vector3.new(tx, FLOOR1_Y, -65.8 + 1.85), 0)
		addYellowChair(lib, Vector3.new(tx, FLOOR1_Y, -65.8 - 1.85), 180)
	end

	-- Room 104 (Back-Right): Art & Music Studio
	local art = P.model(interior, "F1_ArtMusicStudio")
	local artBoard = trim(art, "ArtBoard", Vector3.new(0.24, 4.0, 9.6), CFrame.new(106.8, FLOOR1_Y + 5.6, -81.2), CREAM)
	addSurfaceText(artBoard, Enum.NormalId.Left, "ART & MUSIC STUDIO\nPAINT  •  CREATE  •  PLAY", FLAG_BLUE, 30)
	-- Central craft table with colorful paint pots
	box(art, "CraftTable", Vector3.new(8.2, 0.26, 3.8), CFrame.new(96.5, FLOOR1_Y + 2.5, -81.2), WOOD_LIGHT, Enum.Material.Wood, nil, true)
	for _, lx in { -3.6, 3.6 } do
		for _, lz in { -1.5, 1.5 } do
			trim(art, "CraftLeg", Vector3.new(0.24, 2.45, 0.24), CFrame.new(96.5 + lx, FLOOR1_Y + 1.22, -81.2 + lz), WOOD_DARK, Enum.Material.Wood)
		end
	end
	for i, col in { US_RED, FLAG_BLUE, LOCKER_YELLOW, SHRUB_LIGHT } do
		P.cylinder(art, "PaintPot", Vector3.new(0.55, 0.55, 0.55), CFrame.new(93.8 + i * 1.4, FLOOR1_Y + 2.9, -81.2), col, Enum.Material.SmoothPlastic, nil, false)
	end
	-- Upright school piano against north wall
	box(art, "PianoBody", Vector3.new(6.2, 4.4, 2.2), CFrame.new(96.5, FLOOR1_Y + 2.2, -87.4), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(art, "PianoKeys", Vector3.new(5.4, 0.22, 0.85), CFrame.new(96.5, FLOOR1_Y + 2.6, -86.0), WHITE)

	-- === FLOOR 2 ROOMS (4 full walkable 2nd-floor rooms) ===
	-- Room 201 (Front-Left): English & Reading Classroom
	addStandardClassroom(interior, "F2_EnglishClassroom", 31.0, -65.8, FLOOR2_Y, "ENGLISH CLASS\nREADING  •  WRITING\nSPELLING BEE", CHALKBOARD_GREEN, true)

	-- Room 202 (Back-Left): Computer Lab
	local comp = P.model(interior, "F2_ComputerLab")
	local cBoard = trim(comp, "TechBoard", Vector3.new(0.24, 4.0, 9.6), CFrame.new(21.32, FLOOR2_Y + 5.4, -81.2), TECH_BLUE)
	addSurfaceText(cBoard, Enum.NormalId.Right, "COMPUTER LAB\nCODING 101  •  ROBOTICS", WHITE, 30)
	for _, cx in { 26.8, 34.4 } do
		for _, cz in { -78.0, -84.2 } do
			box(comp, "CompDesk", Vector3.new(4.8, 2.4, 2.2), CFrame.new(cx, FLOOR2_Y + 1.2, cz), STONE, Enum.Material.SmoothPlastic, nil, true)
			trim(comp, "MonitorA", Vector3.new(1.6, 1.15, 0.16), CFrame.new(cx - 1.1, FLOOR2_Y + 3.1, cz), INK)
			trim(comp, "ScreenA", Vector3.new(1.4, 0.95, 0.18), CFrame.new(cx - 1.1, FLOOR2_Y + 3.1, cz + 0.03), Color3.fromRGB(92, 224, 255), Enum.Material.Neon)
			trim(comp, "MonitorB", Vector3.new(1.6, 1.15, 0.16), CFrame.new(cx + 1.1, FLOOR2_Y + 3.1, cz), INK)
			trim(comp, "ScreenB", Vector3.new(1.4, 0.95, 0.18), CFrame.new(cx + 1.1, FLOOR2_Y + 3.1, cz + 0.03), Color3.fromRGB(92, 224, 255), Enum.Material.Neon)
		end
	end

	-- Room 203 (Front-Right): History & Geography Classroom
	addStandardClassroom(interior, "F2_HistoryClassroom", 97.0, -65.8, FLOOR2_Y, "HISTORY & GEOGRAPHY\nWORLD MAP  •  TIMELINE", CHALKBOARD_GREEN, false)
	P.cylinder(interior, "HistoryGlobeStand", Vector3.new(1.2, 2.6, 1.2), CFrame.new(90.5, FLOOR2_Y + 1.3, -60.5), WOOD_DARK, Enum.Material.Wood, nil, true)
	P.ball(interior, "HistoryGlobe", 1.85, CFrame.new(90.5, FLOOR2_Y + 3.6, -60.5), Color3.fromRGB(74, 152, 214), Enum.Material.SmoothPlastic, nil, false)

	-- Room 204 (Back-Right): Principal's Office & Staff Lounge
	local office = P.model(interior, "F2_PrincipalsOffice")
	trim(office, "OfficeRug", Vector3.new(10.0, 0.08, 9.5), CFrame.new(96.5, FLOOR2_Y + 0.08, -81.2), RUG_BLUE, Enum.Material.Fabric)
	box(office, "PrincipalDesk", Vector3.new(3.2, 2.8, 6.4), CFrame.new(102.0, FLOOR2_Y + 1.4, -81.2), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(office, "PrincipalDeskTop", Vector3.new(3.6, 0.24, 6.8), CFrame.new(102.0, FLOOR2_Y + 2.88, -81.2), WOOD, Enum.Material.Wood)
	local pSign = trim(office, "PrincipalPlaque", Vector3.new(0.24, 2.6, 7.2), CFrame.new(106.8, FLOOR2_Y + 6.0, -81.2), FLAG_BLUE)
	addSurfaceText(pSign, Enum.NormalId.Left, "PRINCIPAL'S OFFICE", WHITE, 36, INK)
	-- Staff lounge sofa
	box(office, "LoungeSofaSeat", Vector3.new(6.8, 1.6, 2.6), CFrame.new(94.5, FLOOR2_Y + 0.8, -86.8), RUG_RED, Enum.Material.Fabric, nil, true)
	box(office, "LoungeSofaBack", Vector3.new(6.8, 2.2, 0.7), CFrame.new(94.5, FLOOR2_Y + 2.2, -87.8), RUG_RED, Enum.Material.Fabric, nil, true)
end

-- Remove legacy Polish.lua school overlays synchronously when Builder parents Neighbourhood to Workspace.
local function attachPostPolishCleanup(school: Model, clockTower: Model, clockFace: BasePart, clockCF: CFrame, clockSize: Vector3, signBoard: BasePart, signCF: CFrame)
	local cleaned = false
	local conn: RBXScriptConnection? = nil

	local function cleanup()
		if cleaned then
			return
		end
		cleaned = true
		if conn then
			conn:Disconnect()
			conn = nil
		end

		for _, child in school:GetChildren() do
			if child:IsA("BasePart") and (child.Name == "PitchedRoof" or child.Name == "SchoolWindow" or child.Name == "WhiteWindowBar") then
				child:Destroy()
			end
		end

		for _, child in clockTower:GetChildren() do
			if child:IsA("BasePart") and (child.Name == "ClockMinute" or child.Name == "ClockHour") then
				child:Destroy()
			end
		end
		clockFace.Size = clockSize
		clockFace.CFrame = clockCF

		local legacyGui = signBoard:FindFirstChild("FacadeLettering")
		if legacyGui then
			legacyGui:Destroy()
		end
		signBoard.CFrame = signCF
	end

	conn = school.AncestryChanged:Connect(function()
		if school:IsDescendantOf(Workspace) then
			cleanup()
		end
	end)
end

function School.build(parent: Model): Model
	local school = P.model(parent, "School")
	school:SetAttribute("TownDestination", "maths_exam")

	buildForecourt(school)
	buildExteriorShell(school)
	local signBoard, signCF = buildEntrancePavilion(school)
	local clockTower, clockFace, clockCF, clockSize = buildClockTower(school)
	buildInterior(school)

	attachPostPolishCleanup(school, clockTower, clockFace, clockCF, clockSize, signBoard, signCF)
	return school
end

return School
