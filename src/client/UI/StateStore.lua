--!strict
-- Holds the latest server snapshot. Pure Lua: no Roblox services, so it can be
-- unit-tested with the Luau CLI.
--
-- Contract rules enforced here:
--  * revisions increase per client, and stale snapshots are ignored
--  * a pre-ready snapshot has ready=false, zero balances and empty maps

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
	menace: number,
	ownedItems: { [string]: boolean },
	sabotageCharges: { [string]: number },
	activityId: string?,
	activeItemId: string?,
	protection: Protection?,
	competition: Competition,
}

local function cleanBooleanMap(source: any): { [string]: boolean }
	local result: { [string]: boolean } = {}
	if type(source) ~= "table" then
		return result
	end
	for key, value in source do
		if type(key) == "string" and value == true then
			result[key] = true
		end
	end
	return result
end

local function cleanCountMap(source: any): { [string]: number }
	local result: { [string]: number } = {}
	if type(source) ~= "table" then
		return result
	end
	for key, value in source do
		local count = tonumber(value)
		if type(key) == "string" and count and count > 0 then
			result[key] = math.floor(count)
		end
	end
	return result
end

local function normalize(snapshot: any): State
	local revision = tonumber(snapshot.revision) or 0
	local state: State = {
		revision = revision,
		ready = snapshot.ready == true,
		cash = math.max(0, math.floor(tonumber(snapshot.cash) or 0)),
		menace = math.max(0, math.floor(tonumber(snapshot.menace) or 0)),
		ownedItems = cleanBooleanMap(snapshot.ownedItems),
		sabotageCharges = cleanCountMap(snapshot.sabotageCharges),
		competition = { phase = "idle" },
	}
	local plotId = tonumber(snapshot.plotId)
	if plotId then
		state.plotId = math.floor(plotId)
	end
	if type(snapshot.activityId) == "string" then
		state.activityId = snapshot.activityId
	end
	if type(snapshot.activeItemId) == "string" then
		state.activeItemId = snapshot.activeItemId
	end
	if type(snapshot.protection) == "table" then
		local endsAt = tonumber(snapshot.protection.endsAt)
		if endsAt then
			state.protection = {
				kind = type(snapshot.protection.kind) == "string" and snapshot.protection.kind or nil,
				endsAt = endsAt,
			}
		end
	end
	if type(snapshot.competition) == "table" then
		local phase = snapshot.competition.phase
		if phase == "idle" or phase == "announced" or phase == "resolved" then
			state.competition = {
				phase = phase,
				eventId = type(snapshot.competition.eventId) == "string" and snapshot.competition.eventId or nil,
				typeId = type(snapshot.competition.typeId) == "string" and snapshot.competition.typeId or nil,
				endsAt = tonumber(snapshot.competition.endsAt),
				winnerUserId = tonumber(snapshot.competition.winnerUserId),
			}
		end
	end
	return state
end

function StateStore.new(): any
	local self = setmetatable({}, StateStore)
	self.revision = -1
	self.state = normalize({ revision = -1 })
	self.listeners = {}
	return self
end

-- Returns true when the snapshot was accepted.
function StateStore:apply(snapshot: any): boolean
	if type(snapshot) ~= "table" then
		return false
	end
	local revision = tonumber(snapshot.revision)
	if not revision or revision <= self.revision then
		return false
	end
	self.revision = revision
	self.state = normalize(snapshot)
	for _, listener in table.clone(self.listeners) do
		local ok, err = pcall(listener, self.state)
		if not ok then
			warn("[UI] state listener failed: " .. tostring(err))
		end
	end
	return true
end

function StateStore:get(): State
	return self.state
end

function StateStore:isReady(): boolean
	return self.state.ready == true
end

function StateStore:subscribe(listener: (State) -> ()): () -> ()
	table.insert(self.listeners, listener)
	return function()
		local index = table.find(self.listeners, listener)
		if index then
			table.remove(self.listeners, index)
		end
	end
end

function StateStore:protectionRemaining(now: number): number
	local protection = self.state.protection
	if not protection or not protection.endsAt then
		return 0
	end
	return math.max(0, protection.endsAt - now)
end

function StateStore:charges(itemId: string?): number
	if type(itemId) ~= "string" then
		return 0
	end
	return self.state.sabotageCharges[itemId] or 0
end

function StateStore:owns(itemId: string?): boolean
	if type(itemId) ~= "string" then
		return false
	end
	return self.state.ownedItems[itemId] == true
end

return StateStore
