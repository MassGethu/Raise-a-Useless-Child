--!strict
-- Economy-side normalization for Integration-owned gameplay config.
-- Flat keys and an optional config.economy table are accepted so Integration
-- can keep one shared Config.lua without coupling it to this implementation.

local Config = {}

export type ResolvedConfig = {
	starterCash: number,
	starterMenace: number,
	baseIncomeCash: number,
	baseIncomeInterval: number,
	autosaveInterval: number,
	loadRetryCount: number,
	saveRetryCount: number,
	retryDelay: number,
	leaseSeconds: number,
	maxCash: number,
	maxMenace: number,
	maxCharges: number,
	maxBaseStat: number,
	maxGrantIds: number,
	loadLockTimeout: number,
	storeName: string,
	persistenceMode: string,
	persistenceReason: string,
	leaseWaitSeconds: number,
	grantRetentionSeconds: number,
	starterBaseStats: { [string]: number },
}

local DEFAULT_STATS = {
	intelligence = 0,
	gaming = 0,
	fitness = 0,
	happiness = 0,
	chaos = 0,
}

local function finite(value: any): number?
	if type(value) ~= "number" then
		return nil
	end
	if value ~= value or value == math.huge or value == -math.huge then
		return nil
	end
	return value
end

local function numberFrom(
	economy: any,
	root: any,
	key: string,
	default: number,
	minimum: number?,
	maximum: number?
): number
	local value = finite(economy[key])
	if value == nil then
		value = finite(root[key])
	end
	if value == nil then
		value = default
	end
	local resolved: number = value or default
	if minimum ~= nil and resolved < minimum then
		resolved = minimum
	end
	if maximum ~= nil and resolved > maximum then
		resolved = maximum
	end
	return resolved
end

local function integerFrom(
	economy: any,
	root: any,
	key: string,
	default: number,
	minimum: number,
	maximum: number
): number
	return math.floor(numberFrom(economy, root, key, default, minimum, maximum) + 0.5)
end

local function stringFrom(economy: any, root: any, key: string, default: string): string
	local value = economy[key]
	if type(value) ~= "string" or value == "" then
		value = root[key]
	end
	if type(value) ~= "string" or value == "" then
		return default
	end
	return value
end

local function copyStats(source: any, maximum: number): { [string]: number }
	local stats = {}
	for key, _default in pairs(DEFAULT_STATS) do
		local value = 0
		if type(source) == "table" then
			local candidate = finite(source[key])
			if candidate ~= nil and candidate >= 0 then
				value = math.min(candidate, maximum)
			end
		end
		if type(key) == "string" then
			stats[key] = value
		end
	end
	return stats
end

function Config.resolve(rawConfig: any, isStudio: boolean, placeId: number?): ResolvedConfig
	local root = type(rawConfig) == "table" and rawConfig or {}
	local economy = type(root.economy) == "table" and root.economy or root
	local persistence = type(root.persistence) == "table" and root.persistence or {}

	-- Requested mode: "durable", "volatile" or anything else for automatic.
	local requested = persistence.mode
	if type(requested) ~= "string" then
		requested = economy.persistenceMode
	end
	if type(requested) ~= "string" then
		requested = root.persistenceMode
	end
	if persistence.durable == true or economy.durable == true then
		requested = "durable"
	end

	-- Studio stays volatile unless the owner's designated test place opts in:
	-- persistence.mode = "durable", persistence.testPlaceId = that place and
	-- test.allowDurableSaves = true. Live servers save durably unless the
	-- config explicitly asks for volatile mode.
	local test = type(root.test) == "table" and root.test or {}
	local testPlaceId = finite(persistence.testPlaceId) or 0
	local currentPlaceId = finite(placeId) or 0
	local mode
	local reason
	if isStudio then
		local designated = testPlaceId > 0 and currentPlaceId == testPlaceId and test.allowDurableSaves == true
		if requested == "durable" and designated then
			mode = "durable"
			reason = "designated Studio test place"
		else
			mode = "volatile"
			reason = if requested == "durable" then "Studio durable request refused: not the designated test place" else "Studio default"
		end
	else
		if requested == "volatile" then
			mode = "volatile"
			reason = "explicit volatile config"
		else
			mode = "durable"
			reason = "live server default"
		end
	end

	local baseIncomeInterval = numberFrom(economy, root, "baseIncomeInterval", 5, 0.25, 3600)
	local autosaveInterval = numberFrom(economy, root, "autosaveInterval", 30, 1, 3600)
	local leaseSeconds = numberFrom(economy, root, "leaseSeconds", 300, 10, 86400)
	local maxBaseStat = numberFrom(economy, root, "maxBaseStat", 1e6, 1, 1e12)
	local starterStats = copyStats(economy.starterBaseStats or root.starterBaseStats, maxBaseStat)

	-- Currency counters are integers in Schema v1. Normalize tunables too,
	-- so income and caps cannot produce balances that change on save/reload.
	return {
		starterCash = integerFrom(economy, root, "starterCash", 100, 0, 1e12),
		starterMenace = integerFrom(economy, root, "starterMenace", 0, 0, 1e12),
		baseIncomeCash = integerFrom(economy, root, "baseIncomeCash", 5, 0, 1e12),
		baseIncomeInterval = baseIncomeInterval,
		autosaveInterval = autosaveInterval,
		loadRetryCount = integerFrom(economy, root, "loadRetryCount", 3, 0, 10),
		saveRetryCount = integerFrom(economy, root, "saveRetryCount", 3, 0, 10),
		retryDelay = numberFrom(economy, root, "retryDelay", 0.5, 0, 10),
		leaseSeconds = math.max(leaseSeconds, autosaveInterval * 2),
		maxCash = integerFrom(economy, root, "maxCash", 1e12, 1, 1e15),
		maxMenace = integerFrom(economy, root, "maxMenace", 1e9, 1, 1e15),
		maxCharges = integerFrom(economy, root, "maxCharges", 99, 1, 1e6),
		maxBaseStat = maxBaseStat,
		maxGrantIds = integerFrom(economy, root, "maxGrantIds", 2048, 1, 1e6),
		loadLockTimeout = numberFrom(economy, root, "loadLockTimeout", 15, 1, 120),
		storeName = stringFrom(economy, root, "storeName", "RaiseAUselessChild_v1"),
		persistenceMode = mode,
		persistenceReason = reason,
		leaseWaitSeconds = numberFrom(economy, root, "leaseWaitSeconds", 6, 0, 30),
		grantRetentionSeconds = numberFrom(economy, root, "grantRetentionSeconds", 900, 1, 86400),
		starterBaseStats = starterStats,
	}
end

Config.DEFAULT_STATS = DEFAULT_STATS

return Config
