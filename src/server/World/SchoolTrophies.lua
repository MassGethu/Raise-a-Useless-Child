--!strict

local P = require(script.Parent.Primitives)

local HonorsGallery = {}

local CENTER_X = 67.7
local BASE_Y = 2.0
local CENTER_Z = -74.8
local CASE_WIDTH = 7.7
local CASE_DEPTH = 2.7
local CASE_HEIGHT = 7.0

local WALNUT = Color3.fromRGB(78, 48, 35)
local WALNUT_LIGHT = Color3.fromRGB(132, 86, 51)
local CHARCOAL = Color3.fromRGB(34, 39, 48)
local NAVY_FELT = Color3.fromRGB(19, 32, 58)
local NAVY_DEEP = Color3.fromRGB(12, 23, 43)
local BRASS = Color3.fromRGB(202, 157, 68)
local BRASS_BRIGHT = Color3.fromRGB(242, 202, 105)
local CREAM = Color3.fromRGB(245, 235, 210)
local GLASS_TINT = Color3.fromRGB(181, 216, 221)
local RUBY = Color3.fromRGB(158, 43, 53)
local LAUREL = Color3.fromRGB(78, 143, 91)
local BLUE = Color3.fromRGB(52, 110, 168)
local IVORY = Color3.fromRGB(241, 236, 219)

local function visualPart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material?,
	transparency: number?
): Part
	local part = P.part(parent, name, size, cf, colour, material or Enum.Material.SmoothPlastic, transparency, false)
	part.CanTouch = false
	part.CanQuery = false
	return part
end

local function addFrontText(
	part: BasePart,
	text: string,
	textColour: Color3,
	font: Enum.Font,
	textSize: number,
	strokeColour: Color3?
)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "FrontLettering"
	gui.Face = Enum.NormalId.Back
	gui.LightInfluence = 0
	gui.AlwaysOnTop = false
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = textSize
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.88)
	label.Position = UDim2.fromScale(0.04, 0.06)
	label.Font = font
	label.Text = text
	label.TextColor3 = textColour
	label.TextScaled = true
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	if strokeColour then
		label.TextStrokeColor3 = strokeColour
		label.TextStrokeTransparency = 0.18
	end
	label.Parent = gui
end

local function addShelfLabel(parent: Instance, x: number, y: number, text: string)
	local plaque = visualPart(
		parent,
		"AwardLabel",
		Vector3.new(2.05, 0.28, 0.07),
		CFrame.new(x, y, CENTER_Z + 1.31),
		CHARCOAL,
		Enum.Material.SmoothPlastic
	)
	addFrontText(plaque, text, CREAM, Enum.Font.GothamBold, 34, NAVY_DEEP)
end

