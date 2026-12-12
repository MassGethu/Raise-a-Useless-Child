--!strict
-- Holds the latest server snapshot. Client presentation receives copies only;
-- it cannot mutate server-confirmed balances, inventory, or competition state.

local StateStore = {}
StateStore.__index = StateStore

export type Protection = { kind: string?, endsAt: number? }
export type Competition = {
	eventId: string?,
	typeId: string?,
	phase: string,
	endsAt: number?,
	winnerUserId: number?,
}
export type State = {
	revision: number,
	ready: boolean,
	plotId: number?,
	cash: number,
	incomeBonus: number,
	houseLevel: number,
	houseUpgradeCostCash: number?,
	menace: number,
	ownedItems: { [string]: boolean },
	sabotageCharges: { [string]: number },
	activityId: string?,
	activeItemId: string?,
	protection: Protection?,
	competition: Competition,
}

local VALID_PHASE = { idle = true, announced = true, resolved = true }

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function nonNegativeInteger(value: any): boolean
	return finite(value) and value >= 0 and math.floor(value) == value
end

local function positiveInteger(value: any): boolean
	return nonNegativeInteger(value) and value >= 1
end

local function copyMap(source: any): { [any]: any }
	local result = {}
	if type(source) ~= "table" then
		return result
	end
	for key, value in pairs(source) do
		result[key] = value
	end
	return result
end

local function cleanOwned(source: any): { [string]: boolean }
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

local function cleanCharges(source: any): { [string]: number }
	local result: { [string]: number } = {}
	if type(source) ~= "table" then
		return result
	end
	for key, value in pairs(source) do
		if type(key) == "string" and nonNegativeInteger(value) and value > 0 then
			result[key] = value
		end
	end
	return result
end

local function copyProtection(source: any): Protection?
	if source == nil then
		return nil
	end
	return {
		kind = type(source.kind) == "string" and source.kind or nil,
		endsAt = finite(source.endsAt) and source.endsAt or nil,
	}
end

local function copyCompetition(source: any): Competition
	local result: Competition = { phase = "idle" }
	if type(source) ~= "table" or not VALID_PHASE[source.phase] then
		return result
	end
	result.phase = source.phase
	if type(source.eventId) == "string" then result.eventId = source.eventId end
	if type(source.typeId) == "string" then result.typeId = source.typeId end
	if finite(source.endsAt) then result.endsAt = source.endsAt end
	-- Mirror Transport's signed user ID contract: local Studio players use negative IDs.
	local id = source.winnerUserId
	if finite(id) and id ~= 0 and math.abs(id) < 2 ^ 53 and math.floor(id) == id then
		result.winnerUserId = id
	end
	return result
end

local function validateMap(source: any, validator: (any) -> boolean): boolean
	if type(source) ~= "table" then
		return false
	end
	for key, value in pairs(source) do
		if type(key) ~= "string" or not validator(value) then
			return false
		end
	end
	return true
end

local function validSnapshot(snapshot: any): boolean
	if type(snapshot) ~= "table" or not nonNegativeInteger(snapshot.revision) or type(snapshot.ready) ~= "boolean" then
		return false
	end
	if snapshot.plotId ~= nil and (not positiveInteger(snapshot.plotId) or snapshot.plotId > 8) then
		return false
	end
	if not finite(snapshot.cash) or snapshot.cash < 0 or not finite(snapshot.menace) or snapshot.menace < 0 then
		return false
	end
	if not validateMap(snapshot.ownedItems, function(value) return value == true end) then
		return false
	end
	if not validateMap(snapshot.sabotageCharges, nonNegativeInteger) then
		return false
	end
	if snapshot.houseLevel ~= nil and snapshot.houseLevel ~= 1 and snapshot.houseLevel ~= 2 then return false end
	if snapshot.houseUpgradeCostCash ~= nil and (not positiveInteger(snapshot.houseUpgradeCostCash) or snapshot.houseUpgradeCostCash >= 2^53) then return false end
	if snapshot.activityId ~= nil and type(snapshot.activityId) ~= "string" then return false end
	if snapshot.activeItemId ~= nil and type(snapshot.activeItemId) ~= "string" then return false end
	if snapshot.protection ~= nil then
		if type(snapshot.protection) ~= "table" or type(snapshot.protection.kind) ~= "string" or not finite(snapshot.protection.endsAt) then
			return false
		end
	end
	if type(snapshot.competition) ~= "table" or not VALID_PHASE[snapshot.competition.phase] then
		return false
	end
	return true
