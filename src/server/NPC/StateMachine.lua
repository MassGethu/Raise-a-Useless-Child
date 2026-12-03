--!nonstrict
-- NPC/StateMachine.lua
-- Pure selection logic: given stats and the equipped item, decide what the
-- child does next. No Instances, no services, so it can be unit-tested from
-- the Studio command bar through DevTests without a running server.

local Activities = require(script.Parent.Activities)
local ActivityToken = require(script.Parent.ActivityToken)
local StateMachine = {}

-- Builds the weighted candidate list. Kept separate from choose() so tests can
-- assert that chaos actually reweights behaviour instead of trusting a random draw.
function StateMachine.candidates(stats, activeItemId, cfg)
	local candidates = {}
	local chaosFactor = 1 + (math.clamp(stats.chaos or 0, 0, 100) / 100) * cfg.chaosWeightBonus

	for _, id in Activities.BASE_IDS do
		local activity = Activities.get(id)
		candidates[#candidates + 1] = {
			activity = activity,
			weight = (activity.weight or cfg.baseActivityWeight) * chaosFactor,
		}
	end

	local preferred = activeItemId and Activities.forItem(activeItemId)
	if preferred then
		candidates[#candidates + 1] = {
			activity = preferred,
			weight = cfg.preferredActivityWeight,
		}
	end

	return candidates
end

-- Unhappy children idle more; happy ones move more. Small, visible, configurable.
function StateMachine.weightsForHappiness(candidates, stats)
	local happiness = math.clamp(stats.happiness or 50, 0, 100)
	local mopeFactor = 1 + (1 - happiness / 100) * 1.5
	local bounceFactor = 0.5 + (happiness / 100)

	for _, candidate in candidates do
		if candidate.activity.id == "idle" then
			candidate.weight = candidate.weight * mopeFactor
		elseif candidate.activity.id == "wander" then
			candidate.weight = candidate.weight * bounceFactor
		end
	end

	return candidates
end

function StateMachine.choose(rng, stats, activeItemId, cfg)
	local candidates = StateMachine.weightsForHappiness(StateMachine.candidates(stats, activeItemId, cfg), stats)

	local total = 0
	for _, candidate in candidates do
		total = total + candidate.weight
	end

	if total <= 0 then
		return Activities.get("idle")
	end

	local roll = rng:NextNumber() * total
	local running = 0
	for _, candidate in candidates do
		running = running + candidate.weight
		if roll <= running then
			return candidate.activity
		end
	end

	return candidates[#candidates].activity
end

function StateMachine.durationFor(rng, activity, cfg)
	local range = activity.duration or cfg.activityDuration
	local low = range[1] or cfg.activityDuration.min
	local high = range[2] or cfg.activityDuration.max
	return rng:NextNumber(low, high)
end

-- Action-context lifecycle. These additions do not alter the existing
-- selection API; Controller/A3 action code can use them without importing the
-- registry directly.
function StateMachine.issue(context, actionId)
	return ActivityToken.issue(context, actionId)
end

function StateMachine.current(context)
	return ActivityToken.current(context)
end

function StateMachine.invalidate(context, expectedToken)
	return ActivityToken.invalidate(context, expectedToken)
end

return StateMachine
