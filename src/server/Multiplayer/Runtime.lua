--!nonstrict

local Config = require(script.Parent.Config)
local OutcomeResolver = require(script.Parent.OutcomeResolver)

local Runtime = {}
Runtime.__index = Runtime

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
		practice = {},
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
		assert(type(deps.economy.commitSabotage) == "function",
			"Economy service is missing commitSabotage")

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
			_inFlightByUserId = {},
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
		return ok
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
			state.publishDirty = true
		end
		if state.publishDirty then
			state.publishDirty = false
			if not self:_publish(session) then
				state.publishDirty = true
			end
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

function Runtime:_notifySabotageOutcome(attackerSession, targetSession, plan, newBaseValue, duration)
	local function send(recipient, other)
		self:_notify(recipient, {
			kind = "Sabotage",
			attackerUserId = attackerSession.userId,
			targetUserId = targetSession.userId,
			actorName = getDisplayName(other),
			itemId = plan.itemId,
			outcome = plan.outcome,
			statKey = plan.statKey,
			newBaseValue = newBaseValue,
			menaceReward = plan.menace,
			disruptionSeconds = plan.outcome == "disruption" and duration or nil,
		})
	end
	send(attackerSession, targetSession)
	send(targetSession, attackerSession)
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
		if self._inFlightByUserId[session.userId] or self._inFlightByUserId[targetSession.userId] then
			return false, "UNAVAILABLE"
		end
		if type(sabotageId) ~= "string" or self._tuning.sabotage[sabotageId] == nil then
			return false, "UNKNOWN_ITEM"
		end

		self._inFlightByUserId[session.userId] = true
			self._inFlightByUserId[targetSession.userId] = true
			local committed = false
			local runOk, ok, code = pcall(
				self._attemptFenced,
				self,
				session,
				targetSession,
				sabotageId,
				attackerState,
				now,
				function()
					committed = true
				end
			)
			self._inFlightByUserId[session.userId] = nil
			self._inFlightByUserId[targetSession.userId] = nil
			if not runOk then
				if committed then
					warnMessage("attempt post-commit fault: " .. tostring(ok))
					return true, "OK"
				end
				warnMessage("attempt pre-commit fault: " .. tostring(ok))
				return false, "UNAVAILABLE"
			end
			return ok, code
		end

		function Runtime:_attemptFenced(session, targetSession, sabotageId, attackerState, now, onCommitted)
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

	local forcedOutcome = self._tuning.testOverrides and self._tuning.testOverrides.forceOutcome or nil
			local outcome, outcomeError = OutcomeResolver.resolve(self._tuning.outcomeWeights, self._randomUnit, forcedOutcome)
			if outcome == nil then
				warnMessage("outcome resolution failed: " .. tostring(outcomeError))
				return false, "UNAVAILABLE"
			end

		local transactionId = self:_newGrantId("sabotage", session)
		local benefit = nil
		local plan
		if outcome == "disruption" then
			plan = {
				transactionId = transactionId,
				itemId = sabotageId,
				outcome = "disruption",
				menace = self._tuning.disruptiveMenaceReward,
			}
		else
			benefit = action.benefits[outcome == "minor_benefit" and "minor" or "major"]
			plan = {
				transactionId = transactionId,
				itemId = sabotageId,
				outcome = outcome,
				statKey = benefit.statKey,
				delta = benefit.delta,
			}
		end

		-- Fence both attacker and target across the atomic Economy commit to
			-- Settle atomically via Economy.commitSabotage (attacker and target are
			-- already fenced by Runtime:attempt).
			local callOk, committed, commitCode, newBaseValue = pcall(
				self._deps.economy.commitSabotage,
				session,
				targetSession,
				plan
			)

			if not callOk then
			warnMessage("commitSabotage threw: " .. tostring(committed))
			return false, "UNAVAILABLE"
		end
		if committed ~= true then
				return false, commitCode or "UNAVAILABLE"
			end
			if onCommitted then
				onCommitted()
			end

			-- Economy committed atomically; start both cooldowns and project to NPC.
		-- Post-commit NPC projection faults are logged and never misreported as
		-- charge-conserving rejections.
		attackerAbuseState.attackerCooldownUntil = now + self._tuning.attackerCooldownSeconds
		targetAbuseState.victimCooldownUntil = now + self._tuning.victimCooldownSeconds

		if outcome == "disruption" then
			self:_recordRewardedHit(attackerAbuseState, targetSession.userId, now)
			local npcOk, npcResult = pcall(
				self._deps.npc.applyDisruption,
				targetSession,
				action.effectId,
				action.disruptionSeconds
			)
			if not npcOk or npcResult == false then
				warnMessage(
					"Post-commit NPC disruption projection fault for user "
						.. tostring(targetSession.userId)
						.. ": "
						.. tostring(npcResult)
				)
			end
			self:_publish(session)
			self:_publish(targetSession)
		else
			local tier = outcome == "minor_benefit" and "minor" or "major"
			local taggedBenefitId = benefit.benefitId .. ":" .. tier
			local npcOk, npcResult = pcall(
				self._deps.npc.applyBenefit,
				targetSession,
				taggedBenefitId,
				benefit.statKey,
				newBaseValue
			)
			if not npcOk or npcResult == false then
				warnMessage(
					"Post-commit NPC benefit projection fault for user "
						.. tostring(targetSession.userId)
						.. ": "
						.. tostring(npcResult)
				)
			end
			self:_publish(session)
			self:_publish(targetSession)
		end

		self:_notifySabotageOutcome(session, targetSession, plan, newBaseValue, action.disruptionSeconds)
		return true, "OK"
	end

