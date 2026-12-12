--!strict
-- Config.lua
-- Server-only gameplay tuning for Raise a Useless Child.
--
-- Integration injects this table as `config` into every service `init(deps)`.
-- It is never replicated. Prices and IDs live in src/shared/Catalog.lua; this
-- file holds timings, rewards, limits, income and test switches.
--
-- Layout:
--   Flat economy keys at the root (starterCash, baseIncomeCash, ...) because
--   Economy/Config.resolve reads `config.economy` and then falls back to the
--   root table. Adding a config.economy copy would only create drift.
--   Grouped tables: npc, sabotage, defence, competition, persistence, test.
--   Config.itemIncome  item id -> extra Cash per payout while equipped
--   Config.resolve(overrides)  deep, type-checked merge for tests
--
-- Values marked FROZEN come from docs/CONTRACTS.md "Initial server tunables"
-- and must not change. Every other number is provisional tuning that
-- Integration may rebalance after playtesting.

local Config = {}

-- ---------------------------------------------------------------------------
-- Frozen contract tunables (docs/CONTRACTS.md)
-- ---------------------------------------------------------------------------

local STARTER_CASH = 100 -- FROZEN
local STARTER_MENACE = 0 -- FROZEN
local BASE_INCOME_CASH = 5 -- FROZEN
local BASE_INCOME_INTERVAL = 5 -- FROZEN, seconds
local ATTACK_RANGE = 12 -- FROZEN, studs
local ATTACKER_COOLDOWN = 15 -- FROZEN, seconds
local VICTIM_COOLDOWN = 20 -- FROZEN, seconds
local STARTER_PROTECTION = 30 -- FROZEN, seconds
local MAX_DISRUPTION = 8 -- FROZEN, seconds, contract ceiling
local DISRUPTIVE_MENACE = 5 -- FROZEN, Menace per disruptive hit
local WEIGHT_DISRUPTION = 70 -- FROZEN
local WEIGHT_MINOR = 25 -- FROZEN
local WEIGHT_MAJOR = 5 -- FROZEN
local ROLLING_CAP_HITS = 2 -- FROZEN, rewarded hits
local ROLLING_CAP_WINDOW = 120 -- FROZEN, seconds

-- ---------------------------------------------------------------------------
-- Economy (flat root keys, read by Economy/Config.resolve)
-- ---------------------------------------------------------------------------

-- After buying the textbook, 75 uninterrupted $6 payouts fund Level 2.
Config.houseUpgradeCostCash = 500
Config.equipCooldownSeconds = 2

Config.starterCash = STARTER_CASH
Config.starterMenace = STARTER_MENACE
Config.baseIncomeCash = BASE_INCOME_CASH
Config.baseIncomeInterval = BASE_INCOME_INTERVAL

-- Provisional: save cadence and retry budget.
Config.autosaveInterval = 30
Config.loadRetryCount = 3
Config.saveRetryCount = 3
Config.retryDelay = 0.5
Config.leaseSeconds = 300
Config.loadLockTimeout = 15

-- Provisional: generous ceilings; the MVP never approaches them.
Config.maxCash = 1e12
Config.maxMenace = 1e9
Config.maxCharges = 99 -- stored charges per sabotage id
Config.maxBaseStat = 1e6
Config.maxGrantIds = 2048

Config.storeName = "RaiseAUselessChild_v1"

-- Provisional starter child stats. Matches NPC/Config.BASE_STATS so the first
-- spawn is identical whether or not Economy supplies baseStats.
Config.starterBaseStats = {
	intelligence = 10,
	gaming = 10,
	fitness = 10,
	happiness = 50,
	chaos = 10,
}

-- Extra Cash per tick while equipped. A disruption pauses only this bonus.
Config.itemIncome = {
	textbook = 1,
	art_kit = 2,
	piggy_bank = 3,
	toy_car = 4,
	cooking_equipment = 5,
	dumbbells = 6,
	microphone = 7,
	smartphone = 8,
	telescope = 9,
	computer = 10,
}

