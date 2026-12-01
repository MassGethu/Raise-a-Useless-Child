--!strict

local Workspace = game:GetService("Workspace")

local Common = require(script.Parent.Common)
local HousesEast = require(script.Parent.HousesEast)
local HousesWest = require(script.Parent.HousesWest)
local Layout = require(script.Parent.Layout)
local Park = require(script.Parent.Park)
local PlotMarkers = require(script.Parent.PlotMarkers)
local Props = require(script.Parent.Props)
local Roads = require(script.Parent.Roads)
local School = require(script.Parent.School)
local Shop = require(script.Parent.Shop)
local Wayfinding = require(script.Parent.Wayfinding)

local Builder = {}

local ROOT_NAME = "Neighbourhood"
local PLOT_COUNT = 6
local WORLD_SCHEMA = Layout.version

local function expectFolder(parent: Instance, name: string): Folder
	local child = parent:FindFirstChild(name)
	assert(child and child:IsA("Folder"), string.format("%s must contain Folder %s", parent:GetFullName(), name))
	return child :: Folder
end

local function expectModel(parent: Instance, name: string): Model
	local child = parent:FindFirstChild(name)
	assert(child and child:IsA("Model"), string.format("%s must contain Model %s", parent:GetFullName(), name))
	return child :: Model
end

local function expectMarker(plot: Model, name: string): BasePart
	local marker = plot:FindFirstChild(name)
	assert(marker and marker:IsA("BasePart"), string.format("%s.%s must be a BasePart", plot.Name, name))
	local part = marker :: BasePart
	assert(part.Transparency >= 1, string.format("%s.%s must be invisible", plot.Name, name))
	assert(not part.CanCollide and not part.CanTouch and not part.CanQuery, string.format("%s.%s must be non-physical", plot.Name, name))
	return part
end

local function validateNeighbourhood(root: Instance, allowActiveOwners: boolean)
	assert(root:IsA("Model"), "Workspace.Neighbourhood must be a Model")
	local neighbourhood = root :: Model
	assert(neighbourhood.Name == ROOT_NAME, "Neighbourhood root has an unexpected name")
	assert(neighbourhood:GetAttribute("WorldSchema") == WORLD_SCHEMA, "Workspace.Neighbourhood is not the B1-park-crescent-v1 world; refusing to replace it")
	assert(neighbourhood:GetAttribute("LayoutVersion") == WORLD_SCHEMA, "Workspace.Neighbourhood has no matching layout version")

	local plots = expectFolder(neighbourhood, "Plots")
	local children = plots:GetChildren()
	assert(#children == PLOT_COUNT, "Neighbourhood.Plots must contain exactly six direct children")
	for id = 1, PLOT_COUNT do
		local plot = expectModel(plots, string.format("Plot%02d", id))
		assert(plot:GetAttribute("PlotId") == id, string.format("Plot%02d has an invalid PlotId", id))
		expectMarker(plot, "PlayerSpawn")
		expectMarker(plot, "ChildSpawn")
		expectMarker(plot, "Bounds")
		local house = expectModel(plot, "House")
		local style = house:GetAttribute("HouseStyle")
		assert(type(style) == "string" and style ~= "", string.format("Plot%02d HouseStyle is missing", id))
		if not allowActiveOwners then
			assert(plot:GetAttribute("OwnerUserId") == nil, string.format("Plot%02d has an owner during construction", id))
		end
	end

	expectModel(neighbourhood, "Roads")
	expectModel(neighbourhood, "CentralPark")
	expectModel(neighbourhood, "CompetitionArea")
	expectModel(neighbourhood, "Shop")
	expectModel(neighbourhood, "Wayfinding")
end

local function validateFreshLayout(root: Model)
	validateNeighbourhood(root, false)
	local school = root:FindFirstChild("CompetitionArea") :: Model
	local board = school:FindFirstChild("EntryBoard")
	assert(board and board:IsA("BasePart"), "CompetitionArea.EntryBoard must be a BasePart")
	local competitionPrompt = board:FindFirstChild("CompetitionPrompt")
	assert(competitionPrompt and competitionPrompt:IsA("ProximityPrompt"), "CompetitionPrompt is missing")
	assert(competitionPrompt:GetAttribute("UiPanel") == "Competition", "CompetitionPrompt UiPanel must be Competition")

	local shop = root:FindFirstChild("Shop") :: Model
	local counter = shop:FindFirstChild("Counter")
	assert(counter and counter:IsA("BasePart"), "Shop.Counter must be a BasePart")
	local shopPrompt = counter:FindFirstChild("ShopPrompt")
	assert(shopPrompt and shopPrompt:IsA("ProximityPrompt"), "ShopPrompt is missing")
	assert(shopPrompt:GetAttribute("UiPanel") == "Shop", "ShopPrompt UiPanel must be Shop")
end

local function buildFresh(): Model
	local root = Instance.new("Model")
	root.Name = ROOT_NAME
	root:SetAttribute("WorldSchema", WORLD_SCHEMA)
	root:SetAttribute("LayoutVersion", WORLD_SCHEMA)
	root:SetAttribute("BuildState", "constructing")

	local ok, result = pcall(function()
		local ground = Layout.ground
		assert(typeof(ground.center) == "Vector3", "Layout.ground.center must be a Vector3")
		assert(typeof(ground.size) == "Vector3", "Layout.ground.size must be a Vector3")
		local mapGround = Common.part(
			root,
			"MapGround",
			ground.size,
			CFrame.new(ground.center),
			Color3.fromRGB(105, 173, 109),
			Enum.Material.Grass
		)
		mapGround:SetAttribute("SurfaceTopY", ground.center.Y + ground.size.Y / 2)
		mapGround:SetAttribute("BuildEnvelope", ground.size)

		local plots = Common.folder(root, "Plots")
		local context = {
			root = root,
			plots = plots,
			layout = Layout,
			common = Common,
			props = Props,
		}

		-- Frozen B1 sequence: ground -> markers -> roads -> houses -> park ->
		-- destinations -> wayfinding. The root remains unparented until validation.
		PlotMarkers.build(context)
		Roads.build(context)
		HousesWest.build(context)
		HousesEast.build(context)
		Park.build(context)
		School.build(context)
		Shop.build(context)
		Wayfinding.build(context)

		root:SetAttribute("BuildState", "validated")
		validateFreshLayout(root)
	end)

	if not ok then
		root:Destroy()
		error(result, 0)
	end

	root.Parent = Workspace
	return root
end

function Builder.build(): Model
	local existing = Workspace:FindFirstChild(ROOT_NAME)
	if existing ~= nil then
		-- Never delete or silently rebuild owner work. A current-schema root is
		-- returned by identity; an older/partial root fails loudly and asks the
		-- owner to remove it manually or use a fresh place.
		validateNeighbourhood(existing, true)
		return existing :: Model
	end
	return buildFresh()
end

return Builder
