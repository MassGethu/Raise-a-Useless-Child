--!strict

local P = require(script.Parent.Primitives)
local SchoolInterior = require(script.Parent.SchoolInterior)

local Civic = {}
local BRICK = Color3.fromRGB(177, 83, 72)
local BRICK_DARK = Color3.fromRGB(130, 58, 55)
local CREAM = Color3.fromRGB(250, 232, 188)
local ROAD = Color3.fromRGB(67, 75, 88)
local WHITE = Color3.fromRGB(255, 250, 232)

local function sign(parent: Instance, name: string, position: Vector3, size: Vector3, colour: Color3, text: string): BasePart
	local board = P.part(parent, name, size, CFrame.new(position), colour, Enum.Material.SmoothPlastic)
	P.label(board, text, WHITE, math.max(130, math.floor(size.X * 12)), math.max(32, math.floor(size.Y * 22)))
	return board
end

local function lamp(parent: Instance, position: Vector3)
	P.cylinder(parent, "StreetLamp", Vector3.new(0.35, 8, 0.35), CFrame.new(position + Vector3.new(0, 4, 0)), Color3.fromRGB(28, 31, 39), Enum.Material.Metal)
	P.ball(parent, "LampGlow", 1.1, CFrame.new(position + Vector3.new(0, 8.4, 0)), Color3.fromRGB(255, 226, 143), Enum.Material.Neon, nil, false)
end

local function storefront(parent: Model, name: string, position: Vector3, colour: Color3, destination: string?, title: string, mascotColour: Color3)
	local shop = P.model(parent, name)
	if destination ~= nil then
		shop:SetAttribute("TownDestination", destination)
	end
	P.part(shop, "StoreWall", Vector3.new(29, 12, 7), CFrame.new(position + Vector3.new(0, 6.5, 0)), colour, Enum.Material.SmoothPlastic)
	P.part(shop, "StoreTrim", Vector3.new(31, 0.65, 7.6), CFrame.new(position + Vector3.new(0, 12.6, 0)), CREAM, Enum.Material.SmoothPlastic)
	P.part(shop, "StoreFrontLeft", Vector3.new(3.3, 8.5, 0.45), CFrame.new(position + Vector3.new(-10.5, 5.2, -3.6)), colour, Enum.Material.SmoothPlastic)
	P.part(shop, "StoreFrontRight", Vector3.new(3.3, 8.5, 0.45), CFrame.new(position + Vector3.new(10.5, 5.2, -3.6)), colour, Enum.Material.SmoothPlastic)
	local glass = P.part(shop, "StoreGlass", Vector3.new(17, 8.5, 0.25), CFrame.new(position + Vector3.new(0, 5.2, -3.62)), Color3.fromRGB(163, 225, 244), Enum.Material.Glass, 0.22, false)
	glass.CanQuery = false
	P.part(shop, "Awning", Vector3.new(29, 1.1, 4.6), CFrame.new(position + Vector3.new(0, 10.5, -4.6)), colour, Enum.Material.SmoothPlastic)
	local frontSign = sign(shop, "StoreSign", position + Vector3.new(0, 15.1, -3.7), Vector3.new(23, 3.2, 0.55), mascotColour, title)
	if destination ~= nil then
		P.prompt(frontSign, destination, title, "Open")
	end
	-- Original landmark silhouettes make each destination readable from the street.
	if destination == "items" then
		P.part(shop, "ToysBlock", Vector3.new(4, 3, 3), CFrame.new(position + Vector3.new(0, 17.8, 0)), mascotColour, Enum.Material.SmoothPlastic)
		P.ball(shop, "TeddyHead", 3.1, CFrame.new(position + Vector3.new(0, 20.3, 0)), mascotColour, Enum.Material.SmoothPlastic)
		P.ball(shop, "TeddyEar", 1.1, CFrame.new(position + Vector3.new(-1.2, 21.4, 0)), mascotColour, Enum.Material.SmoothPlastic)
		P.ball(shop, "TeddyEar", 1.1, CFrame.new(position + Vector3.new(1.2, 21.4, 0)), mascotColour, Enum.Material.SmoothPlastic)
	elseif destination == "defence" then
		P.part(shop, "Shield", Vector3.new(5.5, 6.2, 0.7), CFrame.new(position + Vector3.new(0, 18, 0)), mascotColour, Enum.Material.Neon)
		P.part(shop, "ShieldStripe", Vector3.new(0.7, 5.1, 0.8), CFrame.new(position + Vector3.new(0, 18, -0.45)), WHITE, Enum.Material.SmoothPlastic, nil, false)
	elseif destination == "sabotage" then
		P.part(shop, "PrankRoof", Vector3.new(5, 2.3, 4), CFrame.new(position + Vector3.new(0, 18, 0)), mascotColour, Enum.Material.Neon)
		P.part(shop, "PrankFlag", Vector3.new(0.3, 5, 0.3), CFrame.new(position + Vector3.new(0, 21, 0)), Color3.fromRGB(39, 44, 57), Enum.Material.Metal)
	end
	return shop
