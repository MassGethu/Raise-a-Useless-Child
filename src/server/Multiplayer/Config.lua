--!nonstrict
-- Integration owns the values consumed here and supplies them as
-- config.multiplayer. This module validates the shape without duplicating balance defaults.
-- Integrated defaults (all values are server-authoritative):
-- attackRangeStuds=12, attackerCooldownSeconds=15, victimCooldownSeconds=20,
-- starterProtectionSeconds=30, maxDisruptionSeconds=8,
-- pairRewardWindowSeconds=120, pairRewardLimit=2, disruptiveMenaceReward=5,
-- competitionIntervalSeconds=60, competitionAnnouncementSeconds=10,
-- outcomeWeights={disruption=70, minor_benefit=25, major_benefit=5}.
-- sabotage entries are suspicious_candy(8s), gaming_console(6s), drum_kit(5s),
-- fake_homework(7s), and toy_monkey(4s); each has effectId equal to its ID,
-- minor benefit {benefitId=ID, statKey="gaming", delta=2}, and major benefit
-- {benefitId=ID, statKey="gaming", delta=6}.
-- defences are door_lock(45s), guard_dog(60s), and shield(25s).
-- competitions are maths_exam(statKey="intelligence", cashReward=50,
-- menaceReward=10) and gaming_tournament(statKey="gaming", cashReward=50,
-- menaceReward=10).
-- Shape: sabotage[id] = { effectId, disruptionSeconds, benefits = { minor =
-- { benefitId, statKey, delta }, major = { benefitId, statKey, delta } } };
-- defences[id] = { durationSeconds }; competitions[id] = { statKey,
-- cashReward, menaceReward }. Optional Studio-only testOverrides =
-- { forceOutcome = "disruption" | "minor_benefit" | "major_benefit" }.

local OutcomeResolver = require(script.Parent.OutcomeResolver)

local Config = {}

Config.SABOTAGE_IDS = {
	"suspicious_candy",
	"gaming_console",
	"drum_kit",
	"fake_homework",
	"toy_monkey",
}

Config.DEFENCE_IDS = { "door_lock", "guard_dog", "shield" }
Config.COMPETITION_IDS = { "maths_exam", "gaming_tournament" }
Config.STAT_KEYS = {
	intelligence = true,
	gaming = true,
	fitness = true,
	happiness = true,
	chaos = true,
}

local function isFinite(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function requirePositiveNumber(value, label)
	assert(isFinite(value) and value > 0, label .. " must be a finite positive number")
end

local function requireNonNegativeInteger(value, label)
	assert(isFinite(value) and value >= 0 and value % 1 == 0, label .. " must be a non-negative integer")
end

local function requireText(value, label)
	assert(type(value) == "string" and #value > 0, label .. " must be a non-empty string")
end

local function requireBenefit(benefit, label)
	assert(type(benefit) == "table", label .. " must be configured")
	requireText(benefit.benefitId, label .. ".benefitId")
	assert(Config.STAT_KEYS[benefit.statKey] == true, label .. ".statKey must be a supported child stat")
	requirePositiveNumber(benefit.delta, label .. ".delta")
end

function Config.validate(rootConfig, isStudio)
	assert(type(rootConfig) == "table", "Integration must supply a config table")
	local tuning = rootConfig.multiplayer
	assert(type(tuning) == "table", "Integration must supply config.multiplayer")

	requirePositiveNumber(tuning.attackRangeStuds, "config.multiplayer.attackRangeStuds")
	requirePositiveNumber(tuning.attackerCooldownSeconds, "config.multiplayer.attackerCooldownSeconds")
	requirePositiveNumber(tuning.victimCooldownSeconds, "config.multiplayer.victimCooldownSeconds")
	requirePositiveNumber(tuning.starterProtectionSeconds, "config.multiplayer.starterProtectionSeconds")
	requirePositiveNumber(tuning.maxDisruptionSeconds, "config.multiplayer.maxDisruptionSeconds")
	requirePositiveNumber(tuning.pairRewardWindowSeconds, "config.multiplayer.pairRewardWindowSeconds")
	requireNonNegativeInteger(tuning.pairRewardLimit, "config.multiplayer.pairRewardLimit")
	assert(tuning.pairRewardLimit > 0, "config.multiplayer.pairRewardLimit must be positive")
	requireNonNegativeInteger(tuning.disruptiveMenaceReward, "config.multiplayer.disruptiveMenaceReward")
	requirePositiveNumber(tuning.competitionIntervalSeconds, "config.multiplayer.competitionIntervalSeconds")
	requirePositiveNumber(tuning.competitionAnnouncementSeconds, "config.multiplayer.competitionAnnouncementSeconds")
	assert(tuning.competitionAnnouncementSeconds < tuning.competitionIntervalSeconds,
		"competitionAnnouncementSeconds must be shorter than competitionIntervalSeconds")

	local weightsValid, totalWeight = OutcomeResolver.validate(tuning.outcomeWeights)
	assert(weightsValid and totalWeight > 0, "config.multiplayer.outcomeWeights must define positive weights for all outcomes")

	assert(type(tuning.sabotage) == "table", "config.multiplayer.sabotage must be a table")
	for _, sabotageId in ipairs(Config.SABOTAGE_IDS) do
		local action = tuning.sabotage[sabotageId]
		assert(type(action) == "table", "Missing Multiplayer tuning for sabotage " .. sabotageId)
		requireText(action.effectId, sabotageId .. ".effectId")
		requirePositiveNumber(action.disruptionSeconds, sabotageId .. ".disruptionSeconds")
		assert(action.disruptionSeconds <= tuning.maxDisruptionSeconds,
			sabotageId .. ".disruptionSeconds exceeds maxDisruptionSeconds")
		assert(type(action.benefits) == "table", sabotageId .. ".benefits must be configured")
		requireBenefit(action.benefits.minor, sabotageId .. ".benefits.minor")
		requireBenefit(action.benefits.major, sabotageId .. ".benefits.major")
	end

	assert(type(tuning.defences) == "table", "config.multiplayer.defences must be a table")
	for _, defenceId in ipairs(Config.DEFENCE_IDS) do
		local defence = tuning.defences[defenceId]
		assert(type(defence) == "table", "Missing Multiplayer tuning for defence " .. defenceId)
		requirePositiveNumber(defence.durationSeconds, defenceId .. ".durationSeconds")
	end

	assert(type(tuning.competitions) == "table", "config.multiplayer.competitions must be a table")
	for _, competitionId in ipairs(Config.COMPETITION_IDS) do
		local competition = tuning.competitions[competitionId]
		assert(type(competition) == "table", "Missing Multiplayer tuning for competition " .. competitionId)
		assert(Config.STAT_KEYS[competition.statKey] == true,
			competitionId .. ".statKey must be a supported child stat")
		requireNonNegativeInteger(competition.cashReward, competitionId .. ".cashReward")
		requireNonNegativeInteger(competition.menaceReward, competitionId .. ".menaceReward")
	end

	local testOverrides = tuning.testOverrides
	if testOverrides ~= nil then
		assert(type(testOverrides) == "table", "testOverrides must be a table")
		for key in pairs(testOverrides) do
			assert(key == "forceOutcome", "Unknown Multiplayer test override: " .. tostring(key))
		end
		if testOverrides.forceOutcome ~= nil then
			assert(isStudio == true, "Multiplayer test overrides are only allowed in Studio")
			assert(OutcomeResolver.isOutcome(testOverrides.forceOutcome), "forceOutcome is not a supported outcome")
		end
	end

	return tuning
end

return Config
