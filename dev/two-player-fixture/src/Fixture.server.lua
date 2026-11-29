--!strict
-- Temporary two-player integration fixture.
-- This script owns only Workspace.Neighbourhood in the fixture place.

local Workspace = game:GetService("Workspace")

local NEIGHBOURHOOD_NAME = "Neighbourhood"
local PLOT_SIZE = Vector3.new(14, 1, 22)
local PLOT_CENTRES = {
	Vector3.new(-10, 0, 0),
	Vector3.new(10, 0, 0),
}

local function makePart(
	parent: Instance,
	name: string,
	position: Vector3,
	size: Vector3,
	color: Color3,
	transparency: number?,
	canCollide: boolean?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = canCollide ~= false
	part.CanTouch = false
	part.CanQuery = transparency ~= 1
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Transparency = transparency or 0
	part.Parent = parent
	return part
end

local function makeMarker(
	parent: Instance,
	name: string,
	position: Vector3,
	color: Color3,
	markerKind: string
): Part
	local marker = makePart(parent, name, position, Vector3.new(3, 0.25, 3), color, 0.35, false)
	marker:SetAttribute("FixtureMarker", markerKind)
	return marker
end

local function makePlot(parent: Instance, plotId: number, centre: Vector3): Model
	local plot = Instance.new("Model")
	plot.Name = string.format("Plot%02d", plotId)
	plot:SetAttribute("PlotId", plotId)
	plot:SetAttribute("FixturePlot", true)
	plot.Parent = parent

	makePart(plot, "Ground", centre + Vector3.new(0, -0.5, 0), PLOT_SIZE, Color3.fromRGB(98, 190, 103))
	makePart(plot, "House", centre + Vector3.new(0, 2, 5), Vector3.new(9, 4, 7), Color3.fromRGB(244, 190, 92))
	makePart(plot, "Roof", centre + Vector3.new(0, 5, 5), Vector3.new(10, 1, 8), Color3.fromRGB(190, 74, 74))

	local playerSpawn = makeMarker(plot, "PlayerSpawn", centre + Vector3.new(0, 0.2, 8), Color3.fromRGB(72, 155, 255), "player_spawn")
	playerSpawn:SetAttribute("SpawnPlotId", plotId)

	-- Face the two child spawns toward the shared path so the attack range is easy to test.
	local childSpawn = makeMarker(plot, "ChildSpawn", centre + Vector3.new(if plotId == 1 then 5 else -5, 0.2, -5), Color3.fromRGB(255, 224, 79), "child_spawn")
	childSpawn:SetAttribute("SpawnPlotId", plotId)

	local bounds = makePart(plot, "Bounds", centre + Vector3.new(0, 3, 0), Vector3.new(12, 6, 20), Color3.fromRGB(255, 255, 255), 1, false)
	bounds:SetAttribute("BoundsFor", "NPC")
	bounds.CanQuery = false

	return plot
end

local existing = Workspace:FindFirstChild(NEIGHBOURHOOD_NAME)
if existing then
	existing:Destroy()
end

local neighbourhood = Instance.new("Folder")
neighbourhood.Name = NEIGHBOURHOOD_NAME
neighbourhood:SetAttribute("Fixture", "two_player")
neighbourhood:SetAttribute("FixtureVersion", 1)
neighbourhood.Parent = Workspace

local plots = Instance.new("Folder")
plots.Name = "Plots"
plots.Parent = neighbourhood
for plotId, centre in ipairs(PLOT_CENTRES) do
	makePlot(plots, plotId, centre)
end

local paths = Instance.new("Folder")
paths.Name = "Paths"
paths.Parent = neighbourhood
makePart(paths, "SabotagePath", Vector3.new(0, -0.25, -5), Vector3.new(20, 0.5, 4), Color3.fromRGB(177, 177, 177))
makePart(paths, "Walkway", Vector3.new(0, -0.2, 8), Vector3.new(26, 0.4, 3), Color3.fromRGB(205, 178, 132))

local shop = makeMarker(neighbourhood, "Shop", Vector3.new(0, 0.2, 12), Color3.fromRGB(83, 220, 150), "shop")
shop.Size = Vector3.new(5, 0.25, 4)
shop:SetAttribute("Interactable", true)

local competitionArea = makeMarker(neighbourhood, "CompetitionArea", Vector3.new(0, 0.2, -12), Color3.fromRGB(185, 107, 255), "competition_area")
competitionArea.Size = Vector3.new(7, 0.25, 4)
competitionArea:SetAttribute("Interactable", true)

local sign = makePart(neighbourhood, "FixtureSign", Vector3.new(0, 2, 0), Vector3.new(12, 3, 0.3), Color3.fromRGB(35, 35, 45))
sign.CanCollide = false
sign:SetAttribute("Text", "TWO-PLAYER INTEGRATION FIXTURE")

print("[TwoPlayerFixture] Workspace.Neighbourhood created with Plot01 and Plot02")
