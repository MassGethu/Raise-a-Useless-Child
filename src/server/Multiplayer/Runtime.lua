--!nonstrict

local Config = require(script.Parent.Config)
local OutcomeResolver = require(script.Parent.OutcomeResolver)

local Runtime = {}
Runtime.__index = Runtime

-- A transient Economy failure keeps the event announced and is retried on the
-- next scan. After this many failed scans the event resolves without a reward
-- so the competition cycle can never stall.
local MAX_COMPETITION_GRANT_ATTEMPTS = 5

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function warnMessage(message)
	if type(warn) == "function" then
		warn("[MultiplayerService] " .. message)
	end
end

local function getDisplayName(session)
	local player = session and session.player
	if player and type(player.DisplayName) == "string" and player.DisplayName ~= "" then
		return player.DisplayName
	end
	return tostring(session and session.userId or "Unknown")
end

local function getRootPart(model)
	if model == nil then
		return nil
	end

	local root = model.PrimaryPart
	if root == nil and type(model.FindFirstChild) == "function" then
		root = model:FindFirstChild("HumanoidRootPart")
	end
	if root == nil then
		return nil
	end
	if type(root.IsA) == "function" and not root:IsA("BasePart") then
		return nil
	end
	return root
end

local function newSessionState(session, now, serverNow, starterProtectionSeconds)
	return {
		session = session,
		starterProtectionUntil = now + starterProtectionSeconds,
		starterProtectionEndsAt = serverNow + starterProtectionSeconds,
		defence = nil,
		requestIds = {},
		requestOrder = {},
	}
end

function Runtime.new(deps)
	assert(type(deps) == "table", "MultiplayerService.init requires dependencies")
	assert(type(deps.config) == "table", "Integration must inject config")
	assert(type(deps.npc) == "table", "Integration must inject NPC service")
	assert(type(deps.economy) == "table", "Integration must inject Economy service")
	assert(type(deps.publish) == "function", "Integration must inject publish(session)")
	assert(type(deps.notify) == "function", "Integration must inject notify(session, notice)")
	assert(type(deps.getReadySessions) == "function", "Integration must inject getReadySessions()")
	assert(type(deps.npc.getChild) == "function" and type(deps.npc.getState) == "function",
		"NPC service is missing required read APIs")
	assert(type(deps.npc.applyDisruption) == "function" and type(deps.npc.clearDisruption) == "function",
		"NPC service is missing required effect APIs")
	assert(type(deps.npc.applyBenefit) == "function", "NPC service is missing applyBenefit")
	assert(type(deps.economy.getPublic) == "function" and type(deps.economy.getProgress) == "function",
		"Economy service is missing required read APIs")
	assert(type(deps.economy.consumeCharge) == "function" and type(deps.economy.spendDefence) == "function",
		"Economy service is missing charge or defence APIs")
	assert(type(deps.economy.grant) == "function" and type(deps.economy.increaseBaseStat) == "function",
		"Economy service is missing reward or stat APIs")

	local isStudio
	if type(deps.isStudio) == "function" then
		isStudio = deps.isStudio()
	elseif game ~= nil and type(game.GetService) == "function" then
		isStudio = game:GetService("RunService"):IsStudio()
	else
		isStudio = false
	end

	local tuning = Config.validate(deps.config, isStudio)
	local taskApi = deps.scheduler or task
	local clock = deps.clock or os.clock
	local serverTime = deps.serverTime
	if type(serverTime) ~= "function" then
		if game ~= nil and type(game.GetService) == "function" then
			local workspaceService = game:GetService("Workspace")
			serverTime = function()
				return workspaceService:GetServerTimeNow()
			end
		else
			serverTime = os.time
		end
	end

	local serverId = deps.serverId
	if type(serverId) ~= "string" or serverId == "" then
		if game ~= nil and type(game.GetService) == "function" then
			serverId = game:GetService("HttpService"):GenerateGUID(false)
		else
			serverId = string.format("local-%d-%d", os.time(), math.random(1, 2147483647))
		end
	end

	return setmetatable({
		_deps = deps,
		_tuning = tuning,
		_clock = clock,
		_serverTime = serverTime,
		_randomUnit = deps.randomUnit or math.random,
		_spawn = deps.spawn or (taskApi and taskApi.spawn),
		_wait = deps.wait or (taskApi and taskApi.wait),
		_scanIntervalSeconds = deps.sessionScanIntervalSeconds or 1,
		_serverId = serverId,
		_started = false,
		_nextCompetitionAt = nil,
		_nextCompetitionIndex = 0,
		_competitionSequence = 0,
		_grantSequence = 0,
		_currentEvent = nil,
		_competitionState = {
			eventId = nil,
			typeId = nil,
			phase = "idle",
			endsAt = nil,
			winnerUserId = nil,
		},
		_sessions = {},
		_abuseByUserId = {},
	}, Runtime)
