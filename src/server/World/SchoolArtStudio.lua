--!strict
-- F1 Art + Music Studio furnishing.
-- All coordinates are world-space. The room floor is Y=2 and the ceiling is Y=13.94.
-- The north teaching wall is at Z ~= -78.1; its front face looks toward -Z.
local P = require(script.Parent.Primitives)

local Studio = {}

local FLOOR_Y = 2
local CEILING_Y = 13.94
local ROOM_MIN_X = 82.9
local ROOM_MAX_X = 111.425
local ROOM_MIN_Z = -96.425
local ROOM_MAX_Z = -77.86
local BOARD_Z = -78.18
local BOARD_CENTER = Vector3.new(97.15, 8.15, BOARD_Z)
local CAMERA_POSITION = Vector3.new(88.7, 7.15, -91.0)
local CAMERA_LOOK_AT = Vector3.new(97.15, 7.55, -78.35)

local INK = Color3.fromRGB(30, 40, 48)
local PETROL = Color3.fromRGB(48, 91, 96)
local PETROL_DARK = Color3.fromRGB(31, 61, 68)
local PETROL_LIGHT = Color3.fromRGB(103, 157, 153)
local CREAM = Color3.fromRGB(245, 237, 216)
local PAPER = Color3.fromRGB(239, 232, 211)
local WALNUT = Color3.fromRGB(92, 57, 40)
local WALNUT_LIGHT = Color3.fromRGB(143, 91, 57)
local BRASS = Color3.fromRGB(210, 163, 75)
local BRASS_BRIGHT = Color3.fromRGB(245, 204, 104)
local CLAY = Color3.fromRGB(183, 112, 77)
local CLAY_LIGHT = Color3.fromRGB(218, 151, 105)
local CORAL = Color3.fromRGB(214, 105, 105)
local SUN = Color3.fromRGB(239, 191, 74)
local COBALT = Color3.fromRGB(63, 111, 184)
local TEAL = Color3.fromRGB(70, 164, 155)
local VIOLET = Color3.fromRGB(126, 94, 166)
local LEAF = Color3.fromRGB(92, 145, 92)
local GLASS = Color3.fromRGB(150, 206, 211)
local BLACK = Color3.fromRGB(22, 25, 28)

local function visualPart(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?
): Part
	local physical = name=="WorkbenchTop" or name=="WorkbenchLeg" or name=="LowerShelf" or name=="ColorStudyCanvas" or name=="EaselFoot" or name=="RackPost" or name=="RackShelf" or name=="PianoBody" or name=="Seat"
	local part = P.part(parent, name, size, frame, colour, material, transparency, physical)
	part.CanTouch = false
	part.CanQuery = physical
	return part
end

local function addText(part: BasePart, text: string, colour: Color3, font: Enum.Font, pixelsPerStud: number, stroke: Color3?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Lettering"
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.AlwaysOnTop = false
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.86)
	label.Position = UDim2.fromScale(0.04, 0.07)
	label.Font = font
	label.Text = text
	label.TextColor3 = colour
	label.TextScaled = true
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	if stroke then
		label.TextStrokeColor3 = stroke
		label.TextStrokeTransparency = 0.22
	end
	label.Parent = gui
end

local function addBoardText(parent: Instance, name: string, position: Vector3, size: Vector3, text: string, colour: Color3, font: Enum.Font)
	local panel = visualPart(parent, name, size, CFrame.new(position), Color3.fromRGB(38, 75, 78), Enum.Material.SmoothPlastic)
	addText(panel, text, colour, font, 34, PETROL_DARK)
	return panel
end

local function addBoardSwatch(parent: Instance, x: number, y: number, colour: Color3, name: string)
	visualPart(parent, name, Vector3.new(0.48, 0.48, 0.035), CFrame.new(x, y, BOARD_Z - 0.13), colour, Enum.Material.SmoothPlastic)
end

