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
	profile: Schema.Profile,
	writeBlocked: boolean,
	dirty: boolean,
	revision: number,
	saving: boolean,
	renewAt: number,
	closeCode: string?,
	closing: boolean,
	houseUpgradeInFlight: boolean?,
	nextEquipAt: number?,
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
local autosaves = 0
local rotation = 0
local closeBudget = 10
local catalogReady = false
-- The v1 sanitizer removes unknown IDs. Never claim a durable profile with a
-- partial catalog: a missing ModuleScript entry must not erase an unlock.
local PERSISTED_IDS = {
	item = {"textbook", "smartphone", "computer", "toy_car", "cooking_equipment", "microphone", "piggy_bank", "art_kit", "dumbbells", "telescope"},
	sabotage = {"gaming_console", "drum_kit", "fake_homework", "toy_monkey"},
}

local ZERO_PUBLIC = {
	cash = 0,
	menace = 0,
	ownedItems = {},
	sabotageCharges = {},
}

local function validSession(session: any): boolean
	return type(session) == "table"
		and type(session.userId) == "number"
		and session.userId == math.floor(session.userId)
		and math.abs(session.userId) <= 9007199254740991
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
	if record == nil or record.session ~= session then
		return nil, "NOT_READY"
	end
	if record.houseUpgradeInFlight or record.closing or record.writeBlocked then
		return nil, "NOT_READY"
	end
	if requireReady and session.ready ~= true then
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
	record.revision += 1
	record.dirty = true
	publish(record.session)
end

local function terminal(code: string?): boolean
	return code == "STALE" or code == "INCOMPATIBLE_VERSION" or code == "MISSING" or code == "INVALID_DATA"
end

-- Called only after reserving this record. No wallet mutation yields.
local function saveRecord(record: Record)
	local session = record.session
	local function current(): boolean
		return sessions[session.userId] == record and session.active and not record.closing and not record.writeBlocked
	end
	if not current() then return end
	local startedAt = os.clock()
	local revision = record.revision
	local ok, code
	if not record.dirty and type(store.renew) == "function" then
		ok, code = store:renew(session.userId, session.id, current)
	else
		ok, code = store:save(session.userId, session.id, Schema.copy(record.profile), current)
	end
	if sessions[session.userId] ~= record then return end
	if ok then
		if record.revision == revision then record.dirty = false end
		record.renewAt = startedAt + config.leaseSeconds / 2
	elseif terminal(code) then
		record.writeBlocked = true
		warn("[Economy] autosave blocked: " .. tostring(code))
	end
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
end

local function incomeTick()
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
	for _, session in ipairs(list) do
		local record = getRecord(session, true)
		if record ~= nil and record.dirty ~= nil then
			local state = nil
			if type(dependencies.npc) == "table" and type(dependencies.npc.getState) == "function" then
				local stateOk, result = pcall(dependencies.npc.getState, session)
				if stateOk then
					state = result
				end
			end
			if type(state) == "table" and type(state.activityId) == "string" and state.activityId ~= "" then
				local tuning = dependencies.config
				local bonus = 0
				if not state.disruptedUntil and tuning and tuning.itemIncomeFor then
					bonus = tuning.itemIncomeFor(record.profile.activeItemId)
				end
				local newCash = clamp(record.profile.cash + config.baseIncomeCash + bonus, 0, config.maxCash)
				if newCash ~= record.profile.cash then
					record.profile.cash = newCash
					markDirty(record)
				end
			end
		end
	end
end

