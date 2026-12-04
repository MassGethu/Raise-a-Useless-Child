--!strict
-- Grand 2-story Pencilbrook High School exterior, forecourt, clock tower, and eight-room interior.
-- Preserves the maths_exam TownDestination attribute and single TownPrompt binding.

local P = require(script.Parent.Primitives)
local WallFinish = require(script.Parent.SchoolWallFinish)
local Trophies = require(script.Parent.SchoolTrophies)
local Office = require(script.Parent.SchoolPrincipalOffice)
local ArtStudio = require(script.Parent.SchoolArtStudio)

local School = {}

-- Exterior brick, cream trim, terracotta roof & American flag palette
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
local GLASS_EXT = Color3.fromRGB(192, 221, 223)
local WOOD = Color3.fromRGB(146, 98, 60)
local WOOD_DARK = Color3.fromRGB(108, 68, 40)
local WOOD_LIGHT = Color3.fromRGB(186, 138, 92)
local WOOD_FRAME = Color3.fromRGB(168, 122, 74)
local GOLD = Color3.fromRGB(236, 190, 68)
local US_RED = Color3.fromRGB(196, 36, 46)
local US_NAVY = Color3.fromRGB(26, 52, 114)
local FLAG_BLUE = Color3.fromRGB(46, 118, 214)
local IRON = Color3.fromRGB(40, 46, 56)
local LAWN = Color3.fromRGB(112, 188, 108)
local SHRUB = Color3.fromRGB(76, 152, 78)
local SHRUB_LIGHT = Color3.fromRGB(96, 174, 88)

-- Modern American high-school interior palette (St. Bede / Burges / Dougherty Valley / Roosevelt)
local WALL_INT = Color3.fromRGB(246, 244, 240)
local CEILING_LIGHT = Color3.fromRGB(234, 236, 240)
local FLOOR_BAND = Color3.fromRGB(198, 204, 214)
local LOCKER_STEEL = Color3.fromRGB(48, 78, 118)
local LOCKER_DARK = Color3.fromRGB(34, 56, 86)
local COVE_BASE = Color3.fromRGB(46, 52, 62)
local CHROME = Color3.fromRGB(196, 202, 210)
local WHITEBOARD = Color3.fromRGB(246, 248, 250)
local SCREEN_BLUE = Color3.fromRGB(108, 216, 244)
local CHARCOAL_RUG = Color3.fromRGB(72, 78, 88)
local YELLOW_CHAIR = Color3.fromRGB(244, 206, 54)
local TECH_BLUE = Color3.fromRGB(34, 68, 112)
local RUG_BLUE = Color3.fromRGB(64, 96, 142)
local RUG_RED = Color3.fromRGB(168, 76, 68)

-- Keep the entrance and lake setback fixed. The wider wings borrow space from the hall.
local CX = 63.0
local CZ = -77.5
local X_MIN = 14.0
local X_MAX = 112.0
local X_WING_L = 43.5
local X_WING_R = 82.5
local Z_BACK = -97.0
local Z_FRONT = -58.0
local Z_MID = -77.5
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

-- Real see-through divided-light window (visible cleanly from BOTH exterior and interior).
local function addRealWindow(parent: Instance, name: string, cf: CFrame, width: number, height: number, wallThick: number)
	local w = P.model(parent, name)
	-- The four rails tile the actual masonry opening; no rail extends into a pier.
	local t = 0.25
	local clearW, clearH = width-2*t, height-2*t
	local function frame(n: string, w0: number, h0: number, x: number, y: number, col: Color3)
		local part=box(w,n,Vector3.new(w0,h0,wallThick),cf*CFrame.new(x,y,0),col,Enum.Material.SmoothPlastic,nil,true)
		part.CanTouch=false
	end
	frame("FrameTop",width,t,0,(height-t)/2,WHITE)
	frame("FrameBottom",width,t,0,-(height-t)/2,CREAM)
	frame("FrameLeft",t,clearH,-(width-t)/2,0,WHITE)
	frame("FrameRight",t,clearH,(width-t)/2,0,WHITE)
	-- One flush collision plane for the whole opening. Recess the glass only on the exterior.
	local glass=box(w,"Glass",Vector3.new(clearW,clearH,0.12),cf*CFrame.new(0,0,-wallThick/2+0.06),GLASS_EXT,Enum.Material.Glass,0.79,true)
	glass.Reflectance=0.02
	glass.CastShadow=false
	glass.CanTouch=false
	-- Decorative muntins sit outside the glass. Nothing projects into the walking space.
	local function muntin(n: string, wide: number, high: number, x: number, y: number)
		local p=trim(w,n,Vector3.new(wide,high,0.10),cf*CFrame.new(x,y,-wallThick/2+0.17),WHITE)
		p.CanQuery=false; p.CanTouch=false
	end
	muntin("MullionV",0.12,clearH,0,0)
	for _,sgn in {-1,1} do muntin("MullionH",(clearW-0.12)/2,0.12,sgn*(clearW+0.12)/4,0.18) end
	-- Street-side masonry cap butts against the outer face, never against the interior liner.
	local cap=trim(w,"LintelExt",Vector3.new(width+0.48,0.32,0.24),cf*CFrame.new(0,height/2+0.17,wallThick/2+0.12),CREAM)
	cap.CanQuery=false; cap.CanTouch=false
end

-- Build a 2-story wall running along X (front or back) with REAL cut-out see-through windows on BOTH Floor 1 and Floor 2.
local function buildTwoStoryWindowedWallX(
	parent: Instance,
	name: string,
	x0: number,
	x1: number,
	z: number,
	yBottom: number,
	yTop: number,
	windowXs: { number },
	winW: number,
	outwardYawDeg: number
)
	local wall = P.model(parent, name)
	local thick = 1.15
	local totalW = x1 - x0
	local midX = (x0 + x1) * 0.5

	local w1Y, w1H = FLOOR1_Y + 5.2, 5.0
	local w2Y, w2H = FLOOR2_Y + 5.2, 5.0
	local w1Bot, w1Top = w1Y - w1H * 0.5, w1Y + w1H * 0.5
	local w2Bot, w2Top = w2Y - w2H * 0.5, w2Y + w2H * 0.5

	box(wall, "SpandrelLow", Vector3.new(totalW, w1Bot - yBottom, thick), CFrame.new(midX, (yBottom + w1Bot) * 0.5, z), BRICK, Enum.Material.Brick)
	box(wall, "SpandrelMid", Vector3.new(totalW, w2Bot - w1Top, thick), CFrame.new(midX, (w1Top + w2Bot) * 0.5, z), BRICK, Enum.Material.Brick)
	if yTop > w2Top + 0.05 then
		box(wall, "SpandrelTop", Vector3.new(totalW, yTop - w2Top, thick), CFrame.new(midX, (w2Top + yTop) * 0.5, z), BRICK, Enum.Material.Brick)
	end

	local function addPiers(bandName: string, winY: number, winH: number)
		local cursor = x0
		for i, wx in windowXs do
			local wLeft = wx - winW * 0.5
			local wRight = wx + winW * 0.5
			if wLeft > cursor + 0.05 then
				box(wall, bandName .. "Pier" .. tostring(i), Vector3.new(wLeft - cursor, winH, thick), CFrame.new((cursor + wLeft) * 0.5, winY, z), BRICK, Enum.Material.Brick)
			end
			addRealWindow(wall, bandName .. "Win" .. tostring(i), CFrame.new(wx, winY, z) * CFrame.Angles(0, math.rad(outwardYawDeg), 0), winW, winH, thick)
			cursor = wRight
		end
		if x1 > cursor + 0.05 then
			box(wall, bandName .. "PierEnd", Vector3.new(x1 - cursor, winH, thick), CFrame.new((cursor + x1) * 0.5, winY, z), BRICK, Enum.Material.Brick)
		end
	end

	addPiers("F1", w1Y, w1H)
	addPiers("F2", w2Y, w2H)
end

