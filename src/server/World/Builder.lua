--!strict

local Workspace = game:GetService("Workspace")

local Props = require(script.Parent.Props)

local Builder = {}

local ROOT_NAME = "Neighbourhood"
local PLOT_COUNT = 6

local PLOT_CENTRES: { Vector3 } = {
	Vector3.new(0, 0, -70),
	Vector3.new(60.6, 0, -35),
	Vector3.new(60.6, 0, 35),
	Vector3.new(0, 0, 70),
	Vector3.new(-60.6, 0, 35),
	Vector3.new(-60.6, 0, -35),
}

local HOUSE_COLOURS: { Color3 } = {
	Color3.fromRGB(255, 126, 104),
	Color3.fromRGB(255, 190, 86),
	Color3.fromRGB(113, 190, 255),
	Color3.fromRGB(166, 128, 240),
	Color3.fromRGB(104, 203, 151),
	Color3.fromRGB(255, 137, 190),
}

local PATH_COLOURS: { Color3 } = {
	Color3.fromRGB(255, 178, 145),
	Color3.fromRGB(255, 218, 132),
	Color3.fromRGB(145, 211, 255),
	Color3.fromRGB(198, 169, 255),
	Color3.fromRGB(143, 226, 184),
	Color3.fromRGB(255, 174, 216),
}

-- Six compact, visually distinct homes. Every footprint stays inside the
-- 40 x 36 lot behind the child yard (local z < 0 faces the public hub).
type HouseStyle = {
	name: string, -- unique per lot; exposed as the HouseStyle attribute
	width: number,
	height: number,
	depth: number,
	roof: string, -- "gable" | "flat" | "steep" | "hip"
	roofColour: Color3,
	chimney: boolean,
	garage: boolean,
	fence: boolean,
	tree: boolean,
	upperWindows: boolean,
	material: Enum.Material,
}

local HOUSE_STYLES: { HouseStyle } = {
	{ name = "gable", width = 18, height = 9, depth = 14, roof = "gable", roofColour = Color3.fromRGB(122, 64, 54), chimney = true, garage = false, fence = true, tree = false, upperWindows = false, material = Enum.Material.Brick },
	{ name = "flat-garage", width = 16, height = 10, depth = 13, roof = "flat", roofColour = Color3.fromRGB(64, 70, 84), chimney = false, garage = true, fence = false, tree = true, upperWindows = false, material = Enum.Material.SmoothPlastic },
	{ name = "hip-two-storey", width = 14, height = 15, depth = 12, roof = "hip", roofColour = Color3.fromRGB(58, 84, 120), chimney = false, garage = false, fence = true, tree = true, upperWindows = true, material = Enum.Material.WoodPlanks },
	{ name = "wide-gable", width = 22, height = 8, depth = 14, roof = "gable", roofColour = Color3.fromRGB(86, 64, 112), chimney = false, garage = false, fence = true, tree = false, upperWindows = false, material = Enum.Material.Plaster },
	{ name = "steep", width = 15, height = 7, depth = 13, roof = "steep", roofColour = Color3.fromRGB(54, 98, 74), chimney = true, garage = false, fence = false, tree = true, upperWindows = false, material = Enum.Material.WoodPlanks },
	{ name = "gable-garage", width = 17, height = 9, depth = 14, roof = "gable", roofColour = Color3.fromRGB(128, 56, 92), chimney = true, garage = true, fence = true, tree = false, upperWindows = false, material = Enum.Material.Brick },
}

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = colour
	part.Material = material
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if transparency ~= nil then
		part.Transparency = transparency
	end
	if canCollide ~= nil then
		part.CanCollide = canCollide
	end
	part.Parent = parent
	return part
end

local function makeWedge(parent: Instance, name: string, size: Vector3, frame: CFrame, colour: Color3, material: Enum.Material): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Name = name
	wedge.Size = size
	wedge.CFrame = frame
	wedge.Color = colour
	wedge.Material = material
	wedge.Anchored = true
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	wedge.Parent = parent
	return wedge
