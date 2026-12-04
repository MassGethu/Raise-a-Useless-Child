--!strict
-- Original native prank-shop display stock.
-- The builder is intentionally self-contained so each display can be rebuilt
-- without assets, scripts, remotes, timers, or require-time side effects.

local Stock = {}

local PLUM = Color3.fromRGB(91, 45, 111)
local PURPLE = Color3.fromRGB(133, 73, 157)
local DEEP_PURPLE = Color3.fromRGB(57, 32, 76)
local CREAM = Color3.fromRGB(255, 239, 191)
local MINT = Color3.fromRGB(130, 218, 177)
local GOLD = Color3.fromRGB(244, 178, 53)
local PINK = Color3.fromRGB(238, 112, 151)
local RED = Color3.fromRGB(206, 68, 85)
local BLUE = Color3.fromRGB(86, 163, 213)
local INK = Color3.fromRGB(37, 31, 49)
local WHITE = Color3.fromRGB(255, 252, 239)
local SILVER = Color3.fromRGB(190, 198, 208)
local WOOD = Color3.fromRGB(153, 96, 69)

local function clampScale(value: number?): number
	if value == nil then
		return 1
	end
	return math.clamp(value, 0.3, 4)
end

local function localFrame(
	base: CFrame,
	scale: number,
	x: number,
	y: number,
	z: number,
	rx: number?,
	ry: number?,
	rz: number?
): CFrame
	return base
		* CFrame.new(x * scale, y * scale, z * scale)
		* CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

