--!strict

local P = require(script.Parent.Primitives)

local Park = {}
local PATH = Color3.fromRGB(236, 219, 177)
local WATER = Color3.fromRGB(83, 184, 218)
local RED = Color3.fromRGB(238, 71, 82)
local BLUE = Color3.fromRGB(52, 119, 235)

local function lamp(parent: Instance, position: Vector3)
	local post = P.cylinder(parent, "StreetLamp", Vector3.new(0.35, 8, 0.35), CFrame.new(position + Vector3.new(0, 4, 0)), Color3.fromRGB(28, 31, 39), Enum.Material.Metal)
	P.ball(post.Parent :: Instance, "LampGlow", 1.2, CFrame.new(position + Vector3.new(0, 8.5, 0)), Color3.fromRGB(255, 229, 154), Enum.Material.Neon, nil, false)
end

local function addSlide(playground: Model, position: Vector3)
	P.part(playground, "SlideTower", Vector3.new(6, 7, 6), CFrame.new(position + Vector3.new(0, 3.5, 0)), RED, Enum.Material.SmoothPlastic)
	P.part(playground, "TowerTop", Vector3.new(7, 0.45, 7), CFrame.new(position + Vector3.new(0, 7.15, 0)), BLUE, Enum.Material.SmoothPlastic)
	P.wedge(playground, "SlideRamp", Vector3.new(4, 1.5, 10), CFrame.new(position + Vector3.new(0, 2.6, 6)) * CFrame.Angles(math.rad(-13), 0, 0), RED, Enum.Material.SmoothPlastic)
	for x = -2, 2, 4 do
		P.cylinder(playground, "ClimbRail", Vector3.new(0.25, 6, 0.25), CFrame.new(position + Vector3.new(x, 3.4, -3)), BLUE, Enum.Material.Metal)
	end
end

local function addSwings(playground: Model, position: Vector3)
	for x = -5, 5, 10 do
		P.cylinder(playground, "SwingPost", Vector3.new(0.3, 6, 0.3), CFrame.new(position + Vector3.new(x, 3, 0)), BLUE, Enum.Material.Metal)
	end
	P.part(playground, "SwingBeam", Vector3.new(10.5, 0.35, 0.35), CFrame.new(position + Vector3.new(0, 6, 0)), RED, Enum.Material.Metal)
	for x = -2.5, 2.5, 5 do
		P.part(playground, "SwingChain", Vector3.new(0.12, 3.5, 0.12), CFrame.new(position + Vector3.new(x, 4.2, 0)), Color3.fromRGB(35, 39, 48), Enum.Material.Metal)
		P.part(playground, "SwingSeat", Vector3.new(2.1, 0.25, 0.7), CFrame.new(position + Vector3.new(x, 2.4, 0)), RED, Enum.Material.SmoothPlastic)
	end
end

