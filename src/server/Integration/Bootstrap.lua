--!nonstrict
-- Bootstrap.lua
-- Production composition root. This module has no require-time side effects.
--
-- Production resolves the four workstream services from ServerScriptService.
-- Tests may inject contract-shaped service tables through `services`; this is
-- deliberately independent of any workstream module being present.

local Bootstrap = {}
Bootstrap.__index = Bootstrap

local REQUIRED_SERVICES = {
	{
		key = "world",
		module = "WorldService",
		source = "B work/world",
		calls = { "init", "claim", "release", "placePlayer" },
	},
	{
		key = "economy",
		module = "EconomyService",
		source = "A work/economy",
		calls = {
			"init", "load", "close", "getPublic", "getProgress", "buyItem", "buyCharge",
			"spendDefence", "consumeCharge", "grant", "increaseBaseStat",
		},
	},
	{
		key = "npc",
		module = "NPCService",
		source = "A work/npc",
		calls = {
			"init", "spawn", "remove", "getChild", "getState", "equip",
			"applyDisruption", "clearDisruption", "applyBenefit",
		},
	},
	{
		key = "multiplayer",
		module = "MultiplayerService",
		source = "B work/multiplayer",
		calls = {
			"init", "start", "attempt", "activateDefence", "getProtection",
			"getCompetition", "onLeave",
		},
	},
}

local SERVICE_INIT_ORDER = { "world", "economy", "npc", "multiplayer" }

local function defaultWarn(message)
	if type(warn) == "function" then
		warn(message)
	else
		print(message)
	end
end

local function findChild(parent, name)
	if parent == nil or type(parent.FindFirstChild) ~= "function" then
		return nil
	end
	return parent:FindFirstChild(name)
end

local function loadModule(moduleObject, loader)
	if moduleObject == nil then
		return false, "module is missing"
	end
	local ok, value = pcall(loader, moduleObject)
	if not ok then
		return false, tostring(value)
	end
	return true, value
end

local function resolveNamed(options, directValue, modules, key, parent, loader)
	if directValue ~= nil then
		return true, directValue
	end
	if type(modules) == "table" and modules[key] ~= nil then
		local value = modules[key]
		-- Test module maps can contain already-required tables or ModuleScripts.
		if type(value) == "table" then
			return true, value
		end
		return loadModule(value, loader)
	end
	local moduleObject = findChild(parent, key)
	if moduleObject == nil then
		return false, "missing " .. key .. " module"
	end
	return loadModule(moduleObject, loader)
end

local function missingCalls(service, calls)
	local absent = {}
	if type(service) ~= "table" then
		return { "<module did not return a table>" }
	end
	for _, call in ipairs(calls) do
		if type(service[call]) ~= "function" then
			table.insert(absent, call)
		end
	end
	return absent
end

local function validateModuleApi(label, module, calls)
	local absent = missingCalls(module, calls)
	if #absent == 0 then
		return nil
	end
	return string.format("%s lacks %s", label, table.concat(absent, ", "))
end

-- Validate the complete injected service API before any service is initialized.
-- Returning the problems instead of throwing makes this useful to scratch
-- harnesses and keeps production errors explicit at the composition boundary.
function Bootstrap.validateServices(services)
	local problems = {}
	if type(services) ~= "table" then
		return false, { "services must be a table" }
	end

	for _, spec in ipairs(REQUIRED_SERVICES) do
		local service = services[spec.key]
		local absent = missingCalls(service, spec.calls)
		if #absent > 0 then
			table.insert(problems, string.format(
				"%s (from %s) lacks %s",
				spec.module,
				spec.source,
				table.concat(absent, ", ")
			))
		end
	end

	return #problems == 0, problems
end

Bootstrap.validateServiceApi = Bootstrap.validateServices

local function formatProblems(prefix, problems)
	return prefix .. ": " .. table.concat(problems, "; ")
end

