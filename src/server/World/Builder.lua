--!strict

local Workspace = game:GetService("Workspace")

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
	makePart(
		plot,
		"HouseBody",
		Vector3.new(18, 10, 14),
		frame * CFrame.new(0, 5.5, 8),
		houseColour,
		Enum.Material.SmoothPlastic
	)
	makePart(
		plot,
		"Roof",
		Vector3.new(20, 2, 16),
		frame * CFrame.new(0, 11.5, 8),
		Color3.fromRGB(68, 76, 96),
		Enum.Material.Slate
	)
	makePart(
		plot,
		"FrontDoor",
		Vector3.new(3.5, 6, 0.45),
		frame * CFrame.new(0, 3.5, 0.78),
		Color3.fromRGB(116, 73, 48),
		Enum.Material.WoodPlanks
	)
	makePart(
		plot,
		"FrontWindowLeft",
		Vector3.new(3.2, 3, 0.35),
		frame * CFrame.new(-5.2, 7.2, 0.78),
		Color3.fromRGB(160, 224, 255),
		Enum.Material.Glass,
		0.18,
		false
	)
	makePart(
		plot,
		"FrontWindowRight",
		Vector3.new(3.2, 3, 0.35),
		frame * CFrame.new(5.2, 7.2, 0.78),
		Color3.fromRGB(160, 224, 255),
		Enum.Material.Glass,
		0.18,
		false
	)
	makePart(
		plot,
		"Porch",
		Vector3.new(10, 0.6, 5),
		frame * CFrame.new(0, 0.9, -1.5),
		Color3.fromRGB(227, 205, 169),
		Enum.Material.WoodPlanks
	)

	local sign = makePart(
		plot,
		"PlotSign",
		Vector3.new(10, 3, 0.6),
		frame * CFrame.new(0, 14, 8),
		houseColour,
		Enum.Material.SmoothPlastic
	)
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
	makePart(
		shop,
		"Counter",
		Vector3.new(14, 3, 3),
		CFrame.new(-18, 2.5, -2),
		Color3.fromRGB(151, 99, 66),
		Enum.Material.WoodPlanks
	)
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