end

local function addBillboard(adornee: BasePart, text: string, colour: Color3)
	local gui = Instance.new("BillboardGui")
	gui.Name = "WorldLabel"
	gui.Adornee = adornee
	gui.Size = UDim2.fromOffset(220, 58)
	gui.StudsOffset = Vector3.new(0, 2.4, 0)
	gui.MaxDistance = 120
	gui.AlwaysOnTop = true
	gui.Parent = adornee

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = colour
	label.TextStrokeColor3 = Color3.fromRGB(28, 39, 54)
	label.TextStrokeTransparency = 0.15
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = gui
end

local function makeMarker(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame
): Part
	local marker = makePart(
		parent,
		name,
		size,
		frame,
		Color3.new(1, 1, 1),
		Enum.Material.SmoothPlastic,
		1,
		false
	)
	marker.CanTouch = false
	marker.CanQuery = false
	return marker
end

-- A WedgePart rises toward local +Z. Two opposed wedges make a ridge along X.
local function makeRoof(house: Model, style: HouseStyle, frame: CFrame, bodyCentreZ: number)
	local top = 0.5 + style.height
	local w = style.width + 2
	local d = style.depth + 2
	if style.roof == "flat" then
		makePart(house, "Roof", Vector3.new(w, 1, d), frame * CFrame.new(0, top + 0.5, bodyCentreZ), style.roofColour, Enum.Material.Slate)
		makePart(house, "Parapet", Vector3.new(w, 1.2, 0.6), frame * CFrame.new(0, top + 1.6, bodyCentreZ - d / 2 + 0.3), style.roofColour, Enum.Material.Slate)
		return
	end
	local rise = if style.roof == "steep" then 9 elseif style.roof == "hip" then 4 else 5
	local half = d / 2
	makeWedge(house, "RoofFront", Vector3.new(w, rise, half), frame * CFrame.new(0, top + rise / 2, bodyCentreZ - half / 2), style.roofColour, Enum.Material.Slate)
	makeWedge(
		house,
		"RoofBack",
		Vector3.new(w, rise, half),
		frame * CFrame.new(0, top + rise / 2, bodyCentreZ + half / 2) * CFrame.Angles(0, math.pi, 0),
		style.roofColour,
		Enum.Material.Slate
	)
	if style.roof == "hip" then
		makePart(house, "RoofCap", Vector3.new(w * 0.6, 0.6, 1.2), frame * CFrame.new(0, top + rise + 0.2, bodyCentreZ), style.roofColour, Enum.Material.Slate)
	end
end