local function addStudyGui(canvas: BasePart, palette: number)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "OriginalColorStudy"
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 70
	gui.Parent = canvas

	local wash = Instance.new("Frame")
	wash.Name = "WarmWash"
	wash.BorderSizePixel = 0
	wash.BackgroundColor3 = if palette == 1 then Color3.fromRGB(230, 193, 139) elseif palette == 2 then Color3.fromRGB(115, 157, 183) else Color3.fromRGB(202, 166, 126)
	wash.Size = UDim2.fromScale(1, 1)
	wash.Parent = gui

	local sky = Instance.new("Frame")
	sky.Name = "SkyBand"
	sky.BorderSizePixel = 0
	sky.BackgroundColor3 = if palette == 1 then COBALT elseif palette == 2 then PETROL_LIGHT else CORAL
	sky.Position = UDim2.fromScale(0.06, 0.07)
	sky.Size = UDim2.fromScale(0.88, 0.29)
	sky.Parent = gui

	local hill = Instance.new("Frame")
	hill.Name = "GestureShape"
	hill.BorderSizePixel = 0
	hill.BackgroundColor3 = if palette == 1 then LEAF elseif palette == 2 then VIOLET else SUN
	hill.Position = UDim2.fromScale(0.14, 0.43)
	hill.Size = UDim2.fromScale(0.72, 0.40)
	hill.Rotation = if palette == 2 then -7 else 5
	hill.Parent = gui

	local accent = Instance.new("Frame")
	accent.Name = "AccentMark"
	accent.BorderSizePixel = 0
	accent.BackgroundColor3 = if palette == 1 then CORAL elseif palette == 2 then SUN else COBALT
	accent.Position = UDim2.fromScale(0.29, 0.30)
	accent.Size = UDim2.fromScale(0.38, 0.16)
	accent.Rotation = -16
	accent.Parent = gui

	local signature = Instance.new("TextLabel")
	signature.Name = "StudyNumber"
	signature.BackgroundTransparency = 1
	signature.Text = string.format("STUDY 0%d", palette)
	signature.TextColor3 = INK
	signature.TextScaled = true
	signature.Font = Enum.Font.GothamBold
	signature.TextXAlignment = Enum.TextXAlignment.Right
	signature.Size = UDim2.fromScale(0.34, 0.12)
	signature.Position = UDim2.fromScale(0.58, 0.83)
	signature.Parent = gui
end

local function addEasel(parent: Instance, x: number, palette: number)
	local easel = P.model(parent, string.format("Easel_%02d", palette))
	-- The pivot is at floor level. Local -Z points toward the painters and the workbench.
	local at = Vector3.new(x, FLOOR_Y, -94.25)
	local base = CFrame.lookAt(at, at + Vector3.zAxis, Vector3.yAxis)
	local plane = base * CFrame.new(0, 3.82, 0) * CFrame.Angles(math.rad(8), 0, 0)
	local w, h, trimWidth = 2.75, 2.15, 0.13
	local function wood(name: string, size: Vector3, cf: CFrame, dark: boolean?): Part
		return visualPart(easel, name, size, cf, if dark then WALNUT else WALNUT_LIGHT, Enum.Material.Wood)
	end
	local function brace(name: string, bottom: Vector3, top: Vector3)
		local up = (top-bottom).Unit
		local right = up:Cross(base.ZVector).Unit
		wood(name, Vector3.new(0.14, (top-bottom).Magnitude, 0.14), CFrame.fromMatrix((bottom+top)/2, right, up, right:Cross(up)), true)
	end

	local foot = wood("EaselFoot", Vector3.new(2.76, 0.14, 0.42), base * CFrame.new(0, 0.07, -0.43))
	easel.PrimaryPart = foot
	foot.PivotOffset = foot.CFrame:ToObjectSpace(base)
	local canvas = visualPart(easel, "ColorStudyCanvas", Vector3.new(w, h, 0.12), plane, PAPER, Enum.Material.SmoothPlastic)
	addStudyGui(canvas, palette)
	for _, side in {-1, 1} do
		wood("CanvasFrame", Vector3.new(trimWidth, h, 0.17), plane * CFrame.new(side*(w+trimWidth)/2, 0, 0))
		wood("CanvasFrame", Vector3.new(w+2*trimWidth, trimWidth, 0.17), plane * CFrame.new(0, side*(h+trimWidth)/2, 0))
		brace("EaselLeg", base:PointToWorldSpace(Vector3.new(side*1.20, 0.14, -0.43)), plane:PointToWorldSpace(Vector3.new(side*0.58, 0.95, 0.14)))
	end
	wood("CenterRail", Vector3.new(3.18, 0.14, 0.4), plane * CFrame.new(0, -h/2-trimWidth-0.07, -0.04), true)
	local rearFoot = base * CFrame.new(0, 0.06, 1.25)
	wood("RearFoot", Vector3.new(0.38, 0.12, 0.32), rearFoot)
	local hinge = plane:PointToWorldSpace(Vector3.new(0, 0.83, 0.26))
	wood("HingeBar", Vector3.new(1.50, 0.15, 0.25), plane * CFrame.new(0, 0.83, 0.22), true)
	brace("EaselBackLeg", rearFoot.Position + Vector3.yAxis*0.06, hinge)
