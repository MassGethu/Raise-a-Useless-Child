--!strict
--[[
	Transport.lua

	Server-authoritative remote boundary for Raise a Useless Child.

	Owns the four RemoteEvents under ReplicatedStorage.GameRemotes:
		ActionRequest, ActionResult, StateUpdate, Notice

	Responsibilities:
		* Validate client request shape and reject client-supplied prices,
		  positions, stats, and outcome values.
		* Apply a per-session token-bucket request rate limit.
		* Deduplicate routed requests per session (including across service
		  failures) while leaving retryable pre-route failures retryable.
		* Resolve sabotage targets only from active, ready sessions through an
		  injected lookup.
		* Route accepted mutations to injected services.
		* Build owner-only snapshots with monotonically increasing revisions.
		* Send targeted notices.
		* Allow Sync before readiness with a safe zeroed snapshot.
		* Clear all per-session tracking when a player leaves.

	The module has no require-time side effects. Roblox globals are used only by
	the default instance factory; tests and alternate hosts may inject one.

	Public interface:
		Transport.new(deps) -> transport
		transport:start() -> transport
		transport:stop()
		transport:handleRequest(player, payload)
		transport:publish(session)
		transport:notify(session, notice)
		transport:sendSnapshot(session) -> snapshot
		transport:sendNotice(session, notice) -> boolean
		transport:onLeave(player)
		transport:getRemotes() -> table?
]]

local Transport = {}
Transport.__index = Transport

local ACTION_SYNC = "Sync"
local ACTION_EQUIP_ITEM = "EquipItem"
local ACTION_BUY_ITEM = "BuyItem"
local ACTION_BUY_CHARGE = "BuyCharge"
local ACTION_BUY_DEFENCE = "BuyDefence"
local ACTION_SABOTAGE = "Sabotage"
local ACTION_UPGRADE_HOUSE = "UpgradeHouse"

local VALID_ACTIONS: { [string]: boolean } = {
	[ACTION_UPGRADE_HOUSE] = true,
	[ACTION_SYNC] = true,
	[ACTION_BUY_ITEM] = true,
	[ACTION_EQUIP_ITEM] = true,
	[ACTION_BUY_CHARGE] = true,
	[ACTION_BUY_DEFENCE] = true,
	[ACTION_SABOTAGE] = true,
}

local VALID_CODES: { [string]: boolean } = {
	OK = true,
	INVALID_REQUEST = true,
	NOT_READY = true,
	RATE_LIMITED = true,
	DUPLICATE = true,
	UNKNOWN_ITEM = true,
	ALREADY_OWNED = true,
	INSUFFICIENT_FUNDS = true,
	NO_CHARGE = true,
	INVALID_TARGET = true,
	OUT_OF_RANGE = true,
	PROTECTED = true,
	COOLDOWN = true,
	TARGET_LIMIT = true,
	UNAVAILABLE = true,
}

local VALID_NOTICE_KINDS: { [string]: boolean } = {
	Sabotage = true,
	Defence = true,
	Competition = true,
}

local VALID_OUTCOMES: { [string]: boolean } = {
	disruption = true,
	minor_benefit = true,
	major_benefit = true,
	blocked = true,
	announced = true,
	resolved = true,
	prepared = true,
}

local ALLOWED_KEYS: { [string]: { [string]: boolean } } = {
	[ACTION_UPGRADE_HOUSE] = { requestId = true, action = true, plotId = true },
	[ACTION_SYNC] = {
		requestId = true,
		action = true,
	},
	[ACTION_EQUIP_ITEM] = { requestId = true, action = true, itemId = true },
	[ACTION_BUY_ITEM] = {
		requestId = true,
		action = true,
		itemId = true,
	},
	[ACTION_BUY_CHARGE] = {
		requestId = true,
		action = true,
		itemId = true,
	},
	[ACTION_BUY_DEFENCE] = {
		requestId = true,
		action = true,
		itemId = true,
	},
	[ACTION_SABOTAGE] = {
		requestId = true,
		action = true,
		itemId = true,
		targetUserId = true,
	},
}

