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

function Config.resolve(overrides)
	local cfg = {}
	for key, value in Config.DEFAULTS do
		cfg[key] = value
	end

	if type(overrides) == "table" then
		for key, value in overrides do
			if cfg[key] == nil or type(value) == type(cfg[key]) then
				cfg[key] = value
			end
		end
	end

	return cfg
end

-- Returns a sanitized copy of a stat table, filling gaps from BASE_STATS.
function Config.sanitizeStats(source, cfg)
	local stats = {}
	for _, key in Config.STAT_KEYS do
		local value = type(source) == "table" and source[key] or nil
		if type(value) ~= "number" or value ~= value then
			value = Config.BASE_STATS[key]
		end
		stats[key] = math.clamp(value, cfg.statMin, cfg.statMax)
	end
	return stats
end

return Config
