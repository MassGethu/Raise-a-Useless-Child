--!strict

local OutcomeResolver = {}

local OUTCOMES = { "disruption", "minor_benefit", "major_benefit" }
local OUTCOME_SET = {
	disruption = true,
	minor_benefit = true,
	major_benefit = true,
}

function OutcomeResolver.isOutcome(value: any): boolean
	return type(value) == "string" and OUTCOME_SET[value] == true
end

function OutcomeResolver.validate(weights: any): (boolean, number)
	if type(weights) ~= "table" then
		return false, 0
	end

	local total = 0
	for key, value in pairs(weights) do
		if not OUTCOME_SET[key] or type(value) ~= "number" or value ~= value or value < 0 or value == math.huge then
			return false, 0
		end
	end

	for _, outcome in ipairs(OUTCOMES) do
		local weight = weights[outcome]
		if type(weight) ~= "number" or weight ~= weight or weight < 0 or weight == math.huge then
			return false, 0
		end
		total += weight
	end
	if total == math.huge then
		return false, 0
	end

	return total > 0, total
end

function OutcomeResolver.resolve(weights: any, randomUnit: (() -> number)?, forcedOutcome: string?): (string?, string?)
	if forcedOutcome ~= nil then
		if not OutcomeResolver.isOutcome(forcedOutcome) then
			return nil, "INVALID_OUTCOME"
		end
		return forcedOutcome, nil
	end

	local weightsValid, totalWeight = OutcomeResolver.validate(weights)
	if not weightsValid then
		return nil, "INVALID_WEIGHTS"
	end

	local sample = if randomUnit then randomUnit() else math.random()
	if type(sample) ~= "number" or sample ~= sample or sample < 0 or sample > 1 then
		return nil, "INVALID_RANDOM_SAMPLE"
	end
	if sample == 1 then
		sample = 1 - 1e-12
	end

	local threshold = sample * totalWeight
	local cumulative = 0
	local lastWeightedOutcome: string? = nil
	for _, outcome in ipairs(OUTCOMES) do
		local weight = weights[outcome]
		if weight > 0 then
			lastWeightedOutcome = outcome
			cumulative += weight
			if threshold < cumulative then
				return outcome, nil
			end
		end
	end

	return lastWeightedOutcome, nil
end

return OutcomeResolver
