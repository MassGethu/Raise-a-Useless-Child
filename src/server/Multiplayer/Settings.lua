--!strict
-- Proposed optional Integration Config.sabotage shape. Missing fields use frozen v1 values.
local Settings = {}
local defaults = table.freeze({
	attackRange = 12,
	attackerCooldown = 15,
	victimCooldown = 20,
	starterProtection = 30,
	maxDisruption = 8,
	disruptiveGrant = 5,
	pairWindow = 120,
	pairRewardCap = 2,
})

local function finite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function Settings.resolve(config)
	local overrides = if type(config) == "table" and type(config.sabotage) == "table" then config.sabotage else {}
	local result = {}
	for key, default in pairs(defaults) do
		local value = overrides[key]
		if value == nil then value = default end
		assert(finite(value) and value >= 0, "Invalid sabotage setting: " .. key)
		result[key] = value
	end
	assert(result.attackRange > 0 and result.maxDisruption > 0 and result.maxDisruption <= 8, "Invalid sabotage bounds")
	assert(result.pairWindow > 0 and result.pairRewardCap >= 1 and result.pairRewardCap % 1 == 0, "Invalid sabotage pair cap")
	assert(result.disruptiveGrant % 1 == 0, "Sabotage Menace grant must be an integer")
	local source = overrides.weights or { disruption = 70, minor_benefit = 25, major_benefit = 5 }
	assert(type(source) == "table", "Invalid sabotage weights")
	local weights = {}
	local total = 0
	for _, key in ipairs({ "disruption", "minor_benefit", "major_benefit" }) do
		local value = source[key]
		assert(finite(value) and value >= 0, "Invalid sabotage outcome weight: " .. key)
		weights[key] = value
		total += value
	end
	assert(finite(total) and total > 0, "Sabotage weights must have a finite positive sum")
	result.weights = table.freeze(weights)
	return table.freeze(result)
end

return Settings
