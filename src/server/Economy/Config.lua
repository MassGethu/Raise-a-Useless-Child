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

local function copyStats(source: any): { [string]: number }
	local stats = {}
	for key, _default in pairs(DEFAULT_STATS) do
		local value = 0
		if type(source) == "table" then
			local candidate = finite(source[key])
			if candidate ~= nil and candidate >= 0 then
				value = candidate
			end
		end
		if type(key) == "string" then
			stats[key] = value
		end
	end
	return stats
end

function Config.resolve(rawConfig: any, isStudio: boolean): ResolvedConfig
	local root = type(rawConfig) == "table" and rawConfig or {}
	local economy = type(root.economy) == "table" and root.economy or root
	local persistence = type(root.persistence) == "table" and root.persistence or {}

	local mode = persistence.mode
	if type(mode) ~= "string" then
		mode = economy.persistenceMode
	end
	if type(mode) ~= "string" then
		mode = root.persistenceMode
	end
	if mode ~= "durable" and mode ~= "volatile" then
		mode = if isStudio then "volatile" else "durable"
	end
	if persistence.durable == true or economy.durable == true then
		mode = "durable"
	end

	local starterStats = copyStats(economy.starterBaseStats or root.starterBaseStats)
	local baseIncomeInterval = numberFrom(economy, root, "baseIncomeInterval", 5, 0.25, 3600)
	local autosaveInterval = numberFrom(economy, root, "autosaveInterval", 30, 1, 3600)
	local leaseSeconds = numberFrom(economy, root, "leaseSeconds", 300, 10, 86400)

	return {
		starterCash = numberFrom(economy, root, "starterCash", 100, 0, 1e12),
		starterMenace = numberFrom(economy, root, "starterMenace", 0, 0, 1e12),
		baseIncomeCash = numberFrom(economy, root, "baseIncomeCash", 5, 0, 1e12),
		baseIncomeInterval = baseIncomeInterval,
		autosaveInterval = autosaveInterval,
		loadRetryCount = integerFrom(economy, root, "loadRetryCount", 3, 0, 10),
		saveRetryCount = integerFrom(economy, root, "saveRetryCount", 3, 0, 10),
		retryDelay = numberFrom(economy, root, "retryDelay", 0.5, 0, 10),
		leaseSeconds = math.max(leaseSeconds, autosaveInterval * 2),
		maxCash = numberFrom(economy, root, "maxCash", 1e12, 1, 1e15),
		maxMenace = numberFrom(economy, root, "maxMenace", 1e9, 1, 1e15),
		maxCharges = integerFrom(economy, root, "maxCharges", 99, 1, 1e6),
		maxBaseStat = numberFrom(economy, root, "maxBaseStat", 1e6, 1, 1e12),
		maxGrantIds = integerFrom(economy, root, "maxGrantIds", 2048, 1, 1e6),
		loadLockTimeout = numberFrom(economy, root, "loadLockTimeout", 15, 1, 120),
		storeName = stringFrom(economy, root, "storeName", "RaiseAUselessChild_v1"),
		persistenceMode = mode,
		starterBaseStats = starterStats,
	}
end

Config.DEFAULT_STATS = DEFAULT_STATS

return Config