function Bootstrap.new(options)
	options = options or {}
	assert(type(options) == "table", "Bootstrap.new requires an options table")

	local self = setmetatable({}, Bootstrap)
	self._options = options
	self._state = "new"
	self._warn = options.warn or defaultWarn
	self._services = nil
	self._transport = nil
	self._lifecycle = nil
	self._boundToClose = false
	self._shutdownErrors = {}
	return self
end

function Bootstrap:_resolveModules()
	local options = self._options
	local loader = options.requireModule or require
	local modules = options.modules
	local serverParent = options.moduleParent
	local integrationParent = options.integrationParent or findChild(serverParent, "Integration")

	local configOk, configOrError = resolveNamed(
		options,
		options.config,
		modules,
		"Config",
		integrationParent,
		loader
	)
	if not configOk then
		error("[Bootstrap] " .. tostring(configOrError), 0)
	end

	local transportOk, transportOrError = resolveNamed(
		options,
		options.transportModule,
		modules,
		"Transport",
		integrationParent,
		loader
	)
	if not transportOk then
		error("[Bootstrap] " .. tostring(transportOrError), 0)
	end

	local lifecycleOk, lifecycleOrError = resolveNamed(
		options,
		options.lifecycleModule,
		modules,
		"Lifecycle",
		integrationParent,
		loader
	)
	if not lifecycleOk then
		error("[Bootstrap] " .. tostring(lifecycleOrError), 0)
	end
	local integrationProblems = {}
	if type(configOrError) ~= "table" then
		table.insert(integrationProblems, "Config must return a table")
	end
	local transportProblem = validateModuleApi("Transport", transportOrError, { "new" })
	if transportProblem ~= nil then
		table.insert(integrationProblems, transportProblem)
	end
	local lifecycleProblem = validateModuleApi(
		"Lifecycle",
		lifecycleOrError,
		{ "init", "start", "stop", "shutdown", "getSession", "getReadySessions", "getSessionByUserId" }
	)
	if lifecycleProblem ~= nil then
		table.insert(integrationProblems, lifecycleProblem)
	end
	if #integrationProblems > 0 then
		error(formatProblems("[Bootstrap] integration modules are incomplete", integrationProblems), 0)
	end

	local services = {}
	local serviceOptions = if type(options.services) == "table" then options.services else {}
	local serviceModules = if type(options.serviceModules) == "table" then options.serviceModules else {}
	local serviceParent = options.serviceParent or serverParent

	for _, spec in ipairs(REQUIRED_SERVICES) do
		local direct = serviceOptions[spec.key]
			or serviceModules[spec.key]
			or (if type(modules) == "table" then modules[spec.key] or modules[spec.module] else nil)
		local ok, valueOrError
		if direct ~= nil then
			if type(direct) == "table" then
				ok, valueOrError = true, direct
			else
				ok, valueOrError = loadModule(direct, loader)
			end
		else
			local moduleObject = findChild(serviceParent, spec.module)
			if moduleObject == nil then
				ok, valueOrError = false, string.format(
					"%s (from %s) is missing",
					spec.module,
					spec.source
				)
			else
				ok, valueOrError = loadModule(moduleObject, loader)
			end
		end

		if not ok then
			table.insert(services, {
				key = spec.key,
				problem = string.format(
					"%s (from %s) failed to load: %s",
					spec.module,
					spec.source,
					tostring(valueOrError)
				),
			})
		else
			services[spec.key] = valueOrError
		end
	end

	local loadProblems = {}
	for _, entry in ipairs(services) do
		if type(entry) == "table" and entry.key ~= nil then
			table.insert(loadProblems, entry.problem)
		end
	end
	if #loadProblems > 0 then
		error(formatProblems("[Bootstrap] service modules could not be loaded", loadProblems), 0)
	end

	local valid, apiProblems = Bootstrap.validateServices(services)
	if not valid then
		error(formatProblems("[Bootstrap] production composition incomplete", apiProblems), 0)
	end

	return configOrError, transportOrError, lifecycleOrError, services