-- Build a 2-story outer side wall running along Z (left or right) with REAL cut-out see-through windows on BOTH Floor 1 and Floor 2.
local function buildTwoStoryWindowedWallZ(
	parent: Instance,
	name: string,
	z0: number,
	z1: number,
	x: number,
	yBottom: number,
	yTop: number,
	windowZs: { number },
	winW: number,
	outwardYawDeg: number
)
	local wall = P.model(parent, name)
	local thick = 1.15
	local totalD = z1 - z0
	local midZ = (z0 + z1) * 0.5

	local w1Y, w1H = FLOOR1_Y + 5.2, 5.0
	local w2Y, w2H = FLOOR2_Y + 5.2, 5.0
	local w1Bot, w1Top = w1Y - w1H * 0.5, w1Y + w1H * 0.5
	local w2Bot, w2Top = w2Y - w2H * 0.5, w2Y + w2H * 0.5

	box(wall, "SpandrelLow", Vector3.new(thick, w1Bot - yBottom, totalD), CFrame.new(x, (yBottom + w1Bot) * 0.5, midZ), BRICK, Enum.Material.Brick)
	box(wall, "SpandrelMid", Vector3.new(thick, w2Bot - w1Top, totalD), CFrame.new(x, (w1Top + w2Bot) * 0.5, midZ), BRICK, Enum.Material.Brick)
	if yTop > w2Top + 0.05 then
		box(wall, "SpandrelTop", Vector3.new(thick, yTop - w2Top, totalD), CFrame.new(x, (w2Top + yTop) * 0.5, midZ), BRICK, Enum.Material.Brick)
	end

	local function addPiers(bandName: string, winY: number, winH: number)
		local cursor = z0
		for i, wz in windowZs do
			local wMin = wz - winW * 0.5
			local wMax = wz + winW * 0.5
			if wMin > cursor + 0.05 then
				box(wall, bandName .. "Pier" .. tostring(i), Vector3.new(thick, winH, wMin - cursor), CFrame.new(x, winY, (cursor + wMin) * 0.5), BRICK, Enum.Material.Brick)
			end
			addRealWindow(wall, bandName .. "Win" .. tostring(i), CFrame.new(x, winY, wz) * CFrame.Angles(0, math.rad(outwardYawDeg), 0), winW, winH, thick)
			cursor = wMax
		end
		if z1 > cursor + 0.05 then
			box(wall, bandName .. "PierEnd", Vector3.new(thick, winH, z1 - cursor), CFrame.new(x, winY, (cursor + z1) * 0.5), BRICK, Enum.Material.Brick)
		end
	end

	addPiers("F1", w1Y, w1H)
	addPiers("F2", w2Y, w2H)
end

-- Smooth pitched roof with cornice eaves and ridge cap.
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

local function addOrnamentalTree(parent: Instance, pos: Vector3, scale: number)
	local tree = P.model(parent, "ForecourtTree")
	P.cylinder(tree, "Trunk", Vector3.new(1.2 * scale, 5.2 * scale, 1.2 * scale), CFrame.new(pos + Vector3.new(0, 2.6 * scale, 0)), WOOD_DARK, Enum.Material.Wood, nil, true)
	P.ball(tree, "CanopyMain", 5.6 * scale, CFrame.new(pos + Vector3.new(0, 6.4 * scale, 0)), SHRUB, Enum.Material.Grass, nil, false)
	P.ball(tree, "CanopyTop", 4.1 * scale, CFrame.new(pos + Vector3.new(1.0 * scale, 8.0 * scale, 0.6 * scale)), SHRUB_LIGHT, Enum.Material.Grass, nil, false)
	P.ball(tree, "CanopySide", 3.9 * scale, CFrame.new(pos + Vector3.new(-1.1 * scale, 6.8 * scale, -0.7 * scale)), SHRUB, Enum.Material.Grass, nil, false)
end

-- Tall American flagpole on the left forecourt lawn (13 stripes + navy canton + white stars on both faces).
local function buildAmericanFlagpole(parent: Instance, pos: Vector3)
	local m = P.model(parent, "Flagpole")
	box(m, "PedestalBase", Vector3.new(3.0, 0.6, 3.0), CFrame.new(pos + Vector3.new(0, 0.3, 0)), STONE, Enum.Material.Concrete, nil, true)
	trim(m, "PedestalCap", Vector3.new(2.2, 0.42, 2.2), CFrame.new(pos + Vector3.new(0, 0.8, 0)), CREAM)
	P.cylinder(m, "Pole", Vector3.new(0.36, 25.0, 0.36), CFrame.new(pos + Vector3.new(0, 13.4, 0)), WHITE, Enum.Material.Metal, nil, false)
	P.ball(m, "Finial", 0.85, CFrame.new(pos + Vector3.new(0, 26.2, 0)), GOLD, Enum.Material.Metal, nil, false)

	local flagW = 6.2
	local stripeH = 0.26
	local flagTopY = pos.Y + 25.0
	local flagStartX = pos.X + 0.22
	local cantonW = flagW * 0.42
	local cantonH = stripeH * 7

	for i = 1, 13 do
		local isRed = (i % 2 == 1)
		local sy = flagTopY - (i - 0.5) * stripeH
		local isShort = (i <= 7)
		local sw = if isShort then (flagW - cantonW) else flagW
		local sx = if isShort then (flagStartX + cantonW + sw * 0.5) else (flagStartX + flagW * 0.5)
		trim(m, "FlagStripe" .. tostring(i), Vector3.new(sw, stripeH, 0.14), CFrame.new(sx, sy, pos.Z), if isRed then US_RED else WHITE)
	end

	local cantonCX = flagStartX + cantonW * 0.5
	local cantonCY = flagTopY - cantonH * 0.5
	local canton = trim(m, "FlagCanton", Vector3.new(cantonW, cantonH, 0.16), CFrame.new(cantonCX, cantonCY, pos.Z), US_NAVY)
	for _, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
		addSurfaceText(canton, face, "★ ★ ★ ★ ★\n ★ ★ ★ ★ \n★ ★ ★ ★ ★\n ★ ★ ★ ★ ", WHITE, 60)
	end
end

-- Forecourt between Z = -58.0 and Z = -47.2 (clear of ParkStreet at Z = -47.0).
local function buildForecourt(parent: Model)
	local fc = P.model(parent, "Forecourt")

	box(fc, "ForecourtPlaza", Vector3.new(24.0, 0.28, 7.0), CFrame.new(CX, 0.48, -52.9), STONE, Enum.Material.Concrete, nil, true)
	box(fc, "FrontSidewalk", Vector3.new(98.0, 0.26, 2.2), CFrame.new(CX, 0.49, -48.3), STONE, Enum.Material.Concrete, nil, true)
	for _, z in { -50.2, -51.4 } do
		trim(fc, "PaverBand", Vector3.new(22.6, 0.04, 0.42), CFrame.new(CX, 0.64, z), STONE_DARK, Enum.Material.Cobblestone)
	end

	for _, side in { -1, 1 } do
		local lx = CX + side * 30.5
		box(fc, "ForecourtLawn", Vector3.new(37.0, 0.24, 8.4), CFrame.new(lx, 0.46, -53.6), LAWN, Enum.Material.Grass, nil, true)
		trim(fc, "LawnCurbFront", Vector3.new(37.2, 0.22, 0.35), CFrame.new(lx, 0.62, -49.4), CREAM_WARM, Enum.Material.Concrete)
		trim(fc, "LawnCurbInner", Vector3.new(0.35, 0.22, 8.4), CFrame.new(CX + side * 12.1, 0.62, -53.6), CREAM_WARM, Enum.Material.Concrete)
	end

	-- 3-step entrance staircase rising from Y = 0.62 to porch Y = 2.00
	box(fc, "Step1", Vector3.new(18.0, 0.46, 1.25), CFrame.new(CX, 0.85, -52.675), CREAM, Enum.Material.Concrete, nil, true)
	box(fc, "Step2", Vector3.new(18.0, 0.92, 1.25), CFrame.new(CX, 1.08, -53.925), CREAM, Enum.Material.Concrete, nil, true)
	box(fc, "PorchLanding", Vector3.new(20.0, 1.4, 3.45), CFrame.new(CX, 1.3, -56.275), CREAM, Enum.Material.Concrete, nil, true)

	for _, side in { -1, 1 } do
		local sx = CX + side * 9.5
		box(fc, "StepCheekLow", Vector3.new(1.0, 1.55, 3.0), CFrame.new(sx, 1.38, -53.4), CREAM_WARM, Enum.Material.Concrete, nil, true)
		trim(fc, "StepCheekCapLow", Vector3.new(1.2, 0.22, 3.2), CFrame.new(sx, 2.22, -53.4), WHITE)
		box(fc, "StepCheekHigh", Vector3.new(1.0, 2.3, 2.6), CFrame.new(sx, 1.75, -55.8), CREAM_WARM, Enum.Material.Concrete, nil, true)
		trim(fc, "StepCheekCapHigh", Vector3.new(1.2, 0.22, 2.8), CFrame.new(sx, 2.98, -55.8), WHITE)
	end

	buildAmericanFlagpole(fc, Vector3.new(38.5, 0.58, -52.5))
	addBench(fc, Vector3.new(49.2, 0.58, -51.8), 90)
	addBench(fc, Vector3.new(76.8, 0.58, -51.8), -90)

	addForecourtLamp(fc, Vector3.new(51.4, 0.58, -48.6))
	addForecourtLamp(fc, Vector3.new(74.6, 0.58, -48.6))
	addForecourtLamp(fc, Vector3.new(52.4, 0.58, -55.0))
	addForecourtLamp(fc, Vector3.new(73.6, 0.58, -55.0))

	for _, x in { 19.0, 26.5, 34.0, 45.5, 80.5, 92.0, 99.5, 107.0 } do
		addShrub(fc, Vector3.new(x, 0.58, -56.2), 1.0, x == 26.5 or x == 99.5)
	end
	addOrnamentalTree(fc, Vector3.new(15.2, 0.58, -51.8), 0.85)
	addOrnamentalTree(fc, Vector3.new(110.8, 0.58, -51.8), 0.85)
