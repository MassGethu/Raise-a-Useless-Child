--!strict
-- Schema v1. Progression fields are sanitized here; lease metadata is nested
-- under _lease so it never becomes part of the profile schema.

local Catalog = require(script.Parent.Catalog)

local Schema = {}

Schema.VERSION = 1
Schema.STAT_KEYS = { "intelligence", "gaming", "fitness", "happiness", "chaos" }

export type Profile = {
	schemaVersion: number,
	cash: number,
	houseLevel: number,
	menace: number,
	ownedItems: { [string]: boolean },
	sabotageCharges: { [string]: number },
	activeItemId: string?,
	baseStats: { [string]: number },
}

local function finiteNumber(value: any): number?
	if type(value) ~= "number" then
		return nil
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return nil
	end
	return value
end

local function clamp(value: number, minimum: number, maximum: number): number
	return math.max(minimum, math.min(maximum, value))
end

local function integer(value: any, default: number, minimum: number, maximum: number): number
	local numberValue = finiteNumber(value)
	if numberValue == nil then
		return default
	end
	return math.floor(clamp(numberValue, minimum, maximum) + 0.5)
end

local function boundedNumber(value: any, default: number, minimum: number, maximum: number): number
	local numberValue = finiteNumber(value)
	if numberValue == nil then
		return default
	end
	return clamp(numberValue, minimum, maximum)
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

local function sanitizeItems(raw: any, view: Catalog.View): { [string]: boolean }
	local items = {}
	if type(raw) ~= "table" then
		return items
	end
	for id, owned in pairs(raw) do
		if type(id) == "string" and owned == true and Catalog.lookup(view, id) ~= nil then
			local entry = Catalog.lookup(view, id)
			if entry ~= nil and entry.kind == "item" then
				items[id] = true
			end
		end
	end
	return items
end

local function sanitizeCharges(raw: any, view: Catalog.View, maxCharges: number): { [string]: number }
	local charges = {}
	if type(raw) ~= "table" then
		return charges
	end
	for id, count in pairs(raw) do
		if type(id) == "string" then
			local entry = Catalog.lookup(view, id)
			if entry ~= nil and entry.kind == "sabotage" and not Catalog.isFreeSabotage(entry) then
				local value = integer(count, 0, 0, maxCharges)
				if value > 0 then
					charges[id] = value
				end
			end
		end
	end
	return charges
end

local function sanitizeStats(raw: any, maxBaseStat: number): { [string]: number }
	local stats = {}
	for _, key in ipairs(Schema.STAT_KEYS) do
		local value = 0
		if type(raw) == "table" then
			-- Base stats are bounded numbers, not currency counters. Preserve
			-- finite fractional values from valid legacy v1 profiles.
			value = boundedNumber(raw[key], 0, 0, maxBaseStat)
		end
		stats[key] = value
	end
	return stats
end

function Schema.newProfile(config: any, view: Catalog.View): Profile
	local stats = {}
	for _, key in ipairs(Schema.STAT_KEYS) do
		stats[key] = boundedNumber(config.starterBaseStats[key], 0, 0, config.maxBaseStat)
	end
	return {
		schemaVersion = Schema.VERSION,
		cash = clamp(config.starterCash, 0, config.maxCash),
		houseLevel = 1,
		menace = clamp(config.starterMenace, 0, config.maxMenace),
		ownedItems = {},
		sabotageCharges = {},
		activeItemId = nil,
		baseStats = stats,
	}
end

function Schema.sanitize(raw: any, config: any, view: Catalog.View): (Profile?, string?)
	if type(raw) ~= "table" then
		return nil, "INVALID_DATA"
	end
	if raw.schemaVersion ~= Schema.VERSION then
		return nil, "INCOMPATIBLE_VERSION"
	end

	local items = sanitizeItems(raw.ownedItems, view)
	local charges = sanitizeCharges(raw.sabotageCharges, view, config.maxCharges)
	local activeItemId = raw.activeItemId
	if type(activeItemId) ~= "string" or not items[activeItemId] then
		activeItemId = nil
	end

	return {
		schemaVersion = Schema.VERSION,
		cash = integer(raw.cash, 0, 0, config.maxCash),
		houseLevel = if raw.houseLevel == 2 then 2 else 1,
		menace = integer(raw.menace, 0, 0, config.maxMenace),
		ownedItems = items,
		sabotageCharges = charges,
		activeItemId = activeItemId,
		baseStats = sanitizeStats(raw.baseStats, config.maxBaseStat),
	}, nil
end

function Schema.copy(profile: Profile): Profile
	return {
		schemaVersion = Schema.VERSION,
		cash = profile.cash,
		houseLevel = if profile.houseLevel == 2 then 2 else 1,
		menace = profile.menace,
		ownedItems = copyMap(profile.ownedItems),
		sabotageCharges = copyMap(profile.sabotageCharges),
		activeItemId = profile.activeItemId,
		baseStats = copyMap(profile.baseStats),
	}
end

function Schema.serialize(profile: Profile): any
	return Schema.copy(profile)
end

function Schema.withLease(profile: Profile, sessionId: string, expiresAt: number): any
	local record = Schema.serialize(profile)
	record._lease = {
		sessionId = sessionId,
		untilTime = expiresAt,
	}
	return record
end

function Schema.lease(record: any): any
	if type(record) ~= "table" then
		return nil
	end
	return record._lease
end

return Schema