local DEFAULT_CONFIG = {
	rateLimitCapacity = 20,
	rateLimitRefillPerSecond = 10,
	dedupMaxEntries = 256,
	requestIdMaxLength = 64,
}

local MAX_ITEM_ID_LENGTH = 64
local MAX_NAME_LENGTH = 64
local MAX_SESSION_ID_LENGTH = 128

local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function isNonNegativeNumber(value: any): boolean
	return isFiniteNumber(value) and value >= 0
end

local function isPositiveInteger(value: any): boolean
	return isFiniteNumber(value) and value > 0 and value < 2 ^ 53 and math.floor(value) == value
end

-- Studio's local multi-client test players have negative UserIds (-1, -2, ...).
-- Published players always have positive UserIds, so any non-zero integer is a
-- valid session identity; the session lookup still decides who may act.
local function isUserId(value: any): boolean
	return isFiniteNumber(value) and value ~= 0 and math.abs(value) < 2 ^ 53 and math.floor(value) == value
end

local function isBoundedString(value: any, maxLength: number): boolean
	return type(value) == "string" and #value >= 1 and #value <= maxLength
end

local function readPositiveConfig(value: any, fallback: number): number
	if isFiniteNumber(value) and value > 0 then
		return value
	end
	return fallback
end

local function readNonNegativeConfig(value: any, fallback: number): number
	if isFiniteNumber(value) and value >= 0 then
		return value
	end
	return fallback
end

local function readConfig(config: any): {
	rateLimitCapacity: number,
	rateLimitRefillPerSecond: number,
	dedupMaxEntries: number,
	requestIdMaxLength: number,
}
	local section = nil
	if type(config) == "table" and type(config.transport) == "table" then
		section = config.transport
	end
	if section == nil then
		return {
			rateLimitCapacity = DEFAULT_CONFIG.rateLimitCapacity,
			rateLimitRefillPerSecond = DEFAULT_CONFIG.rateLimitRefillPerSecond,
			dedupMaxEntries = DEFAULT_CONFIG.dedupMaxEntries,
			requestIdMaxLength = DEFAULT_CONFIG.requestIdMaxLength,
		}
	end

	return {
		rateLimitCapacity = math.max(
			1,
			math.floor(readPositiveConfig(section.rateLimitCapacity, DEFAULT_CONFIG.rateLimitCapacity))
		),
		rateLimitRefillPerSecond = readNonNegativeConfig(
			section.rateLimitRefillPerSecond,
			DEFAULT_CONFIG.rateLimitRefillPerSecond
		),
		dedupMaxEntries = math.max(1, math.floor(readPositiveConfig(section.dedupMaxEntries, DEFAULT_CONFIG.dedupMaxEntries))),
		requestIdMaxLength = math.clamp(
			math.floor(readPositiveConfig(section.requestIdMaxLength, DEFAULT_CONFIG.requestIdMaxLength)),
			1,
			DEFAULT_CONFIG.requestIdMaxLength
		),
	}
end

local function validateRequest(payload: any, requestIdMaxLength: number): any
	if type(payload) ~= "table" then
		return nil
	end

	local requestId = payload.requestId
	if not isBoundedString(requestId, requestIdMaxLength) then
		return nil
	end

	local action = payload.action
	if type(action) ~= "string" or not VALID_ACTIONS[action] then
		return nil
	end

	local allowed = ALLOWED_KEYS[action]
	for key in pairs(payload) do
		if type(key) ~= "string" or not allowed[key] then
			return nil
		end
	end

	if action == ACTION_SYNC then
		return {
			requestId = requestId,
			action = action,
		}
	end

	if action == ACTION_UPGRADE_HOUSE then
		if not isPositiveInteger(payload.plotId) or payload.plotId > 8 then return nil end
		return {requestId = requestId, action = action, plotId = payload.plotId}
	end

	local itemId = payload.itemId
	if not isBoundedString(itemId, MAX_ITEM_ID_LENGTH) or not string.match(itemId, "^[a-z][a-z0-9_]*$") then
		return nil
	end

	if action == ACTION_SABOTAGE then
		local targetUserId = payload.targetUserId
		if not isUserId(targetUserId) then
			return nil
		end
		return {
			requestId = requestId,
			action = action,
			itemId = itemId,
			targetUserId = targetUserId,
		}
	end

	return {
		requestId = requestId,
		action = action,
		itemId = itemId,
	}
