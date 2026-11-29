--!nonstrict
-- Scratch-only Multiplayer verification suite. NOT production source.
-- Uses the real Multiplayer Runtime and the real Integration Config with
-- minimal contract-shaped NPC and Economy doubles and a controllable clock.
--   print(require(game.ServerStorage.ScratchHarness.MultiplayerSuite).run())

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Suite = {}

function Suite.run()
	local lines = {}
	local passed, failed = 0, 0
	local function check(name, condition, detail)
		if condition then
			passed += 1
		else
			failed += 1
		end
		table.insert(lines, (condition and "PASS " or "FAIL ") .. name .. (detail ~= nil and (" :: " .. tostring(detail)) or ""))
	end

	local GameServer = game:GetService("ServerScriptService"):WaitForChild("GameServer")
	local Runtime = require(GameServer.Multiplayer.Runtime)
	local IntegrationConfig = require(GameServer.Integration.Config)
	local tuning = IntegrationConfig.multiplayer

	local fixtures = Instance.new("Folder")
	fixtures.Name = "MultiplayerHarnessFixtures"
	fixtures.Parent = Workspace
	local function rootModel(name, position, ownerUserId)
		local model = Instance.new("Model")
		model.Name = name
		local root = Instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.Anchored = true
		root.Position = position
		root.Parent = model
		model.PrimaryPart = root
		if ownerUserId then
			model:SetAttribute("OwnerUserId", ownerUserId)
		end
		model.Parent = fixtures
		return model
	end

	local sabotageIds = {}
	for id in tuning.sabotage do
		table.insert(sabotageIds, id)
	end
	table.sort(sabotageIds)

	-- Economy double -------------------------------------------------------
	local economy = { wallets = {}, grants = {}, log = {}, failConsume = false, failGrant = false }
	local function wallet(session)
		local w = economy.wallets[session]
		if not w then
			w = { cash = 500, menace = 0, charges = {}, base = { intelligence = 0, gaming = 0 } }
			for _, id in sabotageIds do
				if id ~= "suspicious_candy" then
					w.charges[id] = 10
				end
			end
			economy.wallets[session] = w
		end
		return w
	end
	function economy.getPublic(session)
		local w = wallet(session)
		return { cash = w.cash, menace = w.menace, sabotageCharges = table.clone(w.charges) }
	end
	function economy.getProgress(session)
		return { baseStats = table.clone(wallet(session).base) }
	end
	function economy.consumeCharge(session, id)
		if economy.failConsume then
			return false, "UNAVAILABLE"
		end
		if id == "suspicious_candy" then
			return true, "OK"
		end
		local w = wallet(session)
		if (w.charges[id] or 0) < 1 then
			return false, "NO_CHARGE"
		end
		w.charges[id] -= 1
		return true, "OK"
	end
	function economy.spendDefence(session, id)
		local w = wallet(session)
		if w.cash < 20 then
			return false, "INSUFFICIENT_FUNDS"
		end
		w.cash -= 20
		return true, "OK"
	end
	function economy.grant(session, grantId, cash, menace)
		if economy.failGrant then
			return false, "UNAVAILABLE"
		end
		if economy.grants[grantId] then
			return false, "DUPLICATE"
		end
		if session.active ~= true then
			return false, "NOT_READY"
		end
		economy.grants[grantId] = true
		local w = wallet(session)
		w.cash += cash
		w.menace += menace
		table.insert(economy.log, { session = session, grantId = grantId, cash = cash, menace = menace })
		return true, "OK"
	end
	function economy.increaseBaseStat(session, key, delta)
		local w = wallet(session)
		w.base[key] = (w.base[key] or 0) + delta
		return w.base[key]
	end

	-- NPC double -------------------------------------------------------------
	local npc = { states = {}, calls = {}, refuse = false, missing = {} }
	function npc.getChild(session)
		return session.child
	end
	function npc.getState(session)
		if npc.missing[session] then
			return nil
		end
		local s = npc.states[session]
		if not s then
			s = { activityId = "idle", stats = { intelligence = 0, gaming = 0 } }
			npc.states[session] = s
		end
		return s
	end
	function npc.applyDisruption(session, effectId, seconds)
		if npc.refuse then
			return false
		end
		table.insert(npc.calls, { "disrupt", session, effectId, seconds })
		npc.getState(session).disruptionId = effectId
		return true
	end
	function npc.clearDisruption(session)
		table.insert(npc.calls, { "clear", session })
		npc.getState(session).disruptionId = nil
		return true
	end
	function npc.applyBenefit(session, benefitId, statKey, newBaseValue)
		table.insert(npc.calls, { "benefit", session, benefitId, statKey, newBaseValue })
		return true
	end

	-- Sessions -----------------------------------------------------------------
	local sessions = {}
	local function newSession(userId, position)
		local player = { UserId = userId, DisplayName = "P" .. userId, Parent = Players }
		player.Character = rootModel("Character" .. userId, position)
		local session = { player = player, userId = userId, id = "mp-" .. userId, active = true, ready = true }
		session.child = rootModel("Child" .. userId, position + Vector3.new(4, 0, 0), userId)
		table.insert(sessions, session)
		return session
	end
	local A = newSession(101, Vector3.new(0, 3, 0))
	local B = newSession(202, Vector3.new(6, 3, 0)) -- B's child at x=10, 10 studs from A
	local C = newSession(303, Vector3.new(2, 3, 6)) -- child at (6,3,6): 8.5 from A, 10 from B's child
	local Far = newSession(404, Vector3.new(200, 3, 0))

	local now = 1000
	local roll = 0.1
	local notices = {}
	local published = {}
	local runtime = Runtime.new({
		config = IntegrationConfig,
		npc = npc,
		economy = economy,
		publish = function(session)
			published[session] = (published[session] or 0) + 1
		end,
		notify = function(session, notice)
			table.insert(notices, { session = session, notice = notice })
		end,
		getReadySessions = function()
			local out = {}
			for _, s in sessions do
				if s.active and s.ready then
					table.insert(out, s)
				end
			end
			return out
		end,
		isStudio = function()
			return true
		end,
		clock = function()
			return now
		end,
		serverTime = function()
			return now
		end,
		randomUnit = function()
			return roll
		end,
		serverId = "harness",
		spawn = function() end,
		wait = function() end,
	})
	check("real Integration Config accepted by Multiplayer validator", runtime ~= nil)
	check("tuning 12/15/20/30/8/120/2/5", tuning.attackRangeStuds == 12 and tuning.attackerCooldownSeconds == 15 and tuning.victimCooldownSeconds == 20 and tuning.starterProtectionSeconds == 30 and tuning.maxDisruptionSeconds == 8 and tuning.pairRewardWindowSeconds == 120 and tuning.pairRewardLimit == 2 and tuning.disruptiveMenaceReward == 5)
	check("five sabotages configured", #sabotageIds == 5, table.concat(sabotageIds, ","))

	local requestCounter = 0
	local function req()
		requestCounter += 1
		return "req-" .. requestCounter
	end
	local function noticesFor(session, kind, outcome, since)
		local count = 0
		for i = since or 1, #notices do
			local entry = notices[i]
			if entry.session == session and entry.notice.kind == kind and entry.notice.outcome == outcome then
				count += 1
			end
		end
		return count
	end

	runtime:_syncReadySessions()

	-- Starter protection -------------------------------------------------------
	local chargeId = sabotageIds[1] == "suspicious_candy" and sabotageIds[2] or sabotageIds[1]
	local before = wallet(A).charges[chargeId]
	local mark = #notices + 1
	local ok, code = runtime:attempt(A, B, chargeId, req())
	check("starter protection blocks", ok == false and code == "PROTECTED", code)
	check("blocked attempt preserves charge", wallet(A).charges[chargeId] == before)
	check("starter block notifies attacker", noticesFor(A, "Sabotage", "blocked", mark) == 1)
	now += tuning.starterProtectionSeconds + 1

	-- Rejections ---------------------------------------------------------------
	ok, code = runtime:attempt(A, A, chargeId, req())
	check("self target rejected", not ok and code == "INVALID_TARGET", code)
	ok, code = runtime:attempt(A, Far, chargeId, req())
	check("distant target rejected", not ok and code == "OUT_OF_RANGE", code)
	C.ready = false
	ok, code = runtime:attempt(A, C, chargeId, req())
	check("inactive target rejected", not ok and code == "INVALID_TARGET", code)
	C.ready = true
	A.ready = false
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("inactive attacker rejected", not ok and code == "NOT_READY", code)
	A.ready = true
	ok, code = runtime:attempt(A, B, "not_a_sabotage", req())
	check("unknown item rejected", not ok and code == "UNKNOWN_ITEM", code)
	wallet(A).charges[chargeId] = 0
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("missing charge rejected", not ok and code == "NO_CHARGE", code)
	wallet(A).charges[chargeId] = 10
	check("rejections preserved charges", wallet(A).charges[chargeId] == 10)

	-- Atomic disruption ---------------------------------------------------------
	npc.refuse = true
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("NPC refusal is a no-op", not ok and code == "UNAVAILABLE" and wallet(A).charges[chargeId] == 10, code)
	npc.refuse = false
	economy.failConsume = true
	local clearsBefore = 0
	for _, call in npc.calls do
		if call[1] == "clear" then
			clearsBefore += 1
		end
	end
	ok, code = runtime:attempt(A, B, chargeId, req())
	local clearsAfter = 0
	for _, call in npc.calls do
		if call[1] == "clear" then
			clearsAfter += 1
		end
	end
	check("charge failure rolls back disruption", not ok and clearsAfter == clearsBefore + 1, code)
	economy.failConsume = false
	npc.missing[B] = true
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("missing NPC controller rejected", not ok and code == "INVALID_TARGET", code)
	npc.missing[B] = nil
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("failed attempts started no cooldown", ok == true, code)
	now += 121

	-- All five sabotages disrupt, award 5 Menace once, notify both sides ----------
	for _, id in sabotageIds do
		local menaceBefore = wallet(A).menace
		local chargesBefore = wallet(A).charges[id]
		mark = #notices + 1
		local calls = #npc.calls
		local requestId = req()
		roll = 0.1
		ok, code = runtime:attempt(A, B, id, requestId)
		local call = npc.calls[calls + 1]
		check("sabotage " .. id .. " disrupts", ok and call and call[1] == "disrupt" and call[3] == tuning.sabotage[id].effectId and call[4] <= 8, code)
		check("sabotage " .. id .. " awards 5 Menace", wallet(A).menace == menaceBefore + 5, wallet(A).menace - menaceBefore)
		if id == "suspicious_candy" then
			check("candy is free", wallet(A).charges[id] == nil)
		else
			check("sabotage " .. id .. " consumes one charge", wallet(A).charges[id] == chargesBefore - 1)
		end
		check("sabotage " .. id .. " notifies both", noticesFor(A, "Sabotage", "disruption", mark) == 1 and noticesFor(B, "Sabotage", "disruption", mark) == 1)
		local replayOk, replayCode = runtime:attempt(A, B, id, requestId)
		check("sabotage " .. id .. " replay rejected", not replayOk and replayCode == "DUPLICATE" and wallet(A).menace == menaceBefore + 5, replayCode)
		now += 121
	end

	-- Cooldowns and pair cap ----------------------------------------------------
	roll = 0.1
	ok = runtime:attempt(A, B, chargeId, req())
	local attackerOk, attackerCode = runtime:attempt(A, C, chargeId, req())
	check("attacker cooldown 15s", ok and not attackerOk and attackerCode == "COOLDOWN", attackerCode)
	local victimOk, victimCode = runtime:attempt(C, B, chargeId, req())
	check("victim spacing 20s", not victimOk and victimCode == "COOLDOWN", victimCode)
	now += 21
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("second rewarded hit in window", ok, code)
	now += 21
	local menaceBefore = wallet(A).menace
	ok, code = runtime:attempt(A, B, chargeId, req())
	check("pair cap: third hit in 120s rejected", not ok and code == "TARGET_LIMIT" and wallet(A).menace == menaceBefore, code)
	ok, code = runtime:attempt(A, C, chargeId, req())
	check("pair cap is per target", ok, code)
	now += 121

	-- Backfires -----------------------------------------------------------------
	for _, case in { { roll = 0.8, outcome = "minor_benefit", key = "minor" }, { roll = 0.99, outcome = "major_benefit", key = "major" } } do
		roll = case.roll
		local benefit = tuning.sabotage[chargeId].benefits[case.key]
		local baseBefore = wallet(B).base[benefit.statKey]
		menaceBefore = wallet(A).menace
		local chargesBefore = wallet(A).charges[chargeId]
		mark = #notices + 1
		ok, code = runtime:attempt(A, B, chargeId, req())
		local last = npc.calls[#npc.calls]
		check(case.outcome .. " improves target base stat", ok and wallet(B).base[benefit.statKey] == baseBefore + benefit.delta, code)
		check(case.outcome .. " gives zero Menace", wallet(A).menace == menaceBefore)
		check(case.outcome .. " consumes the attempt", wallet(A).charges[chargeId] == chargesBefore - 1)
		check(case.outcome .. " visible via NPC with returned base", last[1] == "benefit" and last[5] == baseBefore + benefit.delta)
		check(case.outcome .. " notifies both", noticesFor(A, "Sabotage", case.outcome, mark) == 1 and noticesFor(B, "Sabotage", case.outcome, mark) == 1)
		now += 121
	end
	roll = 0.1

	-- Defences ------------------------------------------------------------------
	for defenceId, definition in tuning.defences do
		ok, code = runtime:activateDefence(B, defenceId)
		check("activate " .. defenceId, ok, code)
		local again, againCode = runtime:activateDefence(B, defenceId)
		check(defenceId .. " cannot stack", not again and againCode == "PROTECTED", againCode)
		local protection = runtime:getProtection(B)
		check(defenceId .. " exposes server endsAt", protection and protection.kind == defenceId and protection.endsAt == now + definition.durationSeconds)
		local chargesBefore = wallet(A).charges[chargeId]
		mark = #notices + 1
		ok, code = runtime:attempt(A, B, chargeId, req())
		check(defenceId .. " blocks", not ok and code == "PROTECTED" and wallet(A).charges[chargeId] == chargesBefore, code)
		check(defenceId .. " block notifies attacker and defender", noticesFor(A, "Defence", "blocked", mark) == 1 and noticesFor(B, "Defence", "blocked", mark) == 1)
		now += definition.durationSeconds + 1
		ok, code = runtime:attempt(A, B, chargeId, req())
		check(defenceId .. " expires on server clock", ok, code)
		now += 121
	end
	roll = 0.1
	-- Ten charges are spent by this point; refill so the disruption lands.
	wallet(A).charges[chargeId] = 10
	local disruptCode
	ok, disruptCode = runtime:attempt(A, B, chargeId, req())
	local clearCount = 0
	for _, call in npc.calls do
		if call[1] == "clear" and call[2] == B then
			clearCount += 1
		end
	end
	local shieldOk, shieldCode = runtime:activateDefence(B, "shield")
	local clearCountAfter = 0
	for _, call in npc.calls do
		if call[1] == "clear" and call[2] == B then
			clearCountAfter += 1
		end
	end
	check(
		"shield clears active disruption",
		ok and shieldOk and clearCountAfter == clearCount + 1 and npc.getState(B).disruptionId == nil,
		tostring(disruptCode) .. "/" .. tostring(shieldCode)
	)
	now += 121

	-- Competitions ----------------------------------------------------------------
	local function stats(session, intelligence, gaming)
		local s = npc.getState(session)
		s.stats.intelligence = intelligence
		s.stats.gaming = gaming
	end
	local function competitionGrants(eventId)
		local out = {}
		for _, entry in economy.log do
			if string.find(entry.grantId, "competition:" .. eventId, 1, true) == 1 then
				table.insert(out, entry)
			end
		end
		return out
	end
	stats(A, 5, 1)
	stats(B, 9, 2)
	stats(C, 9, 7)
	stats(Far, 1, 1)
	runtime:_announceNextCompetition(now)
	local state = runtime:getCompetition()
	check("competition announced with endsAt", state.phase == "announced" and state.endsAt == now + tuning.competitionAnnouncementSeconds and state.typeId ~= nil, state.typeId)
	local firstType = state.typeId
	local firstEvent = state.eventId
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)
	state = runtime:getCompetition()
	local expectedWinner = if firstType == "maths_exam" then B.userId else C.userId
	check(firstType .. " resolves; ties go to lowest userId", state.phase == "resolved" and state.winnerUserId == expectedWinner, state.winnerUserId)
	local grants = competitionGrants(firstEvent)
	check(firstType .. " single grant with competition:<eventId>:<userId>", #grants == 1 and grants[1].grantId == string.format("competition:%s:%d", firstEvent, expectedWinner) and grants[1].cash == 50 and grants[1].menace == 10, #grants)
	runtime:_advanceCompetition(now)
	check(firstType .. " no second grant", #competitionGrants(firstEvent) == 1)
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)
	check("competition returns to idle", runtime:getCompetition().phase == "idle")

	-- Second type, winner leaves during a failed grant, then recapture.
	runtime:_announceNextCompetition(now)
	state = runtime:getCompetition()
	check("competition types alternate", state.typeId ~= firstType, state.typeId)
	local secondEvent = state.eventId
	economy.failGrant = true
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)
	check("failed grant keeps event announced", runtime:getCompetition().phase == "announced")
	local leaver = if state.typeId == "maths_exam" then B else C
	leaver.active = false
	economy.failGrant = false
	now += 1
	runtime:_advanceCompetition(now)
	state = runtime:getCompetition()
	check("departed winner recaptured from remaining entrants", state.phase == "resolved" and state.winnerUserId ~= nil and state.winnerUserId ~= leaver.userId, state.winnerUserId)
	check("one grant to recaptured winner", #competitionGrants(secondEvent) == 1)
	leaver.active = true
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)

	-- Bounded retries.
	runtime:_announceNextCompetition(now)
	local thirdEvent = runtime:getCompetition().eventId
	economy.failGrant = true
	now += tuning.competitionAnnouncementSeconds
	for _ = 1, 5 do
		runtime:_advanceCompetition(now)
		now += 1
	end
	state = runtime:getCompetition()
	check("grant retries are bounded", state.phase == "resolved" and state.winnerUserId == nil and #competitionGrants(thirdEvent) == 0, state.phase)
	economy.failGrant = false
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)

	-- No entrants.
	for _, s in sessions do
		s.ready = false
	end
	runtime:_announceNextCompetition(now)
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)
	state = runtime:getCompetition()
	check("no entrants resolves without winner", state.phase == "resolved" and state.winnerUserId == nil)
	for _, s in sessions do
		s.ready = true
	end
	now += tuning.competitionAnnouncementSeconds
	runtime:_advanceCompetition(now)

	-- Repeat scheduling.
	runtime._nextCompetitionAt = now
	runtime:_advanceCompetition(now)
	check("scheduler announces and reschedules", runtime:getCompetition().phase == "announced" and runtime._nextCompetitionAt == now + tuning.competitionIntervalSeconds, runtime._nextCompetitionAt and (runtime._nextCompetitionAt - now))
	check("test cadence 60s / 10s", tuning.competitionIntervalSeconds == 60 and tuning.competitionAnnouncementSeconds == 10)

	-- Leave cleanup.
	runtime:onLeave(B)
	check("onLeave clears session state", runtime._sessions[B.id] == nil)

	fixtures:Destroy()
	table.insert(lines, 1, string.format("MultiplayerSuite: %d passed, %d failed", passed, failed))
	return table.concat(lines, "\n")
end

return Suite