end

function Bootstrap:_bindShutdown()
	if self._boundToClose then
		return
	end

	local options = self._options
	local bindToClose = options.bindToClose
	if type(bindToClose) ~= "function" and options.game ~= nil then
		bindToClose = function(callback)
			options.game:BindToClose(callback)
		end
	end
	if type(bindToClose) == "function" then
		bindToClose(function()
			self:shutdown()
		end)
		self._boundToClose = true
	end
end

function Bootstrap:_safeStop(service, label)
	if type(service) ~= "table" or type(service.stop) ~= "function" then
		return
	end
	local ok, err = pcall(service.stop)
	if not ok then
		table.insert(self._shutdownErrors, label .. ": " .. tostring(err))
	end
end

function Bootstrap:_abortStartup()
	if self._transport ~= nil then
		pcall(self._transport.stop, self._transport)
	end
	if self._lifecycle ~= nil and type(self._lifecycle.stop) == "function" then
		pcall(self._lifecycle.stop)
	end
	for i = #SERVICE_INIT_ORDER, 1, -1 do
		local key = SERVICE_INIT_ORDER[i]
		self:_safeStop(self._services and self._services[key], key .. ".stop")
	end
	-- Lifecycle.start may already have admitted players before a late failure
	-- (for example a throwing or yielding BindToClose). Perform bounded cleanup
	-- so plots, NPCs and loaded profiles cannot leak.
	if self._lifecycle ~= nil and type(self._lifecycle.shutdown) == "function" then
		pcall(self._lifecycle.shutdown)
	end
end

function Bootstrap:boot()
	if self._state == "booted" or self._state == "starting" then
		return self
	end
	if self._state == "stopping" or self._state == "stopped" then
		error("[Bootstrap] cannot boot after shutdown", 0)
	end
	if self._state == "failed" then
		error("[Bootstrap] cannot retry a failed boot", 0)
	end

	self._state = "starting"
	local function initialize()
		local config, Transport, Lifecycle, services = self:_resolveModules()
		self._services = services
		self._lifecycle = Lifecycle

		local options = self._options
		local players = assert(options.players, "[Bootstrap] players service is required")
		local remotesParent = assert(options.remotesParent, "[Bootstrap] remotesParent is required")

		local runService = options.runService
		local isStudio = options.isStudio
		if type(isStudio) ~= "function" then
			isStudio = function()
				return runService ~= nil and runService:IsStudio()
			end
		end
		if type(config.forEnvironment) == "function" then
			config = config.forEnvironment(isStudio())
		end

		local transport = Transport.new({
			services = services,
			getSession = Lifecycle.getSession,
			getReadySessions = Lifecycle.getReadySessions,
			getSessionByUserId = Lifecycle.getSessionByUserId,
			remotesParent = remotesParent,
			remotes = options.remotes,
			config = config,
			players = players,
			warn = self._warn,
			newInstance = options.newInstance,
			clock = options.clock,
		})
		self._transport = transport

		local function publish(session)
			transport:publish(session)
		end
		local function notify(session, notice)
			transport:notify(session, notice)
		end

		local lifecycleConfig = if type(config.lifecycle) == "table" then config.lifecycle else {}

		local deps = {
			players = players,
			config = config,
			world = services.world,
			economy = services.economy,
			npc = services.npc,
			multiplayer = services.multiplayer,
			publish = publish,
			notify = notify,
			getReadySessions = Lifecycle.getReadySessions,
			getSession = Lifecycle.getSession,
			getSessionByUserId = Lifecycle.getSessionByUserId,
			shutdownTimeout = lifecycleConfig.shutdownTimeoutSeconds,
			isStudio = isStudio,
			spawn = options.spawn,
			wait = options.wait,
			clock = options.clock,
			onSessionEnded = function(session)
				transport:onLeave(session.player)
			end,
		}
		self._deps = deps

		Lifecycle.init(deps)
		transport:start()

		-- Initializers are intentionally ordered: World/Economy establish state,
		-- NPC consumes that state, and Multiplayer starts its bounded timers last.
		for _, key in ipairs(SERVICE_INIT_ORDER) do
			local service = services[key]
			local initialized, reason = service.init(deps)
			if initialized == false then error(key .. ".init refused: " .. tostring(reason), 0) end
		end
		local started, reason = services.multiplayer.start()
		if started == false then error("multiplayer.start refused: " .. tostring(reason), 0) end
		Lifecycle.start()
		self:_bindShutdown()
	end

	-- Roblox require/init may yield. Stop waiting at the deadline and never
	-- resume composition after a timeout. No remote or player listeners remain.
	local scheduler = self._options.scheduler or task
	local ok, err
	if scheduler then
		local clock = self._options.clock or os.clock
		local deadline = clock() + math.clamp(self._options.startupTimeout or 15, 0.05, 30)
		local finished = false
		local worker = scheduler.spawn(function()
			ok, err = pcall(initialize)
			finished = true
		end)
		while not finished and clock() < deadline do scheduler.wait(0.05) end
		if not finished then
			pcall(scheduler.cancel, worker)
			ok, err = false, "startup exceeded its deadline"
		end
	else
		-- Standalone Luau has no scheduler; a yielding component is invalid here.
		local worker = coroutine.create(initialize)
		ok, err = coroutine.resume(worker)
		if ok and coroutine.status(worker) ~= "dead" then
			coroutine.close(worker)
			ok, err = false, "unscheduled startup yielded"
		end
	end
	if not ok then
		self:_abortStartup()
		self._state = "failed"
		error("[Bootstrap] boot failed: " .. tostring(err), 0)
	end

	self._state = "booted"
	return self