end

local function normalizeServiceResult(ok: any, code: any): (boolean, string)
	if ok == true then
		return true, "OK"
	end
	if type(code) == "string" and VALID_CODES[code] and code ~= "OK" then
		return false, code
	end
	return false, "UNAVAILABLE"
end

local function copyBooleanMap(source: any): { [string]: boolean }
	local result: { [string]: boolean } = {}
	if type(source) ~= "table" then
		return result
	end
	for key, value in pairs(source) do
		if type(key) == "string" and value == true then
			result[key] = true
		end
	end
	return result
end

local function copyChargeMap(source: any): { [string]: number }
	local result: { [string]: number } = {}
	if type(source) ~= "table" then
		return result
	end
	for key, value in pairs(source) do
		if type(key) == "string" and isNonNegativeNumber(value) then
			result[key] = math.floor(value :: number)
		end
	end
	return result
end

local function defaultNewInstance(className: string): any
	local environment: any = (getfenv :: any)(0)
	local instanceClass = environment.Instance
	if type(instanceClass) ~= "table" or type(instanceClass.new) ~= "function" then
		error("Transport requires deps.newInstance in this environment")
	end
	return (instanceClass.new :: any)(className)
end

local function sanitizeCompetition(source: any): any
	local result: any = {
		phase = "idle",
	}
	if type(source) ~= "table" then
		return result
	end

	local phase = source.phase
	if phase == "idle" or phase == "announced" or phase == "resolved" then
		result.phase = phase
	end
	if isBoundedString(source.eventId, MAX_NAME_LENGTH) then
		result.eventId = source.eventId
	end
	if isBoundedString(source.typeId, MAX_NAME_LENGTH) then
		result.typeId = source.typeId
	end
	if isFiniteNumber(source.endsAt) then
		result.endsAt = source.endsAt
	end
	if isUserId(source.winnerUserId) then
		result.winnerUserId = source.winnerUserId
	end
	return result
end

local function sanitizeProtection(source: any): any
	if type(source) ~= "table" then
		return nil
	end
	if not isBoundedString(source.kind, MAX_NAME_LENGTH) or not isFiniteNumber(source.endsAt) then
		return nil
	end
	return {
		kind = source.kind,
		endsAt = source.endsAt,
	}
end

local function sanitizeNotice(notice: any): any
	if type(notice) ~= "table" then
		return nil
	end

	local kind = notice.kind
	if type(kind) ~= "string" or not VALID_NOTICE_KINDS[kind] then
		return nil
	end

	local result: any = {
		kind = kind,
	}

	if isBoundedString(notice.statKey, MAX_NAME_LENGTH) then
		result.statKey = notice.statKey
	end
	for _, key in ipairs({"newBaseValue", "cashReward", "menaceReward", "disruptionSeconds", "scoreBonus", "winningScore"}) do
		if isNonNegativeNumber(notice[key]) then result[key] = notice[key] end
	end
	if isUserId(notice.attackerUserId) then
		result.attackerUserId = notice.attackerUserId
	end
	if isUserId(notice.targetUserId) then
		result.targetUserId = notice.targetUserId
	end
	if isBoundedString(notice.actorName, MAX_NAME_LENGTH) then
		result.actorName = notice.actorName
	end
	if isBoundedString(notice.itemId, MAX_ITEM_ID_LENGTH) then
		result.itemId = notice.itemId
	end
	if type(notice.outcome) == "string" and VALID_OUTCOMES[notice.outcome] then
		result.outcome = notice.outcome
	end
	if isBoundedString(notice.eventId, MAX_NAME_LENGTH) then
		result.eventId = notice.eventId
	end
	if isUserId(notice.winnerUserId) then
		result.winnerUserId = notice.winnerUserId
	end
	if isBoundedString(notice.winnerName, MAX_NAME_LENGTH) then
		result.winnerName = notice.winnerName
	end

	return result