end

local function addPalette(parent: Instance, x: number, z: number)
	local palette = P.model(parent, "PaintPalette")
	visualPart(palette, "PaletteBoard", Vector3.new(1.85, 0.10, 1.25), CFrame.new(x, 4.27, z), WALNUT_LIGHT, Enum.Material.Wood)
	for index, colour in {
		{ -0.56, 0.25, CORAL },
		{ 0.00, 0.30, SUN },
		{ 0.56, 0.25, COBALT },
		{ -0.48, -0.25, LEAF },
		{ 0.10, -0.30, VIOLET },
		{ 0.62, -0.24, PAPER },
	} do
		local dot = colour[3] :: Color3
		visualPart(palette, "PigmentDaub" .. tostring(index), Vector3.new(0.28, 0.08, 0.28), CFrame.new(x + (colour[1] :: number), 4.36, z + (colour[2] :: number)), dot, Enum.Material.SmoothPlastic)
	end
end

local function addBrushJar(parent: Instance, x: number, z: number)
	local jar = P.model(parent, "BrushJar")
	P.cylinder(jar, "GlassJar", Vector3.new(0.66, 0.76, 0.66), CFrame.new(x, 4.60, z), GLASS, Enum.Material.Glass, 0.22, false)
	P.cylinder(jar, "JarRim", Vector3.new(0.72, 0.10, 0.72), CFrame.new(x, 4.98, z), WALNUT_LIGHT, Enum.Material.Wood, nil, false)
	for index, angle in { -20, -7, 8, 23 } do
		local radians = math.rad(angle)
		local brushX = x + math.sin(radians) * 0.25
		local brushZ = z + math.cos(radians) * 0.25
		visualPart(jar, "BrushHandle", Vector3.new(0.07, 1.55, 0.07), CFrame.new(brushX, 5.60, brushZ) * CFrame.Angles(math.rad(angle), 0, 0), if index % 2 == 0 then WALNUT else SUN, Enum.Material.Wood)
		visualPart(jar, "BrushTip", Vector3.new(0.10, 0.34, 0.10), CFrame.new(brushX, 6.45, brushZ), if index % 2 == 0 then CORAL else COBALT, Enum.Material.Fabric)
	end
end