local function makeHouse(plot: Model, id: number, frame: CFrame): Model
	local style = HOUSE_STYLES[id]
	local houseColour = HOUSE_COLOURS[id]
	local house = Instance.new("Model")
	house.Name = "House"
	house:SetAttribute("HouseStyle", style.name)
	house.Parent = plot

	local bodyCentreZ = 1 + style.depth / 2
	local frontZ = bodyCentreZ - style.depth / 2
	makePart(
		house,
		"HouseBody",
		Vector3.new(style.width, style.height, style.depth),
		frame * CFrame.new(0, 0.5 + style.height / 2, bodyCentreZ),
		houseColour,
		style.material
	)
	makeRoof(house, style, frame, bodyCentreZ)

	-- Front door collides (the body is solid); glass is decorative and non-colliding.
	makePart(house, "FrontDoor", Vector3.new(3.5, 6, 0.45), frame * CFrame.new(0, 3.5, frontZ - 0.22), Color3.fromRGB(116, 73, 48), Enum.Material.WoodPlanks)
	makePart(house, "DoorFrame", Vector3.new(4.3, 0.5, 0.5), frame * CFrame.new(0, 6.75, frontZ - 0.25), Color3.fromRGB(245, 240, 228), Enum.Material.SmoothPlastic)
	local windowY = math.min(6.6, 0.5 + style.height - 2.2)
	local windowX = math.min(style.width / 2 - 2.6, 5.4)
	for side, x in { Left = -windowX, Right = windowX } do
		makePart(house, "FrontWindow" .. side, Vector3.new(3.2, 3, 0.3), frame * CFrame.new(x, windowY, frontZ - 0.16), Color3.fromRGB(160, 224, 255), Enum.Material.Glass, 0.18, false)
		makePart(house, "WindowSill" .. side, Vector3.new(3.8, 0.4, 0.6), frame * CFrame.new(x, windowY - 1.7, frontZ - 0.3), Color3.fromRGB(245, 240, 228), Enum.Material.SmoothPlastic)
	end
	if style.upperWindows then
		for side, x in { UpperLeft = -3.2, UpperRight = 3.2 } do
			makePart(house, "FrontWindow" .. side, Vector3.new(2.8, 2.8, 0.3), frame * CFrame.new(x, 12.2, frontZ - 0.16), Color3.fromRGB(160, 224, 255), Enum.Material.Glass, 0.18, false)
		end
	end
	makePart(house, "Porch", Vector3.new(10, 0.6, 4), frame * CFrame.new(0, 0.8, frontZ - 2), Color3.fromRGB(227, 205, 169), Enum.Material.WoodPlanks)

	if style.chimney then
		makePart(
			house,
			"Chimney",
			Vector3.new(2, 5, 2),
			frame * CFrame.new(style.width / 2 - 3, 0.5 + style.height + 3, bodyCentreZ + 2),
			Color3.fromRGB(150, 85, 85),
			Enum.Material.Brick
		)
	end
	if style.garage then
		local gx = style.width / 2 + 4.5
		makePart(house, "Garage", Vector3.new(9, 7, 11), frame * CFrame.new(gx, 4, bodyCentreZ + 0.5), houseColour:Lerp(Color3.new(1, 1, 1), 0.35), style.material)
		makePart(house, "GarageDoor", Vector3.new(7, 5, 0.3), frame * CFrame.new(gx, 3, bodyCentreZ - 5.15), Color3.fromRGB(220, 222, 226), Enum.Material.DiamondPlate)
		makePart(house, "Driveway", Vector3.new(8, 0.15, 10), frame * CFrame.new(gx, 0.58, bodyCentreZ - 10.5), Color3.fromRGB(176, 176, 172), Enum.Material.Concrete)
	end
	if style.fence then
		for side, x in { Left = -19.4, Right = 19.4 } do
			makePart(house, "Fence" .. side, Vector3.new(0.4, 2.4, 30), frame * CFrame.new(x, 1.7, 1), Color3.fromRGB(250, 246, 236), Enum.Material.WoodPlanks)
		end
	end
	if style.tree then
		local tx = if style.garage then -(style.width / 2 + 5) else style.width / 2 + 5
		makePart(house, "TreeTrunk", Vector3.new(1.4, 7, 1.4), frame * CFrame.new(tx, 4, 12), Color3.fromRGB(106, 74, 52), Enum.Material.Wood)
		local canopy = makePart(house, "TreeCanopy", Vector3.new(8, 8, 8), frame * CFrame.new(tx, 10, 12), Color3.fromRGB(76, 150, 82), Enum.Material.Grass, nil, false)
		canopy.Shape = Enum.PartType.Ball
	end

	-- Donor-derived mailbox beside the path end, outside the child yard.
	Props.place("BrickMailbox", house, frame * CFrame.new(7.5, 0.5, -16.5) * CFrame.Angles(0, math.pi, 0))
	return house
end