function Park.build(parent: Model): Model
	local park = P.model(parent, "Park")
	park:SetAttribute("Landmark", "CentralPark")
	P.part(park, "ParkLawn", Vector3.new(88, 0.35, 72), CFrame.new(21, 0.4, 0), Color3.fromRGB(119, 195, 115), Enum.Material.Grass)
	P.part(park, "MainWalk", Vector3.new(10, 0.16, 70), CFrame.new(21, 0.65, 0), PATH, Enum.Material.Concrete)
	P.part(park, "CrossWalk", Vector3.new(78, 0.16, 8), CFrame.new(21, 0.68, 0), PATH, Enum.Material.Concrete)
	for x = -15, 55, 8 do
		P.part(park, "CrossingStripe", Vector3.new(4, 0.18, 0.8), CFrame.new(x, 0.78, 0), Color3.fromRGB(255, 255, 246), Enum.Material.SmoothPlastic, nil, false)
	end

	local fountain = P.model(park, "Fountain")
	P.cylinder(fountain, "Basin", Vector3.new(13, 1, 13), CFrame.new(21, 1, 0), Color3.fromRGB(219, 226, 230), Enum.Material.Marble)
	P.cylinder(fountain, "Water", Vector3.new(10.8, 0.25, 10.8), CFrame.new(21, 1.6, 0), WATER, Enum.Material.Glass, 0.18, false)
	P.cylinder(fountain, "Pedestal", Vector3.new(3, 3.3, 3), CFrame.new(21, 3, 0), Color3.fromRGB(250, 245, 223), Enum.Material.Marble)
	P.ball(fountain, "FountainOrb", 2.1, CFrame.new(21, 5.1, 0), Color3.fromRGB(117, 214, 246), Enum.Material.Neon, nil, false)
	P.part(fountain, "FountainJet", Vector3.new(0.35, 3, 0.35), CFrame.new(21, 4.2, 0), WATER, Enum.Material.Neon, 0.2, false)

	local pond = P.model(park, "Pond")
	P.part(pond, "PondWater", Vector3.new(28, 0.25, 15), CFrame.new(21, 0.72, 23), WATER, Enum.Material.Glass, 0.14, false)
	for x = 8, 34, 6 do
		P.ball(pond, "PondRock", 2.3, CFrame.new(x, 1.0, 14.8), Color3.fromRGB(137, 153, 154), Enum.Material.Slate, nil, true)
		P.ball(pond, "PondRock", 2.3, CFrame.new(x, 1.0, 31.2), Color3.fromRGB(137, 153, 154), Enum.Material.Slate, nil, true)
	end
	local bridge = P.model(pond, "PondBridge")
	P.part(bridge, "Deck", Vector3.new(8, 0.7, 18), CFrame.new(21, 1.5, 23), Color3.fromRGB(153, 99, 60), Enum.Material.WoodPlanks)
	for x = 17.3, 24.7, 7.4 do
		P.part(bridge, "RailPost", Vector3.new(0.3, 2.8, 0.3), CFrame.new(x, 2.8, 16), Color3.fromRGB(115, 72, 48), Enum.Material.Wood)
		P.part(bridge, "RailPost", Vector3.new(0.3, 2.8, 0.3), CFrame.new(x, 2.8, 30), Color3.fromRGB(115, 72, 48), Enum.Material.Wood)
	end
	P.part(bridge, "RailLeft", Vector3.new(0.3, 0.3, 15), CFrame.new(17.3, 3.7, 23), Color3.fromRGB(115, 72, 48), Enum.Material.Wood)
	P.part(bridge, "RailRight", Vector3.new(0.3, 0.3, 15), CFrame.new(24.7, 3.7, 23), Color3.fromRGB(115, 72, 48), Enum.Material.Wood)
	-- The west and east lawn edges are the level alternate route around the pond.
	P.part(park, "PondAltRouteWest", Vector3.new(8, 0.2, 25), CFrame.new(2, 0.78, 23), PATH, Enum.Material.Concrete)
	P.part(park, "PondAltRouteEast", Vector3.new(8, 0.2, 25), CFrame.new(40, 0.78, 23), PATH, Enum.Material.Concrete)

	local playground = P.model(park, "Playground")
	P.part(playground, "SafetyMat", Vector3.new(34, 0.25, 24), CFrame.new(57, 0.72, 23), Color3.fromRGB(245, 177, 91), Enum.Material.Sand, nil, false)
	addSlide(playground, Vector3.new(50, 0, 20))
	addSwings(playground, Vector3.new(66, 0, 25))
	P.part(playground, "SandBox", Vector3.new(10, 0.35, 7), CFrame.new(55, 0.9, 34), Color3.fromRGB(244, 201, 113), Enum.Material.Sand)
	P.part(playground, "SandBoxEdge", Vector3.new(11, 0.6, 0.5), CFrame.new(55, 1.2, 30.5), Color3.fromRGB(128, 92, 60), Enum.Material.Wood)

	local stage = P.model(park, "ParkStage")
	P.part(stage, "Deck", Vector3.new(22, 1, 10), CFrame.new(-7, 1, 25), Color3.fromRGB(145, 91, 58), Enum.Material.WoodPlanks)
	P.part(stage, "BackWall", Vector3.new(22, 8, 0.6), CFrame.new(-7, 5, 29.4), Color3.fromRGB(118, 155, 203), Enum.Material.SmoothPlastic)
	P.wedge(stage, "CanopyLeft", Vector3.new(11, 2, 11), CFrame.new(-12.5, 10, 25), Color3.fromRGB(255, 143, 91), Enum.Material.SmoothPlastic)
	P.wedge(stage, "CanopyRight", Vector3.new(11, 2, 11), CFrame.new(-1.5, 10, 25), Color3.fromRGB(255, 143, 91), Enum.Material.SmoothPlastic)
	local stageSign = P.part(stage, "StageSign", Vector3.new(12, 2.2, 0.4), CFrame.new(-7, 8.2, 29), Color3.fromRGB(255, 230, 116), Enum.Material.Neon)
	P.label(stageSign, "PARK SHOW", Color3.fromRGB(38, 47, 67), 150, 34)

	for _, position in {
		Vector3.new(-16, 0, -28), Vector3.new(0, 0, -28), Vector3.new(55, 0, -25),
		Vector3.new(-16, 0, 42), Vector3.new(40, 0, 42), Vector3.new(73, 0, 4),
	} do
		lamp(park, position)
	end
	for _, position in {
		Vector3.new(-18, 0, -21), Vector3.new(1, 0, -22), Vector3.new(51, 0, -29),
		Vector3.new(73, 0, 35), Vector3.new(-20, 0, 40),
	} do
		P.tree(park, position, 0.8, Color3.fromRGB(68, 157, 91))
	end
	local sign = P.part(park, "ParkSign", Vector3.new(18, 3, 0.7), CFrame.new(21, 9, -35), Color3.fromRGB(93, 152, 211), Enum.Material.SmoothPlastic)
	P.label(sign, "PENCIL PARK", Color3.fromRGB(255, 255, 255), 210, 42)
	return park
end

return Park
