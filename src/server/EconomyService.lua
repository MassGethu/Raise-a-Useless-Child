--!strict
-- Server-authoritative wallets, inventory, charges, progression and saves.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Economy = script.Parent:WaitForChild("Economy")
local Config = require(Economy.Config)
local Catalog = require(Economy.Catalog)
local Schema = require(Economy.Schema)
local Store = require(Economy.Store)

local Service = {}

type Session = {
	player: Player,
	userId: number,
	id: string,
	active: boolean,
	ready: boolean,
}

type Record = {
	session: Session,
	sessionId: string,
	profile: Schema.Profile,
	writeBlocked: boolean,
	dirty: boolean,
	mutationVersion: number,
	closing: boolean,
}

-- Server-lifetime grant ledger per user. IDs stay until they expire, so a
-- rejoin on the same server cannot replay a grant while its event can recur.
type Ledger = {
	ids: { [string]: number },
	order: { [number]: string },
	head: number,
	tail: number,
	count: number,
}

local dependencies: any = nil
local config: Config.ResolvedConfig? = nil
local catalogView: Catalog.View? = nil
local store: any = nil
local sessions: { [number]: Record } = {}
local locks: { [number]: any } = {}
local grantLedgers: { [number]: Ledger } = {}
local initialized = false
local running = false
local runGeneration = 0

local ZERO_PUBLIC = {
	cash = 0,
	menace = 0,
	ownedItems = {},
	sabotageCharges = {},
}

local function validSession(session: any): boolean
	return type(session) == "table"
		and type(session.userId) == "number"
		and math.abs(session.userId) <= 9007199254740991
		and session.userId % 1 == 0
		and type(session.id) == "string"
		and session.id ~= ""
		and type(session.active) == "boolean"
		and type(session.ready) == "boolean"
end

local function copyMap(source: any): { [string]: any }
	local result = {}
	if type(source) == "table" then
		for key, value in pairs(source) do
			if type(key) == "string" then
				result[key] = value
			end
		end
	end
	return result
end

local function publicSnapshot(profile: Schema.Profile): any
	return {
		cash = profile.cash,
		menace = profile.menace,
		ownedItems = copyMap(profile.ownedItems),
		sabotageCharges = copyMap(profile.sabotageCharges),
	}
end

local function emptyPublic(): any
	return {
		cash = ZERO_PUBLIC.cash,
		menace = ZERO_PUBLIC.menace,
		ownedItems = {},
		sabotageCharges = {},
	}
end

local function publish(session: Session)
	if dependencies ~= nil and type(dependencies.publish) == "function" then
		pcall(dependencies.publish, session)
	end
end

local function resolveCatalog(): Catalog.View
	local source = nil
	if dependencies ~= nil then
		source = dependencies.catalog
		if source == nil and type(dependencies.config) == "table" then
			source = dependencies.config.catalog
		end
	end
	if source == nil then
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local module = if shared ~= nil then shared:FindFirstChild("Catalog") else nil
		if module ~= nil and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok then
				source = result
			end
		end
	end
	return Catalog.build(source)
end

local function acquireLock(userId: number): any?
	local timeout = if config ~= nil then config.loadLockTimeout else 15
	local deadline = os.clock() + timeout
	while locks[userId] ~= nil do
		if os.clock() >= deadline then
			return nil
		end
		task.wait(0.05)
	end
	local token = {}
	locks[userId] = token
	return token
end

local function releaseLock(userId: number, token: any)
	if locks[userId] == token then
		locks[userId] = nil
	end
end

local function getRecord(session: any, requireReady: boolean): (Record?, string?)
	if not validSession(session) then
		return nil, "INVALID_REQUEST"
	end
	if session.active ~= true then
		return nil, "NOT_READY"
	end
	local record = sessions[session.userId]
	if record == nil or record.session ~= session or record.sessionId ~= session.id then
		return nil, "NOT_READY"
	end
	if record.closing or record.writeBlocked then
		return nil, "NOT_READY"
	end
	if requireReady and record.session.ready ~= true then
		return nil, "NOT_READY"
	end
	return record, nil
