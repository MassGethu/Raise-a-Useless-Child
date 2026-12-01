--!strict
-- Integration owns the real Config. These are v1-compatible fallbacks, not prices.
-- Read once per instance; no ConfigService/network work occurs in mutations.
local Settings = {}

local DEFAULT_DURATIONS: { [string]: number } = { door_lock = 30, guard_dog = 45, shield = 20 }
table.freeze(DEFAULT_DURATIONS)
local TYPE_IDS = table.freeze({ "maths_exam", "gaming_tournament" })

function Settings.finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function positive(value: any, fallback: number, maximum: number): number
	if not Settings.finite(value) or value <= 0 then
		return fallback
	end
	return math.min(value, maximum)
end

local function nonnegative(value: any, fallback: number, maximum: number): number
	if not Settings.finite(value) or value < 0 then
		return fallback
	end
	return math.min(value, maximum)
end

function Settings.resolve(config: any): any
	config = if type(config) == "table" then config else {}
	local rawDefences = if type(config.defences) == "table" then config.defences else {}
	local durations = {}
	for id, fallback in pairs(DEFAULT_DURATIONS) do
		local entry = rawDefences[id]
		local duration = if type(entry) == "table" then entry.durationSeconds else nil
		if duration == nil then
			durations[id] = fallback
		elseif Settings.finite(duration) and duration > 0 and duration <= 3600 then
			durations[id] = duration
		end -- Explicit invalid duration disables that purchase before Economy is called.
	end

	local raw = if type(config.competitions) == "table" then config.competitions else {}
	local interval = positive(raw.intervalSeconds, 600, 86400)
	local announcement = math.min(positive(raw.announcementSeconds, 10, 3600), interval / 2)
	local rewards = {}
	local rawRewards = if type(raw.rewards) == "table" then raw.rewards else {}
	for _, id in ipairs(TYPE_IDS) do
		local reward = rawRewards[id]
		if reward == nil then
			rewards[id] = { cash = 50, menace = 0 }
		elseif type(reward) == "table" and Settings.finite(reward.cash)
			and Settings.finite(reward.menace) and reward.cash >= 0 and reward.menace >= 0 then
			rewards[id] = { cash = reward.cash, menace = reward.menace }
		end -- Bad reward config resolves the event without an unsafe grant.
	end

	return {
		starterSeconds = nonnegative(config.starterProtectionSeconds, 30, 3600),
		durations = durations,
		competition = {
			intervalSeconds = interval,
			announcementSeconds = announcement,
			resolvedSeconds = math.min(nonnegative(raw.resolvedDisplaySeconds, 5, 3600), interval - announcement),
			pollSeconds = math.max(0.03, math.min(positive(raw.pollSeconds, 0.25, 1), 1)),
			rewards = rewards,
		},
	}
end

return table.freeze(Settings)