end

local function buildSchool(parent: Model): Model
	local school = P.model(parent, "School")
	school:SetAttribute("TownDestination", "maths_exam")
	-- Hollow brick shell + furnished interior preserving the exact exterior footprint & silhouette.
	SchoolInterior.build(school)
	P.part(school, "SchoolRoof", Vector3.new(51, 1.2, 21), CFrame.new(71, 14.5, -60), BRICK_DARK, Enum.Material.Slate)
	-- Symmetric front facade with a 10-stud clear entrance.
	P.part(school, "FacadeLeft", Vector3.new(16, 10, 0.7), CFrame.new(56, 6.5, -50.7), BRICK_DARK, Enum.Material.Brick)
	P.part(school, "FacadeRight", Vector3.new(16, 10, 0.7), CFrame.new(86, 6.5, -50.7), BRICK_DARK, Enum.Material.Brick)
	P.part(school, "EntranceHeader", Vector3.new(14, 2.2, 0.7), CFrame.new(71, 10.8, -50.7), CREAM, Enum.Material.SmoothPlastic)
	P.part(school, "EntranceStep", Vector3.new(14, 0.6, 4), CFrame.new(71, 0.55, -53), CREAM, Enum.Material.Concrete)
	P.part(school, "DoorLeft", Vector3.new(4.2, 8, 0.3), CFrame.new(65.5, 4.9, -49.8) * CFrame.Angles(0, math.rad(-58), 0), Color3.fromRGB(87, 151, 195), Enum.Material.Glass, 0.25, false)
	P.part(school, "DoorRight", Vector3.new(4.2, 8, 0.3), CFrame.new(76.5, 4.9, -49.8) * CFrame.Angles(0, math.rad(58), 0), Color3.fromRGB(87, 151, 195), Enum.Material.Glass, 0.25, false)
	for x = 49, 93, 11 do
		P.part(school, "Window", Vector3.new(5, 3, 0.3), CFrame.new(x, 7, -50.8), Color3.fromRGB(146, 215, 240), Enum.Material.Glass, 0.15, false)
	end
	local tower = P.model(school, "ClockTower")
	-- Start Tower shaft above the roof deck (Y=14.0) so the exterior silhouette is preserved without blocking the interior.
	P.part(tower, "Tower", Vector3.new(10, 16.5, 10), CFrame.new(71, 22.25, -60), BRICK_DARK, Enum.Material.Brick)
	P.wedge(tower, "TowerRoof", Vector3.new(12, 5, 12), CFrame.new(71, 33, -60), Color3.fromRGB(49, 55, 71), Enum.Material.Slate)
	local clock = P.cylinder(tower, "ClockFace", Vector3.new(0.45, 5.6, 5.6), CFrame.new(71, 24, -54.7) * CFrame.Angles(math.rad(90), 0, 0), CREAM, Enum.Material.SmoothPlastic)
	P.part(clock, "ClockHand", Vector3.new(0.25, 2.1, 0.2), clock.CFrame * CFrame.new(0, 0.45, -0.32), BRICK_DARK, Enum.Material.SmoothPlastic, nil, false)
	local board = sign(school, "SchoolSign", Vector3.new(71, 16.7, -50.9), Vector3.new(17, 2.8, 0.5), Color3.fromRGB(72, 111, 177), "PENCILBROOK SCHOOL")
	P.prompt(board, "maths_exam", "Maths Exam", "Enter")
	return school
