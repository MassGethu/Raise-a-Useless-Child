--!strict

local P = require(script.Parent.Primitives)

local Office = {}

local FLOOR_Y = 14.5
local DESK_X, DESK_Z = 98.9, -85.35
local VISITOR_OFFSET, VISITOR_SETBACK = 2.65, 5.95
local CEILING_Y = 24.575
local ROOM_LEFT = 82.9
local ROOM_RIGHT = 111.425
local ROOM_FRONT = -96.425
local ROOM_REAR = -77.86

local WALNUT = Color3.fromRGB(83, 45, 28)
local WALNUT_DARK = Color3.fromRGB(52, 29, 21)
local WALNUT_LIGHT = Color3.fromRGB(133, 80, 43)
local WALNUT_EDGE = Color3.fromRGB(176, 112, 60)
local BRASS = Color3.fromRGB(199, 154, 63)
local BRASS_LIGHT = Color3.fromRGB(235, 199, 105)
local BLACK_LEATHER = Color3.fromRGB(21, 24, 29)
local NAVY = Color3.fromRGB(31, 52, 82)
local NAVY_DARK = Color3.fromRGB(21, 35, 58)
local CHROME = Color3.fromRGB(168, 177, 186)
local PAPER = Color3.fromRGB(247, 241, 222)
local PAPER_DARK = Color3.fromRGB(218, 206, 178)
local INK = Color3.fromRGB(33, 35, 42)
local MAROON = Color3.fromRGB(103, 33, 47)
local BINDER_BLUE = Color3.fromRGB(40, 67, 112)
local BINDER_BLACK = Color3.fromRGB(27, 30, 38)
local GREEN = Color3.fromRGB(50, 105, 68)
local PLANT = Color3.fromRGB(54, 126, 75)
local GLASS = Color3.fromRGB(132, 204, 208)

local function solid(parent: Instance, name: string, size: Vector3, position: Vector3, colour: Color3, material: Enum.Material, canCollide: boolean?): Part
	return P.part(parent, name, size, CFrame.new(position), colour, material, nil, canCollide)
end

local function trim(parent: Instance, name: string, size: Vector3, position: Vector3, colour: Color3, canCollide: boolean?): Part
	return P.part(parent, name, size, CFrame.new(position), colour, Enum.Material.Wood, nil, canCollide)
end

local function angled(parent: Instance, name: string, size: Vector3, position: Vector3, angles: Vector3, colour: Color3, material: Enum.Material, canCollide: boolean?): Part
	return P.part(parent, name, size, CFrame.new(position) * CFrame.Angles(angles.X, angles.Y, angles.Z), colour, material, nil, canCollide)
end