end

-- Grand clock tower with ClockFace set to exact 9:00 (synced with gable clock).
local function buildClockTower(school: Model): (Model, BasePart, CFrame, Vector3)
	local tower = P.model(school, "ClockTower")
	local tx, tz = CX, -68.0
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
	trim(dial, "HandMinute", Vector3.new(0.28, 2.45, 0.18), CFrame.new(tx, clockY + 1.05, clockZ + 0.28), INK)
	trim(dial, "HandHour", Vector3.new(1.85, 0.3, 0.18), CFrame.new(tx - 0.78, clockY, clockZ + 0.28), INK)
	P.ball(dial, "CenterPin", 0.52, CFrame.new(tx, clockY, clockZ + 0.3), GOLD, Enum.Material.Metal, nil, false)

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

-- Grand 2-story entrance pavilion, open double doors, gable pediment (9:00 clock), and PENCILBROOK HIGH SCHOOL sign.
local function buildEntrancePavilion(school: Model): (BasePart, CFrame)
	local ent = P.model(school, "EntrancePavilion")
	local frontZ = -57.2

	-- Flanking brick piers framing the 12-stud clear entrance opening (X: 57..69)
	box(ent, "PorticoWallLeft", Vector3.new(5.2, 25.0, 2.075), CFrame.new(54.4, 14.5, -57.5375), BRICK_ACCENT, Enum.Material.Brick)
	box(ent, "PorticoWallRight", Vector3.new(5.2, 25.0, 2.075), CFrame.new(71.6, 14.5, -57.5375), BRICK_ACCENT, Enum.Material.Brick)
	box(ent, "PorticoHeaderLow", Vector3.new(12.0, 4.5, 2.075), CFrame.new(CX, 15.75, -57.5375), BRICK_ACCENT, Enum.Material.Brick)
	box(ent, "PorticoHeaderHigh", Vector3.new(12.0, 9.0, 2.075), CFrame.new(CX, 22.5, -57.5375), BRICK_ACCENT, Enum.Material.Brick)

	for _, dx in { -9.5, -6.5, 6.5, 9.5 } do
		local colX = CX + dx
		trim(ent, "ColumnBase", Vector3.new(1.4, 0.7, 1.4), CFrame.new(colX, FLOOR1_Y + 0.35, frontZ + 1.5), CREAM)
		P.cylinder(ent, "ColumnShaft", Vector3.new(0.96, 11.4, 0.96), CFrame.new(colX, FLOOR1_Y + 6.4, frontZ + 1.5), WHITE, Enum.Material.SmoothPlastic, nil, true)
		trim(ent, "ColumnCap", Vector3.new(1.45, 0.6, 1.45), CFrame.new(colX, FLOOR1_Y + 12.35, frontZ + 1.5), CREAM)
	end

	box(ent, "PorticoCanopy", Vector3.new(21.4, 0.95, 3.6), CFrame.new(CX, 14.85, frontZ + 1.0), CREAM, Enum.Material.SmoothPlastic, nil, false)
	trim(ent, "CanopyTrim", Vector3.new(21.8, 0.3, 3.9), CFrame.new(CX, 15.42, frontZ + 1.05), WHITE)

	trim(ent, "DoorFrameLeft", Vector3.new(0.48, 11.2, 0.48), CFrame.new(CX - 6.0, 7.6, frontZ + 0.55), WHITE)
	trim(ent, "DoorFrameRight", Vector3.new(0.48, 11.2, 0.48), CFrame.new(CX + 6.0, 7.6, frontZ + 0.55), WHITE)
	trim(ent, "DoorTransomBar", Vector3.new(12.4, 0.4, 0.48), CFrame.new(CX, 11.2, frontZ + 0.55), WHITE)
	trim(ent, "DoorHeaderBar", Vector3.new(12.6, 0.44, 0.5), CFrame.new(CX, 13.3, frontZ + 0.55), WHITE)
	local transom = box(ent, "TransomGlass", Vector3.new(11.6, 1.8, 0.14), CFrame.new(CX, 12.25, frontZ + 0.4), GLASS_EXT, Enum.Material.Glass, 0.79)
	transom.CanCollide = true
	transom.CanTouch = false
	for _, dx in { -3.0, 0.0, 3.0 } do
		trim(ent, "TransomMullion", Vector3.new(0.15, 1.8, 0.18), CFrame.new(CX + dx, 12.25, frontZ + 0.46), WHITE)
	end

	-- Swung-open double glass & wood doors
	for _, side in { -1, 1 } do
		local hingeX = CX + side * 5.8
		local doorCF = CFrame.new(hingeX, 6.4, frontZ + 0.35)
			* CFrame.Angles(0, math.rad(side * 68), 0)
			* CFrame.new(-side * 2.1, 0, 0)
		local leaf = box(ent,"DoorLeafCollision",Vector3.new(4.1,8.6,0.32),doorCF,WHITE,Enum.Material.SmoothPlastic,1,true)
		leaf.CastShadow=false; leaf.CanTouch=false
		for _, edge in { -1, 1 } do
			trim(ent, "DoorStile", Vector3.new(0.34, 8.6, 0.32), doorCF * CFrame.new(edge * 1.88, 0, 0), WOOD_DARK, Enum.Material.Wood)
		end
		trim(ent, "DoorKickPanel", Vector3.new(3.42, 2.55, 0.3), doorCF * CFrame.new(0, -3.025, 0), WOOD_DARK, Enum.Material.Wood)
		trim(ent, "DoorHeadRail", Vector3.new(3.42, 0.45, 0.3), doorCF * CFrame.new(0, 4.075, 0), WOOD_DARK, Enum.Material.Wood)
		local pane = trim(ent, "OpenDoorGlass", Vector3.new(3.42, 5.6, 0.12), doorCF * CFrame.new(0, 1.05, 0), GLASS_EXT, Enum.Material.Glass, 0.79)
		pane.CastShadow = false
		trim(ent, "OpenDoorHandle", Vector3.new(0.2, 0.9, 0.38), doorCF * CFrame.new(-side * 1.6, -0.2, 0), GOLD, Enum.Material.Metal)
	end

	-- Grand triangular front gable pediment
	local gableBaseY = ROOF_MAIN_Y
	local gableH = 6.8
	local gableW = 26.0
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
		box(ent, "GableRoof" .. tostring(side), Vector3.new(slopeLen + 0.4, 0.5, 11.5), CFrame.new(midX, midY + 0.42, gableZ - 4.4) * CFrame.Angles(0, 0, -side * slopeAngle), ROOF_RED, Enum.Material.Slate, nil, false)
	end
	trim(ent, "GableBaseCornice", Vector3.new(gableW + 1.4, 0.58, 2.2), CFrame.new(CX, gableBaseY, gableZ + 0.25), CREAM)

	-- Circular gable clock synced to 9:00
	local gClockY = gableBaseY + 2.95
	P.cylinder(ent, "GableMedallionRim", Vector3.new(3.4, 0.38, 3.4), CFrame.new(CX, gClockY, gableZ + 0.72) * CFrame.Angles(math.rad(90), 0, 0), CREAM, Enum.Material.SmoothPlastic, nil, false)
	P.cylinder(ent, "GableMedallionFace", Vector3.new(2.8, 0.42, 2.8), CFrame.new(CX, gClockY, gableZ + 0.76) * CFrame.Angles(math.rad(90), 0, 0), WHITE, Enum.Material.SmoothPlastic, nil, false)
	trim(ent, "GableHandMinute", Vector3.new(0.16, 1.0, 0.12), CFrame.new(CX, gClockY + 0.42, gableZ + 0.98), INK)
	trim(ent, "GableHandHour", Vector3.new(0.78, 0.18, 0.12), CFrame.new(CX - 0.32, gClockY, gableZ + 0.98), INK)
	P.ball(ent, "GableCenterPin", 0.26, CFrame.new(CX, gClockY, gableZ + 1.0), GOLD, Enum.Material.Metal, nil, false)

	-- Full school name exterior sign plaque centered on 2nd-story frieze
	local signCF = CFrame.new(CX, 23.6, frontZ + 0.92)
	trim(ent, "SchoolSignFrame", Vector3.new(25.2, 3.6, 0.4), CFrame.new(CX, 23.6, frontZ + 0.76), CREAM)
	local signBoard = box(school, "SchoolSign", Vector3.new(24.4, 2.95, 0.46), signCF, LOCKER_DARK, Enum.Material.SmoothPlastic, nil, false)
	addSurfaceText(signBoard, Enum.NormalId.Back, "PENCILBROOK HIGH SCHOOL", WHITE, 40, INK)

	-- Preserved maths_exam TownPrompt anchored at avatar height on entrance steps
	local prompt = P.prompt(signBoard, "maths_exam", "Maths Exam", "Enter")
	prompt.MaxActivationDistance = 14
	local anchor = signBoard:FindFirstChild("TownPromptAnchor") :: Attachment?
	if anchor then
		anchor.Position = signBoard.CFrame:PointToObjectSpace(Vector3.new(CX, 4.2, -53.8))
	end

	return signBoard, signCF
