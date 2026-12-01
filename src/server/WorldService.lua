--!strict
-- Require-safe facade. World geometry and lifecycle helpers have no require-time
-- Instances, timers, or sibling-service imports.
local Ownership = require(script.Parent.World.Ownership)
local Placement = require(script.Parent.World.Placement)
local Fixture = require(script.Parent.World.Fixture)

local World = {}
local registry: any = nil

local function validateRoot(root: Instance): {any}
	local folder = root:FindFirstChild("Plots")
	assert(folder and folder:IsA("Folder"), "WorldService: Neighbourhood.Plots must be a Folder")
	assert(#folder:GetChildren() == 6, "WorldService: expected exactly six plots; existing world left intact")
	assert(root:FindFirstChild("Shop"), "WorldService: Neighbourhood.Shop missing")
	assert(root:FindFirstChild("CompetitionArea"), "WorldService: Neighbourhood.CompetitionArea missing")
	local plots = {}
	for id = 1, 6 do
		local name = string.format("Plot%02d", id)
		local model = folder:FindFirstChild(name)
		assert(model and model:IsA("Model"), "WorldService: " .. name .. " must be a Model")
		assert(model:GetAttribute("PlotId") == id, "WorldService: invalid PlotId on " .. name)
		local playerSpawn = model:FindFirstChild("PlayerSpawn")
		local childSpawn = model:FindFirstChild("ChildSpawn")
		local bounds = model:FindFirstChild("Bounds")
		assert(playerSpawn and playerSpawn:IsA("BasePart"), "WorldService: missing PlayerSpawn on " .. name)
		assert(childSpawn and childSpawn:IsA("BasePart"), "WorldService: missing ChildSpawn on " .. name)
		assert(bounds and bounds:IsA("BasePart"), "WorldService: missing Bounds on " .. name)
		table.insert(plots, {id = id, model = model, playerSpawn = playerSpawn, childSpawn = childSpawn, bounds = bounds})
	end
	return plots
end

function World.init(_deps: any)
	if registry ~= nil then
		return
	end
	local root = workspace:FindFirstChild("Neighbourhood")
	if root == nil then
		root = Fixture.build(workspace)
	end
	-- Validate all markers before touching runtime ownership. B1's existing
	-- layout is adopted, never silently replaced with the fallback fixture.
	local plots = validateRoot(root)
	registry = Ownership.new(plots)
end

function World.claim(session: any): any?
	if registry == nil then
		return nil
	end
	return registry.claim(session)
end

function World.release(session: any)
	if registry ~= nil then
		registry.release(session)
	end
end

function World.placePlayer(session: any, character: Model)
	if registry == nil or type(session) ~= "table" or session.active ~= true then
		return
	end
	-- Do not move a stale character when a newer respawn has already replaced it.
	if session.player == nil or session.player.Character ~= character then
		return
	end
	local plot = registry.get(session)
	if plot ~= nil then
		Placement.place(plot, character)
	end
end

return World
