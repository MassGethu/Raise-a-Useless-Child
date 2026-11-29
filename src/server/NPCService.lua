--!nonstrict
-- NPCService.lua
-- Facade for the child NPC engine. Implements the frozen NPC contract:
--   spawn(session, plot, baseStats) -> boolean
--   remove(session)
--   getChild(session) -> Model?
--   getState(session) -> {activityId, stats, disruptedUntil}?
--   equip(session, itemId)
--   applyDisruption(session, effectId, duration)
--   clearDisruption(session)
--   applyBenefit(session, benefitId, statKey, newBaseValue)
--
-- Every public call is non-yielding. All children share one Heartbeat loop with
-- a fixed timestep, so the per-frame cost stays flat as plots fill up.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(script.Parent.NPC.Config)
local Controller = require(script.Parent.NPC.Controller)
local Rig = require(script.Parent.NPC.Rig)
local Activities = require(script.Parent.NPC.Activities)

local NPCService = {}

local MAX_STEPS_PER_FRAME = 5

local state = {
	deps = nil,
	config = nil,
	children = {},
	count = 0,
	folder = nil,
	connection = nil,
	accumulator = 0,
	started = false,
}

-- One shirt colour per plot, so a neighbour can tell whose child they are visiting.
local PLOT_PALETTES = {
	{ shirt = Color3.fromRGB(240, 92, 92), pants = Color3.fromRGB(64, 84, 140) },
	{ shirt = Color3.fromRGB(92, 200, 140), pants = Color3.fromRGB(40, 60, 90) },
	{ shirt = Color3.fromRGB(120, 140, 250), pants = Color3.fromRGB(70, 60, 120) },
	{ shirt = Color3.fromRGB(250, 200, 90), pants = Color3.fromRGB(110, 70, 50) },
	{ shirt = Color3.fromRGB(210, 130, 240), pants = Color3.fromRGB(50, 50, 70) },
	{ shirt = Color3.fromRGB(90, 210, 220), pants = Color3.fromRGB(60, 60, 60) },
}

local function paletteFor(plotId)
	local index = ((tonumber(plotId) or 1) - 1) % #PLOT_PALETTES + 1
	local entry = PLOT_PALETTES[index]
	return {
		skin = Color3.fromRGB(242, 196, 160),
		shirt = entry.shirt,
		pants = entry.pants,
	}
end

local function isValidSession(session)
	return type(session) == "table" and session.active ~= false
end

local function getFolder()
	if state.folder and state.folder.Parent then
		return state.folder
	end

	local neighbourhood = Workspace:FindFirstChild("Neighbourhood")
	local parent = neighbourhood or Workspace
	local folder = parent:FindFirstChild("NPCChildren")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "NPCChildren"
		folder.Parent = parent
	end

	state.folder = folder
	return folder
end

local function publish(session)
	local deps = state.deps
	if deps and type(deps.publish) == "function" then
		-- Publish never yields and must never break the simulation loop.
		pcall(deps.publish, session)
	end
end

--------------------------------------------------------------------------
-- Init
--------------------------------------------------------------------------

function NPCService.init(deps)
	deps = deps or {}
	state.deps = deps
	state.config = Config.resolve(deps.config and deps.config.npc)

	if not state.started then
		state.started = true
		state.connection = RunService.Heartbeat:Connect(function(dt)
			NPCService._step(dt)
		end)
	end

	return NPCService
end

function NPCService.getConfig()
	return state.config or Config.resolve(nil)
end

--------------------------------------------------------------------------
-- Lifecycle
--------------------------------------------------------------------------

local callbacks = {
	onActivityChanged = function(controller)
		publish(controller.session)
	end,
	onGrowth = function(controller, statKey, delta)
		local deps = state.deps
		local economy = deps and deps.economy
		if not economy or type(economy.increaseBaseStat) ~= "function" then
			return
		end

		local ok, newValue = pcall(economy.increaseBaseStat, controller.session, statKey, delta)
		if ok and type(newValue) == "number" then
			controller.baseStats[statKey] = newValue
		end
	end,
}

