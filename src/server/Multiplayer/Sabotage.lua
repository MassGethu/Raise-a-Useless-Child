--!strict
-- B3 consumer handoff on the isolated integration review branch only.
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
	local effects = deps.sabotageEffects or Effects -- Integration-owned real-NPC bindings.
	local clock = deps.clock or function() return workspace:GetServerTimeNow() end
	local rng = Random.new()
	local roll = deps.roll or function() return rng:NextNumber() end
	local limits = Limits.new(settings)
	local lifecycle = Lifecycle.new(deps)
	local protectionStarted = {}
	local closedSessions = setmetatable({}, { __mode = "k" })
	local inFlight = {}
	local api = {}

	local function member(session)
		if type(session) ~= "table" or closedSessions[session] or not session.active or not session.ready then return false end
		for _, readySession in ipairs(deps.getReadySessions()) do
			if readySession == session then return true end
		end
		return false
	end

	local function starter(session, now)
		local began = protectionStarted[session]
		if began == nil then began = now; protectionStarted[session] = began end
		local endsAt = began + settings.starterProtection
		if now < endsAt then return { kind = "starter", endsAt = endsAt } end
		return nil
	end

	function api.getProtection(session)
		if not member(session) then return nil end
		local now = clock()
		local initial = starter(session, now)
		if initial then return initial end
		if deps.getActiveProtection then
			local protection = deps.getActiveProtection(session)
			if protection and finite(protection.endsAt) and now < protection.endsAt then
				return { kind = protection.kind, endsAt = protection.endsAt }
			end
		end
		return nil
	end

	function api.start()
		for _, session in ipairs(deps.getReadySessions()) do
			if member(session) then starter(session, clock()) end
		end
	end

	local function attempt(attacker, target, itemId, requestId, markCommitted)
		local ok, code = Validation.validate(attacker, target, itemId, requestId, effects, deps.npc)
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
		local state = deps.npc.getState(target)
		if type(state) ~= "table" then return false, "UNAVAILABLE" end
		if finite(state.disruptedUntil) and now < state.disruptedUntil then return false, "COOLDOWN" end
		-- Protection is an eligibility rejection and must be checked before the
		-- charge balance is consulted or any transaction can be committed.
		local protection = api.getProtection(target)
		if protection then
			if protection.kind ~= "starter" then lifecycle.notice(attacker, target, itemId, "blocked") end
			return false, "PROTECTED"
		end
		local public = deps.economy.getPublic(attacker)
		if type(public) ~= "table" then return false, "UNAVAILABLE" end
		if itemId ~= "suspicious_candy" then
			local charges = public.sabotageCharges and public.sabotageCharges[itemId]
			if not finite(charges) or charges < 1 then return false, "NO_CHARGE" end
		end
		local effect = effects[itemId]
		local outcome = Outcomes.choose(settings.weights, roll())
		if not outcome then return false, "UNAVAILABLE" end
		if outcome ~= "disruption" then
			local progress = deps.economy.getProgress(target)
			local base = progress and progress.baseStats and progress.baseStats[effect.statKey]
			if not finite(base) or base < 0 then return false, "UNAVAILABLE" end
		end
		-- Fail closed rather than fall back to unsafe independently mutating calls.
		if type(deps.economy.commitSabotage) ~= "function" then return false, "UNAVAILABLE" end
		local plan = {
			transactionId = Outcomes.grantId(attacker, lifecycle.nextSequence()),
			itemId = itemId,
			outcome = outcome,
		}
		if outcome == "disruption" then
			plan.menace = settings.disruptiveGrant
		else
			plan.statKey = effect.statKey
			plan.delta = if outcome == "minor_benefit" then effect.minorDelta else effect.majorDelta
		end
		local newBaseValue
		ok, code, newBaseValue = deps.economy.commitSabotage(attacker, target, plan)
		if not ok then return false, code or "UNAVAILABLE" end
		markCommitted()
		assert(lifecycle.accept(attacker, requestId), "accepted-request capacity changed without yielding")
		limits.record(attacker, target, now, outcome == "disruption")
		-- Settlement is terminal. NPC/presentation failure cannot truthfully be
		-- reported as a rejected, uncharged request. Surface faults and retain dedup.
		local projected, result
		if outcome == "disruption" then
			projected, result = pcall(deps.npc.applyDisruption, target, effect.effectId, math.min(effect.duration, settings.maxDisruption))
		else
			assert(finite(newBaseValue) and newBaseValue >= 0, "atomic benefit returned invalid base stat")
			projected, result = pcall(deps.npc.applyBenefit, target, effect.benefitId, effect.statKey, newBaseValue)
		end
		if not projected or result == false then warn("Sabotage committed; NPC projection failed: " .. tostring(result)) end
		pcall(deps.publish, attacker)
		pcall(deps.publish, target)
		pcall(lifecycle.notice, attacker, target, itemId, outcome)
		return true, "OK"
	end

	function api.attempt(attacker, target, itemId, requestId)
		-- Lock before dependency getters/callbacks, not merely before consumption.
		if type(attacker) ~= "table" or type(target) ~= "table" then
			return attempt(attacker, target, itemId, requestId, function() end)
		end
		if inFlight[attacker] or inFlight[target] then return false, "UNAVAILABLE" end
		inFlight[attacker], inFlight[target] = true, true
		local committed = false
		local ran, ok, code = pcall(attempt, attacker, target, itemId, requestId, function() committed = true end)
		inFlight[attacker], inFlight[target] = nil, nil
		if not ran then
			warn("Sabotage " .. (if committed then "postcommit" else "precommit") .. " fault: " .. tostring(ok))
			return committed, if committed then "OK" else "UNAVAILABLE"
		end
		return ok, code
	end

	function api.onLeave(session)
		closedSessions[session] = true
		protectionStarted[session] = nil
		lifecycle.remove(session)
		limits.remove(session)
		deps.npc.clearDisruption(session)
	end
	return api
end
return Sabotage