end

function Runtime:_readySessions()
	local sessions = self._deps.getReadySessions()
	if type(sessions) ~= "table" then
		return {}
	end
	return sessions
end

function Runtime:_isActiveReadySession(session)
	if type(session) ~= "table"
		or type(session.id) ~= "string"
		or session.id == ""
		or not isFiniteNumber(session.userId)
		or session.userId % 1 ~= 0
		or session.player == nil
		or session.active ~= true
		or session.ready ~= true then
		return false
	end

	for _, candidate in ipairs(self:_readySessions()) do
		if candidate == session then
			return true
		end
	end
	return false
end

function Runtime:_ensureSessionState(session, now, serverNow)
	local state = self._sessions[session.id]
	if state == nil or state.session ~= session then
		state = newSessionState(session, now or self._clock(), serverNow or self._serverTime(), self._tuning.starterProtectionSeconds)
		self._sessions[session.id] = state
	end
	return state
end

function Runtime:_ensureAbuseState(userId)
	local state = self._abuseByUserId[userId]
	if state == nil then
		state = {
			attackerCooldownUntil = 0,
			victimCooldownUntil = 0,
			rewardedHitsByTarget = {},
		}
		self._abuseByUserId[userId] = state
	end
	return state
end

function Runtime:_pruneAbuseState(now)
	for userId, state in pairs(self._abuseByUserId) do
		if state.attackerCooldownUntil <= now then
			state.attackerCooldownUntil = 0
		end
		if state.victimCooldownUntil <= now then
			state.victimCooldownUntil = 0
		end
		for targetUserId, hits in pairs(state.rewardedHitsByTarget) do
			local firstValid = 1
			while firstValid <= #hits and now - hits[firstValid] >= self._tuning.pairRewardWindowSeconds do
				firstValid += 1
			end
			if firstValid > 1 then
				for _ = 1, firstValid - 1 do
					table.remove(hits, 1)
				end
			end
			if #hits == 0 then
				state.rewardedHitsByTarget[targetUserId] = nil
			end
		end
		if state.attackerCooldownUntil == 0
			and state.victimCooldownUntil == 0
			and next(state.rewardedHitsByTarget) == nil then
			self._abuseByUserId[userId] = nil
		end
	end
end

function Runtime:_publish(session)
	local ok, err = pcall(self._deps.publish, session)
	if not ok then
		warnMessage("publish failed: " .. tostring(err))
	end
end

function Runtime:_notify(session, notice)
	local ok, err = pcall(self._deps.notify, session, notice)
	if not ok then
		warnMessage("notify failed: " .. tostring(err))
	end
end

function Runtime:_expireState(session, state, now)
	local changed = false
	if state.defence ~= nil and now >= state.defence.expiresAt then
		state.defence = nil
		changed = true
	end
	if state.starterProtectionUntil ~= nil and now >= state.starterProtectionUntil then
		state.starterProtectionUntil = nil
		state.starterProtectionEndsAt = nil
		changed = true
	end
	if changed then
		self:_publish(session)
	end
	return changed