local function addPigmentTube(parent: Instance, x: number, z: number, colour: Color3, rotation: number)
	local tube = P.model(parent, "PigmentTube")
	local f=CFrame.new(x,4.35,z)*CFrame.Angles(0,math.rad(rotation),math.pi/2)
	P.cylinder(tube,"TubeBody",Vector3.new(.24,.65,.24),f,colour,Enum.Material.SmoothPlastic,nil,false)
	P.cylinder(tube,"TubeCap",Vector3.new(.22,.13,.22),f*CFrame.new(0,.39,0),BRASS,Enum.Material.Metal,nil,false)
end

local function addWorkbench(parent: Instance)
	local bench = P.model(parent, "CommunalWorkBench")
	visualPart(bench, "WorkbenchTop", Vector3.new(9.0, 0.34, 2.05), CFrame.new(98.2, 4.05, -89.65), WALNUT_LIGHT, Enum.Material.Wood)
	visualPart(bench, "WorkbenchEdge", Vector3.new(8.75, 0.10, 0.10), CFrame.new(98.2, 3.83, -90.63), BRASS, Enum.Material.Metal)
	for _, x in {94.25, 102.15} do
		visualPart(bench, "WorkbenchLeg", Vector3.new(0.30, 2.05, 1.48), CFrame.new(x, 3.00, -89.65), WALNUT, Enum.Material.Wood)
	end
	visualPart(bench, "LowerShelf", Vector3.new(7.60, 0.18, 1.10), CFrame.new(98.2, 2.58, -89.65), WALNUT, Enum.Material.Wood)

	addPalette(bench, 95.55, -89.58)
	addBrushJar(bench, 98.10, -89.62)
	addPigmentTube(bench, 99.65, -89.30, CORAL, -18)
	addPigmentTube(bench, 100.10, -89.34, COBALT, 16)
	addPigmentTube(bench, 100.56, -89.30, SUN, -12)

	local paper = visualPart(bench, "SketchPaper", Vector3.new(1.35, 0.035, 0.95), CFrame.new(102.0, 4.24, -89.55) * CFrame.Angles(0, math.rad(-5), 0), PAPER, Enum.Material.SmoothPlastic)
	local paperGui = Instance.new("SurfaceGui")
	paperGui.Name = "SketchMarks"
	paperGui.Face = Enum.NormalId.Top
	paperGui.LightInfluence = 0
	paperGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	paperGui.PixelsPerStud = 55
	paperGui.Parent = paper
	for index, colour in { CORAL, COBALT, LEAF } do
		local mark = Instance.new("Frame")
		mark.Name = "ColourMark" .. tostring(index)
		mark.BorderSizePixel = 0
		mark.BackgroundColor3 = colour
		mark.Size = UDim2.fromScale(0.08, 0.58)
		mark.Position = UDim2.fromScale(0.22 + index * 0.16, 0.22)
		mark.Rotation = index * 13
		mark.Parent = paperGui
	end

	for index, x in {94.9, 98.2, 101.5} do
		local stool = P.model(bench, "WorkshopStool" .. tostring(index))
		local z = -87.95
		P.cylinder(stool, "Seat", Vector3.new(1.15, 0.20, 1.15), CFrame.new(x, 3.55, z), WALNUT_LIGHT, Enum.Material.Wood, nil, true)
		P.cylinder(stool, "Stem", Vector3.new(0.18, 1.45, 0.18), CFrame.new(x, 2.82, z), BRASS, Enum.Material.Metal, nil, false)
		for _, side in {-1, 1} do
			visualPart(stool, "StoolFoot", Vector3.new(1.00, 0.10, 0.14), CFrame.new(x, 2.16, z + side * 0.32), WALNUT, Enum.Material.Wood)
		end
	end
end