end

local function clamp(value: number, minimum: number, maximum: number): number
	return math.max(minimum, math.min(maximum, value))
end

local function finite(value: any): number?
	if type(value) ~= "number" then
		return nil
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return nil
	end
	return value
end

local function validGrantAmount(value: any): boolean
	local amount = finite(value)
	return amount ~= nil and amount >= 0 and math.floor(amount) == amount
end

local function canAfford(profile: Schema.Profile, entry: Catalog.Entry): boolean
	return profile.cash >= entry.costCash and profile.menace >= entry.costMenace
end

local function chargeCost(profile: Schema.Profile, entry: Catalog.Entry)
	profile.cash = clamp(profile.cash - entry.costCash, 0, config.maxCash)
	profile.menace = clamp(profile.menace - entry.costMenace, 0, config.maxMenace)
end

local function markDirty(record: Record)
	record.mutationVersion += 1
	record.dirty = true
	publish(record.session)
end

local function saveRecord(record: Record): boolean
	if record.writeBlocked or record.closing then
		return false
	end
	if record.session.active ~= true or record.session.id ~= record.sessionId then
		return false
	end
	-- Save may yield: snapshot the profile and do not clear a mutation that
	-- arrived while the save was in flight.
	local version = record.mutationVersion
	local callOk, ok, code = pcall(store.save, store, record.session.userId, record.sessionId, Schema.copy(record.profile))
	if sessions[record.session.userId] ~= record or record.closing or record.session.active ~= true or record.session.id ~= record.sessionId then
		return false
	end
	if not callOk then
		return false
	end
	if ok then
		if record.mutationVersion == version then
			record.dirty = false
		end
		return true
	end
	if code == "STALE" or code == "INCOMPATIBLE_VERSION" or code == "MISSING" then
		record.writeBlocked = true
	end
	return false
end

local function clockNow(): number
	if dependencies ~= nil and type(dependencies.clock) == "function" then
		return dependencies.clock()
	end
	return os.clock()
end

local function ledgerFor(userId: number): Ledger
	local ledger = grantLedgers[userId]
	if ledger == nil then
		ledger = { ids = {}, order = {}, head = 1, tail = 0, count = 0 }
		grantLedgers[userId] = ledger
	end
	return ledger
end

local function compactLedger(ledger: Ledger)
	if ledger.head <= 1 or (ledger.count > 0 and ledger.head <= ledger.count) then
		return
	end

	-- Pruning removes entries from the head. Rebuild the retained suffix so
	-- the queue's index range stays bounded by the configured ID cap too.
	local compacted = {}
	local nextIndex = 0
	for index = ledger.head, ledger.tail do
		local id = ledger.order[index]
		if id ~= nil then
			nextIndex += 1
			compacted[nextIndex] = id
		end
	end
	ledger.order = compacted
	ledger.head = 1
	ledger.tail = nextIndex
end

-- Entries share one retention time, so FIFO order is also expiry order.
local function pruneLedger(ledger: Ledger, now: number)
	while ledger.head <= ledger.tail do
		local id = ledger.order[ledger.head]
		local expiresAt = ledger.ids[id]
		if expiresAt ~= nil and expiresAt > now then
			break
		end
		ledger.order[ledger.head] = nil
		ledger.head += 1
		if expiresAt ~= nil then
			ledger.ids[id] = nil
			ledger.count -= 1
		end
	end
	compactLedger(ledger)
end

local function incomeTick(generation: number?)
	if config == nil or dependencies == nil then
		return
	end
	if config.baseIncomeCash <= 0 then
		return
	end
	local ready = dependencies.getReadySessions
	if type(ready) ~= "function" then
		return
	end
	local ok, list = pcall(ready)
	if not ok or type(list) ~= "table" then
		return
	end
	local paid = {}
	for _, session in ipairs(list) do
		if generation ~= nil and generation ~= runGeneration then return end
		local record = getRecord(session, true)
		if record ~= nil and not paid[record] then
			paid[record] = true
			local newCash = clamp(record.profile.cash + config.baseIncomeCash, 0, config.maxCash)
			if newCash ~= record.profile.cash then
				record.profile.cash = newCash
				markDirty(record)
			end
		end
	end
