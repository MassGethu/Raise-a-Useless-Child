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

-- Extra Cash per payout tick (every baseIncomeInterval) while an item is the
-- stored activeItemId. Textbook brings a new player from 5 to 13 Cash per
-- 5 seconds immediately after the first purchase. Provisional.
Config.itemIncome = {
	textbook = 8,
	art_kit = 10,
	piggy_bank = 12,
	toy_car = 14,
	cooking_equipment = 16,
	dumbbells = 18,
	microphone = 20,
	smartphone = 24,
	telescope = 30,
	computer = 40,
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
	benefitStatKeys = { "intelligence", "gaming", "fitness", "happiness" },

	-- Provisional charge limits. Economy.maxCharges bounds the profile;
	-- this bounds how many charges one purchase session may stockpile.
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
	productionIntervalSeconds = 600,
	announceSeconds = 10,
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

local multiplayerSabotage = {}
for sabotageId, seconds in (Config.sabotage.durations :: { [string]: number }) do
	multiplayerSabotage[sabotageId] = {
		effectId = sabotageId,
		disruptionSeconds = seconds,
		benefits = {
			minor = {
				benefitId = sabotageId,
				statKey = Config.sabotage.benefits.minor.statKey,
				delta = Config.sabotage.benefits.minor.delta,
			},
			major = {
				benefitId = sabotageId,
				statKey = Config.sabotage.benefits.major.statKey,
				delta = Config.sabotage.benefits.major.delta,
			},
		},
	}
end

local multiplayerDefences = {}
for defenceId, seconds in (Config.defence.durations :: { [string]: number }) do
	multiplayerDefences[defenceId] = { durationSeconds = seconds }
end

local multiplayerCompetitions = {}
for competitionId, definition in (Config.competition.types :: { [string]: any }) do
	multiplayerCompetitions[competitionId] = {
		statKey = definition.statKey,
		cashReward = Config.competition.rewards.winnerCash,
		menaceReward = Config.competition.rewards.winnerMenace,
	}
end

Config.multiplayer = {
	attackRangeStuds = ATTACK_RANGE,
	attackerCooldownSeconds = ATTACKER_COOLDOWN,
	victimCooldownSeconds = VICTIM_COOLDOWN,
	starterProtectionSeconds = STARTER_PROTECTION,
	maxDisruptionSeconds = MAX_DISRUPTION,
	pairRewardWindowSeconds = ROLLING_CAP_WINDOW,
	pairRewardLimit = ROLLING_CAP_HITS,
	disruptiveMenaceReward = DISRUPTIVE_MENACE,
	-- Placeholders replaced below once Config.test is defined.
	competitionIntervalSeconds = Config.competition.productionIntervalSeconds,
	competitionAnnouncementSeconds = Config.competition.announceSeconds,
	outcomeWeights = {
		disruption = WEIGHT_DISRUPTION,
		minor_benefit = WEIGHT_MINOR,
		major_benefit = WEIGHT_MAJOR,
	},
	sabotage = multiplayerSabotage,
	defences = multiplayerDefences,
	competitions = multiplayerCompetitions,
}

-- ---------------------------------------------------------------------------
-- Persistence
-- ---------------------------------------------------------------------------

Config.persistence = {
	-- Studio defaults to volatile. A published test place must set
	-- mode = "durable" and durable = true to exercise DataStore writes.
	mode = "volatile",
	durable = false,
}

Config.persistenceMode = Config.persistence.mode

-- ---------------------------------------------------------------------------
-- Test switches (server-only; never enable forced outcomes in production)
-- ---------------------------------------------------------------------------

Config.test = {
	-- Force every eligible attempt into one outcome:
	-- "disruption" | "minor_benefit" | "major_benefit" | nil for weighted rolls.
	forceOutcome = nil,
	-- Convenience alias used by sabotage tests: "minor" | "major" | nil.
	-- When set it overrides forceOutcome.
	forceBackfire = nil,
	-- Disable starter protection so a fresh test client can be attacked at once.
	disableStarterProtection = false,
	-- Short competitions: 60-second interval with a 10-second announcement.
	shortCompetitions = true,
	competitionIntervalSeconds = 60,
	announcementSeconds = 10,
	-- Volatile saves: no DataStore reads or writes; profiles reset each session.
	volatileSaves = true,
	-- Set only in the owner's authorized durable test place.
	allowDurableSaves = false,
	-- Seconds of disruption used when forceOutcome = "disruption".
	forcedDisruptionSeconds = 8,
}

-- One source per timing: short Studio competitions use Config.test values,
-- otherwise the production cadence from Config.competition applies.
local multiplayerTuning = Config.multiplayer :: any
if (Config.test :: any).shortCompetitions then
	multiplayerTuning.competitionIntervalSeconds =
		(Config.test :: any).competitionIntervalSeconds
	multiplayerTuning.competitionAnnouncementSeconds =
		(Config.test :: any).announcementSeconds
end

-- Multiplayer accepts testOverrides.forceOutcome only in Studio. Wire it after
-- Config.test exists so the default stays nil in production.
if (Config.test :: any).forceOutcome ~= nil then
	(Config.multiplayer :: any).testOverrides = {
		forceOutcome = (Config.test :: any).forceOutcome,
	}
end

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

-- Returns a copy of Config with `overrides` merged in. Overrides that change a
-- key's type are ignored so a malformed test config cannot break a service.
function Config.resolve(overrides: { [string]: any }?): { [string]: any }
	if type(overrides) ~= "table" then
		return deepMerge(Config :: any, {})
	end
	return deepMerge(Config :: any, overrides)
end

-- Returns the disruption seconds for a sabotage id, clamped to the contract
-- ceiling. Unknown ids fall back to the ceiling.
function Config.disruptionSeconds(sabotageId: string): number
	local raw = Config.sabotage.durations[sabotageId]
	local seconds = if type(raw) == "number" then raw else MAX_DISRUPTION
	return math.clamp(seconds, 0, MAX_DISRUPTION)
end

-- Returns the active seconds for a defence id, or nil for an unknown id.
function Config.defenceDuration(defenceId: string): number?
	local raw = Config.defence.durations[defenceId]
	return if type(raw) == "number" then raw else nil
end

-- Returns extra Cash per payout for an active item id, or 0.
function Config.itemIncomeFor(itemId: string?): number
	if type(itemId) ~= "string" then
		return 0
	end
	local raw = Config.itemIncome[itemId]
	return if type(raw) == "number" then raw else 0
end

return table.freeze(Config)