end

function Runtime:_activeProtection(session, state, now)
	self:_expireState(session, state, now)
	if state.defence ~= nil then
		return {
			kind = state.defence.kind,
			endsAt = state.defence.endsAt,
			isDefence = true,
		}
	end
	if state.starterProtectionUntil ~= nil then
		return {
			kind = "starter",
			endsAt = state.starterProtectionEndsAt,
			isDefence = false,
		}
	end
	return nil
end

function Runtime:_syncReadySessions()
	local now = self._clock()
	local serverNow = self._serverTime()
	local sessions = self:_readySessions()
	for _, session in ipairs(sessions) do
		if type(session) == "table"
			and type(session.id) == "string"
			and session.id ~= ""
			and isFiniteNumber(session.userId)
			and session.userId % 1 == 0
			and session.player ~= nil
			and session.active == true
			and session.ready == true then
			local state = self:_ensureSessionState(session, now, serverNow)
			self:_expireState(session, state, now)
		end
	end

	for sessionId, state in pairs(self._sessions) do
		if state.session.active ~= true then
			self._sessions[sessionId] = nil
		end
	end
	self:_pruneAbuseState(now)
end

function Runtime:_markRequest(state, requestId)
	if state.requestIds[requestId] then
		return false
	end
	state.requestIds[requestId] = true
	table.insert(state.requestOrder, requestId)
	if #state.requestOrder > 128 then
		local expiredId = table.remove(state.requestOrder, 1)
		state.requestIds[expiredId] = nil
	end
	return true
end

function Runtime:_withinPairLimit(attackerState, targetUserId)
	local hits = attackerState.rewardedHitsByTarget[targetUserId]
	return hits == nil or #hits < self._tuning.pairRewardLimit
end

function Runtime:_recordRewardedHit(attackerState, targetUserId, now)
	local hits = attackerState.rewardedHitsByTarget[targetUserId]
	if hits == nil then
		hits = {}
		attackerState.rewardedHitsByTarget[targetUserId] = hits
	end
	table.insert(hits, now)
end

function Runtime:_newGrantId(kind, session)
	self._grantSequence += 1
	return string.format("%s:%s:%s:%d", kind, self._serverId, tostring(session and session.id or "server"), self._grantSequence)
end

function Runtime:_inRange(attackerSession, targetSession)
	local child = self._deps.npc.getChild(targetSession)
	if child == nil or child.Parent == nil then
		return false, "INVALID_TARGET"
	end
	if type(child.GetAttribute) == "function" and child:GetAttribute("OwnerUserId") ~= targetSession.userId then
		return false, "INVALID_TARGET"
	end

	local targetRoot = getRootPart(child)
	local character = attackerSession.player.Character
	local attackerRoot = getRootPart(character)
	if targetRoot == nil or attackerRoot == nil then
		return false, "UNAVAILABLE"
	end

	local ok, distance = pcall(function()
		return (attackerRoot.Position - targetRoot.Position).Magnitude
	end)
	if not ok or not isFiniteNumber(distance) then
		return false, "UNAVAILABLE"
	end
	if distance > self._tuning.attackRangeStuds then
		return false, "OUT_OF_RANGE"
	end
	return true, nil
end

function Runtime:_notifyBlocked(attackerSession, targetSession, sabotageId, protection)
	if protection.isDefence then
		self:_notify(attackerSession, {
			kind = "Defence",
			attackerUserId = attackerSession.userId,
			targetUserId = targetSession.userId,
			actorName = getDisplayName(targetSession),
			itemId = sabotageId,
			outcome = "blocked",
		})
		self:_notify(targetSession, {
			kind = "Defence",
			attackerUserId = attackerSession.userId,
			targetUserId = targetSession.userId,
			actorName = getDisplayName(attackerSession),
			itemId = protection.kind,
			outcome = "blocked",
		})
	else
		self:_notify(attackerSession, {
			kind = "Sabotage",
			attackerUserId = attackerSession.userId,
			targetUserId = targetSession.userId,
			actorName = getDisplayName(targetSession),
			itemId = sabotageId,
			outcome = "blocked",
		})
	end