function NPCService.spawn(session, plot, baseStats)
	local cfg = NPCService.getConfig()

	if not isValidSession(session) then
		warn("[NPC] spawn rejected: invalid or inactive session")
		return false
	end

	if type(plot) ~= "table" then
		warn("[NPC] spawn rejected: no plot")
		return false
	end

	local childSpawn = plot.childSpawn
	if typeof(childSpawn) ~= "Instance" or not childSpawn:IsA("BasePart") then
		warn(("[NPC] spawn rejected: plot %s has no ChildSpawn BasePart"):format(tostring(plot.id)))
		return false
	end

	-- Idempotent: a second spawn for the same session replaces the first child.
	if state.children[session] then
		NPCService.remove(session)
	end

	if state.count >= cfg.maxChildren then
		warn("[NPC] spawn rejected: child ceiling reached")
		return false
	end

	local bounds = plot.bounds
	if typeof(bounds) ~= "Instance" or not bounds:IsA("BasePart") then
		bounds = nil
	end

	local position = childSpawn.CFrame * CFrame.new(0, cfg.groundOffset, 0)
	local rig = Rig.build(position, paletteFor(plot.id))

	rig.model:SetAttribute("OwnerUserId", session.userId)
	rig.model:SetAttribute("PlotId", plot.id)

	local controller = Controller.new({
		session = session,
		plot = plot,
		cfg = cfg,
		rig = rig,
		bounds = bounds,
		baseStats = baseStats or Config.BASE_STATS,
		activeItemId = nil,
		seed = (tonumber(session.userId) or 1) * 7919 + (tonumber(plot.id) or 1) * 104729 + math.floor(os.clock() * 1000),
		callbacks = callbacks,
	})

	rig.model.Parent = getFolder()

	state.children[session] = controller
	state.count = state.count + 1

	return true
end

function NPCService.remove(session)
	local controller = state.children[session]
	if not controller then
		return false
	end

	state.children[session] = nil
	state.count = math.max(state.count - 1, 0)
	controller:destroy()
	return true
end

function NPCService.getChild(session)
	local controller = state.children[session]
	if not controller or controller.removed or not controller.rig then
		return nil
	end
	return controller.rig.model
end

function NPCService.getState(session)
	local controller = state.children[session]
	if not controller or controller.removed then
		return nil
	end

	local remaining = controller.disruptedUntil - controller.clock
	local disruptedUntil = nil
	if controller.disruption and remaining > 0 then
		disruptedUntil = Workspace:GetServerTimeNow() + remaining
	end

	return {
		activityId = controller.activityId,
		stats = controller:getStats(),
		disruptedUntil = disruptedUntil,
		-- Documented extras for UI: readable label and a countdown.
		activityLabel = controller.disruption and controller.disruption.label
			or (controller.activity and controller.activity.label or nil),
		disruptionId = controller.disruptionId,
		disruptedRemaining = disruptedUntil and remaining or nil,
	}
end

--------------------------------------------------------------------------
-- Mutations
--------------------------------------------------------------------------

function NPCService.equip(session, itemId)
	local controller = state.children[session]
	if not controller or not isValidSession(session) then
		return false
	end
	return controller:equip(itemId)
end

function NPCService.applyDisruption(session, effectId, duration)
	local controller = state.children[session]
	if not controller or not isValidSession(session) then
		return false
	end
	return controller:applyDisruption(effectId, duration)
end

function NPCService.clearDisruption(session)
	local controller = state.children[session]
	if not controller or not isValidSession(session) then
		return false
	end
	return controller:clearDisruption()
end

function NPCService.applyBenefit(session, benefitId, statKey, newBaseValue)
	local controller = state.children[session]
	if not controller or not isValidSession(session) then
		return false
	end
	return controller:applyBenefit(benefitId, statKey, newBaseValue)
end

--------------------------------------------------------------------------
-- Simulation
--------------------------------------------------------------------------

function NPCService._step(dt)
	local cfg = state.config
	if not cfg or state.count == 0 then
		state.accumulator = 0
		return
	end

	state.accumulator = state.accumulator + math.min(dt, 0.5)
	local step = 1 / cfg.tickRate
	local steps = 0

	while state.accumulator >= step and steps < MAX_STEPS_PER_FRAME do
		for _, controller in state.children do
			if controller.removed then
				-- Defensive: a controller removed mid-iteration must not tick.
				continue
			end
			controller:update(step)
		end
		state.accumulator = state.accumulator - step
		steps = steps + 1
	end

	if steps >= MAX_STEPS_PER_FRAME then
		state.accumulator = 0 -- drop the backlog rather than spiral
	end
end

-- Deterministic stepping for Studio Edit-mode tests and DevTests.
function NPCService.debugTick(seconds, stepSize)
	local cfg = NPCService.getConfig()
	local step = stepSize or (1 / cfg.tickRate)
	local elapsed = 0
	while elapsed < seconds do
		local dt = math.min(step, seconds - elapsed)
		for _, controller in state.children do
			if not controller.removed then
				controller:update(dt)
			end
		end
		elapsed = elapsed + dt
	end
end

function NPCService.debugCount()
	return state.count
end

function NPCService.destroy()
	if state.connection then
		state.connection:Disconnect()
		state.connection = nil
	end

	for session in state.children do
		NPCService.remove(session)
	end

	state.children = {}
	state.count = 0
	state.started = false
	state.folder = nil
end

NPCService.Activities = Activities

return NPCService