local function addDryingRack(parent: Instance)
	local rack = P.model(parent, "ArtDryingAndClayRack")
	local x = 107.0
	local z = -84.0
	for _, y in {2.70, 5.05, 7.40} do
		visualPart(rack, "RackShelf", Vector3.new(3.10, 0.16, 0.72), CFrame.new(x, y, z), WALNUT_LIGHT, Enum.Material.Wood)
		visualPart(rack, "ShelfBand", Vector3.new(2.80, 0.08, 0.08), CFrame.new(x, y + 0.12, z - 0.34), BRASS, Enum.Material.Metal)
	end
	for _, side in {-1, 1} do
		visualPart(rack, "RackPost", Vector3.new(0.18, 5.25, 0.18), CFrame.new(x + side * 1.40, 5.10, z), WALNUT, Enum.Material.Wood)
	end
	for index, colour in { CORAL, SUN, COBALT, TEAL } do
		local shelfY = 2.70 + math.floor((index-1)/2)*2.35
		local mount = CFrame.new(x + (if index%2 == 1 then -0.70 else 0.70), shelfY+0.08, z-0.22)
		local paper = visualPart(rack, "DryingStudy" .. tostring(index), Vector3.new(0.82, 1.52, 0.055), mount * CFrame.Angles(math.rad(5), 0, 0) * CFrame.new(0, 0.76, 0), if index % 2 == 0 then PAPER else Color3.fromRGB(229, 220, 196), Enum.Material.SmoothPlastic)
		local gui = Instance.new("SurfaceGui")
		gui.Name = "DryingColour"
		gui.Face = Enum.NormalId.Front
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 45
		gui.Parent = paper
		local mark = Instance.new("Frame")
		mark.Name = "PaintSwipe"
		mark.BorderSizePixel = 0
		mark.BackgroundColor3 = colour
		mark.Size = UDim2.fromScale(0.70, 0.20)
		mark.Position = UDim2.fromScale(0.15, 0.38)
		mark.Rotation = -12 + index * 7
		mark.Parent = gui
	end
	for index, colour in { CLAY, CLAY_LIGHT, PETROL_LIGHT } do
		local clay = P.model(rack, "ClayPiece" .. tostring(index))
		P.cylinder(clay, "ClayBody", Vector3.new(0.52, 0.50, 0.52), CFrame.new(x - 0.90 + index * 0.72, 7.73, z), colour, Enum.Material.SmoothPlastic, nil, false)
		P.cylinder(clay, "ClayRim", Vector3.new(0.40, 0.08, 0.40), CFrame.new(x - 0.90 + index * 0.72, 8.02, z), colour, Enum.Material.SmoothPlastic, nil, false)
	end
end

local function addPiano(parent: Instance)
	local piano = P.model(parent, "UprightPiano")
	local x = 107.15
	local z = -91.55
	visualPart(piano, "PianoBody", Vector3.new(4.20, 4.40, 1.15), CFrame.new(x, 4.20, z), BLACK, Enum.Material.Wood)
	visualPart(piano, "PianoTop", Vector3.new(4.38, 0.18, 1.28), CFrame.new(x, 6.47, z), WALNUT_LIGHT, Enum.Material.Wood)
	visualPart(piano, "MusicDesk", Vector3.new(2.85, 1.18, 0.10), CFrame.new(x, 5.65, z - 0.62) * CFrame.Angles(math.rad(-9), 0, 0), WALNUT_LIGHT, Enum.Material.Wood)
	local keybed = visualPart(piano, "KeyBed", Vector3.new(3.62, 0.22, 0.48), CFrame.new(x, 4.95, z - 0.68), PAPER, Enum.Material.SmoothPlastic)
	for index = 0, 11 do
		visualPart(piano, "WhiteKey", Vector3.new(0.27, 0.035, 0.42), CFrame.new(x - 1.48 + index * 0.27, 5.09, z - 0.94), CREAM, Enum.Material.SmoothPlastic)
	end
	for _, index in {1, 2, 4, 5, 6, 8, 9, 11} do
		visualPart(piano, "BlackKey", Vector3.new(0.14, 0.06, 0.25), CFrame.new(x - 1.34 + index * 0.27, 5.15, z - 1.03), BLACK, Enum.Material.SmoothPlastic)
	end
	visualPart(piano, "PianoPedal", Vector3.new(1.05, 0.08, 0.12), CFrame.new(x, 2.25, z - 0.48), BRASS, Enum.Material.Metal)
	local bench = P.model(piano, "PianoBench")
	visualPart(bench, "Seat", Vector3.new(2.0, 0.25, 0.72), CFrame.new(x, 3.45, z - 2.0), WALNUT_LIGHT, Enum.Material.Wood)
	for _, side in {-1, 1} do
		visualPart(bench, "Leg", Vector3.new(0.16, 1.25, 0.16), CFrame.new(x + side * 0.68, 2.76, z - 2.0), BLACK, Enum.Material.Wood)
	end
	local plaque = visualPart(piano, "MusicCornerPlaque", Vector3.new(2.20, 0.42, 0.06), CFrame.new(x, 6.02, z - 0.61), PETROL_DARK, Enum.Material.SmoothPlastic)
	addText(plaque, "MUSIC CORNER", BRASS_BRIGHT, Enum.Font.GothamBold, 42, PETROL_DARK)
