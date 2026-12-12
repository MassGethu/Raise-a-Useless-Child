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

local Adapter = require(script.Parent.NPC.ActionAdapter)
local NPCService = {}

local MAX_STEPS_PER_FRAME = 5

local state = {
	deps = nil,
	config = nil,
	children = {}, -- exact session table -> controller
	childrenByUserId = {}, -- userId -> controller; prevents duplicate user runtimes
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
	{ shirt = Color3.fromRGB(249, 137, 60), pants = Color3.fromRGB(49, 61, 92) },
	{ shirt = Color3.fromRGB(245, 134, 177), pants = Color3.fromRGB(69, 46, 88) },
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

-- The session contract is exact. `player` stays optional for the legacy Studio
-- harness, but when it exposes UserId it must agree with the server session.
local function isSessionShape(session)
	if type(session) ~= "table" then
		return false
	end
	if type(session.userId) ~= "number" or not Config.isFiniteNumber(session.userId) then
		return false
	end
	if session.userId ~= math.floor(session.userId) then
		return false
	end
	if type(session.id) ~= "string" or session.id == "" then
		return false
	end

	if session.player ~= nil then
		local ok, playerUserId = pcall(function()
			return session.player.UserId
		end)
		if ok and playerUserId ~= nil and playerUserId ~= session.userId then
			return false
		end
	end

	return true
end

local function isActiveSession(session)
	return isSessionShape(session) and session.active == true
end

local function controllerMatchesSession(controller, session)
	return controller ~= nil
		and controller.session == session
		and controller.sessionId == session.id
		and controller.userId == session.userId
		and not controller.removed
end

local function getController(session, requireActive)
	if not isSessionShape(session) then
		return nil
	end
	if requireActive and session.active ~= true then
		return nil
	end

	local controller = state.children[session]
	if controllerMatchesSession(controller, session) then
		return controller
	end

	-- The user index is a defensive second path. It also makes a stale session
	-- unable to address a replacement runtime for the same user.
	controller = state.childrenByUserId[session.userId]
	if controllerMatchesSession(controller, session) then
		return controller
	end

	return nil
end

local function getFolder()
	if state.folder and state.folder.Parent then
		return state.folder, false
	end

	local neighbourhood = Workspace:FindFirstChild("Neighbourhood")
	local parent = neighbourhood or Workspace
	local folder = parent:FindFirstChild("NPCChildren")
	local created = false
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "NPCChildren"
		folder.Parent = parent
		created = true
	end

	state.folder = folder
	return folder, created
end

local function publish(session)
	local deps = state.deps
	if deps and type(deps.publish) == "function" then
		-- Publish never yields and must never break the simulation loop.
		pcall(deps.publish, session)
	end
end

local function destroyController(controller)
	if controller == nil then
		return
	end

	local model = controller.rig and controller.rig.model
	local ok = pcall(function()
		controller:destroy()
	end)

	-- Controller:destroy normally delegates to Rig.destroy. The direct fallback
	-- prevents an exception in a custom action/controller hook from orphaning a
	-- model in Workspace.
	if (not ok or (model and model.Parent ~= nil)) and model then
		pcall(function()
			model:Destroy()
		end)
	end
end

local function detachController(controller)
	if controller == nil then
		return
	end

	local session = controller.session
	if state.children[session] == controller then
		state.children[session] = nil
	end
	if state.childrenByUserId[controller.userId] == controller then
		state.childrenByUserId[controller.userId] = nil
	end
	if controller._npcAttached then
		controller._npcAttached = false
		state.count = math.max(state.count - 1, 0)
	end
end

local function removeController(controller)
	if controller == nil then
		return false
	end
	detachController(controller)
	destroyController(controller)
	return true
end

local function resetRuntime()
	if state.connection then
		pcall(function()
			state.connection:Disconnect()
		end)
		state.connection = nil
	end

	local controllers = {}
	for _, controller in state.children do
		controllers[#controllers + 1] = controller
	end
	for _, controller in controllers do
		removeController(controller)
	end

	state.children = {}
	state.childrenByUserId = {}
	state.count = 0
	state.accumulator = 0
	state.folder = nil
	state.started = false
end

local function stepControllers(dt)
	local stale = {}
	for session, controller in state.children do
		if not controllerMatchesSession(controller, session) or session.active ~= true then
			stale[#stale + 1] = controller
		elseif not controller.removed then
			controller:update(dt)
		end
	end
	for _, controller in stale do
		removeController(controller)
	end
end

--------------------------------------------------------------------------
-- Init
--------------------------------------------------------------------------

function NPCService.init(deps)
	deps = deps or {}

	-- A different dependency graph is a new runtime. Tear down the old loop and
	-- children first so callbacks cannot publish through stale dependencies.
	if state.started and state.deps ~= deps then
		resetRuntime()
	end

	state.deps = deps
	state.actionPack = Adapter.loadPack(script.Parent.NPC, deps.actionPack)
	state.config = Config.resolve(deps.config and deps.config.npc)

	if not state.started then
		state.started = true
		local ok, connection = pcall(function()
			return RunService.Heartbeat:Connect(function(dt)
				NPCService._step(dt)
			end)
		end)
		if not ok then
			state.started = false
			state.connection = nil
			error(connection, 0)
		end
		state.connection = connection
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
		if controllerMatchesSession(controller, controller.session) and controller.session.active == true then
			publish(controller.session)
		end
	end,
	onGrowth = function(controller, statKey, delta)
		if not controllerMatchesSession(controller, controller.session) or controller.session.active ~= true then
			return
		end

		local deps = state.deps
		local economy = deps and deps.economy
		if not economy or type(economy.increaseBaseStat) ~= "function" then
			return
		end

		local ok, newValue = pcall(economy.increaseBaseStat, controller.session, statKey, delta)
		if ok and type(newValue) == "number" and controllerMatchesSession(controller, controller.session) then
			return newValue
		end
	end,
}

function NPCService.spawn(session, plot, baseStats)
	local cfg = NPCService.getConfig()

	if not isActiveSession(session) then
		warn("[NPC] spawn rejected: invalid or inactive session")
		return false
	end

	if type(plot) ~= "table" or type(plot.id)~="number" or plot.id%1~=0 or plot.id<1 or plot.id>#PLOT_PALETTES then
		warn("[NPC] spawn rejected: no plot")
		return false
	end

	local childSpawn = plot.childSpawn
	if typeof(childSpawn) ~= "Instance" or not childSpawn:IsA("BasePart") then
		warn(("[NPC] spawn rejected: plot %s has no ChildSpawn BasePart"):format(tostring(plot.id)))
		return false
	end

	-- World plots must carry all required model/marker fields. Do not silently
	-- Bounds is required so a child never silently spawns unbounded.
	-- Validate optional plot fields when supplied so wrong-type fields are
	-- rejected while minimal plot stubs can still use Controller's radius bound.
	if plot.bounds ~= nil and (typeof(plot.bounds) ~= "Instance" or not plot.bounds:IsA("BasePart")) then
		warn(("[NPC] spawn rejected: plot %s has invalid bounds"):format(tostring(plot.id)))
		return false
	end
	if plot.model ~= nil and (typeof(plot.model) ~= "Instance" or not plot.model:IsA("Model")) then
		warn("[NPC] spawn rejected: plot.model is not a Model")
		return false
	end
	if plot.playerSpawn ~= nil and (typeof(plot.playerSpawn) ~= "Instance" or not plot.playerSpawn:IsA("BasePart")) then
		warn(("[NPC] spawn rejected: plot %s has invalid playerSpawn"):format(tostring(plot.id)))
		return false
	end

	local existing = state.childrenByUserId[session.userId]
	if existing and not controllerMatchesSession(existing, session) then
		if existing.session and existing.session.active == true then
			warn("[NPC] spawn rejected: user already has an active child session")
			return false
		end
		-- An inactive predecessor can be replaced, but only after the new child
		-- has been built successfully. This keeps replacement atomic.
	elseif existing and existing.removed then
		existing = nil
	end

	local replacing = existing ~= nil
	local availableCount = state.count - (replacing and 1 or 0)
	if availableCount >= cfg.maxChildren then
		warn("[NPC] spawn rejected: child ceiling reached")
		return false
	end

	local rig = nil
	local controller = nil
	local folder = nil
	local createdFolder = false
	local deps = state.deps or {}
	local ok, failure = xpcall(function()
		local bounds = plot.bounds

		local position = childSpawn.CFrame * CFrame.new(0, cfg.groundOffset, 0)
		rig = Rig.build(position, paletteFor(plot.id))
		if type(rig) ~= "table" or typeof(rig.model) ~= "Instance" then
			error("Rig.build returned an invalid rig", 0)
		end

		rig.model:SetAttribute("OwnerUserId", session.userId)
		rig.model:SetAttribute("PlotId", plot.id)

		controller = Controller.new({
			session = session,
			plot = plot,
			cfg = cfg,
			rig = rig,
			bounds = bounds,
			baseStats = baseStats or Config.BASE_STATS,
			activeItemId = nil,
			seed = (tonumber(session.userId) or 1) * 7919
				+ (tonumber(plot.id) or 1) * 104729
				+ math.floor(os.clock() * 1000),
			callbacks = callbacks,
			actionPack = state.actionPack,
			actionModules = deps.actionModules,
		})
		if type(controller) ~= "table" then
			error("Controller.new returned an invalid controller", 0)
		end

		controller.sessionId = session.id
		controller.userId = session.userId

		folder, createdFolder = getFolder()
		rig.model.Parent = folder
	end, function(message)
		return tostring(message)
	end)

	if not ok then
		if controller then
			destroyController(controller)
		elseif rig then
			pcall(function()
				Rig.destroy(rig)
			end)
		end
		if createdFolder and folder and folder.Parent and #folder:GetChildren() == 0 then
			pcall(function()
				folder:Destroy()
			end)
			state.folder = nil
		end
		warn(("[NPC] spawn failed and rolled back: %s"):format(failure))
		return false
	end

	-- Commit only after the complete rig and controller exist and are parented.
	-- The old controller remains usable until this point.
	if replacing then
		detachController(existing)
	end
	controller._npcAttached = true
	state.children[session] = controller
	state.childrenByUserId[session.userId] = controller
	state.count = state.count + 1

	if replacing then
		destroyController(existing)
	end

	publish(session)
	return true
end

function NPCService.remove(session)
	-- Removal is allowed after Lifecycle marks a session inactive, but the
	-- session and user identity must still be exact.
	local controller = getController(session, false)
	if not controller then
		return false
	end
	return removeController(controller)
end

function NPCService.getChild(session)
	local controller = getController(session, true)
	if not controller or not controller.rig then
		return nil
	end
	return controller.rig.model
end

function NPCService.getState(session)
	local controller = getController(session, true)
	if not controller then
		return nil
	end

	local remaining = controller.disruptedUntil - controller.clock
	local disruptedUntil = nil
	if controller.disruption and remaining > 0 then
		disruptedUntil = controller.publicDeadline
	end

	return {
		activityId = controller.activityId,
		stats = controller:getStats(),
		disruptedUntil = disruptedUntil,
		-- Documented extras for UI: readable label and a countdown.
		activityLabel = controller.disruption and controller.disruption.label
			or (controller.benefit and controller.benefit.label) or (controller.activity and controller.activity.label or nil),
		benefitTier = controller.benefitTier,
		disruptionId = controller.disruptionId,
		disruptedRemaining = disruptedUntil and remaining or nil,
	}
end

--------------------------------------------------------------------------
-- Mutations
--------------------------------------------------------------------------

function NPCService.equip(session, itemId)
	local controller = getController(session, true)
	if not controller then
		return false
	end
	return controller:equip(itemId)
end

function NPCService.applyDisruption(session, effectId, duration)
	local controller = getController(session, true)
	if not controller then
		return false
	end
	return controller:applyDisruption(effectId, duration)
end

function NPCService.clearDisruption(session)
	local controller = getController(session, true)
	if not controller then
		return false
	end
	return controller:clearDisruption()
end

function NPCService.applyBenefit(session, benefitId, statKey, newBaseValue)
	local controller = getController(session, true)
	if not controller then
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
	if type(dt) ~= "number" or dt <= 0 then
		return
	end

	state.accumulator = state.accumulator + math.min(dt, 0.5)
	local step = 1 / cfg.tickRate
	local steps = 0

	while state.accumulator >= step and steps < MAX_STEPS_PER_FRAME do
		stepControllers(step)
		state.accumulator = state.accumulator - step
		steps = steps + 1
	end

	if steps >= MAX_STEPS_PER_FRAME then
		state.accumulator = 0 -- drop the backlog rather than spiral
	end
end

-- Deterministic stepping for Studio Edit-mode tests and DevTests.
function NPCService.debugTick(seconds, stepSize)
	if not Config.isFiniteNumber(seconds) or seconds <= 0 or seconds > 3600 then
		return
	end
	local cfg = NPCService.getConfig()
	local step = stepSize or (1 / cfg.tickRate)
	if not Config.isFiniteNumber(step) or step < 0.001 then
		return
	end

	local elapsed = 0
	while elapsed < seconds do
		local dt = math.min(step, seconds - elapsed)
		stepControllers(dt)
		elapsed = elapsed + dt
	end
end

function NPCService.debugCount()
	return state.count
end

function NPCService.destroy()
	resetRuntime()
	state.deps = nil
	state.config = nil
	state.actionPack = nil
end

NPCService.Activities = Activities

return NPCService
