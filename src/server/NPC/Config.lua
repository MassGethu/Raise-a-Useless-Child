--!nonstrict
-- NPC/Config.lua
-- Default tunables for the child NPC engine.
--
-- Integration owns src/server/Integration/Config.lua. Anything placed there as
-- config.npc = { ... } overrides the matching key below. These defaults keep the
-- engine runnable before that file exists, so the NPC workstream never blocks
-- on Integration wiring.

local Config = {}

-- Used only when Economy supplies no baseStats (for example a volatile profile).
Config.BASE_STATS = {
	intelligence = 10,
	gaming = 10,
	fitness = 10,
	happiness = 50,
	chaos = 10,
}

Config.STAT_KEYS = { "intelligence", "gaming", "fitness", "happiness", "chaos" }

Config.DEFAULTS = {
	-- Simulation
	tickRate = 20, -- controller updates per second, one shared Heartbeat loop
	maxChildren = 8, -- hard ceiling; the MVP needs six

	-- Activities
	activityDuration = { min = 4, max = 9 },
	baseActivityWeight = 3,
	preferredActivityWeight = 9, -- weight of the activity unlocked by the equipped item
	chaosWeightBonus = 1.5, -- chaotic activities gain weight as chaos rises

	-- Motion
	wanderSpeed = 7, -- studs per second, applied to an anchored root
	turnSpeed = 6, -- facing lerp per second
	wanderPadding = 1.5, -- keep this far inside the plot Bounds part
	waypointHold = { min = 1.0, max = 2.5 },
	defaultWanderRadius = 4, -- used when the plot supplies no Bounds part
	groundOffset = 3, -- root height above the ChildSpawn marker
	stallTimeout = 2, -- seconds without progress before a waypoint is dropped

	-- Effects
	maxDisruption = 8, -- seconds, contract ceiling
	reactionFlash = true,
	majorBenefitDelta = 6, -- compatibility for old untiered +2/+6 benefit IDs
	benefitHold = 3.5, -- seconds a backfire reaction stays visible

	-- Stats
	statMin = 0,
	statMax = 100,
	happinessDecay = 0.05, -- per second, keeps idle children visibly mopey
	chaosDecay = 0.15, -- per second

	-- Growth and persistence
	statGrowthEnabled = true, -- runtime growth during activities
	persistGrowth = true, -- forward growth to Economy.increaseBaseStat when present

	-- Presentation
	labelEnabled = true,
	publishOnActivityChange = true,
}

function Config.isFiniteNumber(n)
	return type(n)=="number" and n==n and math.abs(n)<math.huge
end

-- Current table-valued settings are flat numeric ranges. Copy their containers
-- so resolved runtime settings cannot mutate defaults or caller overrides.
local function copyValue(value)
	return if type(value) == "table" then table.clone(value) else value
end

function Config.resolve(overrides)
	local cfg = {}
	for key, value in Config.DEFAULTS do
		cfg[key] = copyValue(value)
	end

	if type(overrides) == "table" then
		for key, value in overrides do
			if cfg[key] ~= nil and type(value) == type(cfg[key]) and (type(value) ~= "number" or Config.isFiniteNumber(value)) then
				cfg[key] = copyValue(value)
			end
		end
	end

	cfg.statMin=math.clamp(cfg.statMin,0,100)
	cfg.statMax=math.clamp(cfg.statMax,cfg.statMin,100)
	cfg.tickRate=math.clamp(cfg.tickRate,1,60)
	cfg.maxDisruption=math.clamp(cfg.maxDisruption,0,8)
	cfg.majorBenefitDelta=math.max(0.001,cfg.majorBenefitDelta)
	-- Successful backfires must remain visible for at least one default tick.
	cfg.benefitHold=math.max(0.05,cfg.benefitHold)
	return cfg
end

-- Returns a sanitized copy of a stat table, filling gaps from BASE_STATS.
function Config.sanitizeStats(source, cfg)
	local stats = {}
	for _, key in Config.STAT_KEYS do
		local value = type(source) == "table" and source[key] or nil
		if not Config.isFiniteNumber(value) then
			value = Config.BASE_STATS[key]
		end
		stats[key] = math.clamp(value, cfg.statMin, cfg.statMax)
	end
	return stats
end

return Config