local function makePlot(plotsFolder: Folder, id: number, centre: Vector3)
	local plot = Instance.new("Model")
	plot.Name = string.format("Plot%02d", id)
	plot:SetAttribute("PlotId", id)
	plot.Parent = plotsFolder

	local horizontalCentre = Vector3.new(centre.X, 0, centre.Z)
	local frame = CFrame.lookAt(horizontalCentre, Vector3.zero)
	local houseColour = HOUSE_COLOURS[id]

	makePart(
		plot,
		"Lot",
		Vector3.new(40, 1, 36),
		frame,
		Color3.fromRGB(102, 181, 109),
		Enum.Material.Grass
	)

	-- The house sits on the outer edge; the marked yard remains clear toward the hub.
	makeHouse(plot, id, frame)

	local sign = makePart(
		plot,
		"PlotSign",
		Vector3.new(10, 3, 0.6),
		frame * CFrame.new(-10.5, 3.4, -15.5),
		houseColour,
		Enum.Material.SmoothPlastic
	)
	makePart(plot, "PlotSignPost", Vector3.new(0.5, 2, 0.5), frame * CFrame.new(-10.5, 1, -15.5), Color3.fromRGB(245, 240, 228), Enum.Material.Wood)
	addBillboard(sign, string.format("HOME %02d\nAVAILABLE", id), Color3.fromRGB(255, 255, 255))
	makePart(
		plot,
		"PlotAccent",
		Vector3.new(12, 0.35, 0.7),
		frame * CFrame.new(0, 1.25, -17.3),
		houseColour,
		Enum.Material.Neon
	)

		makeMarker(plot, "PlayerSpawn", Vector3.new(2, 1, 2), frame * CFrame.new(-4, 3, -8))
		makeMarker(plot, "ChildSpawn", Vector3.new(2, 1, 2), frame * CFrame.new(4, 3, -8))
		-- NPC movement clamps world X/Z rather than applying the marker's rotation.
		-- Keep this child yard axis-aligned and inside the rotated lot so the
		-- controller cannot select positions outside the owning plot.
		local childYard = frame * CFrame.new(0, 6, -8)
		makeMarker(plot, "Bounds", Vector3.new(16, 12, 12), CFrame.new(childYard.Position))
	end

-- ProximityPrompts are the only world entry points to the Shop and
-- Competition panels. The client opens the panel named by the UiPanel
-- attribute; no purchase or entry is performed by the prompt itself.
local function addPanelPrompt(parent: BasePart, name: string, panel: string, actionText: string, objectText: string)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.ClickablePrompt = true
	prompt.Style = Enum.ProximityPromptStyle.Default
	prompt:SetAttribute("UiPanel", panel)
	prompt.Parent = parent
	return prompt
end

local SCHOOL_DONOR_PIECES = {
	wall = "Bldg_A_Bot_7.5_Wall_a",
	window = "Bldg_A_Top_7.5_Window_a",
	cap = "Bldg_A_Cap_7.5_Straight_a",
}

local function findSchoolDonor(): Instance?
	local donors = Workspace:FindFirstChild("TemplateDonors")
	local school = donors and donors:FindFirstChild("SchoolFrontage_Donor")
	if school == nil then
		return nil
	end
	for _, pieceName in SCHOOL_DONOR_PIECES do
		local piece = school:FindFirstChild(pieceName)
		if piece == nil or not piece:IsA("Model") then
			return nil
		end
	end
	return school
end

-- Donor pieces are 7.5 studs wide (local Z) and 1-1.8 studs deep (local X).
-- The 45-stud window tower is scaled to one 15-stud storey beside an R15 rig.
local function placeDonorPiece(source: Model, parent: Instance, name: string, frame: CFrame, heightScale: number)
	local clone = source:Clone()
	clone.Name = name
	for _, item in clone:GetDescendants() do
		if item:IsA("PackageLink") or item:IsA("Script") or item:IsA("LocalScript") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = true
		end
	end
	if heightScale ~= 1 then
		local pivot = clone:GetPivot()
		for _, part in clone:GetDescendants() do
			if part:IsA("BasePart") then
				local rel = pivot:ToObjectSpace(part.CFrame)
				part.Size = Vector3.new(part.Size.X, part.Size.Y * heightScale, part.Size.Z)
				part.CFrame = pivot * CFrame.new(rel.X, rel.Y * heightScale, rel.Z) * rel.Rotation
			end
		end
	end
	local boxFrame, size = clone:GetBoundingBox()
	local pivotFromBox = boxFrame:ToObjectSpace(clone:GetPivot())
	clone:PivotTo(frame * CFrame.new(0, size.Y / 2, 0) * pivotFromBox)
	clone.Parent = parent
	return clone