local function addCup(parent: Instance, x: number, baseY: number, z: number, scale: number, colour: Color3)
	local cup = P.model(parent, "HandledCup")
	P.cylinder(cup, "Base", Vector3.new(0.72 * scale, 0.16 * scale, 0.72 * scale), CFrame.new(x, baseY + 0.08 * scale, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
	P.cylinder(cup, "Foot", Vector3.new(0.48 * scale, 0.16 * scale, 0.48 * scale), CFrame.new(x, baseY + 0.25 * scale, z), colour, Enum.Material.Metal, nil, false)
	P.cylinder(cup, "Stem", Vector3.new(0.16 * scale, 0.52 * scale, 0.16 * scale), CFrame.new(x, baseY + 0.56 * scale, z), colour, Enum.Material.Metal, nil, false)
	P.cylinder(cup, "BowlLower", Vector3.new(0.64 * scale, 0.20 * scale, 0.64 * scale), CFrame.new(x, baseY + 0.86 * scale, z), colour, Enum.Material.Metal, nil, false)
	P.cylinder(cup, "BowlUpper", Vector3.new(0.92 * scale, 0.20 * scale, 0.92 * scale), CFrame.new(x, baseY + 1.04 * scale, z), colour, Enum.Material.Metal, nil, false)
	P.cylinder(cup, "Rim", Vector3.new(1.02 * scale, 0.10 * scale, 1.02 * scale), CFrame.new(x, baseY + 1.18 * scale, z), BRASS_BRIGHT, Enum.Material.Metal, nil, false)

	-- Three-piece side handles make the cup silhouette readable from the lobby.
	for _, side in { -1, 1 } do
		local sx = x + side * 0.54 * scale
		visualPart(cup, "HandleSide", Vector3.new(0.12 * scale, 0.48 * scale, 0.12 * scale), CFrame.new(sx, baseY + 0.98 * scale, z), BRASS_BRIGHT, Enum.Material.Metal)
		visualPart(cup, "HandleTop", Vector3.new(0.26 * scale, 0.12 * scale, 0.12 * scale), CFrame.new(x + side * 0.43 * scale, baseY + 1.22 * scale, z), BRASS_BRIGHT, Enum.Material.Metal)
		visualPart(cup, "HandleLow", Vector3.new(0.22 * scale, 0.12 * scale, 0.12 * scale), CFrame.new(x + side * 0.43 * scale, baseY + 0.76 * scale, z), BRASS_BRIGHT, Enum.Material.Metal)
	end
end

local function addShield(parent: Instance, x: number, baseY: number, z: number)
	local shield = P.model(parent, "ScholarShield")
	P.cylinder(shield, "Plinth", Vector3.new(0.62, 0.14, 0.62), CFrame.new(x, baseY + 0.07, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
	visualPart(shield, "ShieldBody", Vector3.new(0.92, 1.12, 0.14), CFrame.new(x, baseY + 0.72, z), BLUE, Enum.Material.Metal)
	visualPart(shield, "ShieldTop", Vector3.new(1.02, 0.12, 0.16), CFrame.new(x, baseY + 1.28, z), BRASS_BRIGHT, Enum.Material.Metal)
	visualPart(shield, "ShieldPoint", Vector3.new(0.28, 0.22, 0.16), CFrame.new(x, baseY + 0.10, z), BRASS_BRIGHT, Enum.Material.Metal)
	local emblem = visualPart(shield, "ShieldStar", Vector3.new(0.54, 0.44, 0.05), CFrame.new(x, baseY + 0.76, z + 0.10), NAVY_DEEP, Enum.Material.SmoothPlastic)
	addFrontText(emblem, "★", BRASS_BRIGHT, Enum.Font.GothamBlack, 46, NAVY_DEEP)
	for _, side in { -1, 1 } do
		visualPart(shield, "ShieldBorder", Vector3.new(0.08, 0.96, 0.08), CFrame.new(x + side * 0.48, baseY + 0.72, z + 0.08) * CFrame.Angles(0, 0, math.rad(side * 12)), BRASS, Enum.Material.Metal)
	end
end

local function addLaurelMedal(parent: Instance, x: number, baseY: number, z: number)
	local medal = P.model(parent, "ArtsLaurel")
	P.cylinder(medal, "MedalRim", Vector3.new(0.92, 0.12, 0.92), CFrame.new(x, baseY + 0.66, z) * CFrame.Angles(math.rad(90), 0, 0), BRASS, Enum.Material.Metal, nil, false)
	local face = visualPart(medal, "MedalFace", Vector3.new(0.70, 0.70, 0.06), CFrame.new(x, baseY + 0.66, z + 0.10), RUBY, Enum.Material.SmoothPlastic)
	addFrontText(face, "♫", CREAM, Enum.Font.GothamBlack, 42, NAVY_DEEP)
	P.cylinder(medal, "MedalStem", Vector3.new(0.12, 0.42, 0.12), CFrame.new(x, baseY + 0.25, z), BRASS, Enum.Material.Metal, nil, false)
	P.cylinder(medal, "MedalBase", Vector3.new(0.62, 0.14, 0.62), CFrame.new(x, baseY + 0.07, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
	for _, side in { -1, 1 } do
		local leafX = x + side * 0.48
		visualPart(medal, "LaurelStem", Vector3.new(0.08, 0.88, 0.08), CFrame.new(leafX, baseY + 0.70, z - 0.02) * CFrame.Angles(0, 0, math.rad(side * 30)), LAUREL, Enum.Material.Grass)
		for _, dy in { -0.24, 0.04, 0.32 } do
			visualPart(medal, "LaurelLeaf", Vector3.new(0.24, 0.10, 0.07), CFrame.new(x + side * (0.42 + math.abs(dy) * 0.24), baseY + 0.70 + dy, z + 0.02) * CFrame.Angles(0, 0, math.rad(side * 28)), LAUREL, Enum.Material.Grass)
		end
	end
end

local function addOpenBook(parent: Instance, x: number, baseY: number, z: number)
	local book = P.model(parent, "STEMBook")
	P.cylinder(book, "BookBase", Vector3.new(0.72, 0.12, 0.72), CFrame.new(x, baseY + 0.06, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
	visualPart(book, "LeftPage", Vector3.new(0.58, 0.12, 0.82), CFrame.new(x - 0.28, baseY + 0.40, z) * CFrame.Angles(0, 0, math.rad(-18)), IVORY, Enum.Material.SmoothPlastic)
	visualPart(book, "RightPage", Vector3.new(0.58, 0.12, 0.82), CFrame.new(x + 0.28, baseY + 0.40, z) * CFrame.Angles(0, 0, math.rad(18)), IVORY, Enum.Material.SmoothPlastic)
	visualPart(book, "BookSpine", Vector3.new(0.10, 0.52, 0.84), CFrame.new(x, baseY + 0.42, z), BRASS, Enum.Material.Metal)
	visualPart(book, "BookCover", Vector3.new(1.24, 0.08, 0.88), CFrame.new(x, baseY + 0.77, z - 0.01), BLUE, Enum.Material.SmoothPlastic)
	visualPart(book, "Bookmark", Vector3.new(0.12, 0.56, 0.06), CFrame.new(x + 0.22, baseY + 0.62, z + 0.46), RUBY, Enum.Material.SmoothPlastic)
end

local function addPennant(parent: Instance, x: number, baseY: number, z: number)
	local pennant = P.model(parent, "AthleticsPennant")
	P.cylinder(pennant, "Stand", Vector3.new(0.64, 0.14, 0.64), CFrame.new(x, baseY + 0.07, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
	visualPart(pennant, "PennantPole", Vector3.new(0.10, 1.35, 0.10), CFrame.new(x - 0.40, baseY + 0.78, z), BRASS, Enum.Material.Metal)
	visualPart(pennant, "PennantFlag", Vector3.new(0.92, 0.64, 0.10), CFrame.new(x + 0.04, baseY + 1.00, z), RUBY, Enum.Material.Fabric)
	visualPart(pennant, "PennantPoint", Vector3.new(0.30, 0.28, 0.10), CFrame.new(x + 0.62, baseY + 1.00, z), RUBY, Enum.Material.Fabric)
	local mark = visualPart(pennant, "PennantMark", Vector3.new(0.44, 0.24, 0.05), CFrame.new(x + 0.10, baseY + 1.00, z + 0.08), CREAM, Enum.Material.SmoothPlastic)
	addFrontText(mark, "P", NAVY_DEEP, Enum.Font.GothamBlack, 40, RUBY)
end

local function addStarMedal(parent: Instance, x: number, baseY: number, z: number)
	local medal = P.model(parent, "CreativeStar")
	P.cylinder(medal, "StarRim", Vector3.new(0.84, 0.12, 0.84), CFrame.new(x, baseY + 0.70, z) * CFrame.Angles(math.rad(90), 0, 0), BRASS, Enum.Material.Metal, nil, false)
	visualPart(medal, "RibbonLeft", Vector3.new(0.22, 0.54, 0.08), CFrame.new(x - 0.15, baseY + 1.22, z), BLUE, Enum.Material.Fabric)
	visualPart(medal, "RibbonRight", Vector3.new(0.22, 0.54, 0.08), CFrame.new(x + 0.15, baseY + 1.22, z), RUBY, Enum.Material.Fabric)
	local star = visualPart(medal, "StarFace", Vector3.new(0.62, 0.62, 0.06), CFrame.new(x, baseY + 0.70, z + 0.10), BRASS_BRIGHT, Enum.Material.Metal)
	addFrontText(star, "★", NAVY_DEEP, Enum.Font.GothamBlack, 46, CREAM)
	P.cylinder(medal, "StarBase", Vector3.new(0.60, 0.14, 0.60), CFrame.new(x, baseY + 0.07, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
end

local function addShelfSpot(parent: Instance, x: number, sourceY: number, targetY: number)
	local source = Vector3.new(x, sourceY, CENTER_Z + 0.80)
	local target = Vector3.new(x, targetY, CENTER_Z + 0.10)
	local emitter = visualPart(parent, "ShelfSpotEmitter", Vector3.new(0.18, 0.08, 0.18), CFrame.lookAt(source, target), Color3.new(1, 1, 1), Enum.Material.Neon, 1)
	local light = Instance.new("SpotLight")
	light.Name = "DirectedShelfLight"
	light.Face = Enum.NormalId.Front
	light.Color = Color3.fromRGB(255, 224, 164)
	light.Brightness = 2.2
	light.Range = 7.5
	light.Angle = 58
	light.Shadows = true
	light.Parent = emitter
end

function HonorsGallery.build(parent: Instance): Model
	local gallery = P.model(parent, "HonorsGallery")

	-- The sole collidable object spans the exact 7.7 x 7.0 x 2.7 case envelope.
	local collider = P.part(
		gallery,
		"CaseCollider",
		Vector3.new(CASE_WIDTH, CASE_HEIGHT, CASE_DEPTH),
		CFrame.new(CENTER_X, BASE_Y + CASE_HEIGHT * 0.5, CENTER_Z),
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic,
		1,
		true
	)
	collider.CanTouch = false
	collider.CanQuery = true

	-- Walnut plinth and frame. All visible geometry stays inside the collider envelope.
	visualPart(gallery, "Plinth", Vector3.new(7.7, 0.50, 2.50), CFrame.new(CENTER_X, BASE_Y + 0.25, CENTER_Z), WALNUT, Enum.Material.Wood)
	visualPart(gallery, "PlinthCap", Vector3.new(7.55, 0.12, 2.42), CFrame.new(CENTER_X, BASE_Y + 0.56, CENTER_Z), BRASS, Enum.Material.Metal)
	visualPart(gallery, "BackFelt", Vector3.new(7.10, 5.68, 0.14), CFrame.new(CENTER_X, BASE_Y + 3.42, CENTER_Z - 1.22), NAVY_FELT, Enum.Material.Fabric)
	visualPart(gallery, "BackShadow", Vector3.new(6.92, 5.48, 0.06), CFrame.new(CENTER_X, BASE_Y + 3.42, CENTER_Z - 1.13), NAVY_DEEP, Enum.Material.SmoothPlastic)

	for _, side in { -1, 1 } do
		visualPart(gallery, "WalnutSide", Vector3.new(0.30, 5.98, 2.36), CFrame.new(CENTER_X + side * 3.62, BASE_Y + 3.48, CENTER_Z), WALNUT, Enum.Material.Wood)
		visualPart(gallery, "BrassSideLine", Vector3.new(0.07, 5.68, 0.08), CFrame.new(CENTER_X + side * 3.42, BASE_Y + 3.48, CENTER_Z + 1.18), BRASS_BRIGHT, Enum.Material.Metal)
	end

	visualPart(gallery, "TopCrown", Vector3.new(7.7, 0.34, 2.48), CFrame.new(CENTER_X, BASE_Y + 6.78, CENTER_Z), WALNUT, Enum.Material.Wood)
	visualPart(gallery, "TopBrassLine", Vector3.new(7.35, 0.08, 0.08), CFrame.new(CENTER_X, BASE_Y + 6.58, CENTER_Z + 1.20), BRASS_BRIGHT, Enum.Material.Metal)
	local fascia = visualPart(gallery, "HonorsFascia", Vector3.new(6.72, 0.58, 0.12), CFrame.new(CENTER_X, BASE_Y + 6.38, CENTER_Z + 1.29), NAVY_DEEP, Enum.Material.SmoothPlastic)
	addFrontText(fascia, "PENCILBROOK HONORS", BRASS_BRIGHT, Enum.Font.GothamBlack, 34, NAVY_DEEP)

	-- Two generous shelves, each edged with a warm brass highlight.
	for _, shelf in {
		{ y = BASE_Y + 2.25, name = "LowerShelf" },
		{ y = BASE_Y + 4.78, name = "UpperShelf" },
	} do
		visualPart(gallery, shelf.name, Vector3.new(6.92, 0.16, 1.90), CFrame.new(CENTER_X, shelf.y, CENTER_Z + 0.02), WALNUT_LIGHT, Enum.Material.Wood)
		visualPart(gallery, shelf.name .. "BrassEdge", Vector3.new(6.80, 0.08, 0.08), CFrame.new(CENTER_X, shelf.y + 0.12, CENTER_Z + 0.99), BRASS_BRIGHT, Enum.Material.Metal)
	end

	-- Lower shelf: cup, arts/laurel, and scholar shield.
	addCup(gallery, CENTER_X - 2.35, BASE_Y + 2.42, CENTER_Z + 0.02, 0.78, BRASS_BRIGHT)
	addLaurelMedal(gallery, CENTER_X, BASE_Y + 2.42, CENTER_Z + 0.02)
	addShield(gallery, CENTER_X + 2.35, BASE_Y + 2.42, CENTER_Z + 0.02)
	addShelfLabel(gallery, CENTER_X - 2.35, BASE_Y + 2.05, "VARSITY")
	addShelfLabel(gallery, CENTER_X, BASE_Y + 2.05, "ARTS")
	addShelfLabel(gallery, CENTER_X + 2.35, BASE_Y + 2.05, "SCHOLAR")

	-- Upper shelf: STEM book, athletics handled cup, and creative star medal.
	addOpenBook(gallery, CENTER_X - 2.35, BASE_Y + 4.95, CENTER_Z + 0.02)
	addCup(gallery, CENTER_X, BASE_Y + 4.95, CENTER_Z + 0.02, 0.68, RUBY)
	addStarMedal(gallery, CENTER_X + 2.35, BASE_Y + 4.95, CENTER_Z + 0.02)
	addShelfLabel(gallery, CENTER_X - 2.35, BASE_Y + 4.58, "STEM")
	addShelfLabel(gallery, CENTER_X, BASE_Y + 4.58, "SPORT")
	addShelfLabel(gallery, CENTER_X + 2.35, BASE_Y + 4.58, "CREATIVE")

	-- Thin, clear glazing sits at the positive-Z frontage and does not occlude the display.
	local glazing = visualPart(
		gallery,
		"Glazing",
		Vector3.new(7.02, 5.38, 0.06),
		CFrame.new(CENTER_X, BASE_Y + 3.34, CENTER_Z + 1.25),
		GLASS_TINT,
		Enum.Material.SmoothPlastic,
		0.94
	)
	glazing.CastShadow = false
	glazing.Reflectance = 0.02

	-- Warm, directed lights are local to each shelf and aimed back/down at its awards.
	for _, x in { CENTER_X - 2.35, CENTER_X, CENTER_X + 2.35 } do
		addShelfSpot(gallery, x, BASE_Y + 6.13, BASE_Y + 4.90)
		addShelfSpot(gallery, x, BASE_Y + 4.40, BASE_Y + 2.38)
	end

	-- Primitive cylinders expose CanQuery by default; keep only the envelope collider queryable.
	for _, descendant in gallery:GetDescendants() do
		if descendant:IsA("BasePart") and descendant ~= collider then
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end

	return gallery
end

return HonorsGallery