function Runtime:activateDefence(session, defenceId)
		if not self:_isActiveReadySession(session) then
			return false, "NOT_READY"
		end
		if type(defenceId) ~= "string" or self._tuning.defences[defenceId] == nil then
			return false, "UNKNOWN_ITEM"
		end
		if self._inFlightByUserId[session.userId] then
			return false, "UNAVAILABLE"
		end

		self._inFlightByUserId[session.userId] = true
		local runOk, ok, code = pcall(self._activateDefenceFenced, self, session, defenceId)
		self._inFlightByUserId[session.userId] = nil
		if not runOk then
			warnMessage("activateDefence failed unexpectedly: " .. tostring(ok))
			return false, "UNAVAILABLE"
		end
		return ok, code
	end

	function Runtime:_activateDefenceFenced(session, defenceId)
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
		if not self:_isActiveReadySession(session) or self._sessions[session.id] ~= state then
			warnMessage("Session became inactive during spendDefence for user " .. tostring(session.userId))
			return false, "NOT_READY"
		end

		local duration = self._tuning.defences[defenceId].durationSeconds
		state.defence = {
			kind = defenceId,
			expiresAt = now + duration,
			endsAt = self._serverTime() + duration,
		}
		state.publishDirty = false
		if defenceId == "shield" then
			local npcOk, npcResult = pcall(self._deps.npc.clearDisruption, session)
			if not npcOk then
				warnMessage(
					"Post-commit NPC clearDisruption projection fault for user "
						.. tostring(session.userId)
						.. ": "
						.. tostring(npcResult)
				)
			end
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

-- Called only after the server verifies the station and character distance.
function Runtime:practice(session, typeId)
	if not self:_isActiveReadySession(session) then return false, "NOT_READY" end
	if not self._tuning.competitions[typeId] then return false, "INVALID_REQUEST" end
	local now = self._clock()
	local state = self:_ensureSessionState(session, now, self._serverTime())
	local event = self._currentEvent
	if event and typeId == event.typeId and event.phase == "announced" and now >= event.resolveAt then
		return false, "COOLDOWN"
	end
	if state.practice[typeId] then return false, "DUPLICATE" end
	local bonus = self._deps.config.competition.practiceBonus
	state.practice[typeId] = bonus
	self:_notify(session, {kind = "Competition", outcome = "prepared", itemId = typeId, scoreBonus = bonus})
	return true, "OK"
end

function Runtime:_notifyCompetition(session, event, outcome, winnerUserId, winnerName)
	local reward = winnerUserId and self._tuning.competitions[event.typeId]
	self:_notify(session, {
		kind = "Competition",
		cashReward = reward and reward.cashReward,
		menaceReward = reward and reward.menaceReward,
		winningScore = event.winningScore,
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
	-- prevents a disconnect or stat mutation during a transient Economy failure
	-- from changing the deterministic winner or grant ID.
	if not event.winnerCaptured then
		local winner = nil
		local winningScore = -math.huge
		for _, session in ipairs(self:_readySessions()) do
			if session.active == true and session.ready == true and self:_isActiveReadySession(session) then
				local ok, state = pcall(self._deps.npc.getState, session)
				local stats = ok and state and state.stats
				local score = type(stats) == "table" and stats[event.statKey] or nil
				if isFiniteNumber(score) and score >= 0 then
					local entrant = self._sessions[session.id]
					if entrant then
						score += entrant.practice[event.typeId] or 0
						entrant.practice[event.typeId] = nil
					end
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
		event.winningScore = winner and winningScore or nil
		event.winnerName = winner and getDisplayName(winner) or nil
		event.winnerCaptured = true
	end

	local winner = event.winner
	local winnerName = event.winnerName
	if winner ~= nil then
		local definition = self._tuning.competitions[event.typeId]
		local grantId = string.format("competition:%s:%d", event.eventId, winner.userId)
		local called, granted, grantCode = pcall(self._deps.economy.grant,
			winner,
			grantId,
			definition.cashReward,
			definition.menaceReward
		)
		if not called or (not granted and grantCode ~= "DUPLICATE") then
			warnMessage("Competition reward failed for " .. event.eventId .. ": " .. tostring(grantCode))
			event.failures = (event.failures or 0) + 1
			if event.failures < 3 and self:_isActiveReadySession(winner) then return false end
			-- Do not advertise an unconfirmed payout or transfer it to a runner-up.
			winner, winnerName, event.winningScore = nil, nil, nil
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
		if not self:_resolveCompetition(current) then return end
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