end

local function getPlotId(session: any): number?
	local plotId = session.plotId
	if isPositiveInteger(plotId) and plotId <= 8 then
		return plotId
	end
	local plot = session.plot
	if type(plot) == "table" and isPositiveInteger(plot.id) and plot.id <= 8 then
		return plot.id
	end
	return nil
end

function Transport.new(deps: any): any
	assert(type(deps) == "table", "Transport.new requires a deps table")
	assert(type(deps.services) == "table", "Transport.new requires deps.services")
	assert(type(deps.getSession) == "function", "Transport.new requires deps.getSession(player)")
	assert(type(deps.getReadySessions) == "function", "Transport.new requires deps.getReadySessions()")
	assert(deps.remotes ~= nil or deps.remotesParent ~= nil, "Transport.new requires deps.remotes or deps.remotesParent")

	local self: any = setmetatable({}, Transport)
	self._deps = deps
	self._services = deps.services
	self._config = readConfig(deps.config)
	self._states = {}
	-- Pre-session state per Player: rate tokens and the revision counter, so
	-- revisions stay monotonic per client across the pre-ready Sync and join.
	self._preStates = {}
	self._connections = {}
	self._started = false
	self._remotes = deps.remotes
	self._now = deps.clock or os.clock
	self._warn = deps.warn or function(...: any) end
	self._newInstance = deps.newInstance or defaultNewInstance
	return self
end

function Transport:_connect(signal: any, handler: (...any) -> ()): ()
	if signal == nil or type(signal.Connect) ~= "function" then
		return
	end
	local connect: any = signal.Connect
	local connection = connect(signal, handler)
	table.insert(self._connections, connection)
end

function Transport:_findOrCreate(parent: any, name: string, className: string): any
	local existing = parent:FindFirstChild(name)
	if existing ~= nil then
		if existing.ClassName ~= className then
			error(string.format("GameRemotes.%s must be a %s", name, className))
		end
		return existing
	end

	local instance = self._newInstance(className)
	instance.Name = name
	instance.Parent = parent
	return instance
end

function Transport:_ensureRemotes(): any
	if self._remotes ~= nil then
		return self._remotes
	end

	local parent = self._deps.remotesParent
	local folder = parent:FindFirstChild("GameRemotes")
	if folder == nil then
		folder = self._newInstance("Folder")
		folder.Name = "GameRemotes"
		folder.Parent = parent
	elseif folder.ClassName ~= "Folder" then
		error("ReplicatedStorage.GameRemotes must be a Folder")
	end

	local remotes = {
		ActionRequest = self:_findOrCreate(folder, "ActionRequest", "RemoteEvent"),
		ActionResult = self:_findOrCreate(folder, "ActionResult", "RemoteEvent"),
		StateUpdate = self:_findOrCreate(folder, "StateUpdate", "RemoteEvent"),
		Notice = self:_findOrCreate(folder, "Notice", "RemoteEvent"),
	}
	self._remotes = remotes
	return remotes
end

function Transport:start(): any
	if self._started then
		return self
	end

	local remotes = self:_ensureRemotes()
	self:_connect(remotes.ActionRequest.OnServerEvent, function(player: any, payload: any)
		self:handleRequest(player, payload)
	end)

	local players = self._deps.players
	if players ~= nil then
		self:_connect(players.PlayerRemoving, function(player: any)
			self:onLeave(player)
		end)
	end

	self._started = true
	return self
end

function Transport:stop(): ()
	for _, connection in ipairs(self._connections) do
		local connectionAny: any = connection
		if connectionAny ~= nil and type(connectionAny.Disconnect) == "function" then
			local disconnect: any = connectionAny.Disconnect
			disconnect(connectionAny)
		end
	end
	self._connections = {}
	self._started = false
