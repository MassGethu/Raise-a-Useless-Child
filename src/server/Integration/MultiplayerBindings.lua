--!strict
-- Derive B3/B4's constructor view from Integration's canonical config once.
-- No network/config reads, hidden outcome overrides, or tuning work in mutations.
local Bindings = {}

function Bindings.resolve(deps: any, isStudio: boolean): any
	local result = table.clone(deps)
	local source = deps.config
	local config = table.clone(source)
	local sabotage = table.clone(source.sabotage)
	sabotage.attackRange = source.sabotage.range
	sabotage.disruptiveGrant = source.sabotage.disruptiveMenaceGrant
	sabotage.pairWindow = source.sabotage.rollingCap.window
	sabotage.pairRewardCap = source.sabotage.rollingCap.hits
	sabotage.weights = table.clone(source.sabotage.outcomeWeights)
	config.sabotage = sabotage
	config.starterProtectionSeconds = source.starterProtection
	if isStudio and source.test.disableStarterProtection then config.starterProtectionSeconds = 0 end
	config.defences = {}
	for id, duration in pairs(source.defence.durations) do
		config.defences[id] = { durationSeconds = duration }
	end
	local competition = source.competition
	config.competitions = {
		intervalSeconds = competition.productionIntervalSeconds,
		announcementSeconds = competition.announceSeconds,
		rewards = {},
	}
	if isStudio and source.test.shortCompetitions then
		config.competitions.intervalSeconds = source.test.competitionIntervalSeconds
		config.competitions.announcementSeconds = source.test.announcementSeconds
	end
	for id in pairs(competition.types) do
		config.competitions.rewards[id] = {
			cash = competition.rewards.winnerCash,
			menace = competition.rewards.winnerMenace,
		}
	end
	result.config = config

	-- The real NPC accepts stable sabotage IDs for both reactions. Resolve all
	-- tunable timings/benefits here instead of altering B3's independent stubs.
	local minor, major = source.sabotage.benefits.minor, source.sabotage.benefits.major
	assert(minor.statKey == major.statKey, "B3 requires one benefit stat per sabotage descriptor")
	result.sabotageEffects = {}
	for id, duration in pairs(source.sabotage.durations) do
		result.sabotageEffects[id] = table.freeze({
			effectId = id, benefitId = id, duration = duration,
			statKey = minor.statKey, minorDelta = minor.delta, majorDelta = major.delta,
		})
	end
	if isStudio then
		local forced = source.test.forceOutcome
		if source.test.forceBackfire == "minor" then forced = "minor_benefit"
		elseif source.test.forceBackfire == "major" then forced = "major_benefit" end
		if forced ~= nil then
			local weights = sabotage.weights
			local total = weights.disruption + weights.minor_benefit + weights.major_benefit
			local before, weight = 0, weights.disruption
			if forced == "minor_benefit" then before, weight = weights.disruption, weights.minor_benefit
			elseif forced == "major_benefit" then before, weight = weights.disruption + weights.minor_benefit, weights.major_benefit
			else assert(forced == "disruption", "Unknown Studio-only forced outcome") end
			assert(total > 0 and weight > 0, "Forced outcome must have a positive configured weight")
			local selectedRoll = (before + weight / 2) / total
			result.roll = function() return selectedRoll end
		end
	end
	return result
end

return table.freeze(Bindings)