end

local function autosaveTick()
	if config == nil then
		return
	end
	-- Sweep departed users even if they never rejoin this server.
	local now = clockNow()
	for userId, ledger in pairs(grantLedgers) do
		if sessions[userId] == nil then
			pruneLedger(ledger, now)
			if ledger.count == 0 then grantLedgers[userId] = nil end
		end
	end
	for _, record in pairs(sessions) do
		if record.session.active == true
			and record.session.ready == true
			and record.session.id == record.sessionId
			and not record.closing
			and not record.writeBlocked
		then
			-- Renew the durable lease even while progression is unchanged.
			saveRecord(record)
		end
	end
end

function Service.init(deps: any): boolean
	if initialized then
		return true
	end
	dependencies = deps or {}
	local isStudio = if type(dependencies.isStudio) == "function" then dependencies.isStudio() else RunService:IsStudio()
	local placeId = if type(dependencies.placeId) == "number" then dependencies.placeId else game.PlaceId
	config = Config.resolve(dependencies.config or {}, isStudio, placeId)
	catalogView = resolveCatalog()

	local storeOptions = {
		mode = config.persistenceMode,
		storeName = config.storeName,
		retryCount = math.max(config.loadRetryCount, config.saveRetryCount),
		retryDelay = config.retryDelay,
		leaseSeconds = config.leaseSeconds,
		leaseWaitSeconds = config.leaseWaitSeconds,
		serverId = dependencies.serverId,
		now = dependencies.now or os.time,
		dataStore = dependencies.dataStore,
		defaultProfile = function()
			return Schema.newProfile(config, catalogView)
		end,
		sanitize = function(raw: any)
			return Schema.sanitize(raw, config, catalogView)
		end,
		serialize = function(profile: any)
			return Schema.serialize(profile)
		end,
	}

	if dependencies.store ~= nil then
		store = dependencies.store
	else
		store = Store.new(storeOptions)
	end

	initialized = true
	print(("[Economy] persistence mode: %s (%s)"):format(config.persistenceMode, config.persistenceReason))
	if dependencies.autoStart ~= false then
		Service.start()
	end
	return true
end

function Service.start()
	if running or not initialized then
		return
	end
	running = true
	runGeneration += 1
	local generation = runGeneration
	task.spawn(function()
		while running and runGeneration == generation do
			task.wait(config.baseIncomeInterval)
			if running and runGeneration == generation then
				incomeTick(generation)
			end
		end
	end)
	task.spawn(function()
		while running and runGeneration == generation do
			task.wait(config.autosaveInterval)
			if running and runGeneration == generation then
				autosaveTick()
			end
		end
	end)
end

function Service.stop()
	running = false
	runGeneration += 1
end

-- Deterministic test hook. Production income is driven by Service.start().
function Service._tickIncome()
	incomeTick()
end