end

function Runtime:_notifySabotageOutcome(attackerSession, targetSession, sabotageId, outcome)
	self:_notify(attackerSession, {
		kind = "Sabotage",
		attackerUserId = attackerSession.userId,
		targetUserId = targetSession.userId,
		actorName = getDisplayName(targetSession),
		itemId = sabotageId,
		outcome = outcome,
	})
	self:_notify(targetSession, {
		kind = "Sabotage",
		attackerUserId = attackerSession.userId,
		targetUserId = targetSession.userId,
		actorName = getDisplayName(attackerSession),
		itemId = sabotageId,
		outcome = outcome,
	})
end

function Runtime:_validateCharge(session, sabotageId)
	if sabotageId == "suspicious_candy" then
		return true, nil
	end

	local public = self._deps.economy.getPublic(session)
	local charges = public and public.sabotageCharges
	local count = type(charges) == "table" and charges[sabotageId] or nil
	if not isFiniteNumber(count) or count < 1 or count % 1 ~= 0 then
		return false, "NO_CHARGE"
	end
	return true, nil
end

function Runtime:_validateBenefitProfile(session, action)
	local progress = self._deps.economy.getProgress(session)
	local baseStats = progress and progress.baseStats
	if type(baseStats) ~= "table" then
		return false
	end
	for _, outcome in ipairs({ "minor", "major" }) do
		local benefit = action.benefits[outcome]
		if not isFiniteNumber(baseStats[benefit.statKey]) then
			return false
		end
	end
	return true
end