end

-- Expanded 2-story hollow exterior shell: X = 14..112, Z = -97..-58, Y = 2.0..27.0.
local function buildExteriorShell(school: Model)
	local ext = P.model(school, "ExteriorShell")
	local totalW = X_MAX - X_MIN
	local totalD = Z_FRONT - Z_BACK

	box(ext, "FoundationMain", Vector3.new(totalW + 0.8, 1.62, totalD + 0.6), CFrame.new(CX, FLOOR1_Y - 0.24 - 0.81, CZ), CREAM_WARM, Enum.Material.Concrete, nil, true)

	-- FRONT WALLS (Z = -58.0) with real see-through windows on Floor 1 & Floor 2
	buildTwoStoryWindowedWallX(ext, "LeftWingFront", X_MIN-0.575, X_WING_L, Z_FRONT, FLOOR1_Y, ROOF_WING_Y, { 20.6, 28.75, 36.9 }, 4.4, 0)
	buildTwoStoryWindowedWallX(ext, "CenterFrontLeft", X_WING_L, 51.8, Z_FRONT, FLOOR1_Y, ROOF_MAIN_Y, { 47.6 }, 4.0, 0)
	buildTwoStoryWindowedWallX(ext, "CenterFrontRight", 74.2, X_WING_R, Z_FRONT, FLOOR1_Y, ROOF_MAIN_Y, { 78.4 }, 4.0, 0)
	buildTwoStoryWindowedWallX(ext, "RightWingFront", X_WING_R, X_MAX+0.575, Z_FRONT, FLOOR1_Y, ROOF_WING_Y, { 89.1, 97.25, 105.4 }, 4.4, 0)

	-- REAR WALLS (Z = -97.0) with REAL see-through windows on BOTH Floor 1 & Floor 2!
	buildTwoStoryWindowedWallX(ext, "LeftWingBack", X_MIN-0.575, X_WING_L, Z_BACK, FLOOR1_Y, ROOF_WING_Y, { 22.2, 35.3 }, 4.8, 180)
	buildTwoStoryWindowedWallX(ext, "CenterBack", X_WING_L, X_WING_R, Z_BACK, FLOOR1_Y, ROOF_MAIN_Y, { 50.0, 63.0, 76.0 }, 4.8, 180)
	buildTwoStoryWindowedWallX(ext, "RightWingBack", X_WING_R, X_MAX+0.575, Z_BACK, FLOOR1_Y, ROOF_WING_Y, { 90.7, 103.8 }, 4.8, 180)

	-- OUTER SIDE WALLS (X = 14.0 & X = 112.0) with REAL see-through windows on BOTH Floor 1 & Floor 2!
	-- Windows centered cleanly inside front wing rooms (-67.5) and back wing rooms (-87.5), avoiding the partition wall at Z = -77.5!
	buildTwoStoryWindowedWallZ(ext, "LeftOuterWall", Z_BACK+0.575, Z_FRONT-0.575, X_MIN, FLOOR1_Y, ROOF_WING_Y, { -87.5, -67.5 }, 4.8, -90)
	buildTwoStoryWindowedWallZ(ext, "RightOuterWall", Z_BACK+0.575, Z_FRONT-0.575, X_MAX, FLOOR1_Y, ROOF_WING_Y, { -87.5, -67.5 }, 4.8, 90)

	-- Upper gable side cheeks where central block rises 1.5 studs above wings
	box(ext, "CenterUpperLeft", Vector3.new(1.1, 2.5, totalD + 0.4), CFrame.new(X_WING_L, 26.2, CZ), BRICK, Enum.Material.Brick)
	box(ext, "CenterUpperRight", Vector3.new(1.1, 2.5, totalD + 0.4), CFrame.new(X_WING_R, 26.2, CZ), BRICK, Enum.Material.Brick)

	-- Cream belt courses dividing Floor 1 and Floor 2 around the facade
	trim(ext, "BeltFrontLeft", Vector3.new(38.0, 0.5, 0.45), CFrame.new(33.0, FLOOR2_Y - 0.1, Z_FRONT + 0.64), CREAM)
	trim(ext, "BeltFrontRight", Vector3.new(38.0, 0.5, 0.45), CFrame.new(93.0, FLOOR2_Y - 0.1, Z_FRONT + 0.64), CREAM)
	trim(ext, "BeltBack", Vector3.new(totalW + 0.6, 0.5, 0.45), CFrame.new(CX, FLOOR2_Y - 0.1, Z_BACK - 0.64), CREAM)
	trim(ext, "BeltSideLeft", Vector3.new(0.45, 0.5, totalD + 0.6), CFrame.new(X_MIN - 0.64, FLOOR2_Y - 0.1, CZ), CREAM)
	trim(ext, "BeltSideRight", Vector3.new(0.45, 0.5, totalD + 0.6), CFrame.new(X_MAX + 0.64, FLOOR2_Y - 0.1, CZ), CREAM)

	-- Cream corner pilasters framing the grand silhouette
	for _, corner in {
		{ x = X_MIN - 0.2, z = Z_FRONT + 0.2, h = 23.5 },
		{ x = X_MIN - 0.2, z = Z_BACK - 0.2, h = 23.5 },
		{ x = X_WING_L, z = Z_FRONT + 0.2, h = 25.0 },
		{ x = X_WING_R, z = Z_FRONT + 0.2, h = 25.0 },
		{ x = X_MAX + 0.2, z = Z_FRONT + 0.2, h = 23.5 },
		{ x = X_MAX + 0.2, z = Z_BACK - 0.2, h = 23.5 },
	} do
		trim(ext, "CornerPilaster", Vector3.new(0.95, corner.h, 0.95), CFrame.new(corner.x, FLOOR1_Y + corner.h * 0.5, corner.z), CREAM)
	end

	-- Smooth pitched terracotta roofs over central block and both wings
	local roofs = P.model(school, "Roofs")
	buildPitchedRoof(roofs, "MainRoof", Vector3.new(CX, ROOF_MAIN_Y, CZ), X_WING_R - X_WING_L + 1.2, totalD + 1.8, 6.8)
	buildPitchedRoof(roofs, "LeftWingRoof", Vector3.new((X_MIN + X_WING_L)/2, ROOF_WING_Y, CZ), X_WING_L - X_MIN + 1.3, totalD + 1.2, 5.6)
	buildPitchedRoof(roofs, "RightWingRoof", Vector3.new((X_MAX + X_WING_R)/2, ROOF_WING_Y, CZ), X_MAX - X_WING_R + 1.3, totalD + 1.2, 5.6)