end

local function normalize(snapshot: any): State
	local ready = snapshot.ready == true
	local state: State = {
		revision = snapshot.revision,
		ready = ready,
		plotId = ready and snapshot.plotId or nil,
		cash = ready and snapshot.cash or 0,
		incomeBonus = if ready and nonNegativeInteger(snapshot.incomeBonus) then snapshot.incomeBonus else 0,
		houseLevel = if ready and snapshot.houseLevel == 2 then 2 else 1,
		houseUpgradeCostCash = if ready then snapshot.houseUpgradeCostCash else nil,
		menace = ready and snapshot.menace or 0,
		ownedItems = ready and cleanOwned(snapshot.ownedItems) or {},
		sabotageCharges = ready and cleanCharges(snapshot.sabotageCharges) or {},
		activityId = ready and snapshot.activityId or nil,
		activeItemId = ready and snapshot.activeItemId or nil,
		protection = ready and copyProtection(snapshot.protection) or nil,
		competition = ready and copyCompetition(snapshot.competition) or { phase = "idle" },
	}
	return state
end

local function copyState(state: State): State
	return {
		revision = state.revision,
		ready = state.ready,
		plotId = state.plotId,
		cash = state.cash,
		incomeBonus = state.incomeBonus,
		houseLevel = state.houseLevel,
		houseUpgradeCostCash = state.houseUpgradeCostCash,
		menace = state.menace,
		ownedItems = cleanOwned(state.ownedItems),
		sabotageCharges = cleanCharges(state.sabotageCharges),
		activityId = state.activityId,
		activeItemId = state.activeItemId,
		protection = copyProtection(state.protection),
		competition = copyCompetition(state.competition),
	}
end

function StateStore.new(): any
	local self = setmetatable({}, StateStore)
	self.revision = -1
	self.state = normalize({
		revision = -1,
		ready = false,
		cash = 0,
		menace = 0,
		ownedItems = {},
		sabotageCharges = {},
		competition = { phase = "idle" },
	})
	self.listeners = {}
	self.destroyed = false
	return self
end

function StateStore:apply(snapshot: any): boolean
	if self.destroyed or not validSnapshot(snapshot) or snapshot.revision <= self.revision then
		return false
	end
	self.revision = snapshot.revision
	self.state = normalize(snapshot)
	for _, listener in ipairs(self.listeners) do
		local ok, err = pcall(listener, copyState(self.state))
		if not ok then warn("[UI] state listener failed: " .. tostring(err)) end
	end
	return true
end

function StateStore:get(): State
	return copyState(self.state)
end

function StateStore:isReady(): boolean
	return self.state.ready == true
end

function StateStore:subscribe(listener: (State) -> ()): () -> ()
	if type(listener) ~= "function" or self.destroyed then return function() end end
	table.insert(self.listeners, listener)
	return function()
		local index = table.find(self.listeners, listener)
		if index then table.remove(self.listeners, index) end
	end
end

function StateStore:protectionRemaining(now: number): number
	local protection = self.state.protection
	if not protection or not protection.endsAt then return 0 end
	return math.max(0, protection.endsAt - now)
end

function StateStore:charges(itemId: string?): number
	if type(itemId) ~= "string" then return 0 end
	return self.state.sabotageCharges[itemId] or 0
end

function StateStore:owns(itemId: string?): boolean
	if type(itemId) ~= "string" then return false end
	return self.state.ownedItems[itemId] == true
end

function StateStore:destroy()
	self.destroyed = true
	table.clear(self.listeners)
end

return StateStore