function Runtime:attempt(session, targetSession, sabotageId, requestId)
	if not self:_isActiveReadySession(session) then
		return false, "NOT_READY"
	end
	if type(requestId) ~= "string" or #requestId == 0 or #requestId > 64 or string.find(requestId, "[%c]") ~= nil then
		return false, "INVALID_REQUEST"
	end

	local now = self._clock()
	local attackerState = self:_ensureSessionState(session, now, self._serverTime())
	if not self:_markRequest(attackerState, requestId) then
		return false, "DUPLICATE"
	end

	if type(targetSession) ~= "table"
		or targetSession == session
		or targetSession.userId == session.userId
		or not self:_isActiveReadySession(targetSession) then
		return false, "INVALID_TARGET"
	end
	if type(sabotageId) ~= "string" or self._tuning.sabotage[sabotageId] == nil then
		return false, "UNKNOWN_ITEM"
	end

	local inRange, rangeCode = self:_inRange(session, targetSession)
	if not inRange then
		return false, rangeCode
	end

	local targetState = self:_ensureSessionState(targetSession, now, self._serverTime())
	self:_expireState(session, attackerState, now)
	self:_expireState(targetSession, targetState, now)
	self:_pruneAbuseState(now)
	local attackerAbuseState = self:_ensureAbuseState(session.userId)
	local targetAbuseState = self:_ensureAbuseState(targetSession.userId)
	if now < attackerAbuseState.attackerCooldownUntil or now < targetAbuseState.victimCooldownUntil then
		return false, "COOLDOWN"
	end
	if not self:_withinPairLimit(attackerAbuseState, targetSession.userId) then
		return false, "TARGET_LIMIT"
	end

	local hasCharge, chargeCode = self:_validateCharge(session, sabotageId)
	if not hasCharge then
		return false, chargeCode
	end

	local protection = self:_activeProtection(targetSession, targetState, now)
	if protection ~= nil then
		self:_notifyBlocked(session, targetSession, sabotageId, protection)
		return false, "PROTECTED"
	end

	local action = self._tuning.sabotage[sabotageId]
	if not self:_validateBenefitProfile(targetSession, action) then
		return false, "UNAVAILABLE"
	end
	-- The target child must have a live NPC controller before anything commits;
	-- getChild alone can return a model that NPCService has already detached.
	if self._deps.npc.getState(targetSession) == nil then
		return false, "INVALID_TARGET"
	end

	local forcedOutcome = self._tuning.testOverrides and self._tuning.testOverrides.forceOutcome or nil
	local outcome, outcomeError = OutcomeResolver.resolve(self._tuning.outcomeWeights, self._randomUnit, forcedOutcome)
	if outcome == nil then
		warnMessage("outcome resolution failed: " .. tostring(outcomeError))
		return false, "UNAVAILABLE"
	end

	if outcome == "disruption" then
		-- Apply the reversible NPC effect first. If NPCService refuses it, nothing
		-- has been spent. If the charge then fails to commit, the effect is rolled
		-- back so a rejection never leaves a free disruption behind.
		local applied = self._deps.npc.applyDisruption(targetSession, action.effectId, action.disruptionSeconds)
		if applied ~= true then
			return false, "UNAVAILABLE"
		end
		local consumed, consumeCode = self._deps.economy.consumeCharge(session, sabotageId)
		if not consumed then
			self._deps.npc.clearDisruption(targetSession)
			return false, consumeCode or "NO_CHARGE"
		end
		-- Accepted attempts start both cooldowns only after their charge commits.
		attackerAbuseState.attackerCooldownUntil = now + self._tuning.attackerCooldownSeconds
		targetAbuseState.victimCooldownUntil = now + self._tuning.victimCooldownSeconds
		local grantId = self:_newGrantId("sabotage", session)
		local rewarded, grantCode = self._deps.economy.grant(session, grantId, 0, self._tuning.disruptiveMenaceReward)
		if rewarded then
			self:_recordRewardedHit(attackerAbuseState, targetSession.userId, now)
			self:_publish(session)
		elseif grantCode ~= "DUPLICATE" then
			warnMessage("Menace grant failed: " .. tostring(grantCode))
		end
		self:_publish(targetSession)
	else
		local benefit = action.benefits[outcome == "minor_benefit" and "minor" or "major"]
		-- Apply the permanent benefit first. Economy.increaseBaseStat is a
		-- non-yielding, validated mutation; if it cannot commit, return before
		-- consuming the charge or starting either cooldown. This makes failed
		-- backfires a true no-op rather than a partial penalty.
		local newBaseValue = self._deps.economy.increaseBaseStat(targetSession, benefit.statKey, benefit.delta)
		if not isFiniteNumber(newBaseValue) then
			warnMessage("Economy did not return a new base stat value for " .. benefit.statKey)
			return false, "UNAVAILABLE"
		end
		local consumed, consumeCode = self._deps.economy.consumeCharge(session, sabotageId)
		if not consumed then
			warnMessage("Backfire charge commit failed after benefit validation: " .. tostring(consumeCode))
			return false, consumeCode or "NO_CHARGE"
		end
		attackerAbuseState.attackerCooldownUntil = now + self._tuning.attackerCooldownSeconds
		targetAbuseState.victimCooldownUntil = now + self._tuning.victimCooldownSeconds
		if self._deps.npc.applyBenefit(targetSession, benefit.benefitId, benefit.statKey, newBaseValue) ~= true then
			warnMessage("NPC benefit presentation failed for " .. tostring(benefit.benefitId))
		end
		self:_publish(targetSession)
	end

	self:_notifySabotageOutcome(session, targetSession, sabotageId, outcome)
	return true, "OK"
end