end

-- === INTERIOR FURNITURE HELPERS ===

local function addStudentDesk(parent: Instance, pos: Vector3, yawDeg: number)
	local m = P.model(parent, "StudentDesk")
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	box(m, "DeskTop", Vector3.new(2.9, 0.2, 1.9), cf * CFrame.new(0, 2.38, 0), WOOD_LIGHT, Enum.Material.Wood, nil, true)
	trim(m, "BookBox", Vector3.new(2.35, 0.42, 1.42), cf * CFrame.new(0, 2.08, 0), CHROME, Enum.Material.Metal)
	for _, dx in { -1.18, 1.18 } do
		for _, dz in { -0.72, 0.72 } do
			trim(m, "DeskLeg", Vector3.new(0.15, 2.28, 0.15), cf * CFrame.new(dx, 1.14, dz), IRON, Enum.Material.Metal)
		end
	end
	trim(m, "ExamSheet", Vector3.new(0.95, 0.05, 0.72), cf * CFrame.new(-0.15, 2.51, 0.05), WHITE)
	-- Navy student chair with brushed chrome legs tucked behind desk
	trim(m, "ChairSeat", Vector3.new(1.5, 0.18, 1.4), cf * CFrame.new(0, 1.38, 1.28), LOCKER_STEEL, Enum.Material.SmoothPlastic)
	trim(m, "ChairBack", Vector3.new(1.5, 1.25, 0.18), cf * CFrame.new(0, 2.1, 1.92), LOCKER_STEEL, Enum.Material.SmoothPlastic)
	for _, dx in { -0.62, 0.62 } do
		trim(m, "ChairLegF", Vector3.new(0.13, 1.35, 0.13), cf * CFrame.new(dx, 0.68, 0.7), CHROME, Enum.Material.Metal)
		trim(m, "ChairLegB", Vector3.new(0.13, 2.58, 0.13), cf * CFrame.new(dx, 1.29, 1.88), CHROME, Enum.Material.Metal)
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
	local plaque = trim(m, "RoomPlaque", Vector3.new(0.14, 1.05, 5.2), CFrame.new(x + offsetX, floorY + openHeight + 1.05, zCenter), LOCKER_STEEL)
	addSurfaceText(plaque, plaqueFace, plaqueText, WHITE, 46, INK)
end

