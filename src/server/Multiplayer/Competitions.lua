--!strict
local Settings = require(script.Parent.B4Settings)
local Competitions = {}
local TYPES = table.freeze({ "maths_exam", "gaming_tournament" })
local STAT_BY_TYPE: { [string]: string } = { maths_exam = "intelligence", gaming_tournament = "gaming" }
table.freeze(STAT_BY_TYPE)

type Dependencies = {
	config: any,
	economy: { grant: (any, string, number, number) -> (boolean, string?) },
	npc: { getState: (any) -> any },
	publish: (any) -> (), notify: (any, any) -> (), getReadySessions: () -> { any },
}
type Runtime = {
	now: (() -> number)?, spawn: ((() -> ()) -> ())?, wait: ((number) -> ())?,
	report: ((string) -> ())?, eventPrefix: string?, beforeStep: (() -> ())?,
}

function Competitions.new(deps: Dependencies, runtime: Runtime?): any
	assert(type(deps) == "table" and type(deps.getReadySessions) == "function", "ready-session lookup required")
	assert(type(deps.economy.grant) == "function" and type(deps.npc.getState) == "function", "services required")
	assert(type(deps.publish) == "function" and type(deps.notify) == "function", "callbacks required")
	local adapter: Runtime = runtime or {}
	local options = Settings.resolve(deps.config).competition
	local now: () -> number = adapter.now or function(): number return workspace:GetServerTimeNow() end
	local spawn: (() -> ()) -> () = adapter.spawn or function(fn: () -> ()) task.spawn(fn) end
	local wait: (number) -> () = adapter.wait or function(seconds: number) task.wait(seconds) end
	local report: (string) -> () = adapter.report or function(message: string) warn(message) end
	local prefix = adapter.eventPrefix or game:GetService("HttpService"):GenerateGUID(false)
	local state: any = { phase = "idle" }
	local started = false
	local stepping = false
	local generation = 0
	local sequence = 0
	local nextStartAt: number? = nil
	local api = {}

	local function eligible(session: any): boolean
		if type(session) ~= "table" or type(session.id) ~= "string" or session.id == ""
			or not Settings.finite(session.userId) or session.userId % 1 ~= 0
			or session.active ~= true or session.ready ~= true
			or session.player == nil or session.player.Parent == nil then
			return false
		end
		return true
	end

	local function readySnapshot(): { any }
		local snapshot = {}
		local byUser: { [number]: any } = {}
		for _, session in ipairs(deps.getReadySessions()) do
			if eligible(session) then
				local prior = byUser[session.userId]
				if prior == nil then
					byUser[session.userId] = session
				elseif prior ~= session then
					-- Ambiguous old/new active identities fail closed; never pick list order.
					byUser[session.userId] = false
				end
			end
		end
		for _, session in pairs(byUser) do
			if session ~= false then table.insert(snapshot, session) end
		end
		return snapshot
	end

	local function publishAll(notice: any?)
		for _, recipient in ipairs(readySnapshot()) do
			if eligible(recipient) then
				deps.publish(recipient)
				if notice ~= nil then deps.notify(recipient, table.clone(notice)) end
			end
		end
	end

	local function announce(at: number)
		sequence += 1
		local typeId = TYPES[(sequence - 1) % #TYPES + 1]
		state = {
			phase = "announced", typeId = typeId, eventId = prefix .. ":" .. tostring(sequence),
			endsAt = at + options.announcementSeconds,
		}
		nextStartAt = at + options.intervalSeconds
		publishAll({ kind = "Competition", outcome = "announced", eventId = state.eventId })
	end

	local function resolve(at: number)
		-- No entrant references survive this synchronous resolution operation.
		local entrants = readySnapshot()
		local winner: any = nil
		local bestScore: number? = nil
		local statKey = STAT_BY_TYPE[state.typeId]
		local scored: { { session: any, score: number } } = {}
		for _, candidate in ipairs(entrants) do
			local ok, child = pcall(deps.npc.getState, candidate)
			local stats = if ok and type(child) == "table" then child.stats else nil
			local score = if type(stats) == "table" then stats[statKey] else nil
			if eligible(candidate) and type(score) == "number" and Settings.finite(score) and score >= 0 then
				table.insert(scored, { session = candidate, score = score })
			end
		end
		local current = {}
		for _, session in ipairs(readySnapshot()) do current[session] = true end
		for _, result in ipairs(scored) do
			local candidate, score = result.session, result.score
			if current[candidate] and eligible(candidate) then
				if bestScore == nil or score > bestScore
					or (score == bestScore and candidate.userId < winner.userId) then
					winner, bestScore = candidate, score
				end
			end
		end

		-- Terminal BEFORE any grant/callback: reentry, failure and replay cannot pay twice.
		state = {
			phase = "resolved", eventId = state.eventId, typeId = state.typeId,
			endsAt = at + options.resolvedSeconds,
			winnerUserId = if winner ~= nil then winner.userId else nil,
		}
		if winner ~= nil then
			local reward = options.rewards[state.typeId]
			if reward == nil then
				report("B4 competition reward config invalid; event " .. state.eventId .. " resolved without payment")
			else
				local grantId = "competition:" .. state.eventId .. ":" .. tostring(winner.userId)
				local called, granted, code = pcall(deps.economy.grant, winner, grantId, reward.cash, reward.menace)
				if not called or granted ~= true then
					report("B4 competition grant failed for " .. grantId .. ": " .. tostring(if called then code else granted))
				end -- No new grant ID, no automatic retry, and the next event still runs.
			end
		end
		publishAll({
			kind = "Competition", outcome = "resolved", eventId = state.eventId,
			winnerUserId = state.winnerUserId,
			winnerName = if winner ~= nil then winner.player.DisplayName else nil,
		})
	end

	local function stepOnce()
		if adapter.beforeStep ~= nil then adapter.beforeStep() end
		local at = now()
		if state.phase == "idle" then
			if nextStartAt ~= nil and at >= nextStartAt then announce(at) end
		elseif state.phase == "announced" then
			if at >= state.endsAt then resolve(at) end
		elseif at >= state.endsAt then
			-- Do not backfill missed rounds after a long stall. Keep one full notice window.
			state = { phase = "idle", endsAt = nextStartAt }
			publishAll(nil)
		end
	end

	function api.getCompetition(): any
		return table.clone(state)
	end

	-- Internal composition/test seam. At most ONE phase transition per call.
	function api.step()
		if not started or stepping then return end
		stepping = true
		local ok, message = pcall(stepOnce)
		stepping = false
		if not ok then report("B4 competition step error: " .. tostring(message)) end
	end

	function api.start(): boolean
		if started then return false end
		started = true
		generation += 1
		local token = generation
		if nextStartAt == nil then
			nextStartAt = now() + options.intervalSeconds
			state = { phase = "idle", endsAt = nextStartAt }
		end
		local ok, message = pcall(function()
			publishAll(nil)
			spawn(function()
				local ran, failure = pcall(function()
					while started and token == generation do
						api.step()
						wait(options.pollSeconds)
					end
				end)
				if token == generation then started = false end
				if not ran then report("B4 scheduler stopped; call start to recover: " .. tostring(failure)) end
			end)
		end)
		if not ok then
			started = false
			generation += 1 -- A partially spawned stale runner cannot mutate a replacement.
			report("B4 scheduler startup failed: " .. tostring(message))
			return false
		end
		return true
	end

	function api.onLeave(_session: any)
		-- No retained entrants, per-player timers or queued rewards to cancel.
		-- Integration marks inactive first; readySnapshot captures CURRENT sessions.
	end

	return api
end

return table.freeze(Competitions)