local function autosaveTick()
	if config == nil or autosaves >= 2 then return end
	local eligible = {}
	local now = os.clock()
	for userId, record in pairs(sessions) do
		if record.session.active and not record.closing and not record.writeBlocked and not record.saving
			and (record.dirty or (config.persistenceMode == "durable" and now >= record.renewAt)) then
			table.insert(eligible, userId)
		end
	end
	table.sort(eligible)
	local first = 1
	for i, id in ipairs(eligible) do
		if id > rotation then first = i; break end
	end
	for i = 0, math.min(#eligible, 2 - autosaves) - 1 do
		local id = eligible[(first + i - 1) % #eligible + 1]
		local record = sessions[id]
		if record == nil or record.closing or record.saving then continue end
		rotation = id
		record.saving = true
		autosaves += 1
		task.spawn(function()
			local ok = pcall(saveRecord, record)
			record.saving = false
			autosaves -= 1
			if not ok then warn("[Economy] autosave failed: UNAVAILABLE") end
		end)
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
	catalogReady = catalogView.count > 0
	if config.persistenceMode == "durable" then
		for kind, ids in pairs(PERSISTED_IDS) do
			for _, id in ipairs(ids) do
				local entry = Catalog.lookup(catalogView, id)
				if entry == nil or entry.kind ~= kind then catalogReady = false end
			end
		end
	end
	local timeout = finite(dependencies.shutdownTimeout) or 10
	closeBudget = math.clamp(timeout, 1, 20)

	local storeOptions = {
		mode = config.persistenceMode,
		storeName = config.storeName,
		loadRetryCount = config.loadRetryCount,
		saveRetryCount = config.saveRetryCount,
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
				incomeTick()
			end
		end
	end)
	task.spawn(function()
		while running and runGeneration == generation do
			-- Two workers per pass; four passes cover all eight plots.
			task.wait(config.autosaveInterval / 4)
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
			if not existing.closing and not existing.writeBlocked then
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
		if session.active ~= true then
			return false, "NOT_READY"
		end
	end

	local token = acquireLock(session.userId)
	if token == nil then
		return false, "UNAVAILABLE"
	end
	if session.active ~= true or sessions[session.userId] ~= nil then
		releaseLock(session.userId, token)
		return false, "NOT_READY"
	end

	-- Do not sanitize a stored inventory through a missing/failed catalog.
	if not catalogReady then
		releaseLock(session.userId, token)
		return false, "UNAVAILABLE"
	end
	local claimStarted = os.clock()
	local loadOk, profile, code = pcall(store.load, store, session.userId, session.id, function()
		return session.active and locks[session.userId] == token
	end)
	if not loadOk then
		releaseLock(session.userId, token)
		return false, "UNAVAILABLE"
	end
	if profile == nil then
		releaseLock(session.userId, token)
		return false, if session.active then code or "UNAVAILABLE" else "NOT_READY"
	end

	if session.active ~= true or sessions[session.userId] ~= nil then
		pcall(store.release, store, session.userId, session.id)
		releaseLock(session.userId, token)
		return false, "NOT_READY"
	end

	local sanitized, sanitizeCode = Schema.sanitize(profile, config, catalogView)
	if sanitized == nil then
		pcall(store.release, store, session.userId, session.id)
		releaseLock(session.userId, token)
		return false, sanitizeCode or "INVALID_DATA"
	end

	sessions[session.userId] = {
		session = session,
		profile = sanitized,
		writeBlocked = false,
		dirty = false,
		revision = 0,
		saving = false,
		renewAt = claimStarted + config.leaseSeconds / 2,
		closing = false,
	}
	releaseLock(session.userId, token)
	publish(session)
	return true, "OK"
end

-- Existing Lifecycle callers can ignore the optional result. Never wait for a
-- platform RPC beyond the caller budget: revoke its transform and retire locally.
function Service.close(session: any): (boolean, string)
	if not validSession(session) then return false, "INVALID_REQUEST" end
	local record = sessions[session.userId]
	if record == nil or record.session ~= session then return false, "NOT_READY" end
	local deadline = os.clock() + closeBudget
	if record.closing then
		while record.closeCode == nil and os.clock() < deadline do task.wait(0.05) end
		return record.closeCode == "OK", record.closeCode or "TIMEOUT"
	end
	record.closing = true
	local function current(): boolean
		return sessions[session.userId] == record and record.closeCode == nil and os.clock() < deadline
	end
	local function finalize(): (boolean, string)
		while record.saving and current() do task.wait(0.05) end
		if not current() then return false, "TIMEOUT" end
		if record.writeBlocked then return false, "STALE" end
		local snapshot = if record.dirty then Schema.copy(record.profile) else nil
		if type(store.finish) == "function" then
			return store:finish(session.userId, session.id, snapshot, current)
		end
		-- Compatibility with existing v1 injected adapters. Production uses finish.
		if snapshot then
			local ok, code = store:save(session.userId, session.id, snapshot, current)
			if not ok then return false, code or "UNAVAILABLE" end
		end
		if not current() then return false, "TIMEOUT" end
		return store:release(session.userId, session.id, current)
	end
	task.spawn(function()
		local called, saved, code = pcall(finalize)
		if current() then
			record.closeCode = if called and saved then "OK" else (if called then code or "UNAVAILABLE" else "UNAVAILABLE")
		end
	end)
	while record.closeCode == nil and os.clock() < deadline do task.wait(0.05) end
	local result = record.closeCode or "TIMEOUT"
	record.closeCode = result
	if sessions[session.userId] == record then sessions[session.userId] = nil end
	local ledger = grantLedgers[session.userId]
	if ledger then
		pruneLedger(ledger, clockNow())
		if ledger.count == 0 then grantLedgers[session.userId] = nil end
	end
	if result ~= "OK" then warn("[Economy] final save not confirmed: " .. result) end
	return result == "OK", result
end

function Service.getPublic(session: any): any
	if not validSession(session) or session.active ~= true or session.ready ~= true then
		return emptyPublic()
	end
	local record = sessions[session.userId]
	if record == nil or record.session ~= session or record.closing or record.writeBlocked then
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
		houseLevel = record.profile.houseLevel,
		activeItemId = record.profile.activeItemId,
		baseStats = copyMap(record.profile.baseStats),
	}
end

-- Invoke trusted staging methods without allowing an accidental yield to split
-- an in-memory wallet/geometry transaction. Suspended callbacks are cancelled.
local function synchronous(fn: (...any) -> ...any, ...: any): (boolean, any, any)
	local thread = coroutine.create(fn)
	local ok, value, code = coroutine.resume(thread, ...)
	if coroutine.status(thread) ~= "dead" then
		coroutine.close(thread)
		return false, nil, "UNAVAILABLE"
	end
	return ok, value, code
end

-- Integration-only seam; price and factory are NEVER client payload fields.
function Service.commitHouseUpgrade(session: any, price: number, prepare: () -> (any?, string)): (boolean, string)
	local record, code = getRecord(session, true)
	if not record then return false, code or "NOT_READY" end
	if record.profile.houseLevel ~= 1 then return false, "ALREADY_OWNED" end
	if type(price) ~= "number" or price ~= price or price <= 0 or price >= 2^53 or math.floor(price) ~= price or type(prepare) ~= "function" then return false, "UNAVAILABLE" end
	if record.profile.cash < price then return false, "INSUFFICIENT_FUNDS" end
	record.houseUpgradeInFlight = true
	local called, tx, prepareCode = synchronous(prepare)
	local function abort(reason: string): (boolean, string)
		if type(tx) == "table" and type(tx.rollback) == "function" then
			local rolled = synchronous(tx.rollback)
			if not rolled then warn("[Economy] house rollback failed"); reason = "UNAVAILABLE" end
		end
		record.houseUpgradeInFlight = nil
		return false, reason
	end
	if not called or type(tx) ~= "table" or type(tx.apply) ~= "function" or type(tx.rollback) ~= "function" or type(tx.finalize) ~= "function" then
		return abort(if called and prepareCode == "INVALID_TARGET" then "INVALID_TARGET" elseif called and prepareCode == "NOT_READY" then "NOT_READY" else "UNAVAILABLE")
	end
	local applied, ok, applyCode = synchronous(tx.apply)
	if not applied or ok ~= true then return abort(if applyCode == "NOT_READY" then "NOT_READY" else "UNAVAILABLE") end
	if sessions[session.userId] ~= record or record.session ~= session or not session.active or not session.ready or record.closing or record.writeBlocked then return abort("NOT_READY") end
	local oldCash, oldLevel = record.profile.cash, record.profile.houseLevel
	record.profile.cash = oldCash - price
	record.profile.houseLevel = 2
	local finalized, result = synchronous(tx.finalize)
	if not finalized or result ~= true then
		record.profile.cash, record.profile.houseLevel = oldCash, oldLevel
		return abort("UNAVAILABLE")
	end
	record.houseUpgradeInFlight = nil
	markDirty(record)
	return true, "OK"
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

function Service.equipItem(session: any, itemId: string): (boolean, string)
	local record, code = getRecord(session, true)
	if not record then return false, code or "NOT_READY" end
	local entry = Catalog.lookup(catalogView, itemId)
	if not entry or entry.kind ~= "item" or record.profile.ownedItems[itemId] ~= true then
		return false, "UNKNOWN_ITEM"
	end
	if record.profile.activeItemId == itemId then return false, "ALREADY_OWNED" end
	local now = clockNow()
	if record.nextEquipAt and now < record.nextEquipAt then return false, "COOLDOWN" end
	record.nextEquipAt = now + dependencies.config.equipCooldownSeconds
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

	ledger.ids[grantId] = now + config.grantRetentionSeconds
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
	if amount == nil or amount < 0 then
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

-- Atomic server-only sabotage settlement (Issue #10).
-- Validates both exact active ready sessions, distinct users, catalog sabotage
-- item, paid charge availability, receipt deduplication/capacity, and outcome
-- payload before mutating either profile. Publish callbacks run only after all
-- in-memory mutations have committed.
function Service.commitSabotage(attacker: any, target: any, plan: any): (boolean, string, number?)
	if config == nil or catalogView == nil then
		return false, "UNAVAILABLE", nil
	end
	local attackerRecord, attackerCode = getRecord(attacker, true)
	if attackerRecord == nil then
		return false, attackerCode or "NOT_READY", nil
	end
	local targetRecord, targetCode = getRecord(target, true)
	if targetRecord == nil then
		local code = if targetCode == "INVALID_REQUEST" then "INVALID_TARGET" else (targetCode or "INVALID_TARGET")
		return false, code, nil
	end
	if attacker == target or attackerRecord == targetRecord or attacker.userId == target.userId then
		return false, "INVALID_TARGET", nil
	end
	if type(plan) ~= "table" then
		return false, "INVALID_REQUEST", nil
	end

	local transactionId = plan.transactionId
	if type(transactionId) ~= "string" or transactionId == "" or #transactionId > 128 or string.find(transactionId, "[%c]") ~= nil then
		return false, "INVALID_REQUEST", nil
	end
	local itemId = plan.itemId
	local entry = if type(itemId) == "string" then Catalog.lookup(catalogView, itemId) else nil
	if entry == nil or entry.kind ~= "sabotage" then
		return false, "UNKNOWN_ITEM", nil
	end
	local outcome = plan.outcome
	if outcome ~= "disruption" and outcome ~= "minor_benefit" and outcome ~= "major_benefit" then
		return false, "INVALID_REQUEST", nil
	end

	local isFree = Catalog.isFreeSabotage(entry)
	local currentCharge = attackerRecord.profile.sabotageCharges[itemId] or 0
	if not isFree then
		if type(currentCharge) ~= "number" or currentCharge < 1 or math.floor(currentCharge) ~= currentCharge then
			return false, "NO_CHARGE", nil
		end
	end

	local now = clockNow()
	local ledger = ledgerFor(attacker.userId)
	pruneLedger(ledger, now)
	if ledger.ids[transactionId] ~= nil then
		return false, "DUPLICATE", nil
	end
	if ledger.count >= config.maxGrantIds then
		return false, "RATE_LIMITED", nil
	end

	local menaceAmount = 0
	local statKey: string? = nil
	local statDelta = 0
		if outcome == "disruption" then
			if not validGrantAmount(plan.menace) or plan.statKey ~= nil or plan.delta ~= nil then
				return false, "INVALID_REQUEST", nil
			end
			menaceAmount = plan.menace
		else
			if plan.menace ~= nil and plan.menace ~= 0 then
				return false, "INVALID_REQUEST", nil
			end
			if type(plan.statKey) ~= "string" or targetRecord.profile.baseStats[plan.statKey] == nil then
				return false, "INVALID_REQUEST", nil
			end
			local delta = finite(plan.delta)
			if delta == nil or delta < 0 then
				return false, "INVALID_REQUEST", nil
			end
			local existingBase = finite(targetRecord.profile.baseStats[plan.statKey])
			if existingBase == nil or existingBase < 0 then
				return false, "UNAVAILABLE", nil
			end
			statKey = plan.statKey
			statDelta = delta
		end

	-- All validations passed; commit non-yieldingly before any publish callbacks.
	ledger.ids[transactionId] = now + config.grantRetentionSeconds
	ledger.tail += 1
	ledger.order[ledger.tail] = transactionId
	ledger.count += 1

	local attackerChanged = false
	local targetChanged = false
	local newBaseValue: number? = nil

	if not isFree then
		attackerRecord.profile.sabotageCharges[itemId] = currentCharge - 1
		attackerChanged = true
	end

	if outcome == "disruption" then
		local nextMenace = clamp(attackerRecord.profile.menace + menaceAmount, 0, config.maxMenace)
		if nextMenace ~= attackerRecord.profile.menace then
			attackerRecord.profile.menace = nextMenace
			attackerChanged = true
		end
	else
		local key = statKey :: string
		local currentBase = targetRecord.profile.baseStats[key]
		local updatedBase = clamp(currentBase + statDelta, 0, config.maxBaseStat)
		newBaseValue = updatedBase
		if updatedBase ~= currentBase then
			targetRecord.profile.baseStats[key] = updatedBase
			targetRecord.revision += 1
			targetRecord.dirty = true
			targetChanged = true
		end
	end

	if attackerChanged then
		attackerRecord.revision += 1
		attackerRecord.dirty = true
	end

	if attackerChanged then
		publish(attackerRecord.session)
	end
	if targetChanged then
		publish(targetRecord.session)
	end

	return true, "OK", newBaseValue
end

return Service