end

local function addPortraitAndBoard(parent: Instance)
	local board = P.model(parent, "TeachingBoard")
	visualPart(board, "BoardBacking", Vector3.new(22.8, 8.65, 0.16), CFrame.new(BOARD_CENTER), PETROL, Enum.Material.SmoothPlastic)
	for _, side in {-1, 1} do
		visualPart(board, "BoardFrameVertical", Vector3.new(0.24, 8.90, 0.25), CFrame.new(BOARD_CENTER.X + side * 11.55, BOARD_CENTER.Y, BOARD_Z - 0.10), WALNUT, Enum.Material.Wood)
	end
	for _, y in {BOARD_CENTER.Y - 4.30, BOARD_CENTER.Y + 4.30} do
		visualPart(board, "BoardFrameHorizontal", Vector3.new(23.1, 0.24, 0.25), CFrame.new(BOARD_CENTER.X, y, BOARD_Z - 0.10), WALNUT, Enum.Material.Wood)
	end
	local header = addBoardText(board, "BoardHeader", Vector3.new(BOARD_CENTER.X, 12.00, BOARD_Z - 0.14), Vector3.new(9.2, 0.52, 0.05), "LOOK CLOSELY  /  LIGHT + SHAPE", BRASS_BRIGHT, Enum.Font.GothamBlack)
	header.CFrame = CFrame.new(BOARD_CENTER.X, 12.00, BOARD_Z - 0.14)

	-- A real-image surface is intentionally not created. The parent can attach its image directly to this clear -Z face.
	local print = visualPart(parent, "MonaLisaPrint", Vector3.new(4.35, 6.42, 0.08), CFrame.new(BOARD_CENTER.X, 8.00, BOARD_Z - 0.24), CREAM, Enum.Material.SmoothPlastic)
	print:SetAttribute("ImageFace", "Front (-Z)")
	print:SetAttribute("Artwork", "Leonardo da Vinci / Mona Lisa")

	local frame = P.model(parent, "MonaLisaGildedFrame")
	local frameZ = BOARD_Z - 0.30
	for _, side in {-1, 1} do
		visualPart(frame, "GildedSide", Vector3.new(0.34, 6.90, 0.20), CFrame.new(BOARD_CENTER.X + side * 2.38, 8.00, frameZ), BRASS_BRIGHT, Enum.Material.Metal)
	end
	for _, y in {4.55, 11.45} do
		visualPart(frame, "GildedRail", Vector3.new(5.10, 0.34, 0.20), CFrame.new(BOARD_CENTER.X, y, frameZ), BRASS_BRIGHT, Enum.Material.Metal)
	end
	for _, side in {-1, 1} do
		for _, y in {4.55, 11.45} do
			P.ball(frame, "FrameCorner", 0.42, CFrame.new(BOARD_CENTER.X + side * 2.38, y, frameZ), BRASS_BRIGHT, Enum.Material.Metal, nil, false)
		end
	end

	local nameplate = visualPart(parent, "MonaLisaNameplate", Vector3.new(4.95, 0.62, 0.07), CFrame.new(BOARD_CENTER.X, 4.05, BOARD_Z - 0.33), PETROL_DARK, Enum.Material.SmoothPlastic)
	addText(nameplate, "LEONARDO DA VINCI  /  MONA LISA", CREAM, Enum.Font.GothamBold, 38, PETROL_DARK)

	addBoardText(parent, "TeachingNoteLight", Vector3.new(88.94, 9.80, BOARD_Z - 0.22), Vector3.new(3.85, 0.92, 0.05), "LIGHT\nsoft edges guide the eye", CREAM, Enum.Font.GothamBold)
	addBoardText(parent, "TeachingNoteComposition", Vector3.new(88.94, 7.62, BOARD_Z - 0.22), Vector3.new(3.85, 0.92, 0.05), "COMPOSITION\nquiet triangle + balance", CREAM, Enum.Font.GothamBold)
	addBoardText(parent, "TeachingNoteSfumato", Vector3.new(105.59, 9.80, BOARD_Z - 0.22), Vector3.new(3.55, 0.92, 0.05), "SFUMATO\nsmoke-soft transitions", CREAM, Enum.Font.GothamBold)
	addBoardText(parent, "TeachingNoteLook", Vector3.new(105.59, 7.62, BOARD_Z - 0.22), Vector3.new(3.55, 0.92, 0.05), "LOOK FOR\nhands / gaze / horizon", CREAM, Enum.Font.GothamBold)

	for _, swatch in {
		{88.30, 11.16, CORAL, "BoardSwatchCoral"},
		{88.94, 11.16, SUN, "BoardSwatchSun"},
		{89.58, 11.16, COBALT, "BoardSwatchCobalt"},
		{104.95, 11.16, LEAF, "BoardSwatchLeaf"},
		{105.59, 11.16, VIOLET, "BoardSwatchViolet"},
		{106.23, 11.16, PAPER, "BoardSwatchPaper"},
	} do
		addBoardSwatch(parent, swatch[1] :: number, swatch[2] :: number, swatch[3] :: Color3, swatch[4] :: string)
	end