end

local function makePrimitiveBay(parent: Instance, name: string, frame: CFrame, withWindow: boolean)
	local bay = Instance.new("Model")
	bay.Name = name
	bay.Parent = parent
	local wallColour = if withWindow then Color3.fromRGB(124, 92, 70) else Color3.fromRGB(215, 197, 154)
	local wallMaterial = if withWindow then Enum.Material.Brick else Enum.Material.Concrete
	makePart(bay, "Wall", Vector3.new(1, 12.5, 7.5), frame * CFrame.new(0, 6.25, 0), wallColour, wallMaterial)
	makePart(bay, "TopTrim", Vector3.new(1.4, 2.5, 7.5), frame * CFrame.new(0, 13.75, 0), Color3.fromRGB(69, 70, 61), Enum.Material.SmoothPlastic)
	if withWindow then
		makePart(bay, "WindowTrim", Vector3.new(1.4, 9, 5.6), frame * CFrame.new(-0.1, 6.8, 0), Color3.fromRGB(69, 70, 61), Enum.Material.SmoothPlastic, nil, false)
		makePart(bay, "Glass", Vector3.new(0.2, 8, 4.6), frame * CFrame.new(-0.8, 6.8, 0), Color3.fromRGB(155, 239, 255), Enum.Material.Glass, 0.25, false)
		makePart(bay, "WindowPaneBar", Vector3.new(0.3, 0.3, 4.6), frame * CFrame.new(-0.9, 6.8, 0), Color3.fromRGB(17, 17, 17), Enum.Material.SmoothPlastic, nil, false)
	end
	makePart(bay, "Cornice", Vector3.new(2.1, 1, 7.6), frame * CFrame.new(0, 15.5, 0), Color3.fromRGB(69, 70, 61), Enum.Material.SmoothPlastic, nil, false)
	return bay
end