end

function Transport:getRemotes(): any
	return self._remotes
end

function Transport:_lookupSession(player: any): any
	local success, session = pcall(self._deps.getSession, player)
	if not success or type(session) ~= "table" then
		return nil
	end
	if session.player ~= player then
		return nil
	end
	if type(session.userId) ~= "number" or not isUserId(session.userId) then
		return nil
	end
	if not isBoundedString(session.id, MAX_SESSION_ID_LENGTH) then
		return nil
	end
	return session
end

function Transport:_getState(session: any): any
	local sessionId = session.id
	local state = self._states[sessionId]
	if state ~= nil and (state.player ~= session.player or state.userId ~= session.userId) then
		state = nil
	end

	-- A player cannot own two live session identities. Drop stale tracking left
	-- by an earlier join before installing the new state.
	local priorRevision = 0
	for key, other in pairs(self._states) do
		local otherState: any = other
		if key ~= sessionId and otherState.player == session.player then
			if isFiniteNumber(otherState.revision) and otherState.revision > priorRevision then
				priorRevision = otherState.revision
			end
			self._states[key] = nil
		end
	end

	if state == nil then
		local pre = self._preStates[session.player]
		local preRevision = if pre ~= nil and isFiniteNumber(pre.revision) then pre.revision else 0
		state = {
			player = session.player,
			userId = session.userId,
			id = sessionId,
			revision = math.max(priorRevision, preRevision),
			tokens = self._config.rateLimitCapacity,
			lastRefill = self._now(),
			seen = {},
			order = {},
			orderHead = 1,
			seenCount = 0,
		}
		self._states[sessionId] = state
	end
	return state
end

function Transport:_consumeToken(state: any): boolean
	local now = self._now()
	if not isFiniteNumber(now) then
		now = 0
	end
	if not isFiniteNumber(state.lastRefill) then
		state.lastRefill = now
	end

	local elapsed = now - state.lastRefill
	if elapsed < 0 then
		elapsed = 0
	end
	state.tokens = math.min(
		self._config.rateLimitCapacity,
		state.tokens + elapsed * self._config.rateLimitRefillPerSecond
	)
	state.lastRefill = now

	if state.tokens < 1 then
		return false
	end
	state.tokens -= 1
	return true
end

function Transport:_isDuplicate(state: any, requestId: string): boolean
	return state.seen[requestId] == true
end

function Transport:_rememberRequest(state: any, requestId: string): ()
	if state.seen[requestId] == true then
		return
	end

	state.seen[requestId] = true
	table.insert(state.order, requestId)
	state.seenCount += 1

	local maximum = self._config.dedupMaxEntries
	while state.seenCount > maximum do
		local oldest = state.order[state.orderHead]
		state.order[state.orderHead] = nil
		state.orderHead += 1
		if oldest ~= nil then
			state.seen[oldest] = nil
			state.seenCount -= 1
		end
	end

	-- Compact the ring so long sessions do not retain a growing sparse array.
	if state.orderHead > 256 and state.orderHead * 2 > #state.order then
		local compacted = {}
		for index = state.orderHead, #state.order do
			table.insert(compacted, state.order[index])
		end
		state.order = compacted
		state.orderHead = 1
	end
end

function Transport:_reply(player: any, requestId: string, ok: boolean, code: string): ()
	local remotes = self._remotes
	if remotes == nil or remotes.ActionResult == nil or player == nil then
		return
	end
	local payload = {
		requestId = requestId,
		ok = ok,
		code = code,
	}
	pcall(function()
		remotes.ActionResult:FireClient(player, payload)
	end)
end

function Transport:_callService(service: any, method: string, ...: any): (boolean, string)
	if type(service) ~= "table" or type(service[method]) ~= "function" then
		return false, "UNAVAILABLE"
	end
	local success, ok, code = pcall(service[method], ...)
	if not success then
		self._warn(string.format("Transport service %s failed: %s", method, tostring(ok)))
		return false, "UNAVAILABLE"
	end
	return normalizeServiceResult(ok, code)