-- ---------------------------------------------------------------------------
-- NPC overrides (consumed by NPC/Config.resolve as config.npc)
-- ---------------------------------------------------------------------------

Config.npc = {
	maxDisruption = MAX_DISRUPTION, -- FROZEN ceiling, per-effect durations clamp to it
	tickRate = 20,
	statMin = 0,
	statMax = 100,
	labelEnabled = true,
	publishOnActivityChange = true,
}

-- ---------------------------------------------------------------------------
-- Sabotage and defences (consumed by Multiplayer)
-- ---------------------------------------------------------------------------

Config.attackRange = ATTACK_RANGE
Config.attackerCooldown = ATTACKER_COOLDOWN
Config.victimCooldown = VICTIM_COOLDOWN
Config.starterProtection = STARTER_PROTECTION
Config.maxDisruption = MAX_DISRUPTION
Config.disruptiveMenaceGrant = DISRUPTIVE_MENACE

Config.sabotage = {
	range = ATTACK_RANGE, -- FROZEN, studs, server-measured
	attackerCooldown = ATTACKER_COOLDOWN, -- FROZEN, seconds, attacker -> any victim
	victimCooldown = VICTIM_COOLDOWN, -- FROZEN, seconds, any attacker -> victim
	starterProtection = STARTER_PROTECTION, -- FROZEN, seconds after first ready
	maxDisruption = MAX_DISRUPTION, -- FROZEN, seconds
	disruptiveMenaceGrant = DISRUPTIVE_MENACE, -- FROZEN, disruptive outcome only

	-- FROZEN weights. Applied backfires consume the attempt and award zero
	-- Menace (docs/CONTRACTS.md).
	outcomeWeights = {
		disruption = WEIGHT_DISRUPTION,
		minor_benefit = WEIGHT_MINOR,
		major_benefit = WEIGHT_MAJOR,
	},

	-- FROZEN rolling attacker/victim cap, on top of victim spacing.
	rollingCap = {
		hits = ROLLING_CAP_HITS,
		window = ROLLING_CAP_WINDOW,
	},

	-- Provisional disruption seconds per sabotage id. Clamped to maxDisruption.
	durations = {
		suspicious_candy = 8,
		gaming_console = 6,
		drum_kit = 5,
		fake_homework = 7,
		toy_monkey = 4,
	},

	-- Provisional: backfire benefits. `statKey` is the permanent base stat
	-- raised through Economy.increaseBaseStat; NPC shows the reaction for
	-- npc.benefitHold seconds.
	benefits = {
		minor = { statKey = "gaming", delta = 2 },
		major = { statKey = "gaming", delta = 6 },
	},
	benefitStatKeys = {
		suspicious_candy = "intelligence",
		gaming_console = "gaming",
		drum_kit = "happiness",
		fake_homework = "intelligence",
		toy_monkey = "fitness",
	},

	-- Provisional charge limits. Economy.maxCharges bounds the profile;
	-- this proposed lower cap is not consumed by the pinned Economy service.
	maxChargesPerSabotage = 5,
	freeSabotageId = "suspicious_candy",
}

Config.defence = {
	-- Provisional active seconds per defence, session-only. Door lock and
	-- guard dog block an eligible attempt while active; shield also clears
	-- current disruption.
	durations = {
		door_lock = 45,
		guard_dog = 60,
		shield = 25,
	},
	blocks = {
		door_lock = true,
		guard_dog = true,
		shield = true,
	},
	clearsDisruption = {
		door_lock = false,
		guard_dog = false,
		shield = true,
	},
}

-- ---------------------------------------------------------------------------
-- Competitions (consumed by Multiplayer)
-- ---------------------------------------------------------------------------

