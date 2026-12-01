--!strict

local Outcomes = {}

type Outcome = "disruption" | "minor_benefit" | "major_benefit"
type Session = {
	id: string,
}

local function isFiniteNumber(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end

	return value == value and value ~= math.huge and value ~= -math.huge
end

function Outcomes.choose(weights: {[string]: unknown}?, roll: unknown): Outcome?
	if type(weights) ~= "table" or not isFiniteNumber(roll) or roll < 0 or roll >= 1 then
		return nil
	end

	local disruption = weights.disruption
	local minorBenefit = weights.minor_benefit
	local majorBenefit = weights.major_benefit
	if not isFiniteNumber(disruption)
		or not isFiniteNumber(minorBenefit)
		or not isFiniteNumber(majorBenefit)
		or disruption < 0
		or minorBenefit < 0
		or majorBenefit < 0 then
		return nil
	end

	local total = disruption + minorBenefit + majorBenefit
	if not isFiniteNumber(total) or total <= 0 then
		return nil
	end

	local weightedRoll = roll * total
	if weightedRoll < disruption then
		return "disruption"
	end
	if weightedRoll < disruption + minorBenefit then
		return "minor_benefit"
	end
	return "major_benefit"
end

function Outcomes.grantId(session: Session?, sequence: unknown): string?
	if type(session) ~= "table" or type(session.id) ~= "string" or session.id == "" then
		return nil
	end
	if not isFiniteNumber(sequence) or sequence < 1 or sequence % 1 ~= 0 then
		return nil
	end

	return string.format("sabotage:%s:%d", session.id, sequence)
end

return Outcomes