end

function Transport:_resolveTarget(userId: number): any
	local function isUsable(target: any): boolean
		return type(target) == "table"
			and target.active == true
			and target.ready == true
			and target.player ~= nil
			and type(target.userId) == "number"
			and isUserId(target.userId)
			and isBoundedString(target.id, MAX_SESSION_ID_LENGTH)
	end

	local target: any = nil

	if type(self._deps.getSessionByUserId) == "function" then
		local success, found = pcall(self._deps.getSessionByUserId, userId)
		if success and isUsable(found) then
			target = found
		end
	end

	if target == nil then
		local success, sessions = pcall(self._deps.getReadySessions)
		if success and type(sessions) == "table" then
			for _, candidate in ipairs(sessions) do
				if isUsable(candidate) and (candidate :: any).userId == userId then
					target = candidate
					break
				end
			end
		end
	end

	if target == nil then
		return nil
	end
	return target
end

function Transport:_readPublic(session: any): any
	if type(self._services.economy) ~= "table" or type(self._services.economy.getPublic) ~= "function" then
		return {}
	end
	local success, public = pcall(self._services.economy.getPublic, session)
	if not success or type(public) ~= "table" then
		return {}
	end
	return public
end

function Transport:_readProgress(session: any): any
	if type(self._services.economy) ~= "table" or type(self._services.economy.getProgress) ~= "function" then
		return {}
	end
	local success, progress = pcall(self._services.economy.getProgress, session)
	if not success or type(progress) ~= "table" then
		return {}
	end
	return progress
end

function Transport:_readNpcState(session: any): any
	if type(self._services.npc) ~= "table" or type(self._services.npc.getState) ~= "function" then
		return nil
	end
	local success, state = pcall(self._services.npc.getState, session)
	if not success or type(state) ~= "table" then
		return nil
	end
	return state
end

function Transport:_readProtection(session: any): any
	if type(self._services.multiplayer) ~= "table" or type(self._services.multiplayer.getProtection) ~= "function" then
		return nil
	end
	local success, protection = pcall(self._services.multiplayer.getProtection, session)
	if not success then
		return nil
	end
	return sanitizeProtection(protection)
end

function Transport:_readCompetition(): any
	if type(self._services.multiplayer) ~= "table" or type(self._services.multiplayer.getCompetition) ~= "function" then
		return sanitizeCompetition(nil)
	end
	local success, competition = pcall(self._services.multiplayer.getCompetition)
	if not success then
		return sanitizeCompetition(nil)
	end
	return sanitizeCompetition(competition)
end

-- The v1 snapshot before readiness: zero balances and empty maps.
local function zeroSnapshot(revision: number): any
	return {
		revision = revision,
		ready = false,
		houseLevel = 1,
		cash = 0,
		menace = 0,
		ownedItems = {},
		sabotageCharges = {},
		competition = sanitizeCompetition(nil),
	}
end

function Transport:_buildSnapshot(session: any): any
	local state: any = self:_getState(session)
	state.revision += 1
	local revision = state.revision
	local pre = self._preStates[session.player]
	if pre ~= nil then
		pre.revision = revision
	end

	if session.ready ~= true then
		return zeroSnapshot(revision)
	end

	local public = self:_readPublic(session)
	local progress = self:_readProgress(session)
	local npcState = self:_readNpcState(session)

	local snapshot: any = {
		revision = revision,
		ready = true,
		houseLevel = if progress.houseLevel == 2 then 2 else 1,
		houseUpgradeCostCash = self._deps.config.houseUpgradeCostCash,
		cash = isNonNegativeNumber(public.cash) and public.cash or 0,
		menace = isNonNegativeNumber(public.menace) and public.menace or 0,
		ownedItems = copyBooleanMap(public.ownedItems),
		sabotageCharges = copyChargeMap(public.sabotageCharges),
		competition = self:_readCompetition(),
	}

	local plotId = getPlotId(session)
	if plotId ~= nil then
		snapshot.plotId = plotId
	end
	if npcState ~= nil and isBoundedString(npcState.activityId, MAX_NAME_LENGTH) then
		snapshot.activityId = npcState.activityId
	end
	if isBoundedString(progress.activeItemId, MAX_ITEM_ID_LENGTH) then
		snapshot.activeItemId = progress.activeItemId
		local tuning = self._deps.config
		if tuning.itemIncomeFor then
			snapshot.incomeBonus = if npcState and npcState.disruptedUntil then 0 else tuning.itemIncomeFor(progress.activeItemId)
		end
	end
	local protection = self:_readProtection(session)
	if protection ~= nil then
		snapshot.protection = protection
	end

	return snapshot
