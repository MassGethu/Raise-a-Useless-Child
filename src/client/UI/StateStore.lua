--!strict

local StateStore = {}

local VALID_COMPETITION_PHASES = {
	idle = true,
	announced = true,
	resolved = true,
}

local function isFiniteNumber(value)
	return type(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

local function isNonNegativeNumber(value)
	return isFiniteNumber(value) and value >= 0
end

local function isNonNegativeInteger(value)
	return isFiniteNumber(value) and value >= 0 and math.floor(value) == value
end

local function isPositiveInteger(value)
	return isNonNegativeInteger(value) and value >= 1
end

local function isOptionalString(value)
	return value == nil or type(value) == "string"
end

local function copyMap(map)
	local result = {}
	for key, value in pairs(map) do
		result[key] = value
	end
	return result
end

local function copyProtection(protection)
	if protection == nil then
		return nil
	end

	return {
		kind = protection.kind,
		endsAt = protection.endsAt,
	}
end

local function copyCompetition(competition)
	local result = {
		phase = competition.phase,
	}

	if competition.eventId ~= nil then
		result.eventId = competition.eventId
	end
	if competition.typeId ~= nil then
		result.typeId = competition.typeId
	end
	if competition.endsAt ~= nil then
		result.endsAt = competition.endsAt
	end
	if competition.winnerUserId ~= nil then
		result.winnerUserId = competition.winnerUserId
	end

	return result
end

local function copySnapshot(snapshot)
	local result = {
		revision = snapshot.revision,
		ready = snapshot.ready,
		cash = snapshot.cash,
		menace = snapshot.menace,
		ownedItems = copyMap(snapshot.ownedItems),
		sabotageCharges = copyMap(snapshot.sabotageCharges),
		competition = copyCompetition(snapshot.competition),
	}

	if snapshot.plotId ~= nil then
		result.plotId = snapshot.plotId
	end
	if snapshot.activityId ~= nil then
		result.activityId = snapshot.activityId
	end
	if snapshot.activeItemId ~= nil then
		result.activeItemId = snapshot.activeItemId
	end
	if snapshot.protection ~= nil then
		result.protection = copyProtection(snapshot.protection)
	end

	return result
end

local function isValidMap(map, valueValidator)
	if type(map) ~= "table" then
		return false
	end

	for key, value in pairs(map) do
		if type(key) ~= "string" or not valueValidator(value) then
			return false
		end
	end

	return true
end

local function isValidCompetition(competition)
	if type(competition) ~= "table" then
		return false
	end
	if type(competition.phase) ~= "string" or not VALID_COMPETITION_PHASES[competition.phase] then
		return false
	end
	if competition.eventId ~= nil and type(competition.eventId) ~= "string" then
		return false
	end
	if competition.typeId ~= nil and type(competition.typeId) ~= "string" then
		return false
	end
	if competition.endsAt ~= nil and not isFiniteNumber(competition.endsAt) then
		return false
	end
	if competition.winnerUserId ~= nil and (not isFiniteNumber(competition.winnerUserId)
		or competition.winnerUserId == 0 or math.floor(competition.winnerUserId) ~= competition.winnerUserId) then
		return false
	end

	return true
end

local function isValidProtection(protection)
	if protection == nil then
		return true
	end
	if type(protection) ~= "table" then
		return false
	end
	if type(protection.kind) ~= "string" then
		return false
	end
	if not isFiniteNumber(protection.endsAt) then
		return false
	end

	return true
end

local function isValidSnapshot(snapshot)
	if type(snapshot) ~= "table" then
		return false
	end
	if not isNonNegativeInteger(snapshot.revision) then
		return false
	end
	if type(snapshot.ready) ~= "boolean" then
		return false
	end
	if snapshot.plotId ~= nil and (not isPositiveInteger(snapshot.plotId) or snapshot.plotId > 6) then
		return false
	end
	if not isNonNegativeNumber(snapshot.cash) or not isNonNegativeNumber(snapshot.menace) then
		return false
	end
	if not isValidMap(snapshot.ownedItems, function(value)
		return value == true
	end) then
		return false
	end
	if not isValidMap(snapshot.sabotageCharges, isNonNegativeInteger) then
		return false
	end
	if not isOptionalString(snapshot.activityId) or not isOptionalString(snapshot.activeItemId) then
		return false
	end
	if not isValidProtection(snapshot.protection) then
		return false
	end
	if not isValidCompetition(snapshot.competition) then
		return false
	end

	return true
end

local function initialSnapshot()
	return {
		revision = -1,
		ready = false,
		cash = 0,
		menace = 0,
		ownedItems = {},
		sabotageCharges = {},
		competition = {
			phase = "idle",
		},
	}
end

function StateStore.new()
	local self = {
		state = initialSnapshot(),
		subscribers = {},
		destroyed = false,
	}

	function self:get()
		return copySnapshot(self.state)
	end

	function self:apply(snapshot)
		if self.destroyed or not isValidSnapshot(snapshot) or snapshot.revision <= self.state.revision then
			return false
		end

		local nextState = copySnapshot(snapshot)
		self.state = nextState

		local subscribers = copyMap(self.subscribers)
		for _, subscription in ipairs(subscribers) do
			if subscription.active then
				pcall(subscription.callback, copySnapshot(nextState))
			end
		end

		return true
	end

	function self:subscribe(callback)
		if self.destroyed or type(callback) ~= "function" then
			return function() end
		end

		local subscription = {
			callback = callback,
			active = true,
		}
		table.insert(self.subscribers, subscription)

		return function()
			if subscription.active then
				subscription.active = false
			end
		end
	end

	function self:destroy()
		if self.destroyed then
			return
		end

		self.destroyed = true
		for _, subscription in ipairs(self.subscribers) do
			subscription.active = false
		end
		table.clear(self.subscribers)
	end

	return self
end

return StateStore