function Service.load(session: any): (boolean, string?)
	if not validSession(session) or session.active ~= true then
		return false, "NOT_READY"
	end
	local sessionId = session.id
	if config == nil or catalogView == nil or store == nil then
		return false, "UNAVAILABLE"
	end

	-- Serialize a reopen behind the close of an earlier session for this user.
	local deadline = os.clock() + config.loadLockTimeout
	while true do
		local existing = sessions[session.userId]
		if existing == nil then
			break
		end
		if existing.session == session then
			if existing.sessionId == sessionId and not existing.closing and not existing.writeBlocked then
				return true, "OK"
			end
			return false, "NOT_READY"
		end
		if existing.session.active == true and not existing.closing then
			-- A live session for this user still owns the profile.
			return false, "ALREADY_LOADED"
		end
		if os.clock() >= deadline then
			return false, "UNAVAILABLE"
		end
		task.wait(0.05)
		if session.active ~= true or session.id ~= sessionId then
			return false, "NOT_READY"
		end
	end

	local token = acquireLock(session.userId)
	if token == nil then
		return false, "UNAVAILABLE"
	end
	if session.active ~= true or session.id ~= sessionId or sessions[session.userId] ~= nil then
		releaseLock(session.userId, token)
		return false, "NOT_READY"
	end

	local loadOk, profile, code = pcall(store.load, store, session.userId, sessionId)
	if not loadOk then
		pcall(store.release, store, session.userId, sessionId)
		releaseLock(session.userId, token)
		return false, "UNAVAILABLE"
	end
	if profile == nil then
		releaseLock(session.userId, token)
		return false, code or "UNAVAILABLE"
	end

	if session.active ~= true or session.id ~= sessionId or sessions[session.userId] ~= nil then
		pcall(store.release, store, session.userId, sessionId)
		releaseLock(session.userId, token)
		return false, "NOT_READY"
	end

	local sanitized, sanitizeCode = Schema.sanitize(profile, config, catalogView)
	if sanitized == nil then
		pcall(store.release, store, session.userId, sessionId)
		releaseLock(session.userId, token)
		return false, sanitizeCode or "INVALID_DATA"
	end

	sessions[session.userId] = {
		session = session,
		sessionId = sessionId,
		profile = sanitized,
		writeBlocked = false,
		dirty = false,
		mutationVersion = 0,
		closing = false,
	}
	releaseLock(session.userId, token)
	publish(session)
	return true, "OK"
end

function Service.close(session: any)
	if not validSession(session) then
		return
	end
	local record = sessions[session.userId]
	if record == nil or record.session ~= session or record.sessionId ~= session.id then
		return
	end

	local token = acquireLock(session.userId)
	if token == nil then
		return
	end
	record = sessions[session.userId]
	if record == nil or record.session ~= session or record.sessionId ~= session.id then
		releaseLock(session.userId, token)
		return
	end

	record.closing = true
	if not record.writeBlocked then
		local callOk, saved, saveCode = pcall(store.save, store, session.userId, record.sessionId, Schema.copy(record.profile))
		if not callOk or not saved then
			if saveCode == "STALE" or saveCode == "INCOMPATIBLE_VERSION" or saveCode == "MISSING" then
				record.writeBlocked = true
			end
		else
			pcall(store.release, store, session.userId, record.sessionId)
		end
	end

	sessions[session.userId] = nil
	releaseLock(session.userId, token)

	local ledger = grantLedgers[session.userId]
	if ledger ~= nil then
		local now = clockNow()
		for id, expiry in pairs(ledger.ids) do
			if expiry == math.huge then
				ledger.ids[id] = now + config.grantRetentionSeconds
			end
		end
		pruneLedger(ledger, now)
		if ledger.count == 0 then
			grantLedgers[session.userId] = nil
		end
	end
end

function Service.getPublic(session: any): any
	local record = getRecord(session, true)
	if record == nil then
		return emptyPublic()
	end
	return publicSnapshot(record.profile)
end

function Service.getProgress(session: any): any
	local record = getRecord(session, false)
	if record == nil then
		return {
			activeItemId = nil,
			baseStats = {
				intelligence = 0,
				gaming = 0,
				fitness = 0,
				happiness = 0,
				chaos = 0,
			},
		}
	end
	return {
		activeItemId = record.profile.activeItemId,
		baseStats = copyMap(record.profile.baseStats),
	}
end

function Service.buyItem(session: any, itemId: string): (boolean, string)
	local record, code = getRecord(session, true)
	if record == nil then
		return false, code or "NOT_READY"
	end
	local entry = Catalog.lookup(catalogView, itemId)
	if entry == nil or entry.kind ~= "item" then
		return false, "UNKNOWN_ITEM"
	end
	if record.profile.ownedItems[itemId] == true then
		return false, "ALREADY_OWNED"
	end
	if not canAfford(record.profile, entry) then
		return false, "INSUFFICIENT_FUNDS"
	end

	chargeCost(record.profile, entry)
	record.profile.ownedItems[itemId] = true
	record.profile.activeItemId = itemId
	markDirty(record)
	return true, "OK"