-- School frontage backdrop east of the stage, between the Plot02 and Plot03
-- paths. Uses SchoolFrontage_Donor pieces when the donor folder is present,
-- otherwise an equivalent primitive wall/window/trim/glass/cornice set.
local function makeSchoolFacade(area: Model)
	local facade = Instance.new("Model")
	facade.Name = "SchoolFacade"
	facade.Parent = area
	local donor = findSchoolDonor()
	facade:SetAttribute("Source", if donor then "SchoolFrontage_Donor:70444907477046" else "primitive")
	-- Three bays (22.5 studs) keep clear of the Plot02 and Plot03 paths.
	local bays = { false, true, false }
	local bayWidth = 7.5
	local startZ = -((#bays - 1) * bayWidth) / 2
	for index, withWindow in bays do
		-- Local -X of each bay faces the stage (west).
		local frame = CFrame.new(34, 0.5, startZ + (index - 1) * bayWidth)
		local name = string.format("Bay%02d", index)
		if donor then
			local source = donor:FindFirstChild(if withWindow then SCHOOL_DONOR_PIECES.window else SCHOOL_DONOR_PIECES.wall) :: Model
			local piece = placeDonorPiece(source, facade, name, frame, if withWindow then 15 / 45 else 1)
			local _, size = piece:GetBoundingBox()
			placeDonorPiece(donor:FindFirstChild(SCHOOL_DONOR_PIECES.cap) :: Model, facade, name .. "Cap", frame * CFrame.new(0, size.Y, 0), 1)
		else
			makePrimitiveBay(facade, name, frame, withWindow)
		end
	end
	return facade
end

local function makeShop(parent: Model)
	local shop = Instance.new("Model")
	shop.Name = "Shop"
	shop.Parent = parent

	makePart(
		shop,
		"Platform",
		Vector3.new(24, 0.5, 28),
		CFrame.new(-18, 0.75, 0),
		Color3.fromRGB(236, 222, 185),
		Enum.Material.Concrete
	)
	local counter = makePart(
		shop,
		"Counter",
		Vector3.new(14, 3, 3),
		CFrame.new(-18, 2.5, -2),
		Color3.fromRGB(151, 99, 66),
		Enum.Material.WoodPlanks
	)
	addPanelPrompt(counter, "ShopPrompt", "Shop", "Open shop", "Kid Stuff")

	-- Display props from the Suburban Study donor. The textbook sits front and
	-- centre on the counter so it is easy to find.
	local props = Instance.new("Folder")
	props.Name = "Props"
	props.Parent = shop
	Props.place("Book", props, CFrame.new(-18, 4, -2.4) * CFrame.Angles(0, math.rad(20), 0))
	Props.place("Blender", props, CFrame.new(-13.5, 4, -2))
	Props.place("Bench", props, CFrame.new(-28, 1, -8) * CFrame.Angles(0, math.rad(90), 0))
	Props.place("Bench", props, CFrame.new(-8, 1, -8) * CFrame.Angles(0, math.rad(-90), 0))
	makePart(
		shop,
		"Awning",
		Vector3.new(20, 1, 9),
		CFrame.new(-18, 8, 1),
		Color3.fromRGB(255, 106, 121),
		Enum.Material.SmoothPlastic
	)
	makePart(
		shop,
		"AwningPostLeft",
		Vector3.new(1, 6, 1),
		CFrame.new(-26.5, 4, 1),
		Color3.fromRGB(255, 244, 218),
		Enum.Material.SmoothPlastic
	)
	makePart(
		shop,
		"AwningPostRight",
		Vector3.new(1, 6, 1),
		CFrame.new(-9.5, 4, 1),
		Color3.fromRGB(255, 244, 218),
		Enum.Material.SmoothPlastic
	)
	local sign = makePart(
		shop,
		"ShopSign",
		Vector3.new(15, 3, 0.6),
		CFrame.new(-18, 10.5, -5),
		Color3.fromRGB(255, 237, 149),
		Enum.Material.SmoothPlastic
	)
	addBillboard(sign, "KID STUFF", Color3.fromRGB(255, 255, 255))
end

local function makeCompetitionArea(parent: Model)
	local area = Instance.new("Model")
	area.Name = "CompetitionArea"
	area.Parent = parent

	makePart(
		area,
		"Platform",
		Vector3.new(30, 0.5, 34),
		CFrame.new(17, 0.75, 0),
		Color3.fromRGB(224, 229, 235),
		Enum.Material.Concrete
	)
	makePart(
		area,
		"Stage",
		Vector3.new(20, 1, 10),
		CFrame.new(17, 1.5, 6),
		Color3.fromRGB(129, 188, 230),
		Enum.Material.SmoothPlastic
	)
	makePart(
		area,
		"PodiumFirst",
		Vector3.new(5, 3, 5),
		CFrame.new(17, 3.5, 6),
		Color3.fromRGB(255, 213, 75),
		Enum.Material.SmoothPlastic
	)
	makePart(
		area,
		"PodiumSecond",
		Vector3.new(5, 2, 5),
		CFrame.new(11, 3, 6),
		Color3.fromRGB(190, 199, 211),
		Enum.Material.SmoothPlastic
	)
	makePart(
		area,
		"PodiumThird",
		Vector3.new(5, 1.5, 5),
		CFrame.new(23, 2.75, 6),
		Color3.fromRGB(214, 143, 99),
		Enum.Material.SmoothPlastic
	)
	local sign = makePart(
		area,
		"CompetitionSign",
		Vector3.new(18, 7, 1),
		CFrame.new(17, 5, -13),
		Color3.fromRGB(92, 127, 190),
		Enum.Material.SmoothPlastic
	)
	addBillboard(sign, "SCHOOL SHOWDOWN", Color3.fromRGB(255, 255, 255))
	local board = makePart(
		area,
		"EntryBoard",
		Vector3.new(5, 4, 0.6),
		CFrame.new(17, 3, -9),
		Color3.fromRGB(245, 240, 228),
		Enum.Material.SmoothPlastic
	)
	addPanelPrompt(board, "CompetitionPrompt", "Competition", "View competition", "School Showdown")
	makeSchoolFacade(area)
end

local function validateExistingNeighbourhood(neighbourhood: Instance)
	local plotsFolder = neighbourhood:FindFirstChild("Plots")
	if not plotsFolder or not plotsFolder:IsA("Folder") then
		error("Workspace.Neighbourhood exists but has no Plots folder; refusing to replace it")
	end

	for id = 1, PLOT_COUNT do
		local name = string.format("Plot%02d", id)
		local plot = plotsFolder:FindFirstChild(name)
		if not plot or not plot:IsA("Model") or plot:GetAttribute("PlotId") ~= id then
			error(string.format("Workspace.Neighbourhood.Plots.%s is missing or has an invalid PlotId", name))
		end
		for _, markerName in { "PlayerSpawn", "ChildSpawn", "Bounds" } do
			local marker = plot:FindFirstChild(markerName)
			if not marker or not marker:IsA("BasePart") then
				error(string.format("%s is missing required BasePart %s", name, markerName))
			end
			if markerName == "Bounds" then
				local bounds = marker :: BasePart
				if bounds.Transparency < 1 or bounds.CanCollide then
					error(string.format("%s.Bounds must be invisible and non-colliding", name))
				end
			end
		end
	end

	if #plotsFolder:GetChildren() ~= PLOT_COUNT then
		error("Workspace.Neighbourhood.Plots must contain exactly Plot01 through Plot06")
	end
	if not neighbourhood:FindFirstChild("Shop") then
		error("Workspace.Neighbourhood is missing Shop")
	end
	if not neighbourhood:FindFirstChild("CompetitionArea") then
		error("Workspace.Neighbourhood is missing CompetitionArea")
	end
end

function Builder.build(): Instance
	local existing = Workspace:FindFirstChild(ROOT_NAME)
	if existing then
		validateExistingNeighbourhood(existing)
		return existing
	end

	local neighbourhood = Instance.new("Model")
	neighbourhood.Name = ROOT_NAME
	neighbourhood:SetAttribute("WorldSchema", 1)

	makePart(
		neighbourhood,
		"MapGround",
		Vector3.new(240, 1, 240),
		CFrame.new(0, -1, 0),
		Color3.fromRGB(105, 173, 109),
		Enum.Material.Grass
	)
	makePart(
		neighbourhood,
		"PublicPlaza",
		Vector3.new(72, 1, 54),
		CFrame.new(0, 0, 0),
		Color3.fromRGB(195, 204, 208),
		Enum.Material.Concrete
	)

	for id, centre in PLOT_CENTRES do
		local radial = centre.Unit
			local pathCentre = Vector3.new(radial.X * 40, 0.55, radial.Z * 40)
		local pathFrame = CFrame.lookAt(pathCentre, Vector3.new(0, pathCentre.Y, 0))
		makePart(
			neighbourhood,
			string.format("Path%02d", id),
				Vector3.new(9, 0.15, 34),
				pathFrame,
				PATH_COLOURS[id],
			Enum.Material.Concrete
		)
	end

	local plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "Plots"
	plotsFolder.Parent = neighbourhood
	for id, centre in PLOT_CENTRES do
		makePlot(plotsFolder, id, centre)
	end

	makeShop(neighbourhood)
	makeCompetitionArea(neighbourhood)
	neighbourhood.Parent = Workspace
	return neighbourhood
end

return Builder
