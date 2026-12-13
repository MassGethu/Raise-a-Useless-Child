--!strict

local Workspace = game:GetService("Workspace")
local P = require(script.Parent.Primitives)
local Houses = require(script.Parent.Houses)
local Park = require(script.Parent.Park)
local Civic = require(script.Parent.Civic)
local Polish = require(script.Parent.Polish)
local Toys = require(script.Parent.Toys)
local Pranks = require(script.Parent.Pranks)
local Cafe = require(script.Parent.Cafe)
local FootballShed = require(script.Parent.StreetAssets.FootballShed)
local SchoolPickup = require(script.Parent.StreetAssets.SchoolPickup)
local ParkPicnic = require(script.Parent.StreetAssets.ParkPicnic)
local CafePatio = require(script.Parent.StreetAssets.CafePatio)
local BusStop = require(script.Parent.StreetAssets.BusStop)

local Districts = require(script.Parent.Districts)
local Boulevard = require(script.Parent.Boulevard)
local Builder = {}
local ROOT_NAME = "Neighbourhood"
local WORLD_SCHEMA = 3
local PLOT_COUNT = 8

-- Mirrored rows with a pedestrian green between them.
local PLOT_CENTRES: { Vector3 } = {
	Vector3.new(-186, 0, -72),
	Vector3.new(-143, 0, -72),
	Vector3.new(-100, 0, -72),
	Vector3.new(-57, 0, -72),
	Vector3.new(-186, 0, 48),
	Vector3.new(-143, 0, 48),
	Vector3.new(-100, 0, 48),
	Vector3.new(-57, 0, 48),
}

Builder.plotCentres = table.freeze(PLOT_CENTRES)

local function validateExistingNeighbourhood(neighbourhood: Instance)
	if neighbourhood:GetAttribute("WorldSchema") ~= WORLD_SCHEMA then
		error("Workspace.Neighbourhood has an old or unknown WorldSchema; refusing to replace it")
	end
	local plotsFolder = neighbourhood:FindFirstChild("Plots")
	if not plotsFolder or not plotsFolder:IsA("Folder") then
		error("Workspace.Neighbourhood exists but has no Plots folder; refusing to replace it")
	end
	for id = 1, PLOT_COUNT do
		local name = string.format("Plot%02d", id)
		local plot = plotsFolder:FindFirstChild(name)
		if not plot or not plot:IsA("Model") or plot:GetAttribute("PlotId") ~= id then
			error(string.format("%s is missing or has an invalid PlotId", name))
		end
		for _, markerName in { "PlayerSpawn", "ChildSpawn", "Bounds" } do
			local marker = plot:FindFirstChild(markerName)
			if not marker or not marker:IsA("BasePart") then
				error(string.format("%s.%s must be a BasePart", name, markerName))
			end
			if markerName == "Bounds" then
				local bounds = marker :: BasePart
				if bounds.Transparency < 1 or bounds.CanCollide or bounds.CFrame.Position.Y < 0 then
					error(string.format("%s.Bounds must be invisible, non-colliding and above the floor", name))
				end
			end
		end
	end
	if #plotsFolder:GetChildren() ~= PLOT_COUNT then
		error("Workspace.Neighbourhood.Plots must contain exactly Plot01 through Plot08")
	end
	local shop = neighbourhood:FindFirstChild("Shop")
	local competition = neighbourhood:FindFirstChild("CompetitionArea")
	if not shop or not shop:IsA("Model") then
		error("Workspace.Neighbourhood is missing Shop")
	end
	if not competition or not competition:IsA("Model") then
		error("Workspace.Neighbourhood is missing CompetitionArea")
	end
	for _, requiredName in { "Park", "DistantBackdrop", "RoadNetwork" } do
		if not neighbourhood:FindFirstChild(requiredName) then
			error("Workspace.Neighbourhood is missing " .. requiredName)
		end
	end
end

local function addStreetAssets(neighbourhood: Instance)
	local track = neighbourhood:FindFirstChild("SportsTrack")
	if track and track:GetAttribute("Venue") == "PencilbrookAthletics" and not track:FindFirstChild("FootballEquipmentShed") then
		FootballShed.build(track)
	end
	local area = neighbourhood:FindFirstChild("CompetitionArea")
	local school = if area then area:FindFirstChild("School") else nil
	if school and school:FindFirstChild("Forecourt") and not school:FindFirstChild("SchoolPickupShelter") then
		SchoolPickup.build(school)
	end
	local park = neighbourhood:FindFirstChild("Park")
	local pavilion = if park then park:FindFirstChild("TimberPavilion") else nil
	if pavilion and pavilion:IsA("Model") and pavilion:FindFirstChild("PatioFloor") then
		ParkPicnic.finish(pavilion)
	end
	local shop = neighbourhood:FindFirstChild("Shop")
	local cafe = if shop then shop:FindFirstChild("Cafe") else nil
	if cafe and cafe:GetAttribute("SocialSpace") and not cafe:FindFirstChild("CafePatio") then
		CafePatio.build(cafe)
	end
	if not neighbourhood:FindFirstChild("NeighborhoodBusStop") then
		BusStop.build(neighbourhood)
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
	neighbourhood:SetAttribute("WorldSchema", WORLD_SCHEMA)
	neighbourhood:SetAttribute("WorldStyle", "PastelNeighbourhood")

	P.part(neighbourhood, "MapGround", Vector3.new(700, 1, 580), CFrame.new(0, -0.55, -25), Color3.fromRGB(103, 171, 105), Enum.Material.Grass)
	P.part(neighbourhood, "TownFoundation", Vector3.new(422, 0.25, 240), CFrame.new(0, 0.05, -25), Color3.fromRGB(112, 177, 105), Enum.Material.Grass, nil, false)
	P.part(neighbourhood, "CentralPlaza", Vector3.new(112, 0.2, 88), CFrame.new(31, 0.3, 0), Color3.fromRGB(196, 204, 204), Enum.Material.Concrete, nil, false)

	local plotsFolder = Instance.new("Folder")
	plotsFolder.Name = "Plots"
	plotsFolder.Parent = neighbourhood
	for id, centre in PLOT_CENTRES do
		Houses.buildPlot(plotsFolder, id, centre)
	end

	Civic.buildRoads(neighbourhood)
	Park.build(neighbourhood)
	Civic.buildShop(neighbourhood)
	Civic.buildCompetitionArea(neighbourhood)
	Civic.buildTrack(neighbourhood)
	Civic.buildBackdrop(neighbourhood)
	Polish.apply(neighbourhood)
	Toys.rebuild(neighbourhood.Shop.Toys)
	Pranks.rebuild(neighbourhood.Shop.Pranks)
	Cafe.rebuild(neighbourhood.Shop.Cafe)
	addStreetAssets(neighbourhood)
	Districts.build(neighbourhood)
	Boulevard.build(neighbourhood)

	P.optimizeDetails(neighbourhood)
	neighbourhood.Parent = Workspace
	return neighbourhood
end

return Builder