Config.competition = {
	-- Production cadence only. Short test cadence lives in Config.test and is
	-- applied to Config.multiplayer after Config.test is defined.
	productionIntervalSeconds = 180,
	announceSeconds = 35,
	practiceBonus = 3,
	minimumEntrants = 1,
	rotation = { "maths_exam", "gaming_tournament" },
	types = {
		maths_exam = {
			typeId = "maths_exam",
			label = "Maths Exam",
			statKey = "intelligence",
		},
		gaming_tournament = {
			typeId = "gaming_tournament",
			label = "Gaming Tournament",
			statKey = "gaming",
		},
	},
	-- Provisional single winner reward. Ties break by lowest user ID.
	rewards = {
		winnerCash = 50,
		winnerMenace = 10,
	},
}

-- ---------------------------------------------------------------------------
-- Multiplayer section (consumed by Multiplayer/Config.validate)
-- ---------------------------------------------------------------------------
-- Multiplayer reads its own camelCase shape: config.multiplayer. Every value
-- is derived from the frozen constants and the grouped tables above so the
-- two views cannot drift. Integration owns this mapping.

local isStudio = game:GetService("RunService"):IsStudio()
local function projectMultiplayer(source: { [string]: any }): { [string]: any }
	local short = isStudio and source.test.shortCompetitions == true
	local multiplayerSabotage = {}
	for sabotageId, seconds in (source.sabotage.durations :: { [string]: number }) do
		multiplayerSabotage[sabotageId] = {
			effectId = sabotageId,
			disruptionSeconds = seconds,
			benefits = {
				minor = {
					benefitId = sabotageId,
					statKey = source.sabotage.benefitStatKeys[sabotageId] or source.sabotage.benefits.minor.statKey,
					delta = source.sabotage.benefits.minor.delta,
				},
				major = {
					benefitId = sabotageId,
					statKey = source.sabotage.benefitStatKeys[sabotageId] or source.sabotage.benefits.major.statKey,
					delta = source.sabotage.benefits.major.delta,
				},
			},
		}
	end

	local multiplayerDefences = {}
	for defenceId, seconds in (source.defence.durations :: { [string]: number }) do
		multiplayerDefences[defenceId] = { durationSeconds = seconds }
	end

	local multiplayerCompetitions = {}
	for competitionId, definition in (source.competition.types :: { [string]: any }) do
		multiplayerCompetitions[competitionId] = {
			statKey = definition.statKey,
			cashReward = source.competition.rewards.winnerCash,
			menaceReward = source.competition.rewards.winnerMenace,
		}
	end

	return {
		attackRangeStuds = source.sabotage.range,
		attackerCooldownSeconds = source.sabotage.attackerCooldown,
		victimCooldownSeconds = source.sabotage.victimCooldown,
		starterProtectionSeconds = source.sabotage.starterProtection,
		maxDisruptionSeconds = source.sabotage.maxDisruption,
		pairRewardWindowSeconds = source.sabotage.rollingCap.window,
		pairRewardLimit = source.sabotage.rollingCap.hits,
		disruptiveMenaceReward = source.sabotage.disruptiveMenaceGrant,
		-- Only Studio may select the short cadence.
		competitionIntervalSeconds = if short then source.test.competitionIntervalSeconds else source.competition.productionIntervalSeconds,
		competitionAnnouncementSeconds = if short then source.test.announcementSeconds else source.competition.announceSeconds,
		outcomeWeights = {
			disruption = source.sabotage.outcomeWeights.disruption,
			minor_benefit = source.sabotage.outcomeWeights.minor_benefit,
			major_benefit = source.sabotage.outcomeWeights.major_benefit,
		},
		sabotage = multiplayerSabotage,
		defences = multiplayerDefences,
		competitions = multiplayerCompetitions,
	}
end

-- ---------------------------------------------------------------------------
-- Persistence
-- ---------------------------------------------------------------------------