end

function Bootstrap:shutdown()
	if self._state == "new" or self._state == "stopped" then
		return self
	end
	if self._state == "stopping" then
		return self
	end

	self._state = "stopping"
	self._shutdownErrors = {}

	-- Stop ingress and timers before bounded profile cleanup. Lifecycle marks
	-- sessions inactive before it cancels effects and closes profiles.
	if self._transport ~= nil then
		local ok, err = pcall(self._transport.stop, self._transport)
		if not ok then
			table.insert(self._shutdownErrors, "transport.stop: " .. tostring(err))
		end
	end
	for i = #SERVICE_INIT_ORDER, 1, -1 do
		local key = SERVICE_INIT_ORDER[i]
		self:_safeStop(self._services and self._services[key], key .. ".stop")
	end

	if self._lifecycle ~= nil and type(self._lifecycle.shutdown) == "function" then
		local ok, err = pcall(self._lifecycle.shutdown)
		if not ok then
			table.insert(self._shutdownErrors, "lifecycle.shutdown: " .. tostring(err))
		end
	end
	if self._lifecycle ~= nil and type(self._lifecycle.stop) == "function" then
		local ok, err = pcall(self._lifecycle.stop)
		if not ok then
			table.insert(self._shutdownErrors, "lifecycle.stop: " .. tostring(err))
		end
	end

	if #self._shutdownErrors > 0 then
		self._warn("[Bootstrap] shutdown completed with errors: " .. table.concat(self._shutdownErrors, "; "))
	end
	self._state = "stopped"
	return self
end

function Bootstrap:getState()
	return self._state
end

function Bootstrap:getServices()
	return self._services
end

function Bootstrap:getTransport()
	return self._transport
end

function Bootstrap.getRequiredServices()
	return REQUIRED_SERVICES
end

-- One composition per server folder, even if a second entry script runs.
local byRoot = setmetatable({}, { __mode = "k" })
function Bootstrap.start(options)
	local root = assert(options.moduleParent or options, "missing composition root")
	local instance = byRoot[root]
	if not instance then
		instance = Bootstrap.new(options)
		byRoot[root] = instance
	end
	return instance:boot()
end

return Bootstrap
