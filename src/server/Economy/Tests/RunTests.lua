--!nonstrict
-- Manual Studio harness. This module is not required by production code.
-- After Rojo sync, run:
-- require(game.ServerScriptService.GameServer.Economy.Tests.RunTests).run()

local Economy = script.Parent.Parent
local Service = require(Economy.Parent.EconomyService)
local Config = require(Economy.Config)
local Catalog = require(Economy.Catalog)
local Schema = require(Economy.Schema)
local Store = require(Economy.Store)

local Tests = {}

local function copy(value)
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, child in pairs(value) do
		result[copy(key)] = copy(child)
	end
	return result
end

local function assertEqual(actual, expected, label)
	if actual ~= expected then
		error(("%s: expected %s, got %s"):format(label, tostring(expected), tostring(actual)), 2)
	end
end

local function assertNil(actual, label)
	if actual ~= nil then
		error(("%s: expected nil, got %s"):format(label, tostring(actual)), 2)
	end
end

local FakeDataStore = {}
FakeDataStore.__index = FakeDataStore

function FakeDataStore.new()
	return setmetatable({
		data = {},
		writeCount = 0,
		failReads = 0,
		failWrites = 0,
	}, FakeDataStore)
end

function FakeDataStore:GetAsync(key)
	if self.failReads > 0 then
		self.failReads -= 1
		error("forced read failure")
	end
	return copy(self.data[key])
end

function FakeDataStore:UpdateAsync(key, transform)
	if self.failWrites > 0 then
		self.failWrites -= 1
		error("forced write failure")
	end
	local current = copy(self.data[key])
	local updated = transform(copy(current))
	if updated == nil then
		return nil
	end
	self.data[key] = copy(updated)
	self.writeCount += 1
	return copy(self.data[key])
end

local function makeCatalog()
	return {
		textbook = {
			id = "textbook",
			label = "Textbook",
			description = "Book-eating lessons",
			kind = "item",
			costCash = 50,
			costMenace = 0,
		},
		computer = {
			id = "computer",
			label = "Computer",
			description = "Gaming income",
			kind = "item",
			costCash = 500,
			costMenace = 0,
		},
		suspicious_candy = {
			id = "suspicious_candy",
			label = "Suspicious Candy",
			description = "Free starter sabotage",
			kind = "sabotage",
			costCash = 0,
			costMenace = 0,
		},
		gaming_console = {
			id = "gaming_console",
			label = "Gaming Console",
			description = "Distraction",
			kind = "sabotage",
			costCash = 20,
			costMenace = 0,
		},
		door_lock = {
			id = "door_lock",
			label = "Door Lock",
			description = "Defence",
			kind = "defence",
			costCash = 25,
			costMenace = 0,
		},
	}
end

local function makeStore(dataStore, clock, config, catalogView)
	return Store.new({
		mode = "durable",
		storeName = "RaiseAUselessChild_v1",
		retryCount = 0,
		retryDelay = 0,
		leaseSeconds = config.leaseSeconds,
		now = function()
			return clock.value
		end,
		dataStore = dataStore,
		defaultProfile = function()
			return Schema.newProfile(config, catalogView)
		end,
		sanitize = function(raw)
			return Schema.sanitize(raw, config, catalogView)
		end,
		serialize = function(profile)
			return Schema.serialize(profile)
		end,
	})
end

