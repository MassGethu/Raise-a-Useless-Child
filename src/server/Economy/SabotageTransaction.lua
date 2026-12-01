--!strict
-- Proposed additive server-only transaction. Integration review: GitHub issue #10.
-- No callbacks, yielding work, or NPC operations are allowed in this module.
local Transaction = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function Transaction.commit(attacker: any, target: any, plan: any, config: any, free: boolean): (boolean, string, number?)
	if type(plan) ~= "table" or type(plan.transactionId) ~= "string"
		or #plan.transactionId == 0 or #plan.transactionId > 128 then
		return false, "INVALID_REQUEST", nil
	end
	local prefix = "sabotage:" .. attacker.session.id .. ":"
	if string.sub(plan.transactionId, 1, #prefix) ~= prefix
		or not string.match(string.sub(plan.transactionId, #prefix + 1), "^[1-9]%d*$") then
		return false, "INVALID_REQUEST", nil
	end
	local disruption = plan.outcome == "disruption"
	local benefit = plan.outcome == "minor_benefit" or plan.outcome == "major_benefit"
	if not disruption and not benefit then return false, "INVALID_REQUEST", nil end
	if attacker.grants[plan.transactionId] then return false, "DUPLICATE", nil end
	if attacker.grantCount >= config.maxGrantIds then return false, "RATE_LIMITED", nil end

	local charge = attacker.profile.sabotageCharges[plan.itemId] or 0
	if not free and (not finite(charge) or charge < 1 or charge % 1 ~= 0) then
		return false, "NO_CHARGE", nil
	end
	local menace, updated = nil, nil
	if disruption then
		if not finite(plan.menace) or plan.menace < 0 or plan.menace % 1 ~= 0
			or plan.statKey ~= nil or plan.delta ~= nil then
			return false, "INVALID_REQUEST", nil
		end
		menace = math.min(config.maxMenace, attacker.profile.menace + plan.menace)
	else
		if plan.menace ~= nil and plan.menace ~= 0 then return false, "INVALID_REQUEST", nil end
		if type(plan.statKey) ~= "string" or not finite(plan.delta) or plan.delta < 0 then
			return false, "INVALID_REQUEST", nil
		end
		local current = target.profile.baseStats[plan.statKey]
		if not finite(current) or current < 0 then return false, "UNAVAILABLE", nil end
		updated = math.min(config.maxBaseStat, current + plan.delta)
	end

	-- Every rejectable operation is above this boundary. Both profiles and the
	-- dedup receipt become authoritative before any publish/presentation callback.
	if not free then attacker.profile.sabotageCharges[plan.itemId] = charge - 1 end
	attacker.grants[plan.transactionId] = true
	attacker.grantCount += 1
	attacker.dirty = true
	if disruption then
		attacker.profile.menace = menace
	else
		target.profile.baseStats[plan.statKey] = updated
		target.dirty = true
	end
	return true, "OK", updated
end

return table.freeze(Transaction)