end

function Service.buyCharge(session: any, sabotageId: string): (boolean, string)
	local record, code = getRecord(session, true)
	if record == nil then
		return false, code or "NOT_READY"
	end
	local entry = Catalog.lookup(catalogView, sabotageId)
	if entry == nil or entry.kind ~= "sabotage" then
		return false, "UNKNOWN_ITEM"
	end
	if Catalog.isFreeSabotage(entry) then
		return false, "UNAVAILABLE"
	end
	if not canAfford(record.profile, entry) then
		return false, "INSUFFICIENT_FUNDS"
	end

	local current = record.profile.sabotageCharges[sabotageId] or 0
	if current >= config.maxCharges then
		return false, "UNAVAILABLE"
	end
	chargeCost(record.profile, entry)
	record.profile.sabotageCharges[sabotageId] = current + 1
	markDirty(record)
	return true, "OK"
end

function Service.spendDefence(session: any, defenceId: string): (boolean, string)
	local record, code = getRecord(session, true)
	if record == nil then
		return false, code or "NOT_READY"
	end
	local entry = Catalog.lookup(catalogView, defenceId)
	if entry == nil or entry.kind ~= "defence" then
		return false, "UNKNOWN_ITEM"
	end
	if not canAfford(record.profile, entry) then
		return false, "INSUFFICIENT_FUNDS"
	end

	chargeCost(record.profile, entry)
	markDirty(record)
	return true, "OK"
end

function Service.consumeCharge(session: any, sabotageId: string): (boolean, string)
	local record, code = getRecord(session, true)
	if record == nil then
		return false, code or "NOT_READY"
	end
	local entry = Catalog.lookup(catalogView, sabotageId)
	if entry == nil or entry.kind ~= "sabotage" then
		return false, "UNKNOWN_ITEM"
	end
	if Catalog.isFreeSabotage(entry) then
		return true, "OK"
	end

	local current = record.profile.sabotageCharges[sabotageId] or 0
	if current <= 0 then
		return false, "NO_CHARGE"
	end
	record.profile.sabotageCharges[sabotageId] = current - 1
	markDirty(record)
	return true, "OK"
end

function Service.grant(session: any, grantId: string, cash: number, menace: number): (boolean, string)
	local record, code = getRecord(session, true)
	if record == nil then
		return false, code or "NOT_READY"
	end
	if type(grantId) ~= "string" or grantId == "" or #grantId > 128 then
		return false, "INVALID_REQUEST"
	end
	if not validGrantAmount(cash) or not validGrantAmount(menace) then
		return false, "INVALID_REQUEST"
	end
	local now = clockNow()
	local ledger = ledgerFor(session.userId)
	pruneLedger(ledger, now)
	if ledger.ids[grantId] ~= nil then
		return false, "DUPLICATE"
	end
	if ledger.count >= config.maxGrantIds then
		-- Refuse rather than forget an ID that could still replay.
		return false, "RATE_LIMITED"
	end

	-- Live joins never forget an accepted ID. Start its retention clock on close.
	ledger.ids[grantId] = math.huge
	ledger.tail += 1
	ledger.order[ledger.tail] = grantId
	ledger.count += 1
	record.profile.cash = clamp(record.profile.cash + cash, 0, config.maxCash)
	record.profile.menace = clamp(record.profile.menace + menace, 0, config.maxMenace)
	markDirty(record)
	return true, "OK"
end

function Service.increaseBaseStat(session: any, statKey: string, delta: number): number?
	local record, _code = getRecord(session, true)
	if record == nil then
		return nil
	end
	if type(statKey) ~= "string" or record.profile.baseStats[statKey] == nil then
		return nil
	end
	local amount = finite(delta)
	if amount == nil or amount <= 0 then
		return nil
	end
	local current = record.profile.baseStats[statKey]
	local updated = clamp(current + amount, 0, config.maxBaseStat)
	if updated ~= current then
		record.profile.baseStats[statKey] = updated
		markDirty(record)
	end
	return updated
end

return Service