function Tests.run()
	local catalog = makeCatalog()
	local catalogView = Catalog.build(catalog)
	local config = Config.resolve({
		persistence = { mode = "durable" },
		starterCash = 100,
		starterMenace = 0,
		baseIncomeCash = 5,
		baseIncomeInterval = 0.1,
		autosaveInterval = 100,
		leaseSeconds = 10,
		loadRetryCount = 0,
		saveRetryCount = 0,
		retryDelay = 0,
		maxGrantIds = 10,
	}, false)

	-- Failed load must not create or overwrite a record.
	local failedDataStore = FakeDataStore.new()
	failedDataStore.failReads = 5
	local failedStore = makeStore(failedDataStore, { value = 1 }, config, catalogView)
	local failedProfile, failedCode = failedStore:load(101, "failed")
	assertNil(failedProfile, "failed load profile")
	assertEqual(failedCode, "UNAVAILABLE", "failed load code")
	assertEqual(failedDataStore.writeCount, 0, "failed load writes")

	-- Incompatible schema must not be rewritten.
	local incompatibleDataStore = FakeDataStore.new()
	incompatibleDataStore.data["user:102"] = {
		schemaVersion = 2,
		cash = 999,
		menace = 0,
		ownedItems = {},
		sabotageCharges = {},
		baseStats = {},
	}
	local incompatibleStore = makeStore(incompatibleDataStore, { value = 1 }, config, catalogView)
	local incompatibleProfile, incompatibleCode = incompatibleStore:load(102, "incompatible")
	assertNil(incompatibleProfile, "incompatible profile")
	assertEqual(incompatibleCode, "INCOMPATIBLE_VERSION", "incompatible code")
	assertEqual(incompatibleDataStore.writeCount, 0, "incompatible writes")

	-- A lease fences a second server, then rejects the old server's late write.
	local clock = { value = 10 }
	local leaseDataStore = FakeDataStore.new()
	local storeA = makeStore(leaseDataStore, clock, config, catalogView)
	local storeB = makeStore(leaseDataStore, clock, config, catalogView)
	local profileA = storeA:load(103, "server-a")
	assertTrue(profileA ~= nil, "server A load")
	local profileB, codeB = storeB:load(103, "server-b")
	assertNil(profileB, "server B early load")
	assertEqual(codeB, "PROFILE_IN_USE", "server B early code")
	clock.value = 211
	profileB, codeB = storeB:load(103, "server-b")
	assertTrue(profileB ~= nil, "server B expired-lease load")
	assertEqual(codeB, nil, "server B expired-lease code")
	local savedA, saveCodeA = storeA:save(103, "server-a", profileA)
	assertEqual(savedA, false, "stale save result")
	assertEqual(saveCodeA, "STALE", "stale save code")

	-- Service wallet, inventory, charges, rewards and snapshot isolation.
	local currentSession = nil
	local dataStore = FakeDataStore.new()
	local published = 0
	local serviceConfig = {
		persistence = { mode = "durable" },
		starterCash = 100,
		starterMenace = 0,
		baseIncomeCash = 5,
		baseIncomeInterval = 0.1,
		autosaveInterval = 100,
		leaseSeconds = 10,
		loadRetryCount = 0,
		saveRetryCount = 0,
		retryDelay = 0,
		maxGrantIds = 10,
	}
	local initialized = Service.init({
		config = serviceConfig,
		catalog = catalog,
		dataStore = dataStore,
		now = function()
			return clock.value
		end,
		autoStart = false,
		npc = {
			getState = function()
				return { activityId = "test_activity" }
			end,
		},
		publish = function()
			published += 1
		end,
		getReadySessions = function()
			if currentSession ~= nil and currentSession.ready then
				return { currentSession }
			end
			return {}
		end,
	})
	assertTrue(initialized, "service init")

	currentSession = {
		player = {},
		userId = 104,
		id = "session-1",
		active = true,
		ready = false,
	}
	assertTrue(Service.load(currentSession), "service load")
	assertEqual(Service.getPublic(currentSession).cash, 0, "pre-ready snapshot")
	currentSession.ready = true
	local public = Service.getPublic(currentSession)
	assertEqual(public.cash, 100, "starter cash")

	public.cash = 99999
	assertEqual(Service.getPublic(currentSession).cash, 100, "snapshot copy isolation")

	local bought = Service.buyItem(currentSession, "textbook")
	assertEqual(bought, true, "buy textbook")
	assertEqual(Service.getPublic(currentSession).cash, 50, "textbook cost")
	local duplicate = Service.buyItem(currentSession, "textbook")
	assertEqual(duplicate, false, "duplicate textbook result")
	assertEqual(select(2, Service.buyItem(currentSession, "textbook")), "ALREADY_OWNED", "duplicate textbook code")
	local unaffordable = Service.buyItem(currentSession, "computer")
	assertEqual(unaffordable, false, "unaffordable result")
	assertEqual(select(2, Service.buyItem(currentSession, "computer")), "INSUFFICIENT_FUNDS", "unaffordable code")

	assertTrue(Service.grant(currentSession, "sabotage:test:1", 10, 5), "first grant")
	assertEqual(Service.getPublic(currentSession).cash, 60, "first grant cash")
	local duplicateGrant, duplicateGrantCode = Service.grant(currentSession, "sabotage:test:1", 10, 5)
	assertEqual(duplicateGrant, false, "duplicate grant result")
	assertEqual(duplicateGrantCode, "DUPLICATE", "duplicate grant code")
	assertEqual(Service.getPublic(currentSession).cash, 60, "duplicate grant cash")

	assertTrue(Service.buyCharge(currentSession, "gaming_console"), "buy charge")
	assertEqual(Service.getPublic(currentSession).sabotageCharges.gaming_console, 1, "charge count")
	assertTrue(Service.consumeCharge(currentSession, "gaming_console"), "consume charge")
	assertEqual(Service.getPublic(currentSession).sabotageCharges.gaming_console, 0, "charge consumed")
	local noCharge, noChargeCode = Service.consumeCharge(currentSession, "gaming_console")
	assertEqual(noCharge, false, "no charge result")
	assertEqual(noChargeCode, "NO_CHARGE", "no charge code")
	assertTrue(Service.consumeCharge(currentSession, "suspicious_candy"), "free starter charge")
	assertTrue(Service.spendDefence(currentSession, "door_lock"), "spend defence")
	assertEqual(Service.getPublic(currentSession).cash, 15, "defence cost")

	Service._tickIncome()
	assertTrue(Service.getPublic(currentSession).cash > 15, "passive income")

	local beforeClose = Service.getPublic(currentSession).cash
	Service.close(currentSession)
	local savedRecord = dataStore.data["user:104"]
	assertTrue(savedRecord ~= nil, "final save record")
	assertEqual(savedRecord.cash, beforeClose, "final save cash")

	local rejoined = {
		player = {},
		userId = 104,
		id = "session-2",
		active = true,
		ready = false,
	}
	assertTrue(Service.load(rejoined), "rejoin load")
	rejoined.ready = true
	assertEqual(Service.getPublic(rejoined).cash, beforeClose, "rejoin cash")
	assertTrue(published > 0, "publish called")
	Service.close(rejoined)

	return true
end

function assertTrue(value, label)
	if value ~= true then
		error(("%s: expected true, got %s"):format(label, tostring(value)), 2)
	end
end

return Tests