-- Recessed St. Bede steel locker bank oriented along Z (against east/west corridor walls).
local function addLockerBankAlongZ(parent: Instance, bankName: string, xPos: number, floorY: number, zStart: number, count: number, startNum: number, faceDirX: number)
	local bank = P.model(parent, bankName)
	local lockerW = 1.48
	local totalLen = count * lockerW
	local midZ = zStart + totalLen * 0.5
	local faceNormal = if faceDirX > 0 then Enum.NormalId.Right else Enum.NormalId.Left

	box(bank, "LockerBase", Vector3.new(1.48, 0.45, totalLen + 0.2), CFrame.new(xPos, floorY + 0.225, midZ), COVE_BASE, Enum.Material.SmoothPlastic, nil, true)
	box(bank, "LockerBody", Vector3.new(1.42, 6.4, totalLen), CFrame.new(xPos, floorY + 3.65, midZ), LOCKER_STEEL, Enum.Material.Metal, nil, true)
	trim(bank, "LockerTopTrim", Vector3.new(1.56, 0.32, totalLen + 0.3), CFrame.new(xPos, floorY + 7.0, midZ), WOOD_FRAME, Enum.Material.Wood)

	for i = 0, count - 1 do
		local lz = zStart + (i + 0.5) * lockerW
		local fx = xPos + faceDirX * 0.72
		trim(bank, "Seam", Vector3.new(0.06, 6.3, 0.05), CFrame.new(fx, floorY + 3.65, lz - lockerW * 0.5), LOCKER_DARK)
		trim(bank, "VentTop", Vector3.new(0.06, 0.36, 0.88), CFrame.new(fx, floorY + 5.95, lz), LOCKER_DARK)
		trim(bank, "VentLow", Vector3.new(0.06, 0.32, 0.88), CFrame.new(fx, floorY + 1.35, lz), LOCKER_DARK)
		trim(bank, "Handle", Vector3.new(0.12, 0.52, 0.14), CFrame.new(fx + faceDirX * 0.03, floorY + 3.8, lz + 0.44), CHROME, Enum.Material.Metal)
		local plate = trim(bank, "NumPlate", Vector3.new(0.05, 0.24, 0.46), CFrame.new(fx, floorY + 6.42, lz), WHITE)
		if i % 2 == 0 then
			addSurfaceText(plate, faceNormal, tostring(startNum + i), INK, 64)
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
	local shelfCount = if height < 4.0 then 2 else 3
	for s = 1, shelfCount do
		local sy = 0.85 + (s - 1) * ((height - 1.35) / shelfCount)
		trim(m, "Shelf", Vector3.new(width - 0.52, 0.16, 1.18), cf * CFrame.new(0, sy, 0.05), WOOD_LIGHT, Enum.Material.Wood)
		local cols = math.max(4, math.floor((width - 0.9) / 1.15))
		for b = 1, cols do
			local bx = -width * 0.5 + 0.55 + (b - 0.5) * ((width - 1.1) / cols)
			local bh = 0.78 + ((s + b) % 3) * 0.14
			local col = bookPalette[((s * 3 + b) % #bookPalette) + 1]
			trim(m, "Book", Vector3.new(0.84, bh, 0.88), cf * CFrame.new(bx, sy + 0.09 + bh * 0.5, 0.12), col)
		end
	end
end

local function addCeilingLight(parent: Instance, pos: Vector3)
	trim(parent, "LightHousing", Vector3.new(7.2, 0.16, 1.65), CFrame.new(pos + Vector3.new(0, 0.06, 0)), CHROME, Enum.Material.Metal)
	local panel = trim(parent, "CeilingLight", Vector3.new(6.9, 0.14, 1.35), CFrame.new(pos), Color3.fromRGB(255, 250, 238), Enum.Material.Neon)
	local pt = Instance.new("PointLight")
	pt.Color = Color3.fromRGB(255, 248, 234)
	pt.Brightness = 0.85
	pt.Range = 26
	pt.Shadows = true
	pt.Parent = panel
end

local function addStandardClassroom(
	parent: Instance,
	name: string,
	centerX: number,
	floorY: number,
	boardTitle: string,
	isFrontRoom: boolean
)
	local room = P.model(parent, name)
	local boardZ = if isFrontRoom then (Z_MID + 0.52) else (Z_MID - 0.52)
	local dirZ = if isFrontRoom then 1 else -1 -- direction from board toward students
	local boardFace = if isFrontRoom then Enum.NormalId.Back else Enum.NormalId.Front

	trim(room, "WhiteboardFrame", Vector3.new(13.6, 4.9, 0.26), CFrame.new(centerX, floorY + 5.6, boardZ), CHROME, Enum.Material.Metal)
	local board = trim(room, "Whiteboard", Vector3.new(13.0, 4.4, 0.22), CFrame.new(centerX, floorY + 5.6, boardZ + dirZ * 0.08), WHITEBOARD, Enum.Material.SmoothPlastic)
	addSurfaceText(board, boardFace, boardTitle, INK, 30, nil, Enum.TextXAlignment.Center)
	trim(room, "MarkerTray", Vector3.new(13.0, 0.16, 0.42), CFrame.new(centerX, floorY + 3.32, boardZ + dirZ * 0.26), CHROME, Enum.Material.Metal)
	trim(room, "MarkerRed", Vector3.new(0.65, 0.14, 0.14), CFrame.new(centerX - 1.2, floorY + 3.45, boardZ + dirZ * 0.34), US_RED)
	trim(room, "MarkerBlue", Vector3.new(0.65, 0.14, 0.14), CFrame.new(centerX - 0.3, floorY + 3.45, boardZ + dirZ * 0.34), LOCKER_STEEL)
	trim(room, "MarkerBlack", Vector3.new(0.65, 0.14, 0.14), CFrame.new(centerX + 0.6, floorY + 3.45, boardZ + dirZ * 0.34), INK)

	-- Warm wood teacher desk off to the side of the whiteboard (leaving a wide central aisle)
	local tDeskZ = boardZ + dirZ * 3.8
	local tDeskX = centerX + (if centerX < CX then -7.5 else 7.5)
	box(room, "TeacherDesk", Vector3.new(5.0, 2.7, 2.5), CFrame.new(tDeskX, floorY + 1.35, tDeskZ), WOOD_DARK, Enum.Material.Wood, nil, true)
	trim(room, "TeacherDeskTop", Vector3.new(5.3, 0.22, 2.85), CFrame.new(tDeskX, floorY + 2.78, tDeskZ), WOOD_FRAME, Enum.Material.Wood)
	trim(room, "TeacherMonitor", Vector3.new(1.85, 1.2, 0.16), CFrame.new(tDeskX - 1.1, floorY + 3.65, tDeskZ - dirZ * 0.4), INK)
	trim(room, "TeacherScreen", Vector3.new(1.65, 1.0, 0.18), CFrame.new(tDeskX - 1.1, floorY + 3.65, tDeskZ - dirZ * 0.36), SCREEN_BLUE, Enum.Material.Neon)
	trim(room, "ExamBinder", Vector3.new(1.35, 0.48, 1.05), CFrame.new(tDeskX + 1.35, floorY + 3.12, tDeskZ + dirZ * 0.2), LOCKER_STEEL)

	local deskYaw = if isFrontRoom then 0 else 180
	for _, r in { 1, 2 } do
		local dz = boardZ + dirZ * (7.5 + (r - 1) * 6.1)
		for _, dx in { -9.1, -4.3, 4.3, 9.1 } do
			addStudentDesk(room, Vector3.new(centerX + dx, floorY, dz), deskYaw)
		end
	end
end

-- One solid part per floor finish. Adjoining pieces meet edge to edge.
local CREAM_TILE = Color3.fromRGB(218, 214, 198)
local SAND_TILE = Color3.fromRGB(201, 194, 174)
local INLAY_TEAL = Color3.fromRGB(67, 100, 99)
local BRASS = Color3.fromRGB(191, 157, 99)
local MAPLE = Color3.fromRGB(202, 166, 123)
local STUDIO_FLOOR = Color3.fromRGB(184, 193, 176)
local STAIR_STONE = Color3.fromRGB(207, 202, 185)
local STEEL = Color3.fromRGB(56, 69, 71)
local WELL_L, WELL_R, STAIR_FRONT = 53.4, 72.6, -72
local LOWER_X, UPPER_X, STAIR_WIDTH = 58.3, 67.7, 8.6
local N_RISES, TREAD = 13, 1.3
local TURN_Z = STAIR_FRONT - (N_RISES - 1) * TREAD
local LAND_BACK = TURN_Z - 6.0

local function floorRect(parent: Instance, name: string, x0: number, x1: number, z0: number, z1: number, y: number, h: number, color: Color3, mat: Enum.Material)
	return box(parent, name, Vector3.new(x1-x0, h, z1-z0), CFrame.new((x0+x1)/2, y-h/2, (z0+z1)/2), color, mat, nil, true)
end

local function buildFloors(interior: Model, upper: boolean)
	local fl = P.model(interior, if upper then "Floor2Finishes" else "Floor1Finishes")
	local y = if upper then FLOOR2_Y else FLOOR1_Y
	local h = if upper then 0.56 else 0.24
	local function lay(name: string, x0: number, x1: number, z0: number, z1: number, color: Color3, mat: Enum.Material)
		floorRect(fl, name, x0, x1, z0, z1, y, h, color, mat)
	end
	local tile = Enum.Material.Concrete
	lay("WestFrontMaple", X_MIN, X_WING_L, Z_MID, Z_FRONT, MAPLE, Enum.Material.WoodPlanks)
	lay("WestLabLinoleum", X_MIN, X_WING_L, Z_BACK, Z_MID, STUDIO_FLOOR, Enum.Material.SmoothPlastic)
	lay("EastFrontMaple", X_WING_R, X_MAX, Z_MID, Z_FRONT, MAPLE, Enum.Material.WoodPlanks)
	if upper then
		floorRect(fl, "EastRearFinish", X_WING_R, X_MAX, Z_BACK, Z_MID, y, 0.12, Color3.fromRGB(58, 95, 78), Enum.Material.Fabric)
		floorRect(fl, "ArtStudioCeiling", X_WING_R, X_MAX, Z_BACK, Z_MID, y-0.12, h-0.12, CEILING_LIGHT, Enum.Material.SmoothPlastic)
	else
		lay("EastRearFinish", X_WING_R, X_MAX, Z_BACK, Z_MID, STUDIO_FLOOR, Enum.Material.SmoothPlastic)
	end
	-- A narrow, flush school-color band follows each classroom corridor.
	for _, west in {true, false} do
		local function band(name: string, a: number, b: number, c: Color3)
			local x0 = if west then X_WING_L+a else X_WING_R-b
			local x1 = if west then X_WING_L+b else X_WING_R-a
			lay(name, x0, x1, Z_BACK, Z_FRONT, c, tile)
		end
		band("GalleryStone", 0, 1.9, SAND_TILE)
		band("GalleryInlay", 1.9, 2.22, INLAY_TEAL)
		band("GalleryPinstripe", 2.22, 2.34, BRASS)
		band("GalleryField", 2.34, WELL_L-X_WING_L, CREAM_TILE)
	end
	if not upper then
		lay("RearHall", WELL_L, WELL_R, Z_BACK, STAIR_FRONT, CREAM_TILE, tile)
	end
	-- The stair opening consumes the entire rear central bay upstairs. No hidden slab spans it.
	local zEntry = -63.4
	lay("CrossHall", WELL_L, WELL_R, STAIR_FRONT, zEntry, CREAM_TILE, tile)
	if upper then
		lay("UpperFrontHall", WELL_L, WELL_R, zEntry, Z_FRONT, CREAM_TILE, tile)
	else
		-- The entrance mat and brass threshold belong to the slab, not to a decal or a raised overlay.
		lay("VestibuleWest", WELL_L, CX-4.8, zEntry, Z_FRONT, CREAM_TILE, tile)
		lay("VestibuleEast", CX+4.8, WELL_R, zEntry, Z_FRONT, CREAM_TILE, tile)
		lay("VestibuleCrossing", CX-4.8, CX+4.8, zEntry, -61.9, CREAM_TILE, tile)
		lay("MatTrim", CX-4.8, CX+4.8, -61.9, -61.76, BRASS, Enum.Material.Metal)
		lay("RecessedEntryMat", CX-4.8, CX+4.8, -61.76, -58.55, LOCKER_DARK, Enum.Material.Fabric)
		lay("DoorSill", CX-4.8, CX+4.8, -58.55, Z_FRONT, SAND_TILE, tile)
	end
end

-- Straight rails and stringers between two endpoints. Local Z follows the run.
local function stairBeam(parent: Instance, name: string, a: Vector3, b: Vector3, w: number, h: number, color: Color3, mat: Enum.Material, collide: boolean)
	box(parent, name, Vector3.new(w, h, (b-a).Magnitude), CFrame.lookAt((a+b)*0.5, b), color, mat, nil, collide)
end

local function guard(parent: Instance, a: Vector3, b: Vector3)
	local n = math.max(1, math.ceil((b-a).Magnitude / 2.8))
	for i = 0, n do
		local p = a+(b-a)*(i/n)
		box(parent, "SteelBaluster", Vector3.new(0.16, 2.85, 0.16), CFrame.new(p+Vector3.new(0,1.425,0)), STEEL, Enum.Material.Metal, nil, true)
	end
	for _, height in {0.95, 1.87, 2.88} do
		local v = Vector3.new(0,height,0)
		local top = height > 2
		stairBeam(parent, if top then "OakHandrail" else "SteelRail", a+v,b+v, if top then 0.32 else 0.11, if top then 0.23 else 0.11, if top then WOOD_FRAME else STEEL, if top then Enum.Material.Wood else Enum.Material.Metal, true)
	end
end

local function buildStair(interior: Model)
	local model = P.model(interior, "ReturnStair")
	local middle = (FLOOR1_Y+FLOOR2_Y)/2
	local rise = (middle-FLOOR1_Y)/N_RISES
	local function flight(name: string, x: number, zStart: number, dir: number, base: number)
		local f = P.model(model, name)
		for i = 1, N_RISES-1 do
			local zA = zStart + dir*(i-1)*TREAD
			local zB = zA + dir*TREAD
			local zN = zA + dir*0.16
			local top = base + i*rise
			-- The colored nosing is the front piece of the tread, not a layer above it.
			floorRect(f, "Tread"..i, x-STAIR_WIDTH/2, x+STAIR_WIDTH/2, math.min(zN,zB), math.max(zN,zB), top, 0.56, STAIR_STONE, Enum.Material.Concrete)
			floorRect(f, "Nosing"..i, x-STAIR_WIDTH/2, x+STAIR_WIDTH/2, math.min(zA,zN), math.max(zA,zN), top, 0.56, Color3.fromRGB(145, 151, 136), Enum.Material.Concrete)
		end
		local zEnd = zStart + dir*(N_RISES-1)*TREAD
		for _, side in {-1, 1} do
			local sx = x + side*(STAIR_WIDTH/2 - 0.28)
			local a = Vector3.new(sx,base+rise/2-0.61,zStart)
			local b = Vector3.new(sx,base+(N_RISES-0.5)*rise-0.61,zEnd)
			stairBeam(f, "SteelStringer", a,b,0.38,0.64,STEEL,Enum.Material.Metal,false)
			local railX = x + side*(STAIR_WIDTH/2-0.12)
			guard(f, Vector3.new(railX,base+rise/2,zStart), Vector3.new(railX,base+(N_RISES-0.5)*rise,zEnd))
		end
	end
	flight("LowerFlight", LOWER_X, STAIR_FRONT, -1, FLOOR1_Y)
	flight("ReturnFlight", UPPER_X, TURN_Z, 1, middle)
	local left, right = LOWER_X-STAIR_WIDTH/2, UPPER_X+STAIR_WIDTH/2
	floorRect(model,"HalfLanding",left,right,LAND_BACK,TURN_Z,middle,0.58,STAIR_STONE,Enum.Material.Concrete)
	for _, x in {left+0.34, right-0.34} do
		for _, z in {LAND_BACK+0.34, TURN_Z-0.34} do
			local h = middle - 0.58 - FLOOR1_Y
			box(model,"LandingPier",Vector3.new(0.65,h,0.65),CFrame.new(x,FLOOR1_Y+h/2,z),STONE_DARK,Enum.Material.Concrete,nil,true)
		end
	end
	guard(model,Vector3.new(left+0.12,middle,TURN_Z),Vector3.new(left+0.12,middle,LAND_BACK+0.12))
	guard(model,Vector3.new(right-0.12,middle,TURN_Z),Vector3.new(right-0.12,middle,LAND_BACK+0.12))
	guard(model,Vector3.new(left+0.12,middle,LAND_BACK+0.12),Vector3.new(right-0.12,middle,LAND_BACK+0.12))
	local gallery = P.model(interior,"GalleryGuard")
	for _, x in {WELL_L-0.14,WELL_R+0.14} do
		guard(gallery,Vector3.new(x,FLOOR2_Y,Z_BACK+0.7),Vector3.new(x,FLOOR2_Y,STAIR_FRONT+0.14))
	end
	-- Guard the edge over the lower flight; leave the upper flight exit open.
	guard(gallery,Vector3.new(WELL_L-0.14,FLOOR2_Y,STAIR_FRONT+0.14),Vector3.new(UPPER_X-STAIR_WIDTH/2+0.12,FLOOR2_Y,STAIR_FRONT+0.14))
	guard(gallery,Vector3.new(UPPER_X+STAIR_WIDTH/2-0.12,FLOOR2_Y,STAIR_FRONT+0.14),Vector3.new(WELL_R+0.14,FLOOR2_Y,STAIR_FRONT+0.14))
end

local function buildInterior(school: Model)
	local interior = P.model(school, "Interior")
	buildFloors(interior, false)
	buildFloors(interior, true)
	buildStair(interior)
	local totalD = Z_FRONT-Z_BACK
	for _, span in {{X_MIN,X_WING_L,24.8}, {X_WING_L,X_WING_R,26.2}, {X_WING_R,X_MAX,24.8}} do
		box(interior, "Ceiling", Vector3.new(span[2]-span[1],0.45,totalD), CFrame.new((span[1]+span[2])/2,span[3],CZ), CEILING_LIGHT, Enum.Material.SmoothPlastic,nil,false)
	end
	for _, lx in {28.75,97.25} do
		for _, lz in {-67.5,-87.5} do
			for _, ly in {13.8,24.47} do addCeilingLight(interior,Vector3.new(lx,ly,lz)) end
		end
	end
	for _, lx in {49,77} do
		for _, lz in {-67.5,-87.5} do
			for _, ly in {13.8,25.87} do addCeilingLight(interior,Vector3.new(lx,ly,lz)) end
		end
	end
	addCeilingLight(interior,Vector3.new(CX,25.87,-83))

	-- === INTERIOR PARTITION WALLS WITH WIDE 7.4-STUD WOOD-FRAMED DOORWAYS (BOTH FLOORS) ===
	local function buildWingPartitions(floorY: number, height: number, tag: string, plaques: { leftFront: string, leftBack: string, rightFront: string, rightBack: string })
		local p = P.model(interior, "Partitions_" .. tag)
		-- Mid-divider between front rooms (-77.5..-58.0) and back rooms (-97.0..-77.5)
		for _, wx in { (X_MIN+X_WING_L)/2, (X_MAX+X_WING_R)/2 } do
			box(p, "MidDivider", Vector3.new((X_WING_L-X_MIN)-0.6, height, 0.72), CFrame.new(wx, floorY + height * 0.5, Z_MID), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
		end
		-- Corridor walls at X = 40.0 and X = 86.0 with wide open doorways into front (-67.5) & back (-86.5) rooms
		for _, hx in { X_WING_L, X_WING_R } do
			box(p, "HallWallFront", Vector3.new(0.75, height, 5.8), CFrame.new(hx, floorY + height * 0.5, -60.9), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
			box(p, "HallWallMid", Vector3.new(0.75, height, 11.6), CFrame.new(hx, floorY + height * 0.5, -77.0), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
			box(p, "HallWallBack", Vector3.new(0.75, height, 6.8), CFrame.new(hx, floorY + height * 0.5, -93.6), WALL_INT, Enum.Material.SmoothPlastic, nil, true)
			for _, dz in { -67.5, -86.5 } do
				box(p, "DoorHeader", Vector3.new(0.82, height - 8.4, 7.6), CFrame.new(hx, floorY + 8.4 + (height - 8.4) * 0.5, dz), WALL_INT, Enum.Material.SmoothPlastic, nil, false)
				local face = if hx == X_WING_L then Enum.NormalId.Right else Enum.NormalId.Left
				local text = if hx == X_WING_L
					then (if dz > Z_MID then plaques.leftFront else plaques.leftBack)
					else (if dz > Z_MID then plaques.rightFront else plaques.rightBack)
				addWoodDoorFrame(p, hx, dz, floorY, 7.2, 8.2, text, face)
			end
		end
	end
	buildWingPartitions(FLOOR1_Y, FLOOR2_Y-FLOOR1_Y-0.56, "F1", {
		leftFront = "ROOM 101 · MATHS",
		leftBack = "ROOM 102 · SCIENCE",
		rightFront = "SCHOOL LIBRARY",
		rightBack = "ART & MUSIC",
	})
	buildWingPartitions(FLOOR2_Y, 24.575-FLOOR2_Y, "F2", {
		leftFront = "ROOM 201 · ENGLISH",
		leftBack = "COMPUTER LAB",
		rightFront = "ROOM 203 · HISTORY",
		rightBack = "PRINCIPAL'S OFFICE",
	})

	local lobby = P.model(interior, "Floor1_Lobby")
	Trophies.build(lobby)

	-- Potted lobby plants framing the entrance interior
	for _, px in { 55.2, 70.8 } do
		P.cylinder(lobby, "PlanterPot", Vector3.new(1.5, 1.7, 1.5), CFrame.new(px, FLOOR1_Y + 0.85, -59.5), FLOOR_BAND, Enum.Material.Concrete, nil, true)
		P.ball(lobby, "PlantFoliage", 2.1, CFrame.new(px, FLOOR1_Y + 2.5, -59.5), SHRUB, Enum.Material.Grass, nil, false)
	end

	-- St. Bede recessed navy steel locker banks along the middle corridor piers (Z = -81.8..-72.2) on BOTH Floor 1 and Floor 2!
	addLockerBankAlongZ(lobby, "F1_LockersWest", X_WING_L + 1.15, FLOOR1_Y, -81.5, 6, 101, 1)
	addLockerBankAlongZ(lobby, "F1_LockersEast", X_WING_R - 1.15, FLOOR1_Y, -81.5, 6, 107, -1)
	addLockerBankAlongZ(lobby, "F2_LockersWest", X_WING_L + 1.15, FLOOR2_Y, -81.5, 6, 201, 1)
	addLockerBankAlongZ(lobby, "F2_LockersEast", X_WING_R - 1.15, FLOOR2_Y, -81.5, 6, 207, -1)

	-- Room 101 (Front-Left): Dougherty Valley Maths Classroom
	addStandardClassroom(interior, "F1_MathsClassroom", 28.75, FLOOR1_Y, "MATHS EXAM  •  ROOM 101\n2x + 6 = 14   |   A² + B² = C²\nEXAM FEEDBACK & SCORE BOARD", true)

	local sci = P.model(interior, "F1_ScienceLab")
	trim(sci, "LabBoardFrame", Vector3.new(12.2, 4.6, 0.28), CFrame.new(28.75, FLOOR1_Y + 5.6, Z_MID - 0.52), CHROME, Enum.Material.Metal)
	local sBoard = trim(sci, "LabBoard", Vector3.new(11.6, 4.1, 0.22), CFrame.new(28.75, FLOOR1_Y + 5.6, Z_MID - 0.6), WHITEBOARD, Enum.Material.SmoothPlastic)
	addSurfaceText(sBoard, Enum.NormalId.Front, "SCIENCE LAB  •  ROOM 102\nH₂O   |   E = MC²   |   SAFETY FIRST", INK, 30)
	for _, bx in { 22.0, 34.2 } do
		for _, bz in { -83.0, -91.0 } do
			box(sci, "LabBench", Vector3.new(5.8, 2.9, 2.8), CFrame.new(bx, FLOOR1_Y + 1.45, bz), INK, Enum.Material.SmoothPlastic, nil, true)
			trim(sci, "LabTop", Vector3.new(6.0, 0.2, 3.0), CFrame.new(bx, FLOOR1_Y + 2.95, bz), STONE)
			P.cylinder(sci, "BeakerA", Vector3.new(0.45, 0.8, 0.45), CFrame.new(bx - 1.3, FLOOR1_Y + 3.45, bz), Color3.fromRGB(78, 224, 242), Enum.Material.Neon, 0.2, false)
			P.cylinder(sci, "BeakerB", Vector3.new(0.42, 0.7, 0.42), CFrame.new(bx + 0.9, FLOOR1_Y + 3.4, bz + 0.3), Color3.fromRGB(122, 236, 98), Enum.Material.Neon, 0.2, false)
		end
	end

	-- Room 103 (Front-Right): Roosevelt High School Library & Study Hall
	local lib = P.model(interior, "F1_Library")
	trim(lib, "LibraryRug", Vector3.new(14.5, 0.06, 12.2), CFrame.new(98.5, FLOOR1_Y + 0.04, -67.5), CHARCOAL_RUG, Enum.Material.Fabric)
	-- Tall perimeter bookshelves along the solid partition wall (Z = -76.3), low window-sill bookshelves along the East wall (X = 110.4)
	addBookshelf(lib, CFrame.new(98.8, FLOOR1_Y, -76.3), 16.0, 7.4)
	addBookshelf(lib, CFrame.new(110.4, FLOOR1_Y, -67.5) * CFrame.Angles(0, -math.pi * 0.5, 0), 8.2, 2.35)
	local libSign = trim(lib, "LibraryBanner", Vector3.new(9.2, 1.45, 0.16), CFrame.new(98.8, FLOOR1_Y + 8.8, -77.0), LOCKER_STEEL)
	addSurfaceText(libSign, Enum.NormalId.Back, "PENCILBROOK LIBRARY", WHITE, 42, INK)
	for _, tx in { 91.7, 102.8 } do
		box(lib, "StudyTable", Vector3.new(5.4, 0.22, 3.2), CFrame.new(tx, FLOOR1_Y + 2.35, -67.5), WOOD_LIGHT, Enum.Material.Wood, nil, true)
		for _, lx in { -2.3, 2.3 } do
			for _, lz in { -1.3, 1.3 } do
				trim(lib, "TableLeg", Vector3.new(0.2, 2.3, 0.2), CFrame.new(tx + lx, FLOOR1_Y + 1.15, -67.5 + lz), WOOD_DARK, Enum.Material.Wood)
			end
		end
		trim(lib, "OpenBook", Vector3.new(1.05, 0.08, 0.78), CFrame.new(tx - 0.6, FLOOR1_Y + 2.5, -67.5), WHITE)
		addYellowChair(lib, Vector3.new(tx, FLOOR1_Y, -67.5 + 1.95), 0)
		addYellowChair(lib, Vector3.new(tx, FLOOR1_Y, -67.5 - 1.95), 180)
	end

	ArtStudio.build(interior)
	local artRoom=interior:FindFirstChild("F1_ArtMusicStudio")
	local artPrint=if artRoom then artRoom:FindFirstChild("MonaLisaPrint",true) else nil
	if artPrint then game:GetService("CollectionService"):AddTag(artPrint,"PencilbrookMuseumPrint") end

	-- Room 201 (Front-Left): English & Reading Classroom
	addStandardClassroom(interior, "F2_EnglishClassroom", 28.75, FLOOR2_Y, "ENGLISH CLASS  •  ROOM 201\nREADING  •  WRITING  •  SPELLING BEE", true)

	-- Room 202 (Back-Left): Computer Lab
	local comp = P.model(interior, "F2_ComputerLab")
	local cBoard = trim(comp, "TechBoard", Vector3.new(12.0, 4.0, 0.22), CFrame.new(28.75, FLOOR2_Y + 5.4, Z_MID - 0.6), TECH_BLUE)
	addSurfaceText(cBoard, Enum.NormalId.Front, "COMPUTER LAB  •  ROOM 202\nCODING 101  •  ROBOTICS", WHITE, 30)
	for _, cx in { 22.0, 34.2 } do
		for _, cz in { -83.0, -91.0 } do
			box(comp, "CompDesk", Vector3.new(5.6, 2.4, 2.4), CFrame.new(cx, FLOOR2_Y + 1.2, cz), STONE, Enum.Material.SmoothPlastic, nil, true)
			trim(comp, "MonitorA", Vector3.new(1.6, 1.15, 0.16), CFrame.new(cx - 1.3, FLOOR2_Y + 3.1, cz), INK)
			trim(comp, "ScreenA", Vector3.new(1.4, 0.95, 0.18), CFrame.new(cx - 1.3, FLOOR2_Y + 3.1, cz + 0.03), SCREEN_BLUE, Enum.Material.Neon)
			trim(comp, "MonitorB", Vector3.new(1.6, 1.15, 0.16), CFrame.new(cx + 1.3, FLOOR2_Y + 3.1, cz), INK)
			trim(comp, "ScreenB", Vector3.new(1.4, 0.95, 0.18), CFrame.new(cx + 1.3, FLOOR2_Y + 3.1, cz + 0.03), SCREEN_BLUE, Enum.Material.Neon)
		end
	end

	-- Room 203 (Front-Right): History & Geography Classroom
	addStandardClassroom(interior, "F2_HistoryClassroom", 97.25, FLOOR2_Y, "HISTORY & GEOGRAPHY  •  ROOM 203\nWORLD MAP  •  TIMELINE", true)
	P.cylinder(interior, "HistoryGlobeStand", Vector3.new(1.2, 2.6, 1.2), CFrame.new(90.5, FLOOR2_Y + 1.3, -61.0), WOOD_DARK, Enum.Material.Wood, nil, true)
	P.ball(interior, "HistoryGlobe", 1.85, CFrame.new(90.5, FLOOR2_Y + 3.6, -61.0), Color3.fromRGB(74, 152, 214), Enum.Material.SmoothPlastic, nil, false)

	Office.build(interior)
end

function School.build(parent: Model): Model
	local school = P.model(parent, "School")
	school:SetAttribute("TownDestination", "maths_exam")
	buildForecourt(school)
	buildExteriorShell(school)
	buildEntrancePavilion(school)
	buildClockTower(school)
	buildInterior(school)
	WallFinish.apply(school)
	return school
end

return School