end

local function buildArcade(parent: Model): Model
	local arcade = P.model(parent, "Arcade")
	arcade:SetAttribute("TownDestination", "gaming_tournament")
	P.part(arcade, "ArcadeBody", Vector3.new(32, 11, 18), CFrame.new(108, 5.5, -57), Color3.fromRGB(74, 82, 128), Enum.Material.SmoothPlastic)
	P.part(arcade, "ArcadeRoof", Vector3.new(35, 1.2, 21), CFrame.new(108, 12, -57), Color3.fromRGB(42, 46, 72), Enum.Material.Slate)
	P.part(arcade, "ArcadeGlass", Vector3.new(25, 7, 0.3), CFrame.new(108, 5, -47.7), Color3.fromRGB(87, 223, 232), Enum.Material.Glass, 0.2, false)
	for x = 97, 119, 7 do
		P.part(arcade, "Cabinet", Vector3.new(4, 5, 2), CFrame.new(x, 2.7, -43.8), Color3.fromRGB(55, 47, 102), Enum.Material.SmoothPlastic)
		P.part(arcade, "CabinetScreen", Vector3.new(3, 1.8, 0.25), CFrame.new(x, 4, -44.9), Color3.fromRGB(255, 81, 190), Enum.Material.Neon, nil, false)
	end
	P.part(arcade, "ControllerSign", Vector3.new(10, 2.5, 1), CFrame.new(108, 16, -57), Color3.fromRGB(255, 76, 192), Enum.Material.Neon)
	local board = sign(arcade, "ArcadeSign", Vector3.new(108, 19.1, -47.5), Vector3.new(23, 3, 0.5), Color3.fromRGB(72, 42, 117), "NEON ARCADE")
	P.prompt(board, "gaming_tournament", "Gaming Tournament", "Play")
	return arcade
end

function Civic.buildTrack(parent: Model): Model
	local track = P.model(parent, "SportsTrack")
	track:SetAttribute("Landmark", "EastTrack")
	P.part(track, "TrackBase", Vector3.new(62, 0.3, 50), CFrame.new(120, 0.45, 6), Color3.fromRGB(199, 72, 77), Enum.Material.SmoothPlastic)
	P.part(track, "TrackInner", Vector3.new(44, 0.38, 32), CFrame.new(120, 0.65, 6), Color3.fromRGB(107, 184, 110), Enum.Material.Grass)
	for offset = -15, 15, 5 do
		P.part(track, "LaneMark", Vector3.new(0.22, 0.12, 31), CFrame.new(120 + offset, 0.86, 6), WHITE, Enum.Material.SmoothPlastic, nil, false)
	end
	P.part(track, "FinishLine", Vector3.new(14, 0.14, 3), CFrame.new(120, 0.92, -18), WHITE, Enum.Material.SmoothPlastic, nil, false)
	P.part(track, "Bleachers", Vector3.new(23, 4, 7), CFrame.new(151, 2.4, 6), Color3.fromRGB(68, 94, 137), Enum.Material.Metal)
	P.part(track, "TrackSign", Vector3.new(16, 3, 0.5), CFrame.new(120, 8, 32), Color3.fromRGB(223, 83, 91), Enum.Material.SmoothPlastic)
	P.label(track:FindFirstChild("TrackSign") :: BasePart, "SPORTS DAY", WHITE, 160, 42)
	return track
end

