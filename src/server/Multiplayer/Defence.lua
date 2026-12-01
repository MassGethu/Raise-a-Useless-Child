--!strict
local Settings = require(script.Parent.B4Settings)
local Defence = {}
local DEFENCE_IDS: { [string]: boolean } = { door_lock = true, guard_dog = true, shield = true }
table.freeze(DEFENCE_IDS)

type Dependencies = {
	config: any,
	economy: { spendDefence: (any, string) -> (boolean, string?) },
	npc: { clearDisruption: (any) -> () },
	publish: (any) -> (), notify: (any, any) -> (), getReadySessions: () -> { any },
}
type Runtime = { now: (() -> number)? }
type Protection = { kind: string, endsAt: number }
type Entry = { session: any, protection: Protection?, dirty: boolean, pending: boolean }

-- The second argument is an INTERNAL runtime adapter, not a new Integration API.
function Defence.new(deps: Dependencies, runtime: Runtime?): any
	assert(type(deps) == "table" and type(deps.getReadySessions) == "function", "ready-session lookup required")
	assert(type(deps.economy.spendDefence) == "function", "economy.spendDefence required")
	assert(type(deps.npc.clearDisruption) == "function", "npc.clearDisruption required")
	assert(type(deps.publish) == "function" and type(deps.notify) == "function", "callbacks required")
	local options = Settings.resolve(deps.config)
	local adapter: Runtime = runtime or {}
	local now: () -> number = adapter.now or function(): number return workspace:GetServerTimeNow() end
	local records: { [string]: Entry } = {}
	local api = {}

	local function isCurrent(session: any): boolean
		if type(session) ~= "table" or type(session.id) ~= "string" or session.id == ""
			or not Settings.finite(session.userId) or session.userId % 1 ~= 0
			or session.active ~= true or session.ready ~= true
			or session.player == nil or session.player.Parent == nil then
			return false
		end
		for _, current in ipairs(deps.getReadySessions()) do
			if current == session then return true end
		end
		return false
	end

	local function entryFor(session: any, at: number): any
		local entry = records[session.id]
		if entry ~= nil and entry.session ~= session then return nil end
		if entry == nil then
			-- Retain this entry after expiry: starter protection is initialized ONCE.
			local created: Entry = { session = session, protection = nil, dirty = false, pending = false }
			if options.starterSeconds > 0 then
				created.protection = { kind = "starter", endsAt = at + options.starterSeconds }
			end
			entry = created
			records[session.id] = entry
		end
		if entry.protection ~= nil and at >= entry.protection.endsAt then
			entry.protection = nil
			entry.dirty = true
		end
		return entry
	end

	function api.getProtection(session: any): any
		if not isCurrent(session) then return nil end
		local entry = entryFor(session, now())
		local protection = entry and entry.protection
		if protection == nil then return nil end
		-- Never publish recursively from a snapshot getter or leak the private record.
		return { kind = protection.kind, endsAt = protection.endsAt }
	end

	function api.activateDefence(session: any, defenceId: any): (boolean, string)
		if not isCurrent(session) then return false, "NOT_READY" end
		if type(defenceId) ~= "string" or not DEFENCE_IDS[defenceId] then return false, "UNKNOWN_ITEM" end
		local duration = options.durations[defenceId]
		if duration == nil then return false, "UNAVAILABLE" end
		local at = now()
		local entry = entryFor(session, at)
		if entry == nil or entry.protection ~= nil or entry.pending then return false, "UNAVAILABLE" end
		-- All preconditions precede the sole authoritative, non-yielding spend.
		entry.pending = true
		local called, ok, code = pcall(deps.economy.spendDefence, session, defenceId)
		entry.pending = false
		if not called then return false, "UNAVAILABLE" end -- No retry of an uncertain transaction.
		if ok ~= true then return false, code or "UNAVAILABLE" end
		entry.protection = { kind = defenceId, endsAt = at + duration }
		entry.dirty = false
		if defenceId == "shield" then deps.npc.clearDisruption(session) end
		deps.publish(session)
		deps.notify(session, {
			kind = "Defence", outcome = "announced", targetUserId = session.userId, itemId = defenceId,
		})
		return true, "OK"
	end

	-- B3 calls ONLY after its non-mutating eligibility checks, BEFORE consumeCharge.
	-- This helper never consumes charges, grants rewards, or changes attack cooldowns.
	function api.blockEligibleAttempt(attacker: any, target: any): (boolean, string?)
		if not isCurrent(attacker) or not isCurrent(target) or attacker.userId == target.userId then
			return false, nil
		end
		local protection = api.getProtection(target)
		if protection == nil then return false, nil end
		local itemId = if protection.kind == "starter" then nil else protection.kind
		local notice = {
			kind = "Defence", outcome = "blocked", attackerUserId = attacker.userId,
			targetUserId = target.userId, itemId = itemId, actorName = attacker.player.DisplayName,
		}
		deps.notify(attacker, table.clone(notice))
		deps.notify(target, table.clone(notice))
		return true, "PROTECTED"
	end

	-- Called by the SINGLE competition loop; no per-defence timers or connections.
	function api.step()
		local at = now()
		for id, entry in pairs(records) do
			if not isCurrent(entry.session) then records[id] = nil end
		end
		for _, session in ipairs(deps.getReadySessions()) do
			if isCurrent(session) then
				local entry = entryFor(session, at)
				if entry ~= nil and entry.dirty then
					entry.dirty = false
					deps.publish(session)
				end
			end
		end
	end

	function api.onLeave(session: any)
		if type(session) ~= "table" then return end
		local entry = records[session.id]
		if entry ~= nil and entry.session == session then records[session.id] = nil end
	end

	return api
end

return table.freeze(Defence)
