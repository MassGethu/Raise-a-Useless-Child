--!nonstrict
-- Scratch-only World verification suite. NOT production source.
-- Run from the Studio command bar (Edit) in the scratch place:
--   print(require(game.ServerStorage.ScratchHarness.WorldSuite).run())

local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")

local Suite = {}

function Suite.run(options)
	options = options or {}
	local lines = {}
	local passed, failed = 0, 0
	local function check(name, condition, detail)
		if condition then
			passed += 1
			table.insert(lines, "PASS " .. name .. (detail and (" :: " .. tostring(detail)) or ""))
		else
			failed += 1
			table.insert(lines, "FAIL " .. name .. (detail and (" :: " .. tostring(detail)) or ""))
		end
	end

	local existing = Workspace:FindFirstChild("Neighbourhood")
	if existing and options.keepExisting ~= true then
		existing:Destroy()
	end
	local donorsPresent = Workspace:FindFirstChild("TemplateDonors") ~= nil

	local GameServer = game:GetService("ServerScriptService"):WaitForChild("GameServer")
	local WorldService = require(GameServer.WorldService)
	local Props = require(GameServer.World.Props)

	local okInit, initError = pcall(WorldService.init, {})
	check("world.init builds neighbourhood", okInit, initError)
	local hood = Workspace:FindFirstChild("Neighbourhood")
	check("Workspace.Neighbourhood exists", hood ~= nil)
	if not hood then
		return table.concat(lines, "\n")
	end
	local plots = hood:FindFirstChild("Plots")
	check("Plots folder has six plots", plots and #plots:GetChildren() == 6, plots and #plots:GetChildren())

	local signatures = {}
	local styleNames = {}
	for id = 1, 6 do
		local plot = plots:FindFirstChild(string.format("Plot%02d", id))
		local ok = plot and plot:GetAttribute("PlotId") == id
		local bounds = plot and plot:FindFirstChild("Bounds")
		local ps = plot and plot:FindFirstChild("PlayerSpawn")
		local cs = plot and plot:FindFirstChild("ChildSpawn")
		check(string.format("Plot%02d markers", id), ok and bounds and ps and cs and bounds.Transparency == 1 and bounds.CanCollide == false)
		local house = plot and plot:FindFirstChild("House")
		if house then
			local count = 0
			for _, d in house:GetDescendants() do
				if d:IsA("BasePart") then
					count += 1
				end
			end
			local body = house:FindFirstChild("HouseBody")
			styleNames[tostring(house:GetAttribute("HouseStyle"))] = true
			signatures[string.format("%s|%d|%s", tostring(house:GetAttribute("HouseStyle")), count, body and tostring(body.Size) or "?")] = true
		end
		-- ChildSpawn must sit inside Bounds so the NPC starts in its own yard.
		if bounds and cs then
			local rel = bounds.CFrame:PointToObjectSpace(cs.Position)
			local half = bounds.Size / 2
			check(string.format("Plot%02d ChildSpawn inside Bounds", id), math.abs(rel.X) <= half.X and math.abs(rel.Z) <= half.Z)
		end
	end
	local distinct = 0
	for _ in signatures do
		distinct += 1
	end
	check("six distinct house styles", distinct == 6, distinct)
	local named = 0
	for _ in styleNames do
		named += 1
	end
	check("six unique HouseStyle attributes", named == 6, named)

	local shop = hood:FindFirstChild("Shop")
	local area = hood:FindFirstChild("CompetitionArea")
	local shopPrompt = shop and shop:FindFirstChild("ShopPrompt", true)
	local compPrompt = area and area:FindFirstChild("CompetitionPrompt", true)
	check("ShopPrompt with UiPanel=Shop", shopPrompt and shopPrompt:IsA("ProximityPrompt") and shopPrompt:GetAttribute("UiPanel") == "Shop")
	check("CompetitionPrompt with UiPanel=Competition", compPrompt and compPrompt:IsA("ProximityPrompt") and compPrompt:GetAttribute("UiPanel") == "Competition")
	check("prompt keys E / ButtonX", shopPrompt and shopPrompt.KeyboardKeyCode == Enum.KeyCode.E and shopPrompt.GamepadKeyCode == Enum.KeyCode.ButtonX)
	local book = shop and shop:FindFirstChild("Props") and shop.Props:FindFirstChild("Book")
	local blender = shop and shop:FindFirstChild("Props") and shop.Props:FindFirstChild("Blender")
	check("Shop.Props.Book placed", book ~= nil and book.PrimaryPart ~= nil)
	check("Shop.Props.Blender placed", blender ~= nil and blender.PrimaryPart ~= nil)
	local bookMesh = book and book:FindFirstChildWhichIsA("SpecialMesh", true)
	check("Book keeps donor mesh 1136139", bookMesh and bookMesh.MeshId == "rbxassetid://1136139", bookMesh and bookMesh.MeshId)
	local fallback = Props.create("Book", { primitive = true })
	check("Book primitive fallback has no mesh", fallback:FindFirstChildWhichIsA("SpecialMesh", true) == nil)
	fallback:Destroy()
	for _, name in Props.NAMES do
		local ok, model = pcall(Props.create, name)
		check("Props.create " .. name, ok and model and model.PrimaryPart ~= nil, not ok and model or nil)
		if ok and model then
			model:Destroy()
		end
	end
	local facade = area and area:FindFirstChild("SchoolFacade")
	check("SchoolFacade source matches donor presence", facade and facade:GetAttribute("Source") == (donorsPresent and "SchoolFrontage_Donor:70444907477046" or "primitive"), facade and facade:GetAttribute("Source"))
	local glass = facade and facade:FindFirstChild("Glass", true)
	if glass then
		check("facade glass non-colliding", glass.CanCollide == false)
	end
	local door = plots.Plot01.House:FindFirstChild("FrontDoor")
	check("doors collide, windows do not", door and door.CanCollide == true and plots.Plot01.House.FrontWindowLeft.CanCollide == false)

	-- Claims and releases with fake contract-shaped sessions.
	local sessions = {}
	for i = 1, 7 do
		local player = { UserId = 9000 + i, DisplayName = "Harness" .. i, Parent = Players }
		sessions[i] = { player = player, userId = player.UserId, id = "world-" .. i, active = true, ready = false }
	end
	local claimed = {}
	for i = 1, 6 do
		local plot = WorldService.claim(sessions[i])
		claimed[i] = plot
		check("claim " .. i, plot ~= nil and plot.model:GetAttribute("OwnerUserId") == sessions[i].userId, plot and plot.id)
	end
	local ids = {}
	for i = 1, 6 do
		if claimed[i] then
			ids[claimed[i].id] = true
		end
	end
	local unique = 0
	for _ in ids do
		unique += 1
	end
	check("six unique plots", unique == 6, unique)
	check("seventh claim refused", WorldService.claim(sessions[7]) == nil)
	check("repeat claim returns same plot", WorldService.claim(sessions[2]) == claimed[2])
	check("plot sign shows owner", claimed[1] and claimed[1].model.PlotSign.WorldLabel.Label.Text:find("Harness1") ~= nil)

	local impostor = { player = sessions[3].player, userId = sessions[3].userId, id = "stale", active = true }
	WorldService.release(impostor)
	check("release ignores stale session with same UserId", claimed[3].model:GetAttribute("OwnerUserId") == sessions[3].userId)
	WorldService.release(sessions[3])
	check("release clears OwnerUserId", claimed[3].model:GetAttribute("OwnerUserId") == nil)
	check("released sign shows AVAILABLE", claimed[3].model.PlotSign.WorldLabel.Label.Text:find("AVAILABLE") ~= nil)
	local reclaimed = WorldService.claim(sessions[7])
	check("reclaim reuses freed plot", reclaimed ~= nil and reclaimed.id == claimed[3].id, reclaimed and reclaimed.id)

	-- Respawn placement uses the owned plot's PlayerSpawn.
	local character = Instance.new("Model")
	character.Name = "HarnessCharacter"
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.Parent = character
	character.PrimaryPart = root
	character.Parent = Workspace
	local placed = WorldService.placePlayer(sessions[1], character)
	check("placePlayer moves character to PlayerSpawn", placed and (root.Position - claimed[1].playerSpawn.Position).Magnitude < 0.01)
	check("placePlayer refuses non-owner", WorldService.placePlayer(sessions[3], character) == false)
	character:Destroy()

	-- R15-sized pathing from every PlayerSpawn to the Shop counter and the
	-- competition entry board, plus to each neighbour's child yard.
	local goals = {
		Shop = Vector3.new(-18, 1.5, -7),
		Competition = Vector3.new(17, 1.5, -6),
	}
	if options.skipPathing ~= true then
		for id = 1, 6 do
			local spawnPart = plots[string.format("Plot%02d", id)].PlayerSpawn
			for goalName, goal in goals do
				local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
				local ok = pcall(function()
					path:ComputeAsync(spawnPart.Position, goal)
				end)
				local length = 0
				if ok and path.Status == Enum.PathStatus.Success then
					local points = path:GetWaypoints()
					for i = 2, #points do
						length += (points[i].Position - points[i - 1].Position).Magnitude
					end
				end
				check(string.format("R15 path Plot%02d -> %s", id, goalName), ok and path.Status == Enum.PathStatus.Success, string.format("%s %.0f studs", tostring(path.Status), length))
			end
			local nextId = id % 6 + 1
			local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
			local ok = pcall(function()
				path:ComputeAsync(spawnPart.Position, plots[string.format("Plot%02d", nextId)].ChildSpawn.Position)
			end)
			check(string.format("R15 path Plot%02d -> Plot%02d child yard", id, nextId), ok and path.Status == Enum.PathStatus.Success, tostring(path.Status))
		end
	end

	for i = 1, 7 do
		WorldService.release(sessions[i])
	end
	local free = 0
	for id = 1, 6 do
		if plots[string.format("Plot%02d", id)]:GetAttribute("OwnerUserId") == nil then
			free += 1
		end
	end
	check("all plots free after cleanup", free == 6, free)

	if options.keepBuilt ~= true then
		hood:Destroy()
	end
	table.insert(lines, 1, string.format("WorldSuite: %d passed, %d failed (donors %s)", passed, failed, donorsPresent and "present" or "absent"))
	return table.concat(lines, "\n")
end

return Suite