function Runtime:activateDefence(session, defenceId)
	if not self:_isActiveReadySession(session) then
		return false, "NOT_READY"
	end
	if type(defenceId) ~= "string" or self._tuning.defences[defenceId] == nil then
		return false, "UNKNOWN_ITEM"
	end

	local now = self._clock()
	local state = self:_ensureSessionState(session, now, self._serverTime())
	self:_expireState(session, state, now)
	if state.defence ~= nil then
		return false, "PROTECTED"
	end

	local spent, spendCode = self._deps.economy.spendDefence(session, defenceId)
	if not spent then
		return false, spendCode or "INSUFFICIENT_FUNDS"
	end

	local duration = self._tuning.defences[defenceId].durationSeconds
	state.defence = {
		kind = defenceId,
		expiresAt = now + duration,
		endsAt = self._serverTime() + duration,
	}
	if defenceId == "shield" then
		self._deps.npc.clearDisruption(session)
	end
	self:_publish(session)
	return true, "OK"
end

function Runtime:getProtection(session)
	if not self:_isActiveReadySession(session) then
		return nil
	end
	local now = self._clock()
	local state = self:_ensureSessionState(session, now, self._serverTime())
	local protection = self:_activeProtection(session, state, now)
	if protection == nil then
		return nil
	end
	return {
		kind = protection.kind,
		endsAt = protection.endsAt,
	}
end

function Runtime:getCompetition()
	local state = self._competitionState
	return {
		eventId = state.eventId,
		typeId = state.typeId,
		phase = state.phase,
		endsAt = state.endsAt,
		winnerUserId = state.winnerUserId,
	}
end

function Runtime:_notifyCompetition(session, event, outcome, winnerUserId, winnerName)
	self:_notify(session, {
		kind = "Competition",
		eventId = event.eventId,
		itemId = event.typeId,
		outcome = outcome,
		winnerUserId = winnerUserId,
		winnerName = winnerName,
	})
end

