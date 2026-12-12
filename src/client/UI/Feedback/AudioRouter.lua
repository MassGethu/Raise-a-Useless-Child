local AudioRouter = {}

local MAX_EVENT_KEYS = 128
local MAX_REQUEST_KEYS = 256
local REQUEST_TTL = 10
local MISSING_EVENT_COALESCE = 0.75

local EXPECTED_ACTIONS = {
	Sync = true,
	BuyItem = true,
	EquipItem = true,
	UpgradeHouse = true,
	BuyCharge = true,
	BuyDefence = true,
	Sabotage = true,
}

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function identifier(value)
	if type(value) == "string" then
		if value ~= "" then
			return value
		end
	elseif isFiniteNumber(value) then
		return tostring(value)
	end
	return nil
end

local function field(value)
	if value == nil then
		return "-"
	end
	return type(value) .. ":" .. tostring(value)
end

local function removeFirst(list)
	if #list == 0 then
		return nil
	end
	local value = list[1]
	table.remove(list, 1)
	return value
end

function AudioRouter.new(playCue, now)
	local emitCue = playCue
	local clock = now
	if type(clock) ~= "function" then
		clock = os.clock
	end

	local destroyed = false
	local eventSeen = {}
	local eventOrder = {}
	local fallbackSeen = {}
	local fallbackOrder = {}
	local requestSeen = {}
	local requestOrder = {}
	local countdownSeen = {}
	local countdownOrder = {}

	local function currentTime()
		local ok, value = pcall(clock)
		if ok and isFiniteNumber(value) then
			return value
		end
		return os.clock()
	end

	local function play(cue)
		if destroyed or type(emitCue) ~= "function" then
			return false
		end
		local ok = pcall(emitCue, cue)
		return ok
	end

	local function rememberEvent(key)
		if eventSeen[key] ~= nil then
			return false
		end
		if #eventOrder >= MAX_EVENT_KEYS then
			local oldest = removeFirst(eventOrder)
			if oldest ~= nil then
				eventSeen[oldest] = nil
			end
		end
		eventSeen[key] = true
		table.insert(eventOrder, key)
		return true
	end

	local function pruneFallback(current)
		local index = #fallbackOrder
		while index >= 1 do
			local key = fallbackOrder[index]
			local stamp = fallbackSeen[key]
			if stamp == nil or (current >= stamp and current - stamp >= MISSING_EVENT_COALESCE) then
				fallbackSeen[key] = nil
				table.remove(fallbackOrder, index)
			end
			index -= 1
		end
	end

	local function rememberFallback(key, current)
		pruneFallback(current)
		local previous = fallbackSeen[key]
		if previous ~= nil and current >= previous and current - previous < MISSING_EVENT_COALESCE then
			return false
		end
		if previous == nil then
			if #fallbackOrder >= MAX_EVENT_KEYS then
				local oldest = removeFirst(fallbackOrder)
				if oldest ~= nil then
					fallbackSeen[oldest] = nil
				end
			end
			table.insert(fallbackOrder, key)
		end
		fallbackSeen[key] = current
		return true
	end

	local function pruneRequests(current)
		while #requestOrder > 0 do
			local oldest = requestOrder[1]
			local entry = requestSeen[oldest]
			if entry == nil or current >= entry.expiresAt then
				removeFirst(requestOrder)
				requestSeen[oldest] = nil
			else
				break
			end
		end
	end

	local function rememberRequest(requestId, entry, current)
		local previous = requestSeen[requestId]
		if previous ~= nil and current < previous.expiresAt then
			return false
		end
		if previous ~= nil then
			requestSeen[requestId] = nil
		end
		if #requestOrder >= MAX_REQUEST_KEYS then
			local oldest = removeFirst(requestOrder)
			if oldest ~= nil then
				requestSeen[oldest] = nil
			end
		end
		entry.createdAt = current
		entry.expiresAt = current + REQUEST_TTL
		requestSeen[requestId] = entry
		table.insert(requestOrder, requestId)
		return true
	end

	local function rememberCountdown(eventKey)
		local entry = countdownSeen[eventKey]
		if entry ~= nil then
			return entry
		end
		if #countdownOrder >= MAX_EVENT_KEYS then
			local oldest = removeFirst(countdownOrder)
			if oldest ~= nil then
				countdownSeen[oldest] = nil
			end
		end
		entry = { mask = 0 }
		countdownSeen[eventKey] = entry
		table.insert(countdownOrder, eventKey)
		return entry
	end

	local function cueForNotice(notice)
		if type(notice) ~= "table" then
			return nil
		end

		local kind = notice.kind
		local outcome = notice.outcome
		if kind == "Sabotage" then
			if outcome == "disruption" then
				return "disruption"
			elseif outcome == "minor_benefit" or outcome == "major_benefit" then
				return "backfire"
			elseif outcome == "blocked" then
				return "blocked"
			end
		elseif kind == "Defence" and outcome == "blocked" then
			return "blocked"
		elseif kind == "Competition" then
			if outcome == "prepared" then
				return "purchase"
			elseif outcome == "announced" then
				return "competition_announced"
			elseif outcome == "resolved" then
				return "competition_resolved"
			end
		end
		return nil
	end

	local function noticeFallbackKey(notice, cue)
		-- The two perspectives can use Sabotage/Defence and different item IDs.
		-- Without a stable event ID, coalesce only briefly by the affected pair.
		if cue == "blocked" then
			return table.concat({cue, field(notice.attackerUserId), field(notice.targetUserId)}, "|")
		end
		return table.concat({
			cue,
			field(notice.kind),
			field(notice.outcome),
			field(notice.attackerUserId),
			field(notice.targetUserId),
			field(notice.actorName),
			field(notice.itemId),
			field(notice.winnerUserId),
			field(notice.winnerName),
			notice.typeId and field(notice.typeId) or "-",
		}, "|")
	end

	local router = {}

	function router.trackRequest(request)
		if destroyed or type(request) ~= "table" then
			return
		end
		local requestId = identifier(request.requestId)
		local action = request.action
		if requestId == nil or not EXPECTED_ACTIONS[action] then
			return
		end

		local current = currentTime()
		pruneRequests(current)
		local entry = {
			requestId = requestId,
			action = action,
			itemId = type(request.itemId) == "string" and request.itemId or nil,
			resolved = false,
		}
		rememberRequest(requestId, entry, current)
	end

	function router.onResult(result)
		if destroyed or type(result) ~= "table" then
			return
		end
		local requestId = identifier(result.requestId)
		local code = result.code
		if requestId == nil or type(code) ~= "string" then
			return
		end
		if result.ok ~= true and result.ok ~= false then
			return
		end

		local current = currentTime()
		pruneRequests(current)
		local entry = requestSeen[requestId]
		if entry == nil or entry.resolved then
			return
		end
		if result.ok == true and code ~= "OK" then
			return
		end
		if result.ok == false and code == "OK" then
			return
		end

		entry.resolved = true
		if result.ok == true then
			if entry.action == "BuyItem" or entry.action == "BuyCharge" or entry.action == "EquipItem" or entry.action == "UpgradeHouse" then
				play("purchase")
			elseif entry.action == "BuyDefence" then
				if entry.itemId == "shield" then
					play("shield_activate")
				else
					play("purchase")
				end
			end
		elseif code ~= "DUPLICATE" and code ~= "PROTECTED" then
			play("item_rejected")
		end
	end

	function router.onNotice(notice)
		if destroyed or type(notice) ~= "table" then
			return false
		end
		local cue = cueForNotice(notice)
		if cue == nil then
			return false
		end

		local eventId = identifier(notice.eventId)
		if eventId ~= nil then
			local key = cue .. "|" .. eventId
			if not rememberEvent(key) then
				return false
			end
		else
			local current = currentTime()
			local key = noticeFallbackKey(notice, cue)
			if not rememberFallback(key, current) then
				return false
			end
		end

		play(cue)
		return true
	end

	function router.countdown(eventId, remaining)
		if destroyed or identifier(eventId) == nil or not isFiniteNumber(remaining) then
			return false
		end
		if remaining ~= 1 and remaining ~= 2 and remaining ~= 3 then
			return false
		end

		local eventKey = identifier(eventId)
		local entry = rememberCountdown(eventKey)
		local bit = remaining == 1 and 1 or (remaining == 2 and 2 or 4)
		if entry.mask % (bit * 2) >= bit then
			return false
		end
		entry.mask += bit
		play("competition_tick")
		return true
	end

	function router.destroy()
		if destroyed then
			return
		end
		destroyed = true
		emitCue = nil
		for key in pairs(eventSeen) do
			eventSeen[key] = nil
		end
		for key in pairs(fallbackSeen) do
			fallbackSeen[key] = nil
		end
		for key in pairs(requestSeen) do
			requestSeen[key] = nil
		end
		for key in pairs(countdownSeen) do
			countdownSeen[key] = nil
		end
		eventOrder = {}
		fallbackOrder = {}
		requestOrder = {}
		countdownOrder = {}
	end

	return router
end

return AudioRouter
