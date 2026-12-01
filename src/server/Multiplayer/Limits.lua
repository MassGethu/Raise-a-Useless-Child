--!strict

-- Session identity is deliberately retained in cooldown entries. Numeric user IDs
-- are used only for the rolling rewarded-pair limit, which must survive a rejoin.
type Session = {
	userId: number,
}

type Settings = {
	attackerCooldown: number,
	victimCooldown: number,
	pairWindow: number,
	pairRewardCap: number,
}

type CooldownEntry = {
	session: Session,
	at: number,
}

type Limiter = {
	check: (Session, Session, number) -> (boolean, string),
	record: (Session, Session, number, boolean) -> (),
	remove: (Session) -> (),
}

local Limits = {}

local function new(settings: Settings): Limiter
	local attackerCooldowns: {[number]: CooldownEntry} = {}
	local victimCooldowns: {[number]: CooldownEntry} = {}
	local pairRewards: {[string]: {number}} = {}

	local function makePairKey(attacker: Session, target: Session): string
		local attackerUserId = attacker.userId
		local targetUserId = target.userId
		if attackerUserId <= targetUserId then
			return tostring(attackerUserId) .. ":" .. tostring(targetUserId)
		end
		return tostring(targetUserId) .. ":" .. tostring(attackerUserId)
	end

	local function prunePairs(now: number)
		local cutoff = now - settings.pairWindow
		for key, timestamps in pairs(pairRewards) do
			local count = #timestamps
			local writeIndex = 1
			for readIndex = 1, count do
				local timestamp = timestamps[readIndex]
				-- The boundary expires: only timestamps newer than now-window remain.
				if timestamp > cutoff then
					timestamps[writeIndex] = timestamp
					writeIndex += 1
				end
			end
			for index = writeIndex, count do
				timestamps[index] = nil
			end
			if writeIndex == 1 then
				pairRewards[key] = nil
			end
		end
	end

	local function isCoolingDown(
		entries: {[number]: CooldownEntry},
		session: Session,
		now: number,
		duration: number
	): boolean
		local entry = entries[session.userId]
		-- A different session with the same user ID is a fresh join. Its old
		-- session entry is ignored and will be replaced by record when accepted.
		return entry ~= nil and entry.session == session and now - entry.at < duration
	end

	local limiter: Limiter = {} :: Limiter

	function limiter.check(attacker: Session, target: Session, now: number): (boolean, string)
		prunePairs(now)

		local key = makePairKey(attacker, target)
		local timestamps = pairRewards[key]
		if timestamps ~= nil and #timestamps >= settings.pairRewardCap then
			return false, "TARGET_LIMIT"
		end

		if isCoolingDown(attackerCooldowns, attacker, now, settings.attackerCooldown) then
			return false, "COOLDOWN"
		end
		if isCoolingDown(victimCooldowns, target, now, settings.victimCooldown) then
			return false, "COOLDOWN"
		end
		return true, "OK"
	end

	function limiter.record(attacker: Session, target: Session, now: number, rewarded: boolean)
		prunePairs(now)

		if rewarded then
			local key = makePairKey(attacker, target)
			local timestamps = pairRewards[key]
			-- check is the normal gate; this defensive guard prevents a direct
			-- record call from bypassing the pair cap or mutating cooldowns.
			if timestamps ~= nil and #timestamps >= settings.pairRewardCap then
				return
			end
		end

		attackerCooldowns[attacker.userId] = {
			session = attacker,
			at = now,
		}
		victimCooldowns[target.userId] = {
			session = target,
			at = now,
		}

		if rewarded then
			local key = makePairKey(attacker, target)
			local timestamps = pairRewards[key]
			if timestamps == nil then
				timestamps = {}
				pairRewards[key] = timestamps
			end
			timestamps[#timestamps + 1] = now
		end
	end

	function limiter.remove(session: Session)
		local userId = session.userId
		local attackerEntry = attackerCooldowns[userId]
		if attackerEntry ~= nil and attackerEntry.session == session then
			attackerCooldowns[userId] = nil
		end

		local victimEntry = victimCooldowns[userId]
		if victimEntry ~= nil and victimEntry.session == session then
			victimCooldowns[userId] = nil
		end
		-- Pair timestamps intentionally remain keyed by numeric user IDs until
		-- prunePairs removes them at the rolling-window boundary.
	end

	return limiter
end

Limits.new = new

return Limits