Config.persistence = {
	-- "auto": Studio is volatile and live servers save durably.
	-- Durable Studio tests need all three: mode = "durable", testPlaceId set
	-- to the owner's designated test place, and test.allowDurableSaves = true.
	mode = "auto",
	testPlaceId = 0, -- owner fills in the designated test place ID
}
Config.persistenceMode = Config.persistence.mode

-- ---------------------------------------------------------------------------
-- Lifecycle
-- ---------------------------------------------------------------------------
Config.lifecycle = {
	-- BindToClose allows 30 seconds; leave headroom for the save retries.
	shutdownTimeoutSeconds = 20,
}

-- ---------------------------------------------------------------------------
-- Test switches (server-only). Forced outcomes and fake rewards live in the
-- scratch harness, never in production source.
-- ---------------------------------------------------------------------------
Config.test = {
	-- Short competitions in Studio only: 60-second interval, 10-second notice.
	shortCompetitions = true,
	competitionIntervalSeconds = 60,
	announcementSeconds = 10,
	-- Set only in the owner's designated durable test place.
	allowDurableSaves = false,
}

-- One source per timing: Studio uses the short Config.test values, and live
-- servers always use the production cadence from Config.competition.
Config.multiplayer = projectMultiplayer(Config :: any)

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

local function deepMerge(base: { [string]: any }, overrides: { [string]: any }): { [string]: any }
	local merged: { [string]: any } = {}
	for key, value in base do
		if type(value) == "table" then
			merged[key] = deepMerge(value, {})
		else
			merged[key] = value
		end
	end
	for key, value in overrides do
		local current = merged[key]
		if type(current) == "table" and type(value) == "table" then
			merged[key] = deepMerge(current, value)
		elseif current == nil or type(current) == type(value) then
			merged[key] = value
		end
	end
	return merged
end

-- Bind dot-call accessors to their owning config, never the original module.
local function bindHelpers(c: { [string]: any })
	c.disruptionSeconds = function(id: string): number
		local seconds = c.sabotage.durations[id]
		local cap = math.clamp(c.sabotage.maxDisruption, 0, MAX_DISRUPTION)
		return math.clamp(if type(seconds) == "number" then seconds else cap, 0, cap)
	end
	c.defenceDuration = function(id: string): number?
		return c.defence.durations[id]
	end
	c.itemIncomeFor = function(id: string?): number
		return if id then c.itemIncome[id] or 0 else 0
	end
end

-- The grouped fields are canonical. Legacy root aliases can still be overridden.
local aliases: { [string]: string } = {
	attackRange = "range", attackerCooldown = "attackerCooldown", victimCooldown = "victimCooldown",
	starterProtection = "starterProtection", maxDisruption = "maxDisruption", disruptiveMenaceGrant = "disruptiveMenaceGrant",
}
function Config.resolve(overrides: { [string]: any }?): { [string]: any }
	local opts: { [string]: any } = if type(overrides) == "table" then overrides else {}
	local resolved = deepMerge(Config :: any, opts)
	local sabotage: { [string]: any } = if type(opts.sabotage) == "table" then opts.sabotage :: any else {}
	for alias, field in aliases do
		if type(sabotage[field]) ~= "number" and type(opts[alias]) == "number" then
			resolved.sabotage[field] = opts[alias]
		end
		resolved[alias] = resolved.sabotage[field]
	end
	resolved.npc.maxDisruption = resolved.sabotage.maxDisruption
	if type(opts.persistenceMode) == "string" and not (type(opts.persistence) == "table" and type(opts.persistence.mode) == "string") then
		resolved.persistence.mode = opts.persistenceMode
	end
	resolved.persistenceMode = resolved.persistence.mode
	local tuning = projectMultiplayer(resolved)
	-- Explicit B-shaped scratch overrides take priority for that consumer only.
	resolved.multiplayer = if type(opts.multiplayer) == "table" then deepMerge(tuning, opts.multiplayer :: any) else tuning
	bindHelpers(resolved)
	return resolved
end

bindHelpers(Config :: any)
return table.freeze(Config)
