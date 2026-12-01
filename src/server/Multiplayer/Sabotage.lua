--!strict
-- B3 owns sabotage only. B4 can compose this constructor without overwriting it.
local Validation = require(script.Parent.Validation)
local Limits = require(script.Parent.Limits)
local Outcomes = require(script.Parent.Outcomes)
local Lifecycle = require(script.Parent.Lifecycle)
local Settings = require(script.Parent.Settings)
local Effects = require(script.Parent.Effects)

local Sabotage = {}

local function finite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function Sabotage.new(deps)
	assert(type(deps) == "table", "B3 requires injected dependencies")
	assert(deps.npc and deps.economy and deps.getReadySessions and deps.publish and deps.notify,
		"B3 requires NPC, Economy, ready-session lookup and presentation callbacks")
	local settings = Settings.resolve(deps.config)
	local clock = deps.clock or function() return workspace:GetServerTimeNow() end
	local rng = Random.new()
	local roll = deps.roll or function() return rng:NextNumber() end
	local limits = Limits.new(settings)
	local lifecycle = Lifecycle.new(deps)
	local protectionStarted = {}
	local closedSessions = setmetatable({}, { __mode = "k" })
	local api = {}

	local function member(session)
		if type(session) ~= "table" or closedSessions[session] or not session.active or not session.ready then
			return false
		end
		for _, readySession in ipairs(deps.getReadySessions()) do
			if readySession == session then return true end
		end
		return false
	end

	local function starter(session, now)
		local began = protectionStarted[session]
		if began == nil then
			began = now
			protectionStarted[session] = began
		end
		local endsAt = began + settings.starterProtection
		if now < endsAt then return { kind = "starter", endsAt = endsAt } end
		return nil
	end

	function api.getProtection(session)
		if not member(session) then return nil end
		local now = clock()
		local initial = starter(session, now)
		if initial then return initial end
		-- Optional parent-owned composition seam, not a new public v1 service API.
		if deps.getActiveProtection then
			local protection = deps.getActiveProtection(session)
			if protection and finite(protection.endsAt) and now < protection.endsAt then
				return { kind = protection.kind, endsAt = protection.endsAt }
			end
		end
		return nil
	end

	function api.start()
		-- Starts protection for currently ready sessions; later snapshots/attempts enroll joins.
		for _, session in ipairs(deps.getReadySessions()) do
			if member(session) then starter(session, clock()) end
		end
	end

	function api.attempt(attacker, target, itemId, requestId)
		local ok, code = Validation.validate(attacker, target, itemId, requestId, Effects, deps.npc)
		if not ok then return false, code end
		if not member(attacker) then return false, "NOT_READY" end
		if not member(target) then return false, "INVALID_TARGET" end
		ok, code = lifecycle.canAccept(attacker, requestId)
		if not ok then return false, code end
		ok, code = Validation.inRange(attacker, target, deps.npc, settings.attackRange)
		if not ok then return false, code end
		local now = clock()
		ok, code = limits.check(attacker, target, now)
		if not ok then return false, code end
		local protection = api.getProtection(target)
		if protection then
			if protection.kind ~= "starter" then lifecycle.notice(attacker, target, itemId, "blocked") end
			return false, "PROTECTED"
		end
		local state = deps.npc.getState(target)
		if type(state) ~= "table" then return false, "UNAVAILABLE" end
		-- No overwrite/extension of a still-active disruption, even with shortened cooldown config.
		if finite(state.disruptedUntil) and now < state.disruptedUntil then return false, "COOLDOWN" end
		local public = deps.economy.getPublic(attacker)
		if type(public) ~= "table" then return false, "UNAVAILABLE" end
		if itemId ~= "suspicious_candy" then
			local charges = public.sabotageCharges and public.sabotageCharges[itemId]
			if not finite(charges) or charges < 1 then return false, "NO_CHARGE" end
		end
		local effect = Effects[itemId]
		local outcome = Outcomes.choose(settings.weights, roll())
		if not outcome then return false, "UNAVAILABLE" end
		if outcome ~= "disruption" then
			local progress = deps.economy.getProgress(target)
			local base = progress and progress.baseStats and progress.baseStats[effect.statKey]
			if not finite(base) or base < 0 then return false, "UNAVAILABLE" end
		end
		-- Contract mutation boundary: all remaining dependency calls MUST NOT yield.
		ok, code = deps.economy.consumeCharge(attacker, itemId)
		if not ok then return false, code or "UNAVAILABLE" end
		assert(lifecycle.accept(attacker, requestId), "B3 accepted-request capacity changed without yielding")
		local sequence = lifecycle.nextSequence()
		local rewarded = false
		local applied = true
		if outcome == "disruption" then
			deps.npc.applyDisruption(target, effect.effectId, math.min(effect.duration, settings.maxDisruption))
			ok = deps.economy.grant(attacker, Outcomes.grantId(attacker, sequence), 0, settings.disruptiveGrant)
			rewarded = ok == true
			applied = rewarded
		else
			local delta = if outcome == "minor_benefit" then effect.minorDelta else effect.majorDelta
			local newBaseValue = deps.economy.increaseBaseStat(target, effect.statKey, delta)
			if finite(newBaseValue) and newBaseValue >= 0 then
				deps.npc.applyBenefit(target, effect.benefitId, effect.statKey, newBaseValue)
			else
				-- No rollback API exists in v1. Keep the consumed attempt fenced; expose the failure.
				applied = false
			end
		end
		limits.record(attacker, target, now, rewarded)
		deps.publish(attacker)
		deps.publish(target)
		if applied then lifecycle.notice(attacker, target, itemId, outcome) end
		if not applied then return false, "UNAVAILABLE" end
		return true, "OK"
	end

	function api.onLeave(session)
		closedSessions[session] = true
		protectionStarted[session] = nil
		lifecycle.remove(session)
		limits.remove(session)
		-- Called before Integration removes the child. No profile mutations or retained timers.
		deps.npc.clearDisruption(session)
	end

	return api
end

return Sabotage