local function guiText(parent: Instance, name: string, value: string, colour: Color3, font: Enum.Font, size: UDim2, position: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Text = value
	label.TextColor3 = colour
	label.Font = font
	label.TextScaled = true
	label.TextWrapped = true
	label.Size = size
	label.Position = position
	label.Parent = parent
	return label
end

local function makeSurface(parent: BasePart, name: string, face: Enum.NormalId): Frame
	local surface = Instance.new("SurfaceGui")
	surface.Name = name
	surface.Face = face
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 52
	surface.LightInfluence = 0
	surface.AlwaysOnTop = false
	surface.Parent = parent

	local frame = Instance.new("Frame")
	frame.Name = "Content"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = surface
	return frame
end

local function addNameplate(parent: Model, position: Vector3)
	local plaque = solid(parent, "DeskNameplate", Vector3.new(3.8, 0.72, 0.12), position, WALNUT_DARK, Enum.Material.Wood, false)
	local inlay = solid(parent, "DeskNameplateInlay", Vector3.new(3.45, 0.52, 0.035), position + Vector3.new(0, 0, -0.075), BRASS_LIGHT, Enum.Material.Metal, false)
	local frame = makeSurface(inlay, "NameplateSurface", Enum.NormalId.Front)
	guiText(frame, "Name", "DR. EVELYN BROOKS", WALNUT_DARK, Enum.Font.GothamBold, UDim2.fromScale(0.96, 0.62), UDim2.fromScale(0.02, 0.03))
	guiText(frame, "Role", "PRINCIPAL", WALNUT_DARK, Enum.Font.Gotham, UDim2.fromScale(0.96, 0.3), UDim2.fromScale(0.02, 0.66))
	return plaque
end

local function addDiploma(parent: Model, position: Vector3)
	local diploma = P.model(parent, "FictionalDiploma")
	local outer = solid(diploma, "DiplomaWalnutFrame", Vector3.new(9.4, 5.25, 0.24), position, WALNUT_DARK, Enum.Material.Wood, false)
	local frameTrim = solid(diploma, "DiplomaBrassBorder", Vector3.new(8.98, 4.83, 0.08), position + Vector3.new(0, 0, -0.15), BRASS, Enum.Material.Metal, false)
	local paper = solid(diploma, "DiplomaPaper", Vector3.new(8.62, 4.46, 0.04), position + Vector3.new(0, 0, -0.21), PAPER, Enum.Material.SmoothPlastic, false)
	local content = makeSurface(paper, "DiplomaSurface", Enum.NormalId.Front)

	local border = Instance.new("UIStroke")
	border.Name = "PaperBorder"
	border.Color = BRASS
	border.Thickness = 3
	border.Parent = content
	guiText(content, "Header", "ASHFORD COLLEGE OF EDUCATION", WALNUT_DARK, Enum.Font.Garamond, UDim2.fromScale(0.88, 0.12), UDim2.fromScale(0.06, 0.08))
	guiText(content, "Title", "DIPLOMA", MAROON, Enum.Font.Garamond, UDim2.fromScale(0.88, 0.18), UDim2.fromScale(0.06, 0.22))
	guiText(content, "Recipient", "Principal Dr. Evelyn Brooks", INK, Enum.Font.Garamond, UDim2.fromScale(0.88, 0.12), UDim2.fromScale(0.06, 0.42))
	guiText(content, "Degree", "Doctor of Education\nin Educational Leadership", MAROON, Enum.Font.Garamond, UDim2.fromScale(0.7, 0.19), UDim2.fromScale(0.15, 0.55))
	guiText(content, "Institution", "For distinguished service to learning and community", INK, Enum.Font.Garamond, UDim2.fromScale(0.88, 0.09), UDim2.fromScale(0.06, 0.77))
	guiText(content, "Date", "Ashford, 2024", WALNUT_DARK, Enum.Font.Garamond, UDim2.fromScale(0.28, 0.08), UDim2.fromScale(0.07, 0.88))
	guiText(content, "Signatures", "M. Hart     E. Vale", WALNUT_DARK, Enum.Font.Garamond, UDim2.fromScale(0.42, 0.08), UDim2.fromScale(0.51, 0.88))

	local seal = Instance.new("Frame")
	seal.Name = "AshfordSeal"
	seal.Size = UDim2.fromScale(0.14, 0.2)
	seal.Position = UDim2.fromScale(0.79, 0.23)
	seal.BackgroundColor3 = BRASS_LIGHT
	seal.BorderSizePixel = 0
	seal.Parent = content
	local sealCorner = Instance.new("UICorner")
	sealCorner.CornerRadius = UDim.new(1, 0)
	sealCorner.Parent = seal
	local sealStroke = Instance.new("UIStroke")
	sealStroke.Color = MAROON
	sealStroke.Thickness = 2
	sealStroke.Parent = seal
	guiText(seal, "SealText", "AC\n1848", MAROON, Enum.Font.Garamond, UDim2.fromScale(0.88, 0.82), UDim2.fromScale(0.06, 0.08))
	return outer, frameTrim
end

local function addBookshelf(parent: Model, name: string, centerX: number, width: number)
	local shelf = P.model(parent, name)
	local z = ROOM_REAR - 0.68
	local height = 8.45
	local bottomY = FLOOR_Y + height * 0.5
	solid(shelf, "Back", Vector3.new(width, height, 0.24), Vector3.new(centerX, bottomY, z + 0.34), WALNUT_DARK, Enum.Material.Wood, true)
	solid(shelf, "LeftStile", Vector3.new(0.3, height, 0.86), Vector3.new(centerX - width * 0.5 + 0.16, bottomY, z), WALNUT, Enum.Material.Wood, true)
	solid(shelf, "RightStile", Vector3.new(0.3, height, 0.86), Vector3.new(centerX + width * 0.5 - 0.16, bottomY, z), WALNUT, Enum.Material.Wood, true)
	solid(shelf, "Crown", Vector3.new(width + 0.26, 0.35, 0.98), Vector3.new(centerX, FLOOR_Y + height - 0.18, z), WALNUT_EDGE, Enum.Material.Wood, true)
	for row = 0, 4 do
		local y = FLOOR_Y + 0.25 + row * 1.66
		solid(shelf, "ShelfBoard", Vector3.new(width - 0.42, 0.18, 0.78), Vector3.new(centerX, y, z - 0.02), WALNUT_LIGHT, Enum.Material.Wood, true)
		local count=if row==1 or row==3 then 6 else 10
		for column = 0, count-1 do
			local binderColour = if (column + row) % 3 == 0 then MAROON elseif (column + row) % 3 == 1 then BINDER_BLUE else BINDER_BLACK
			local binderX = centerX - width * 0.5 + 0.7 + column * 0.57
			local binder = solid(shelf, "Binder", Vector3.new(0.46, 1.05, 0.5), Vector3.new(binderX, y + 0.61, z - 0.04), binderColour, Enum.Material.SmoothPlastic, false)
			binder:SetAttribute("Decorative", true)
			trim(shelf, "BinderSpine", Vector3.new(0.06, 0.82, 0.53), Vector3.new(binderX - 0.22, y + 0.61, z - 0.055), BRASS_LIGHT, false)
		end
		if row == 1 or row == 3 then
			solid(shelf, "DocumentStack", Vector3.new(1.25, 0.24, 0.55), Vector3.new(centerX + width * 0.5 - 1.0, y + 0.26, z - 0.06), PAPER_DARK, Enum.Material.SmoothPlastic, false)
			solid(shelf, "FileFolder", Vector3.new(0.82, 0.48, 0.52), Vector3.new(centerX + width * 0.5 - 1.9, y + 0.47, z - 0.06), MAROON, Enum.Material.SmoothPlastic, false)
		end
	end
	return shelf
end

local function addDesk(parent: Model)
	local desk = P.model(parent, "BowFrontWalnutDesk")
	local x, z = DESK_X, DESK_Z
	-- Pedestals and rear modesty provide the readable, heavy executive silhouette.
	solid(desk, "LeftPedestal", Vector3.new(1.18, 2.25, 3.05), Vector3.new(x - 2.82, FLOOR_Y + 1.12, z + 0.12), WALNUT_DARK, Enum.Material.Wood, true)
	solid(desk, "RightPedestal", Vector3.new(1.18, 2.25, 3.05), Vector3.new(x + 2.82, FLOOR_Y + 1.12, z + 0.12), WALNUT_DARK, Enum.Material.Wood, true)
	solid(desk, "ModestyPanel", Vector3.new(5.25, 1.95, 0.34), Vector3.new(x, FLOOR_Y + 1.02, z + 1.44), WALNUT, Enum.Material.Wood, true)
	for _, drawerX in { x - 2.82, x + 2.82 } do
		for row = 0, 2 do
			local drawer = solid(desk, "Drawer", Vector3.new(0.9, 0.4, 2.72), Vector3.new(drawerX, FLOOR_Y + 0.42 + row * 0.62, z - 0.05), WALNUT_LIGHT, Enum.Material.Wood, true)
			trim(desk, "DrawerPull", Vector3.new(0.3, 0.06, 0.06), Vector3.new(drawerX, FLOOR_Y + 0.42 + row * 0.62, z - 1.43), BRASS, false)
			drawer:SetAttribute("FurnitureCollision", true)
		end
	end
	-- Three top sections make the front edge bow toward visitors.
	solid(desk, "TopCentre", Vector3.new(4.7, 0.24, 4.18), Vector3.new(x, FLOOR_Y + 2.34, z - 0.12), WALNUT_EDGE, Enum.Material.Wood, true)
	solid(desk, "TopLeftBow", Vector3.new(1.8, 0.24, 3.82), Vector3.new(x - 3.25, FLOOR_Y + 2.34, z + 0.03), WALNUT_EDGE, Enum.Material.Wood, true)
	solid(desk, "TopRightBow", Vector3.new(1.8, 0.24, 3.82), Vector3.new(x + 3.25, FLOOR_Y + 2.34, z + 0.03), WALNUT_EDGE, Enum.Material.Wood, true)
	trim(desk, "FrontInlay", Vector3.new(6.8, 0.06, 0.06), Vector3.new(x, FLOOR_Y + 2.48, z - 2.02), BRASS, false)
	addNameplate(desk, Vector3.new(x, FLOOR_Y + 2.72, z - 2.03))
	return desk
end

local function addExecutiveChair(parent: Model)
	local chair = P.model(parent, "BlackTuftedExecutiveChair")
	local x, z = DESK_X, DESK_Z + 4.0
	local seat = solid(chair, "Seat", Vector3.new(2.65, 0.55, 2.45), Vector3.new(x, FLOOR_Y + 2.15, z), BLACK_LEATHER, Enum.Material.SmoothPlastic, true)
	chair.PrimaryPart = seat
	seat.PivotOffset = CFrame.new(0, -2.15, 0)
	solid(chair, "Back", Vector3.new(2.7, 3.45, 0.58), Vector3.new(x, FLOOR_Y + 3.72, z + 0.82), BLACK_LEATHER, Enum.Material.SmoothPlastic, true)
	for _, tuftY in { FLOOR_Y + 3.02, FLOOR_Y + 3.72, FLOOR_Y + 4.42 } do
		for _, tuftX in { x - 0.72, x, x + 0.72 } do
			P.ball(chair, "TuftButton", 0.12, CFrame.new(tuftX, tuftY, z + 0.49), BRASS, Enum.Material.Metal, nil, false)
		end
	end
	angled(chair, "LeftArm", Vector3.new(0.22, 0.35, 1.9), Vector3.new(x - 1.22, FLOOR_Y + 3.0, z + 0.18), Vector3.new(math.rad(-7), 0, 0), BLACK_LEATHER, Enum.Material.SmoothPlastic, false)
	angled(chair, "RightArm", Vector3.new(0.22, 0.35, 1.9), Vector3.new(x + 1.22, FLOOR_Y + 3.0, z + 0.18), Vector3.new(math.rad(-7), 0, 0), BLACK_LEATHER, Enum.Material.SmoothPlastic, false)
	P.cylinder(chair, "ChairColumn", Vector3.new(0.34, 1.7, 0.34), CFrame.new(x, FLOOR_Y + 0.92, z), CHROME, Enum.Material.Metal, nil, false)
	for angle = 0, 270, 90 do
		local radians = math.rad(angle)
		angled(chair, "ChairBase", Vector3.new(1.85, 0.12, 0.18), Vector3.new(x + math.cos(radians) * 0.78, FLOOR_Y + 0.25, z + math.sin(radians) * 0.78), Vector3.new(0, radians, 0), CHROME, Enum.Material.Metal, false)
	end
	return chair
end

local function addGuestChair(parent: Model, name: string, position: Vector3)
	local chair = P.model(parent, name)
	local x = position.X
	local z = position.Z
	local seat = solid(chair, "NavySeat", Vector3.new(2.45, 0.48, 2.12), Vector3.new(x, FLOOR_Y + 1.85, z), NAVY, Enum.Material.Fabric, true)
	seat.CFrame = seat.CFrame * CFrame.Angles(0, math.pi, 0)
	seat.PivotOffset = CFrame.new(0, -1.85, 0)
	chair.PrimaryPart = seat
	solid(chair,"NavyBack",Vector3.new(2.42,2.05,.38),Vector3.new(x,FLOOR_Y+2.65,z-.90),NAVY_DARK,Enum.Material.Fabric,true)
	for _,side in {-1,1} do
		local railX=x+side*1.05
		solid(chair,"ChromeRunner",Vector3.new(.13,.13,2.55),Vector3.new(railX,FLOOR_Y+.065,z),CHROME,Enum.Material.Metal,false)
		solid(chair,"FrontUpright",Vector3.new(.13,1.67,.13),Vector3.new(railX,FLOOR_Y+.93,z+1.20),CHROME,Enum.Material.Metal,false)
		solid(chair,"SeatRail",Vector3.new(.13,.13,2.25),Vector3.new(railX,FLOOR_Y+1.69,z+.12),CHROME,Enum.Material.Metal,false)
		solid(chair,"ArmSupport",Vector3.new(.12,.78,.13),Vector3.new(railX,FLOOR_Y+2.38,z+.62),CHROME,Enum.Material.Metal,false)
		solid(chair,"PaddedArm",Vector3.new(.23,.21,1.62),Vector3.new(railX,FLOOR_Y+2.80,z-.10),NAVY,Enum.Material.Fabric,false)
	end
	return chair
end

local function addLowCabinet(parent: Model)
	local cabinet = P.model(parent, "BrightWindowLowCabinet")
	local x = 107.15
	local z = -92.6
	solid(cabinet, "CabinetBody", Vector3.new(6.2, 1.6, 1.18), Vector3.new(x, FLOOR_Y + 0.82, z), WALNUT_DARK, Enum.Material.Wood, true)
	trim(cabinet, "CabinetTop", Vector3.new(6.42, 0.2, 1.34), Vector3.new(x, FLOOR_Y + 1.7, z), WALNUT_EDGE, false)
	for _, doorX in { x - 1.9, x, x + 1.9 } do
		trim(cabinet, "CabinetDoor", Vector3.new(1.72, 1.02, 0.08), Vector3.new(doorX, FLOOR_Y + 0.82, z - 0.62), WALNUT_LIGHT, false)
		P.cylinder(cabinet, "CabinetKnob", Vector3.new(0.12, 0.16, 0.12), CFrame.new(doorX, FLOOR_Y + 0.82, z - 0.71), BRASS, Enum.Material.Metal, nil, false)
	end
	return cabinet
end

local function addDeskAccessories(parent: Model)
	local accessories = P.model(parent, "DeskAccessories")
	local deskX, deskZ = DESK_X, DESK_Z
	-- Warm reading lamp, kept decorative and non-colliding.
	P.cylinder(accessories, "LampStem", Vector3.new(0.12, 1.15, 0.12), CFrame.new(deskX - 1.7, FLOOR_Y + 3.05, deskZ - 0.5), BRASS, Enum.Material.Metal, nil, false)
	local glow=P.ball(accessories, "LampGlow", 0.3, CFrame.new(deskX - 1.7, FLOOR_Y + 3.65, deskZ - 0.5), BRASS_LIGHT, Enum.Material.Neon, nil, false)
	local lamp=Instance.new("PointLight");lamp.Color=Color3.fromRGB(255,224,175);lamp.Brightness=.55;lamp.Range=7;lamp.Parent=glow
	angled(accessories, "LampShade", Vector3.new(0.72, 0.32, 0.72), Vector3.new(deskX - 1.7, FLOOR_Y + 3.75, deskZ - 0.5), Vector3.new(0, 0, 0), BRASS_LIGHT, Enum.Material.Metal, false)
	-- Pen cup and pens.
	P.cylinder(accessories, "PenCup", Vector3.new(0.48, 0.62, 0.48), CFrame.new(deskX + 1.85, FLOOR_Y + 2.78, deskZ - 0.45), NAVY_DARK, Enum.Material.SmoothPlastic, nil, false)
	for _, dx in { -0.1, 0, 0.1 } do
		angled(accessories, "Pen", Vector3.new(0.05, 0.62, 0.05), Vector3.new(deskX + 1.85 + dx, FLOOR_Y + 3.18, deskZ - 0.45), Vector3.new(0, 0, math.rad(dx * 80)), BRASS_LIGHT, Enum.Material.Metal, false)
	end
	-- Notebook, telephone, and stacked trays.
	solid(accessories, "Notebook", Vector3.new(1.1, 0.07, 0.82), Vector3.new(deskX + 0.45, FLOOR_Y + 2.52, deskZ - 0.78), PAPER, Enum.Material.SmoothPlastic, false)
	trim(accessories, "NotebookBand", Vector3.new(0.1, 0.08, 0.84), Vector3.new(deskX + 0.45, FLOOR_Y + 2.56, deskZ - 0.78), MAROON, false)
	solid(accessories, "Telephone", Vector3.new(0.86, 0.2, 0.62), Vector3.new(deskX + 2.35, FLOOR_Y + 2.56, deskZ - 1.0), BLACK_LEATHER, Enum.Material.SmoothPlastic, false)
	P.cylinder(accessories, "PhoneDial", Vector3.new(0.24, 0.04, 0.24), CFrame.new(deskX + 2.35, FLOOR_Y + 2.68, deskZ - 1.0), PAPER_DARK, Enum.Material.SmoothPlastic, nil, false)
	for row = 0, 2 do
		solid(accessories, "Tray", Vector3.new(1.25, 0.13, 0.86), Vector3.new(deskX - 3.75, FLOOR_Y + 2.6 + row * 0.22, deskZ - 0.62), NAVY_DARK, Enum.Material.SmoothPlastic, false)
	end
	-- Miniature desk flags.
	P.cylinder(accessories, "FlagPole", Vector3.new(0.08, 0.78, 0.08), CFrame.new(deskX + 0.92, FLOOR_Y + 2.96, deskZ - 0.48), BRASS, Enum.Material.Metal, nil, false)
	angled(accessories, "AshfordFlag", Vector3.new(0.48, 0.22, 0.04), Vector3.new(deskX + 1.16, FLOOR_Y + 3.2, deskZ - 0.48), Vector3.new(0, 0, 0), MAROON, Enum.Material.Fabric, false)
	P.cylinder(accessories, "FlagPoleSecond", Vector3.new(0.08, 0.65, 0.08), CFrame.new(deskX + 1.35, FLOOR_Y + 2.9, deskZ - 0.48), BRASS, Enum.Material.Metal, nil, false)
	angled(accessories, "SchoolFlag", Vector3.new(0.42, 0.2, 0.04), Vector3.new(deskX + 1.56, FLOOR_Y + 3.1, deskZ - 0.48), Vector3.new(0, 0, 0), BINDER_BLUE, Enum.Material.Fabric, false)
end

local function addWindowLightDetails(parent: Model)
	local window = P.model(parent, "WindowLightDetails")
	-- This sits below the bright east opening and ends before the window line.
	local x = 109.95
	local z = -92.6
	P.cylinder(window, "Planter", Vector3.new(0.55, 0.7, 0.55), CFrame.new(x, FLOOR_Y + 2.15, z), WALNUT_LIGHT, Enum.Material.Concrete, nil, false)
	P.ball(window, "PlantLeaves", 1.25, CFrame.new(x, FLOOR_Y + 3.0, z), PLANT, Enum.Material.Grass, nil, false)
	P.ball(window, "PlantLeafSmall", 0.72, CFrame.new(x - 0.48, FLOOR_Y + 3.2, z + 0.12), GREEN, Enum.Material.Grass, nil, false)
	P.ball(window, "PlantLeafSmall", 0.72, CFrame.new(x + 0.46, FLOOR_Y + 3.25, z - 0.1), GREEN, Enum.Material.Grass, nil, false)
end

function Office.build(interior: Model): Model
	local office = P.model(interior, "F2_PrincipalsOffice")
	office:SetAttribute("RoomBounds", string.format("X %.3f..%.3f | Y %.3f..%.3f | Z %.3f..%.3f", ROOM_LEFT, ROOM_RIGHT, FLOOR_Y, CEILING_Y, ROOM_FRONT, ROOM_REAR))
	office:SetAttribute("DoorClearance", "West x82.5 z-86.5, 7.2 studs")
	office:SetAttribute("WindowClearance", "East x112 z-87.5; rear z-97 x90.7,103.8")

	-- The parent owns the floor finish; this room module deliberately adds no rug or floor cover.
	addBookshelf(office, "WestWalnutBookcase", 89.0, 6.8)
	addBookshelf(office, "EastWalnutBookcase", 107.05, 6.9)
	addDiploma(office, Vector3.new(98.35, 20.55, ROOM_REAR - 0.25))
	addDesk(office)
	addExecutiveChair(office)
	addGuestChair(office, "VisitorChairWest", Vector3.new(DESK_X - VISITOR_OFFSET, FLOOR_Y, DESK_Z - VISITOR_SETBACK))
	addGuestChair(office, "VisitorChairEast", Vector3.new(DESK_X + VISITOR_OFFSET, FLOOR_Y, DESK_Z - VISITOR_SETBACK))
	addLowCabinet(office)
	addDeskAccessories(office)
	addWindowLightDetails(office)

	return office
end

return Office