end

function Transport:sendSnapshot(session: any): any
	local snapshot = self:_buildSnapshot(session)
	local remotes = self._remotes
	local player = session.player
	if remotes ~= nil and remotes.StateUpdate ~= nil and player ~= nil then
		pcall(function()
			remotes.StateUpdate:FireClient(player, snapshot)
		end)
	end
	return snapshot
end

function Transport:publish(session: any): ()
	if type(session) ~= "table" then
		return
	end
	if type(self._deps.publish) == "function" then
		local success, message = pcall(self._deps.publish, session)
		if not success then
			self._warn("Transport publish callback failed: " .. tostring(message))
		end
		return
	end
	if session.active == true and session.ready == true then
		self:sendSnapshot(session)
	end
end

function Transport:sendNotice(session: any, notice: any): boolean
	if type(session) ~= "table" or session.player == nil then
		return false
	end
	if session.active ~= true then
		return false
	end
	local payload = sanitizeNotice(notice)
	if payload == nil then
		return false
	end
	local remotes = self._remotes
	if remotes == nil or remotes.Notice == nil then
		return false
	end
	local success = pcall(function()
		remotes.Notice:FireClient(session.player, payload)
	end)
	return success
end

function Transport:notify(session: any, notice: any): ()
	if type(session) ~= "table" then
		return
	end
	if type(self._deps.notify) == "function" then
		local success, message = pcall(self._deps.notify, session, notice)
		if not success then
			self._warn("Transport notify callback failed: " .. tostring(message))
		end
		return
	end
	self:sendNotice(session, notice)
end

function Transport:_route(session: any, request: any, target: any): (boolean, string)
	local services = self._services
	local action = request.action
	local callService: any = self._callService

	if action == ACTION_UPGRADE_HOUSE then
		if request.plotId ~= getPlotId(session) then return false, "INVALID_TARGET" end
		local ok, code = callService(self, services.economy, "commitHouseUpgrade", session, self._deps.config.houseUpgradeCostCash, function()
			return services.world.prepareHouseUpgrade(session, request.plotId)
		end)
		return ok, code
	end

	if action == ACTION_BUY_ITEM or action == ACTION_EQUIP_ITEM then
		local method = if action == ACTION_EQUIP_ITEM then "equipItem" else "buyItem"
		local ok, code = callService(self, services.economy, method, session, request.itemId)
		if ok then
			-- Integration equips after a successful purchase or restore.
			if type(services.npc) == "table" and type(services.npc.equip) == "function" then
				local equipped, message = pcall(services.npc.equip, session, request.itemId)
				if not equipped or message == false then
					self._warn("Transport item equip failed: " .. tostring(message))
				end
			end
			self:publish(session)
		end
		return ok, code
	end

	if action == ACTION_BUY_CHARGE then
		local ok, code = callService(self, services.economy, "buyCharge", session, request.itemId)
		if ok then
			self:publish(session)
		end
		return ok, code
	end

	if action == ACTION_BUY_DEFENCE then
		local ok, code = callService(self, services.multiplayer, "activateDefence", session, request.itemId)
		if ok then
			self:publish(session)
		end
		return ok, code
	end

	if action == ACTION_SABOTAGE then
		local ok, code = callService(
			self,
			services.multiplayer,
			"attempt",
			session,
			target,
			request.itemId,
			request.requestId
		)
		self:publish(session)
		self:publish(target)
		return ok, code
	end

	return false, "INVALID_REQUEST"