function Civic.buildShop(parent: Model): Model
	local shop = P.model(parent, "Shop")
	shop:SetAttribute("Landmark", "HighStreet")
	P.part(shop, "HighStreetRoad", Vector3.new(126, 0.3, 18), CFrame.new(63, 0.48, 62), ROAD, Enum.Material.Asphalt)
	storefront(shop, "Toys", Vector3.new(22, 0, 57), Color3.fromRGB(248, 108, 128), "items", "TOYS", Color3.fromRGB(255, 194, 84))
	storefront(shop, "Safehome", Vector3.new(55, 0, 57), Color3.fromRGB(75, 161, 203), "defence", "SAFEHOME", Color3.fromRGB(113, 220, 255))
	storefront(shop, "Cafe", Vector3.new(88, 0, 57), Color3.fromRGB(220, 149, 91), nil, "CAFÉ", Color3.fromRGB(255, 224, 156))
	storefront(shop, "Pranks", Vector3.new(121, 0, 57), Color3.fromRGB(167, 101, 209), "sabotage", "PRANKS", Color3.fromRGB(255, 133, 214))
	P.part(shop, "HighStreetSign", Vector3.new(31, 3, 0.5), CFrame.new(72, 17, 47), Color3.fromRGB(73, 96, 128), Enum.Material.SmoothPlastic)
	P.label(shop:FindFirstChild("HighStreetSign") :: BasePart, "MISCHIEF MILE", WHITE, 230, 42)
	return shop
end

function Civic.buildCompetitionArea(parent: Model): Model
	local area = P.model(parent, "CompetitionArea")
	area:SetAttribute("Landmark", "SchoolAndArcade")
	buildSchool(area)
	buildArcade(area)
	return area
end

function Civic.buildBackdrop(parent: Model)
	local backdrop = P.model(parent, "DistantBackdrop")
	P.part(backdrop, "Lake", Vector3.new(170, 0.25, 26), CFrame.new(28, 0.35, -111), Color3.fromRGB(83, 178, 216), Enum.Material.Glass, 0.1, false)
	for x = -90, 145, 32 do
		P.ball(backdrop, "WoodedHill", 30, CFrame.new(x, 12, -122), Color3.fromRGB(70, 135, 86), Enum.Material.Grass)
	end
	local tower = P.model(backdrop, "WaterTower")
	P.cylinder(tower, "TowerLeg", Vector3.new(1, 30, 1), CFrame.new(137, 15, -104), Color3.fromRGB(94, 103, 113), Enum.Material.Metal)
	P.cylinder(tower, "Tank", Vector3.new(10, 6, 10), CFrame.new(137, 32, -104), Color3.fromRGB(211, 220, 219), Enum.Material.Metal)
	P.wedge(tower, "TankRoof", Vector3.new(11, 4, 11), CFrame.new(137, 37, -104), Color3.fromRGB(73, 86, 104), Enum.Material.Slate)
	local title = P.part(backdrop, "HillsideTitle", Vector3.new(46, 4, 0.6), CFrame.new(-27, 25, -123), Color3.fromRGB(249, 214, 101), Enum.Material.Neon)
	P.label(title, "RAISE A USELESS CHILD", Color3.fromRGB(45, 49, 67), 420, 46)
end

function Civic.buildRoads(parent: Model)
	local roads = P.model(parent, "RoadNetwork")
	P.part(roads, "WestStreet", Vector3.new(28, 0.28, 180), CFrame.new(-25, 0.45, 0), ROAD, Enum.Material.Asphalt)
	P.part(roads, "ParkStreet", Vector3.new(190, 0.28, 18), CFrame.new(50, 0.46, -38), ROAD, Enum.Material.Asphalt)
	P.part(roads, "ShopStreet", Vector3.new(190, 0.28, 18), CFrame.new(50, 0.47, 47), ROAD, Enum.Material.Asphalt)
	P.part(roads, "EastStreet", Vector3.new(18, 0.28, 120), CFrame.new(92, 0.48, 6), ROAD, Enum.Material.Asphalt)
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