local function makePart(
	model: Model,
	name: string,
	size: Vector3,
	base: CFrame,
	scale: number,
	x: number,
	y: number,
	z: number,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	rx: number?,
	ry: number?,
	rz: number?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size * scale
	part.CFrame = localFrame(base, scale, x, y, z, rx, ry, rz)
	part.Color = colour
	part.Material = material
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if transparency ~= nil then
		part.Transparency = transparency
	end
	part.Parent = model
	return part
end

local function makeBall(
	model: Model,
	name: string,
	diameter: number,
	base: CFrame,
	scale: number,
	x: number,
	y: number,
	z: number,
	colour: Color3,
	material: Enum.Material,
	transparency: number?
): Part
	local ball = makePart(
		model,
		name,
		Vector3.new(diameter, diameter, diameter),
		base,
		scale,
		x,
		y,
		z,
		colour,
		material,
		transparency
	)
	ball.Shape = Enum.PartType.Ball
	return ball
end

local function makeCylinder(
	model: Model,
	name: string,
	diameter: number,
	height: number,
	base: CFrame,
	scale: number,
	x: number,
	y: number,
	z: number,
	colour: Color3,
	material: Enum.Material,
	transparency: number?
): Part
	-- Roblox cylinders use local X as their axis; rotate that axis to local Y.
	local cylinder = makePart(
		model,
		name,
		Vector3.new(height, diameter, diameter),
		base,
		scale,
		x,
		y,
		z,
		colour,
		material,
		transparency,
		0,
		0,
		90
	)
	cylinder.Shape = Enum.PartType.Cylinder
	return cylinder
end

local function makeLabel(
	model: Model,
	name: string,
	text: string,
	size: Vector3,
	base: CFrame,
	scale: number,
	x: number,
	y: number,
	z: number,
	panelColour: Color3,
	textColour: Color3,
	textSize: number?
): Part
	local host = makePart(model, name, size, base, scale, x, y, z, panelColour, Enum.Material.SmoothPlastic)
	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.AlwaysOnTop = false
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 42
	gui.Parent = host

	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColour
	label.TextStrokeColor3 = INK
	label.TextStrokeTransparency = 0.35
	label.TextScaled = textSize == nil
	if textSize ~= nil then
		label.TextSize = textSize
	end
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = gui
	return host
end

local function buildCandy(model: Model, base: CFrame, scale: number, accent: Color3)
	makeCylinder(model, "CandyJarBase", 1.82, 0.12, base, scale, 0, 0.06, 0, PLUM, Enum.Material.SmoothPlastic)
	makeCylinder(model, "CandyJarBody", 1.72, 1.08, base, scale, 0, 0.66, 0, CREAM, Enum.Material.Glass, 0.32)
	makeCylinder(model, "CandyStripeLower", 1.78, 0.13, base, scale, 0, 0.34, 0, accent, Enum.Material.SmoothPlastic)
	makeCylinder(model, "CandyStripeMiddle", 1.80, 0.13, base, scale, 0, 0.70, 0, PINK, Enum.Material.SmoothPlastic)
	makeCylinder(model, "CandyStripeUpper", 1.77, 0.13, base, scale, 0, 1.04, 0, accent, Enum.Material.SmoothPlastic)
	makeCylinder(model, "CandyJarNeck", 1.22, 0.16, base, scale, 0, 1.30, 0, CREAM, Enum.Material.SmoothPlastic)
	makeCylinder(model, "CandyJarLid", 1.65, 0.18, base, scale, 0, 1.47, 0, accent, Enum.Material.SmoothPlastic)
	makeBall(model, "CandyLidKnob", 0.22, base, scale, 0, 1.64, 0, GOLD, Enum.Material.SmoothPlastic)

	local sweets = {
		{ "CandySweetRose", -0.48, 0.38, PINK },
		{ "CandySweetMint", 0.06, 0.67, MINT },
		{ "CandySweetGold", -0.38, 0.93, GOLD },
		{ "CandySweetBlue", 0.46, 0.48, BLUE },
	}
	for _, sweet in ipairs(sweets) do
		local name = sweet[1] :: string
		local x = sweet[2] :: number
		local y = sweet[3] :: number
		local colour = sweet[4] :: Color3
		makeBall(model, name .. "Body", 0.28, base, scale, x, y, -0.86, colour, Enum.Material.SmoothPlastic)
		makeBall(model, name .. "TwistLeft", 0.10, base, scale, x - 0.18, y, -0.86, CREAM, Enum.Material.SmoothPlastic)
		makeBall(model, name .. "TwistRight", 0.10, base, scale, x + 0.18, y, -0.86, CREAM, Enum.Material.SmoothPlastic)
	end
	makeLabel(model, "Free Starter", "FREE STARTER", Vector3.new(1.42, 0.30, 0.07), base, scale, 0, 0.16, -0.91, PLUM, CREAM)
end

local function buildConsole(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "ConsoleBase", Vector3.new(2.60, 0.18, 1.20), base, scale, 0, 0.09, 0, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ConsoleBody", Vector3.new(2.32, 1.02, 1.02), base, scale, 0, 0.68, 0, PLUM, Enum.Material.SmoothPlastic)
	makePart(model, "ConsoleTop", Vector3.new(2.05, 0.16, 0.92), base, scale, 0, 1.26, 0, CREAM, Enum.Material.SmoothPlastic)
	makeLabel(model, "GAME DEMO", "GAME DEMO", Vector3.new(1.74, 0.80, 0.06), base, scale, 0, 1.73, -0.54, INK, MINT)
	makePart(model, "ConsoleScreenFrameTop", Vector3.new(1.96, 0.10, 0.10), base, scale, 0, 2.16, -0.53, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ConsoleScreenFrameBottom", Vector3.new(1.96, 0.10, 0.10), base, scale, 0, 1.30, -0.53, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ConsoleScreenFrameLeft", Vector3.new(0.10, 0.96, 0.10), base, scale, -0.92, 1.73, -0.53, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ConsoleScreenFrameRight", Vector3.new(0.10, 0.96, 0.10), base, scale, 0.92, 1.73, -0.53, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ConsoleStatusLightA", Vector3.new(0.16, 0.12, 0.08), base, scale, -0.72, 1.18, -0.56, GOLD, Enum.Material.Neon)
	makePart(model, "ConsoleStatusLightB", Vector3.new(0.16, 0.12, 0.08), base, scale, -0.47, 1.18, -0.56, PINK, Enum.Material.Neon)
	makePart(model, "ControllerBody", Vector3.new(1.25, 0.18, 0.52), base, scale, 0, 0.34, -0.84, PINK, Enum.Material.SmoothPlastic, nil, -8)
	makeBall(model, "ControllerButtonA", 0.14, base, scale, 0.28, 0.42, -1.08, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "ControllerButtonB", 0.14, base, scale, 0.50, 0.42, -1.08, MINT, Enum.Material.SmoothPlastic)
	makePart(model, "ControllerCord", Vector3.new(0.08, 0.08, 0.90), base, scale, -0.62, 0.35, -0.58, INK, Enum.Material.SmoothPlastic, nil, 0, 0, -25)
end

local function buildDrums(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "DrumMat", Vector3.new(2.85, 0.08, 1.85), base, scale, 0, 0.04, 0, PLUM, Enum.Material.SmoothPlastic)
	makeCylinder(model, "KickDrum", 1.16, 0.72, base, scale, -0.72, 0.54, 0.10, accent, Enum.Material.SmoothPlastic)
	makeCylinder(model, "KickDrumFace", 0.90, 0.08, base, scale, -0.72, 0.54, -0.51, CREAM, Enum.Material.SmoothPlastic)
	makeCylinder(model, "SnareDrum", 0.72, 0.46, base, scale, 0.23, 0.53, -0.30, PINK, Enum.Material.SmoothPlastic)
	makeCylinder(model, "TomDrumLeft", 0.62, 0.48, base, scale, -0.26, 0.98, 0.05, MINT, Enum.Material.SmoothPlastic)
	makeCylinder(model, "TomDrumRight", 0.62, 0.48, base, scale, 0.50, 1.02, 0.05, GOLD, Enum.Material.SmoothPlastic)
	makeCylinder(model, "CymbalStand", 0.10, 1.86, base, scale, 0.98, 0.96, 0.20, SILVER, Enum.Material.Metal)
	makeCylinder(model, "Cymbal", 0.96, 0.10, base, scale, 0.98, 1.95, 0.20, GOLD, Enum.Material.Metal)
	makeCylinder(model, "HiHatStand", 0.08, 1.35, base, scale, -0.12, 0.70, -0.58, SILVER, Enum.Material.Metal)
	makeCylinder(model, "HiHat", 0.66, 0.09, base, scale, -0.12, 1.39, -0.58, GOLD, Enum.Material.Metal)
	makePart(model, "DrumstickLeft", Vector3.new(0.08, 1.12, 0.08), base, scale, 0.08, 1.12, -0.76, WOOD, Enum.Material.Wood, nil, 0, 0, -28)
	makePart(model, "DrumstickRight", Vector3.new(0.08, 1.12, 0.08), base, scale, 0.42, 1.14, -0.76, WOOD, Enum.Material.Wood, nil, 0, 0, 28)
	makePart(model, "KickPedal", Vector3.new(0.42, 0.07, 0.56), base, scale, -0.72, 0.16, -0.70, SILVER, Enum.Material.Metal, nil, -8)
	makeBall(model, "CymbalKnob", 0.14, base, scale, 0.98, 2.08, 0.20, PINK, Enum.Material.SmoothPlastic)
end

local function buildHomework(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "HomeworkRackLeft", Vector3.new(0.16, 2.72, 0.62), base, scale, -1.08, 1.36, 0, accent, Enum.Material.WoodPlanks)
	makePart(model, "HomeworkRackRight", Vector3.new(0.16, 2.72, 0.62), base, scale, 1.08, 1.36, 0, accent, Enum.Material.WoodPlanks)
	makePart(model, "HomeworkRackTop", Vector3.new(2.32, 0.16, 0.66), base, scale, 0, 2.66, 0, accent, Enum.Material.WoodPlanks)
	makePart(model, "HomeworkRackShelf", Vector3.new(2.28, 0.14, 0.66), base, scale, 0, 1.18, 0, WOOD, Enum.Material.WoodPlanks)
	makePart(model, "HomeworkRackBack", Vector3.new(2.12, 2.30, 0.10), base, scale, 0, 1.42, 0.24, PLUM, Enum.Material.SmoothPlastic)
	makeLabel(model, "2+2=FISH", "2+2=FISH", Vector3.new(0.92, 0.64, 0.06), base, scale, -0.54, 1.78, -0.40, CREAM, PLUM)
	makeLabel(model, "NAP MATH", "NAP MATH", Vector3.new(0.92, 0.64, 0.06), base, scale, 0.54, 1.78, -0.40, MINT, PLUM)
	makePart(model, "WorksheetThree", Vector3.new(0.74, 0.52, 0.06), base, scale, -0.62, 0.78, -0.40, WHITE, Enum.Material.SmoothPlastic, nil, 0, 0, -6)
	makePart(model, "WorksheetFour", Vector3.new(0.74, 0.52, 0.06), base, scale, 0.22, 0.76, -0.40, WHITE, Enum.Material.SmoothPlastic, nil, 0, 0, 8)
	makePart(model, "WorksheetFive", Vector3.new(0.74, 0.52, 0.06), base, scale, -0.20, 2.35, -0.40, WHITE, Enum.Material.SmoothPlastic, nil, 0, 0, -8)
	makePart(model, "HomeworkPencil", Vector3.new(0.08, 0.82, 0.08), base, scale, 0.78, 1.36, -0.52, GOLD, Enum.Material.Wood, nil, 0, 0, 34)
	makeBall(model, "HomeworkStar", 0.18, base, scale, 0.78, 2.42, -0.46, PINK, Enum.Material.Neon)
end

local function buildMonkey(model: Model, base: CFrame, scale: number, accent: Color3)
	makeBall(model, "MonkeyBody", 0.82, base, scale, -0.72, 0.76, 0, WOOD, Enum.Material.SmoothPlastic)
	makeBall(model, "MonkeyHead", 0.70, base, scale, -0.72, 1.38, 0, WOOD, Enum.Material.SmoothPlastic)
	makeBall(model, "MonkeyEarLeft", 0.28, base, scale, -1.03, 1.47, 0, PINK, Enum.Material.SmoothPlastic)
	makeBall(model, "MonkeyEarRight", 0.28, base, scale, -0.41, 1.47, 0, PINK, Enum.Material.SmoothPlastic)
	makeBall(model, "MonkeyMuzzle", 0.36, base, scale, -0.72, 1.22, -0.30, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "MonkeyEyeLeft", 0.12, base, scale, -0.84, 1.50, -0.31, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "MonkeyEyeRight", 0.12, base, scale, -0.60, 1.50, -0.31, INK, Enum.Material.SmoothPlastic)
	makePart(model, "MonkeyArmLeft", Vector3.new(0.16, 0.70, 0.16), base, scale, -1.18, 0.77, -0.04, WOOD, Enum.Material.SmoothPlastic, nil, 0, 0, -28)
	makePart(model, "MonkeyArmRight", Vector3.new(0.16, 0.70, 0.16), base, scale, -0.26, 0.77, -0.04, WOOD, Enum.Material.SmoothPlastic, nil, 0, 0, 28)
	makePart(model, "MonkeyBox", Vector3.new(1.16, 1.54, 0.92), base, scale, 0.72, 0.82, 0.10, accent, Enum.Material.SmoothPlastic)
	makePart(model, "MonkeyBoxWindow", Vector3.new(0.88, 0.92, 0.06), base, scale, 0.72, 0.94, -0.38, CREAM, Enum.Material.Glass, 0.20)
	makeLabel(model, "ORIGINAL MONKEY", "ORIGINAL MONKEY", Vector3.new(0.98, 0.28, 0.07), base, scale, 0.72, 1.72, -0.40, PLUM, CREAM)
	makeBall(model, "MonkeyBoxSeal", 0.16, base, scale, 0.72, 0.22, -0.40, GOLD, Enum.Material.Neon)
end

local function buildCushion(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "CushionBody", Vector3.new(1.48, 0.38, 1.16), base, scale, 0, 0.32, 0, accent, Enum.Material.Fabric, nil, -4)
	makePart(model, "CushionPipingFront", Vector3.new(1.44, 0.08, 0.08), base, scale, 0, 0.50, -0.59, CREAM, Enum.Material.Fabric)
	makePart(model, "CushionPipingBack", Vector3.new(1.44, 0.08, 0.08), base, scale, 0, 0.50, 0.59, CREAM, Enum.Material.Fabric)
	makePart(model, "CushionPipingLeft", Vector3.new(0.08, 0.08, 1.06), base, scale, -0.74, 0.50, 0, CREAM, Enum.Material.Fabric)
	makePart(model, "CushionPipingRight", Vector3.new(0.08, 0.08, 1.06), base, scale, 0.74, 0.50, 0, CREAM, Enum.Material.Fabric)
	makeBall(model, "CushionButtonA", 0.14, base, scale, -0.38, 0.55, -0.20, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "CushionButtonB", 0.14, base, scale, 0.38, 0.55, -0.20, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "CushionButtonC", 0.14, base, scale, -0.38, 0.55, 0.20, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "CushionButtonD", 0.14, base, scale, 0.38, 0.55, 0.20, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "CushionTasselLeft", 0.20, base, scale, -0.82, 0.16, 0, PINK, Enum.Material.Fabric)
	makeBall(model, "CushionTasselRight", 0.20, base, scale, 0.82, 0.16, 0, PINK, Enum.Material.Fabric)
end

local function buildEyes(model: Model, base: CFrame, scale: number, accent: Color3)
	makeCylinder(model, "GooglyEyeStemLeft", 0.12, 0.42, base, scale, -0.42, 0.30, 0, accent, Enum.Material.SmoothPlastic)
	makeCylinder(model, "GooglyEyeStemRight", 0.12, 0.42, base, scale, 0.42, 0.30, 0, accent, Enum.Material.SmoothPlastic)
	makeBall(model, "GooglyEyeWhiteLeft", 0.62, base, scale, -0.42, 0.72, -0.04, WHITE, Enum.Material.SmoothPlastic)
	makeBall(model, "GooglyEyeWhiteRight", 0.62, base, scale, 0.42, 0.72, -0.04, WHITE, Enum.Material.SmoothPlastic)
	makeBall(model, "GooglyEyeIrisLeft", 0.28, base, scale, -0.42, 0.73, -0.34, BLUE, Enum.Material.SmoothPlastic)
	makeBall(model, "GooglyEyeIrisRight", 0.28, base, scale, 0.42, 0.73, -0.34, BLUE, Enum.Material.SmoothPlastic)
	makeBall(model, "GooglyEyePupilLeft", 0.12, base, scale, -0.42, 0.73, -0.48, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "GooglyEyePupilRight", 0.12, base, scale, 0.42, 0.73, -0.48, INK, Enum.Material.SmoothPlastic)
	makePart(model, "GooglyEyeBase", Vector3.new(1.34, 0.10, 0.46), base, scale, 0, 0.10, 0, PLUM, Enum.Material.SmoothPlastic)
end

local function buildMoustache(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "MoustachePlaque", Vector3.new(1.76, 0.12, 0.70), base, scale, 0, 0.74, 0.12, accent, Enum.Material.SmoothPlastic)
	makePart(model, "MoustacheHandle", Vector3.new(0.12, 0.82, 0.12), base, scale, 0, 0.50, -0.28, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "MoustacheLobeLeft", 0.46, base, scale, -0.34, 0.78, -0.32, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "MoustacheLobeRight", 0.46, base, scale, 0.34, 0.78, -0.32, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "MoustacheTipLeft", 0.34, base, scale, -0.70, 0.68, -0.30, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "MoustacheTipRight", 0.34, base, scale, 0.70, 0.68, -0.30, INK, Enum.Material.SmoothPlastic)
	makePart(model, "MoustacheComb", Vector3.new(0.62, 0.08, 0.08), base, scale, 0, 1.13, -0.30, CREAM, Enum.Material.SmoothPlastic)
	makeLabel(model, "MOUSTACHE", "MOUSTACHE", Vector3.new(1.22, 0.23, 0.06), base, scale, 0, 0.26, -0.30, PLUM, CREAM)
end

local function buildChicken(model: Model, base: CFrame, scale: number, accent: Color3)
	makeBall(model, "ChickenBody", 1.10, base, scale, 0, 0.70, 0.04, RED, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenHead", 0.66, base, scale, 0, 1.46, -0.02, CREAM, Enum.Material.SmoothPlastic)
	makePart(model, "ChickenBeak", Vector3.new(0.36, 0.22, 0.30), base, scale, 0, 1.40, -0.44, GOLD, Enum.Material.SmoothPlastic, nil, 0, 0, 18)
	makeBall(model, "ChickenEyeLeft", 0.12, base, scale, -0.18, 1.58, -0.31, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenEyeRight", 0.12, base, scale, 0.18, 1.58, -0.31, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenCombA", 0.20, base, scale, -0.18, 1.82, -0.02, RED, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenCombB", 0.20, base, scale, 0, 1.90, -0.02, RED, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenCombC", 0.20, base, scale, 0.18, 1.82, -0.02, RED, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenWingLeft", 0.48, base, scale, -0.55, 0.78, -0.12, accent, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenWingRight", 0.48, base, scale, 0.55, 0.78, -0.12, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ChickenLegLeft", Vector3.new(0.12, 0.44, 0.12), base, scale, -0.22, 0.18, -0.02, GOLD, Enum.Material.SmoothPlastic)
	makePart(model, "ChickenLegRight", Vector3.new(0.12, 0.44, 0.12), base, scale, 0.22, 0.18, -0.02, GOLD, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenTailA", 0.40, base, scale, -0.54, 0.91, 0.40, RED, Enum.Material.SmoothPlastic)
	makeBall(model, "ChickenTailB", 0.34, base, scale, -0.66, 1.12, 0.34, PINK, Enum.Material.SmoothPlastic)
end

local function buildSnake(model: Model, base: CFrame, scale: number, accent: Color3)
	makeCylinder(model, "SnakeCoilBase", 1.02, 0.12, base, scale, 0, 0.06, 0, accent, Enum.Material.SmoothPlastic)
	makeCylinder(model, "SnakeSpringA", 0.72, 0.14, base, scale, 0, 0.20, 0, GOLD, Enum.Material.Metal)
	makeCylinder(model, "SnakeSpringB", 0.64, 0.14, base, scale, 0, 0.36, 0, PLUM, Enum.Material.Metal)
	makeCylinder(model, "SnakeSpringC", 0.56, 0.14, base, scale, 0, 0.52, 0, GOLD, Enum.Material.Metal)
	makeCylinder(model, "SnakeSpringD", 0.48, 0.14, base, scale, 0, 0.68, 0, PLUM, Enum.Material.Metal)
	makeCylinder(model, "SnakeSpringE", 0.40, 0.14, base, scale, 0, 0.84, 0, GOLD, Enum.Material.Metal)
	makeBall(model, "SnakeNeck", 0.42, base, scale, 0, 1.06, 0, accent, Enum.Material.SmoothPlastic)
	makeBall(model, "SnakeHead", 0.64, base, scale, 0, 1.42, -0.02, accent, Enum.Material.SmoothPlastic)
	makeBall(model, "SnakeEyeLeft", 0.12, base, scale, -0.18, 1.54, -0.29, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "SnakeEyeRight", 0.12, base, scale, 0.18, 1.54, -0.29, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "SnakePupilLeft", 0.06, base, scale, -0.18, 1.54, -0.36, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "SnakePupilRight", 0.06, base, scale, 0.18, 1.54, -0.36, INK, Enum.Material.SmoothPlastic)
	makePart(model, "SnakeTongue", Vector3.new(0.06, 0.36, 0.06), base, scale, 0, 1.23, -0.36, RED, Enum.Material.SmoothPlastic, nil, -58)
end

local function buildGlasses(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "GlassesFrameLeft", Vector3.new(0.10, 0.74, 0.10), base, scale, -0.48, 0.76, -0.18, accent, Enum.Material.SmoothPlastic, nil, 0, 0, -8)
	makePart(model, "GlassesFrameRight", Vector3.new(0.10, 0.74, 0.10), base, scale, 0.48, 0.76, -0.18, accent, Enum.Material.SmoothPlastic, nil, 0, 0, 8)
	makePart(model, "GlassesTopBarLeft", Vector3.new(0.66, 0.10, 0.10), base, scale, -0.30, 1.02, -0.18, accent, Enum.Material.SmoothPlastic)
	makePart(model, "GlassesTopBarRight", Vector3.new(0.66, 0.10, 0.10), base, scale, 0.30, 1.02, -0.18, accent, Enum.Material.SmoothPlastic)
	makePart(model, "GlassesBridge", Vector3.new(0.32, 0.10, 0.10), base, scale, 0, 0.98, -0.18, GOLD, Enum.Material.SmoothPlastic)
	makePart(model, "GlassesArmLeft", Vector3.new(0.78, 0.08, 0.08), base, scale, -0.72, 0.82, 0.04, accent, Enum.Material.SmoothPlastic, nil, 0, 0, -6)
	makePart(model, "GlassesArmRight", Vector3.new(0.78, 0.08, 0.08), base, scale, 0.72, 0.82, 0.04, accent, Enum.Material.SmoothPlastic, nil, 0, 0, 6)
	makePart(model, "GlassesLensLeft", Vector3.new(0.62, 0.48, 0.05), base, scale, -0.48, 0.77, -0.12, BLUE, Enum.Material.Glass, 0.48)
	makePart(model, "GlassesLensRight", Vector3.new(0.62, 0.48, 0.05), base, scale, 0.48, 0.77, -0.12, BLUE, Enum.Material.Glass, 0.48)
	makeBall(model, "GlassesNose", 0.16, base, scale, 0, 0.68, -0.28, PINK, Enum.Material.SmoothPlastic)
end

local function buildConfetti(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "ConfettiBox", Vector3.new(1.20, 1.08, 0.92), base, scale, 0, 0.58, 0, accent, Enum.Material.SmoothPlastic)
	makePart(model, "ConfettiBoxLid", Vector3.new(1.28, 0.16, 0.98), base, scale, 0, 1.20, 0, GOLD, Enum.Material.SmoothPlastic, nil, -12)
	makePart(model, "ConfettiTrimLeft", Vector3.new(0.10, 1.12, 0.10), base, scale, -0.57, 0.58, -0.49, CREAM, Enum.Material.SmoothPlastic)
	makePart(model, "ConfettiTrimRight", Vector3.new(0.10, 1.12, 0.10), base, scale, 0.57, 0.58, -0.49, CREAM, Enum.Material.SmoothPlastic)
	makeLabel(model, "ORIGINAL CONFETTI", "ORIGINAL CONFETTI", Vector3.new(0.94, 0.38, 0.07), base, scale, 0, 0.58, -0.50, PLUM, CREAM)
	makePart(model, "ConfettiBitA", Vector3.new(0.12, 0.12, 0.12), base, scale, -0.54, 1.58, -0.20, PINK, Enum.Material.Neon, nil, 0, 0, 22)
	makePart(model, "ConfettiBitB", Vector3.new(0.12, 0.12, 0.12), base, scale, -0.22, 1.75, -0.12, MINT, Enum.Material.Neon, nil, 0, 0, -15)
	makePart(model, "ConfettiBitC", Vector3.new(0.12, 0.12, 0.12), base, scale, 0.12, 1.56, -0.18, GOLD, Enum.Material.Neon, nil, 0, 0, 30)
	makePart(model, "ConfettiBitD", Vector3.new(0.12, 0.12, 0.12), base, scale, 0.48, 1.82, -0.02, BLUE, Enum.Material.Neon, nil, 0, 0, -25)
	makePart(model, "ConfettiBitE", Vector3.new(0.12, 0.12, 0.12), base, scale, -0.80, 1.36, 0.04, GOLD, Enum.Material.Neon, nil, 0, 0, 10)
	makePart(model, "ConfettiBitF", Vector3.new(0.12, 0.12, 0.12), base, scale, 0.78, 1.47, 0.10, PINK, Enum.Material.Neon, nil, 0, 0, -18)
	makePart(model, "ConfettiRibbonLeft", Vector3.new(0.08, 0.76, 0.08), base, scale, -0.38, 1.52, 0, MINT, Enum.Material.SmoothPlastic, nil, 0, 0, -18)
	makePart(model, "ConfettiRibbonRight", Vector3.new(0.08, 0.82, 0.08), base, scale, 0.38, 1.54, 0, PINK, Enum.Material.SmoothPlastic, nil, 0, 0, 20)
end

local function buildJack(model: Model, base: CFrame, scale: number, accent: Color3)
	makePart(model, "JackBoxBody", Vector3.new(1.68, 1.34, 1.44), base, scale, 0, 0.70, 0.08, accent, Enum.Material.SmoothPlastic)
	makePart(model, "JackBoxTopTrim", Vector3.new(1.78, 0.12, 1.52), base, scale, 0, 1.40, 0.08, GOLD, Enum.Material.SmoothPlastic)
	makePart(model, "JackBoxFrontTrim", Vector3.new(1.48, 0.12, 0.10), base, scale, 0, 0.26, -0.69, CREAM, Enum.Material.SmoothPlastic)
	makePart(model, "JackOpenLid", Vector3.new(1.70, 0.12, 1.40), base, scale, 0, 2.00, 0.58, accent, Enum.Material.SmoothPlastic, nil, -48)
	makePart(model, "JackLidInner", Vector3.new(1.42, 0.06, 1.16), base, scale, 0, 1.94, 0.48, CREAM, Enum.Material.SmoothPlastic, nil, -48)
	makeCylinder(model, "JackSpringLower", 0.42, 0.16, base, scale, 0, 1.61, 0.03, SILVER, Enum.Material.Metal)
	makeCylinder(model, "JackSpringMiddle", 0.34, 0.16, base, scale, 0, 1.80, 0.03, PINK, Enum.Material.Metal)
	makeCylinder(model, "JackSpringUpper", 0.26, 0.16, base, scale, 0, 1.99, 0.03, SILVER, Enum.Material.Metal)
	makeCylinder(model, "JackNeck", 0.20, 0.38, base, scale, 0, 2.24, 0.03, PURPLE, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterHead", 0.78, base, scale, 0, 2.70, 0, WOOD, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterEarLeft", 0.24, base, scale, -0.38, 2.76, 0, PINK, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterEarRight", 0.24, base, scale, 0.38, 2.76, 0, PINK, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterEyeLeft", 0.13, base, scale, -0.18, 2.82, -0.36, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterEyeRight", 0.13, base, scale, 0.18, 2.82, -0.36, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterPupilLeft", 0.06, base, scale, -0.18, 2.82, -0.43, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterPupilRight", 0.06, base, scale, 0.18, 2.82, -0.43, INK, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterNose", 0.22, base, scale, 0, 2.62, -0.40, RED, Enum.Material.SmoothPlastic)
	makeCylinder(model, "JesterHatBrim", 0.90, 0.12, base, scale, 0, 3.16, 0, accent, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterHatBellLeft", 0.24, base, scale, -0.32, 3.38, 0, GOLD, Enum.Material.Neon)
	makeBall(model, "JesterHatBellRight", 0.24, base, scale, 0.32, 3.38, 0, GOLD, Enum.Material.Neon)
	makeBall(model, "JesterHatBellTop", 0.24, base, scale, 0, 3.46, 0, GOLD, Enum.Material.Neon)
	makeBall(model, "JesterRuffA", 0.28, base, scale, -0.38, 2.34, -0.12, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterRuffB", 0.28, base, scale, 0, 2.28, -0.18, CREAM, Enum.Material.SmoothPlastic)
	makeBall(model, "JesterRuffC", 0.28, base, scale, 0.38, 2.34, -0.12, CREAM, Enum.Material.SmoothPlastic)
	makeLabel(model, "JACK IN A BOX", "JACK IN A BOX", Vector3.new(1.12, 0.24, 0.07), base, scale, 0, 0.72, -0.76, PLUM, CREAM)
end

function Stock.build(parent: Instance, cf: CFrame, kind: string, scale: number?, colour: Color3?): Model
	local model = Instance.new("Model")
	model.Name = "PrankDisplay_" .. kind
	model:SetAttribute("PrankDisplayKind", kind)
	model.Parent = parent

	local resolvedScale = clampScale(scale)
	local accent = colour or PURPLE

	if kind == "candy" then
		buildCandy(model, cf, resolvedScale, accent)
	elseif kind == "console" then
		buildConsole(model, cf, resolvedScale, accent)
	elseif kind == "drums" then
		buildDrums(model, cf, resolvedScale, accent)
	elseif kind == "homework" then
		buildHomework(model, cf, resolvedScale, accent)
	elseif kind == "monkey" then
		buildMonkey(model, cf, resolvedScale, accent)
	elseif kind == "cushion" then
		buildCushion(model, cf, resolvedScale, accent)
	elseif kind == "eyes" then
		buildEyes(model, cf, resolvedScale, accent)
	elseif kind == "moustache" then
		buildMoustache(model, cf, resolvedScale, accent)
	elseif kind == "chicken" then
		buildChicken(model, cf, resolvedScale, accent)
	elseif kind == "snake" then
		buildSnake(model, cf, resolvedScale, accent)
	elseif kind == "glasses" then
		buildGlasses(model, cf, resolvedScale, accent)
	elseif kind == "confetti" then
		buildConfetti(model, cf, resolvedScale, accent)
	elseif kind == "jack" then
		buildJack(model, cf, resolvedScale, accent)
	else
		-- Unknown catalog kinds still get a harmless, readable native fallback.
		buildCushion(model, cf, resolvedScale, accent)
	end

	return model
end

return Stock