end

-- Requests that arrive before Lifecycle has a session for the player. Only
-- Sync is served: it returns the zeroed v1 snapshot.
function Transport:_handlePreSession(player: any, payload: any, requestId: string): ()
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return
	end
	local pre = self._preStates[player]
	if pre == nil then
		pre = {
			revision = 0,
			tokens = self._config.rateLimitCapacity,
			lastRefill = self._now(),
		}
		self._preStates[player] = pre
	end
	if not self:_consumeToken(pre) then
		self:_reply(player, requestId, false, "RATE_LIMITED")
		return
	end
	local request = validateRequest(payload, self._config.requestIdMaxLength)
	if request == nil then
		self:_reply(player, requestId, false, "INVALID_REQUEST")
		return
	end
	if request.action ~= ACTION_SYNC then
		self:_reply(player, requestId, false, "NOT_READY")
		return
	end
	pre.revision += 1
	local remotes = self._remotes
	if remotes ~= nil and remotes.StateUpdate ~= nil then
		local snapshot = zeroSnapshot(pre.revision)
		pcall(function()
			remotes.StateUpdate:FireClient(player, snapshot)
		end)
	end
	self:_reply(player, requestId, true, "OK")
end

function Transport:_handleRequest(player: any, payload: any, requestId: string): ()
	local session = self:_lookupSession(player)
	if session == nil then
		self:_handlePreSession(player, payload, requestId)
		return
	end
	if session.active ~= true then
		self:_reply(player, requestId, false, "NOT_READY")
		return
	end

	local state = self:_getState(session)
	if not self:_consumeToken(state) then
		self:_reply(player, requestId, false, "RATE_LIMITED")
		return
	end

	local request = validateRequest(payload, self._config.requestIdMaxLength)
	if request == nil then
		self:_reply(player, requestId, false, "INVALID_REQUEST")
		return
	end

	if request.action == ACTION_SYNC then
		self:sendSnapshot(session)
		self:_reply(player, requestId, true, "OK")
		return
	end

	if session.active ~= true or session.ready ~= true then
		self:_reply(player, requestId, false, "NOT_READY")
		return
	end

	local target = nil
	if request.action == ACTION_SABOTAGE then
		target = self:_resolveTarget(request.targetUserId)
		if target == nil or target.userId == session.userId or target.id == session.id then
			self:_reply(player, requestId, false, "INVALID_TARGET")
			return
		end
	end

	if request.action == ACTION_UPGRADE_HOUSE and request.plotId ~= getPlotId(session) then
		self:_reply(player, requestId, false, "INVALID_TARGET")
		return
	end

	if self:_isDuplicate(state, request.requestId) then
		self:_reply(player, requestId, false, "DUPLICATE")
		return
	end
	self:_rememberRequest(state, request.requestId)

	local ok, code = self:_route(session, request, target)
	self:_reply(player, requestId, ok, code)
end

function Transport:handleRequest(player: any, payload: any): ()
	local requestId = ""
	if type(payload) == "table" and type(payload.requestId) == "string" and #payload.requestId <= self._config.requestIdMaxLength then
		requestId = payload.requestId
	end

	local success, message = pcall(function()
		self:_handleRequest(player, payload, requestId)
	end)
	if not success then
		self._warn("Transport request failed: " .. tostring(message))
		self:_reply(player, requestId, false, "UNAVAILABLE")
	end
end

function Transport:onLeave(player: any): ()
	if player == nil then
		return
	end
	self._preStates[player] = nil
	local userId = player.UserId
	for key, state in pairs(self._states) do
		local stateAny: any = state
		if stateAny.player == player or (userId ~= nil and stateAny.userId == userId) then
			self._states[key] = nil
		end
	end
end

return Transport