end

function Studio.build(interior: Instance): Model
	for _, oldName in {"F1_ArtMusicStudio", "ArtMusicStudio", "ArtStudio", "MusicStudio", "F1_ArtStudio"} do
		local old = interior:FindFirstChild(oldName)
		if old then
			old:Destroy()
		end
	end

	local studio = P.model(interior, "F1_ArtMusicStudio")
	studio:SetAttribute("FloorY", FLOOR_Y)
	studio:SetAttribute("CeilingY", CEILING_Y)
	studio:SetAttribute("RoomBounds", string.format("X %.3f..%.3f / Z %.3f..%.3f", ROOM_MIN_X, ROOM_MAX_X, ROOM_MIN_Z, ROOM_MAX_Z))
	studio:SetAttribute("SuggestedCameraPosition", CAMERA_POSITION)
	studio:SetAttribute("SuggestedCameraLookAt", CAMERA_LOOK_AT)
	studio:SetAttribute("BoardCenter", BOARD_CENTER)
	studio:SetAttribute("BoardFacing", "-Z")
	studio:SetAttribute("WestDoorwayClear", "x82.5 z-86.5 / approx 7.2 studs")
	studio:SetAttribute("WindowSightlines", "East x112 z-87.5; rear z-97 x90.7 and x103.8")

	addPortraitAndBoard(studio)
	for index, x in {90.20, 95.35, 100.50} do
		addEasel(studio, x, index)
	end
	addWorkbench(studio)
	addDryingRack(studio)
	addPiano(studio)

	return studio
end

return Studio
