--!strict

local P = require(script.Parent.Primitives)
local School = require(script.Parent.School)
local Athletics = require(script.Parent.Athletics)

local Civic = {}
local Venues = require(script.Parent.Venues)
local ROAD = Color3.fromRGB(67, 75, 88)
local WHITE = Color3.fromRGB(255, 250, 232)

local function lamp(parent: Instance, position: Vector3)
	P.cylinder(parent, "StreetLamp", Vector3.new(0.35, 8, 0.35), CFrame.new(position + Vector3.new(0, 4, 0)), Color3.fromRGB(28, 31, 39), Enum.Material.Metal)
	P.ball(parent, "LampGlow", 1.1, CFrame.new(position + Vector3.new(0, 8.4, 0)), Color3.fromRGB(255, 226, 143), Enum.Material.Neon, nil, false)
end

function Civic.buildTrack(parent: Model): Model
	return Athletics.build(parent)
end

function Civic.buildShop(parent: Model): Model
	local shop = P.model(parent, "Shop")
	shop:SetAttribute("Landmark", "HighStreet")
	P.part(shop, "HighStreetRoad", Vector3.new(126, 0.3, 18), CFrame.new(63, 0.48, 62), ROAD, Enum.Material.Asphalt)
	for _, id in {"Toys", "Cafe", "Pranks"} do P.model(shop, id) end
	shop.Toys:SetAttribute("TownDestination", "items")
	shop.Pranks:SetAttribute("TownDestination", "sabotage")
	Venues.safehome(shop)
	return shop
end

function Civic.buildCompetitionArea(parent: Model): Model
	local area = P.model(parent, "CompetitionArea")
	area:SetAttribute("Landmark", "SchoolAndArcade")
	Venues.training(School.build(area), false)
	Venues.arcade(area)
	return area
end

function Civic.buildBackdrop(parent: Model)
	local backdrop = P.model(parent, "DistantBackdrop")
	local tower = P.model(backdrop, "WaterTower")
	P.cylinder(tower, "TowerLeg", Vector3.new(1, 30, 1), CFrame.new(137, 15, -104), Color3.fromRGB(94, 103, 113), Enum.Material.Metal)
	P.cylinder(tower, "Tank", Vector3.new(10, 6, 10), CFrame.new(137, 32, -104), Color3.fromRGB(211, 220, 219), Enum.Material.Metal)
	P.wedge(tower, "TankRoof", Vector3.new(11, 4, 11), CFrame.new(137, 37, -104), Color3.fromRGB(73, 86, 104), Enum.Material.Slate)
end

function Civic.buildRoads(parent: Model)
	local roads = P.model(parent, "RoadNetwork")
	P.part(roads, "WestStreet", Vector3.new(20, 0.28, 194), CFrame.new(-25, 0.45, -10), ROAD, Enum.Material.Asphalt)
	P.part(roads, "ParkStreet", Vector3.new(190, 0.28, 18), CFrame.new(50, 0.46, -38), ROAD, Enum.Material.Asphalt)
	P.part(roads, "ShopStreet", Vector3.new(190, 0.28, 18), CFrame.new(50, 0.47, 47), ROAD, Enum.Material.Asphalt)
	P.part(roads, "EastStreet", Vector3.new(18, 0.28, 90), CFrame.new(92, 0.48, 6), ROAD, Enum.Material.Asphalt)
	for z = -88, 88, 16 do
		P.part(roads, "CrossingStripe", Vector3.new(18, 0.35, 1.1), CFrame.new(-25, 0.68, z), WHITE, Enum.Material.SmoothPlastic, nil, false)
	end
	for x = 0, 150, 10 do
		P.part(roads, "CrossingStripe", Vector3.new(4, 0.35, 1), CFrame.new(x, 0.7, 47), WHITE, Enum.Material.SmoothPlastic, nil, false)
	end
	for _, position in {
		Vector3.new(-42, 0, -35), Vector3.new(-8, 0, -35), Vector3.new(32, 0, -35),
		Vector3.new(53, 0, 42), Vector3.new(93, 0, 42), Vector3.new(143, 0, 42),
		Vector3.new(92, 0, -27), Vector3.new(-42, 0, 37),
	} do
		lamp(roads, position)
	end
end

return Civic