function Runtime:_announceNextCompetition(now)
	local ids = Config.COMPETITION_IDS
	self._nextCompetitionIndex = (self._nextCompetitionIndex % #ids) + 1
	local typeId = ids[self._nextCompetitionIndex]
	local definition = self._tuning.competitions[typeId]
	self._competitionSequence += 1
	local eventId = string.format("%s:competition:%d", self._serverId, self._competitionSequence)
	local endsAt = self._serverTime() + self._tuning.competitionAnnouncementSeconds
		local event = {
			eventId = eventId,
			typeId = typeId,
			statKey = definition.statKey,
			resolveAt = now + self._tuning.competitionAnnouncementSeconds,
			endsAt = endsAt,
			phase = "announced",
			grantAttempted = false,
			winnerCaptured = false,
			winner = nil,
			winnerName = nil,
		}
	self._currentEvent = event
	self._competitionState = {
		eventId = eventId,
		typeId = typeId,
		phase = "announced",
		endsAt = endsAt,
		winnerUserId = nil,
	}

	for _, session in ipairs(self:_readySessions()) do
		if session.active == true and session.ready == true then
			self:_notifyCompetition(session, event, "announced", nil, nil)
			self:_publish(session)
		end
	end
end

function Runtime:_resolveCompetition(event)
	if event == nil or event ~= self._currentEvent or event.phase ~= "announced" then
		return false
	end

	-- Capture the entrant once, then keep retrying only the pending grant. This
	-- prevents a stat mutation during a transient Economy failure from changing
	-- the deterministic winner or grant ID. If the captured winner leaves before
	-- the grant commits, the winner is recaptured from the remaining entrants.
	if event.winnerCaptured and event.winner ~= nil and not self:_isActiveReadySession(event.winner) then
		event.winnerCaptured = false
		event.winner = nil
		event.winnerName = nil
	end
	if not event.winnerCaptured then
		local winner = nil
		local winningScore = -math.huge
		for _, session in ipairs(self:_readySessions()) do
			if session.active == true and session.ready == true and self:_isActiveReadySession(session) then
				local state = self._deps.npc.getState(session)
				local stats = state and state.stats
				local score = type(stats) == "table" and stats[event.statKey] or nil
				if isFiniteNumber(score) and score >= 0 then
					if winner == nil
						or score > winningScore
						or (score == winningScore and session.userId < winner.userId) then
						winner = session
						winningScore = score
					end
				end
			end
		end
		event.winner = winner
		event.winnerName = winner and getDisplayName(winner) or nil
		event.winnerCaptured = true
	end

	local winner = event.winner
	local winnerName = event.winnerName
	if winner ~= nil then
		local definition = self._tuning.competitions[event.typeId]
		local grantId = string.format("competition:%s:%d", event.eventId, winner.userId)
		local granted, grantCode = self._deps.economy.grant(
			winner,
			grantId,
			definition.cashReward,
			definition.menaceReward
		)
		if not granted and grantCode ~= "DUPLICATE" then
			event.grantFailures = (event.grantFailures or 0) + 1
			warnMessage("Competition reward failed for " .. event.eventId .. ": " .. tostring(grantCode))
			if event.grantFailures < MAX_COMPETITION_GRANT_ATTEMPTS then
				-- Keep the event announced and retry on the next scan. No resolved
				-- notice or state is published until the reward is committed.
				return false
			end
			warnMessage("Competition " .. event.eventId .. " resolved without a reward after repeated failures")
			winner = nil
			winnerName = nil
		else
			event.grantAttempted = true
		end
	end

	event.phase = "resolved"
	self._competitionState = {
		eventId = event.eventId,
		typeId = event.typeId,
		phase = "resolved",
		endsAt = nil,
		winnerUserId = winner and winner.userId or nil,
	}
	-- Keep the winner visible briefly, then explicitly return to idle. The
	-- existing announcement duration is used as the display window so this
	-- remains compatible with the frozen multiplayer config shape.
	event.resolvedUntil = self._clock() + self._tuning.competitionAnnouncementSeconds

	for _, session in ipairs(self:_readySessions()) do
		if session.active == true and session.ready == true then
			self:_notifyCompetition(session, event, "resolved", winner and winner.userId or nil, winnerName)
			self:_publish(session)
		end
	end
	return true
end

function Runtime:_advanceCompetition(now)
	local current = self._currentEvent
	if current ~= nil and current.phase == "announced" and now >= current.resolveAt then
		self:_resolveCompetition(current)
	end
	if current ~= nil and current.phase == "resolved" and current.resolvedUntil ~= nil and now >= current.resolvedUntil then
		current.phase = "idle"
		self._competitionState = {
			eventId = nil,
			typeId = nil,
			phase = "idle",
			endsAt = nil,
			winnerUserId = nil,
		}
		for _, session in ipairs(self:_readySessions()) do
			if session.active == true and session.ready == true then
				self:_publish(session)
			end
		end
	end

	if self._nextCompetitionAt ~= nil and now >= self._nextCompetitionAt then
		self:_announceNextCompetition(now)
		self._nextCompetitionAt = now + self._tuning.competitionIntervalSeconds
	end
end

function Runtime:start()
	if self._started then
		return true, "OK"
	end
	if type(self._spawn) ~= "function" or type(self._wait) ~= "function" then
		return false, "UNAVAILABLE"
	end

	self._started = true
	self._nextCompetitionAt = self._clock() + self._tuning.competitionIntervalSeconds
	self:_syncReadySessions()
	self._spawn(function()
		while self._started do
			self._wait(self._scanIntervalSeconds)
			if not self._started then
				break
			end
			self:_syncReadySessions()
			self:_advanceCompetition(self._clock())
		end
	end)
	return true, "OK"
end

function Runtime:onLeave(session)
	if type(session) ~= "table" or type(session.id) ~= "string" then
		return
	end
	local state = self._sessions[session.id]
	if state ~= nil and state.session == session then
		self._sessions[session.id] = nil
	end
	self:_pruneAbuseState(self._clock())
end

return Runtime
