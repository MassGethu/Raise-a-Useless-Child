--!strict

local Requests = {}
Requests.__index = Requests

local MAX_REQUEST_ID_LENGTH = 64
local MAX_PENDING = 8
local REQUEST_TIMEOUT_SECONDS = 10

local ALLOWED_ACTIONS = {
	Sync = true,
	BuyItem = true,
	BuyCharge = true,
	BuyDefence = true,
	Sabotage = true,
}

local RESULT_MESSAGES = {
	OK = "Done.",
	INVALID_REQUEST = "That request is invalid.",
	NOT_READY = "You are not ready yet.",
	RATE_LIMITED = "Too many requests. Try again shortly.",
	DUPLICATE = "That action is already pending.",
	UNKNOWN_ITEM = "That item is unavailable.",
	ALREADY_OWNED = "You already own that.",
	INSUFFICIENT_FUNDS = "You need more Cash or Menace for that purchase.",
	NO_CHARGE = "No charges remain.",
	INVALID_TARGET = "Choose a valid target.",
	OUT_OF_RANGE = "Move closer to that child.",
	PROTECTED = "That child is protected.",
	COOLDOWN = "Wait before trying again.",
	TARGET_LIMIT = "That target has been hit too often.",
	UNAVAILABLE = "That action is unavailable right now.",
}

local UNKNOWN_RESULT_MESSAGE = "Something went wrong. Please try again."
local TIMEOUT_MESSAGE = "Request timed out; the outcome is unknown. Check your state before trying again."

local function isNonEmptyString(value: any): boolean
	return type(value) == "string" and #value > 0
end

local function isPositiveInteger(value: any): boolean
	-- Studio multi-client test players may have negative user IDs.
	-- Actual target authorization remains entirely on the server.
	return type(value) == "number" and value == value and value ~= 0 and value % 1 == 0
end

local function callSafely(callback: (...any) -> (), ...: any)
	pcall(callback, ...)
end

function Requests.new(deps: any)
	assert(type(deps) == "table", "Requests.new requires dependencies")
	assert(type(deps.fire) == "function", "Requests.new requires deps.fire")
	assert(type(deps.guid) == "function", "Requests.new requires deps.guid")
	assert(type(deps.clock) == "function", "Requests.new requires deps.clock")
	assert(type(deps.onChange) == "function", "Requests.new requires deps.onChange")
	assert(type(deps.onFeedback) == "function", "Requests.new requires deps.onFeedback")

	local self = setmetatable({
		_fire = deps.fire,
		_guid = deps.guid,
		_clock = deps.clock,
		_onChange = deps.onChange,
		_onFeedback = deps.onFeedback,
		_pendingByKey = {},
		_pendingByRequestId = {},
		_pendingCount = 0,
		_sequence = 0,
		_destroyed = false,
	}, Requests)

	return self
end

function Requests:_pendingSnapshot(): any
	local snapshot: any = {}
	for key in pairs(self._pendingByKey) do
		snapshot[key] = true
	end
	return snapshot
end

function Requests:_notifyChange()
	if not self._destroyed then
		callSafely(self._onChange, self:_pendingSnapshot())
	end
end

function Requests:_feedback(text: string, tone: string, result: any?)
	if not self._destroyed then
		callSafely(self._onFeedback, text, tone, result)
	end
end

function Requests:_removeEntry(entry: any): boolean
	if self._pendingByRequestId[entry.requestId] ~= entry then
		return false
	end

	self._pendingByRequestId[entry.requestId] = nil
	if self._pendingByKey[entry.key] == entry then
		self._pendingByKey[entry.key] = nil
		self._pendingCount -= 1
	end
	return true
end

function Requests:_allocateRequestId(): string?
	local guidOk, guid = pcall(self._guid)
	if not guidOk or not isNonEmptyString(guid) then
		return nil
	end
	-- A monotonic suffix guarantees uniqueness even with a repeated GUID stub.
	-- No unbounded history of completed requests is retained.
	self._sequence += 1
	local requestId = guid .. "-" .. tostring(self._sequence)
	if #requestId > MAX_REQUEST_ID_LENGTH then return nil end
	return requestId
end

function Requests:_validateAction(action: any, itemId: any, targetUserId: any): string?
	if type(action) ~= "string" or not ALLOWED_ACTIONS[action] then
		return "INVALID_REQUEST"
	end

	if action == "Sync" then
		if itemId ~= nil or targetUserId ~= nil then
			return "INVALID_REQUEST"
		end
		return nil
	end

	if not isNonEmptyString(itemId) then
		return "INVALID_REQUEST"
	end

	if action == "Sabotage" then
		if not isPositiveInteger(targetUserId) then
			return "INVALID_REQUEST"
		end
	elseif targetUserId ~= nil then
		return "INVALID_REQUEST"
	end

	return nil
end

function Requests:_reject(code: string): (nil, string)
	self:_feedback(RESULT_MESSAGES[code] or UNKNOWN_RESULT_MESSAGE, "error", nil)
	return nil, code
end

function Requests:send(action: any, itemId: any?, targetUserId: any?): (string?, string?)
	if self._destroyed then
		return self:_reject("UNAVAILABLE")
	end

	local validationCode = self:_validateAction(action, itemId, targetUserId)
	if validationCode ~= nil then
		return self:_reject(validationCode)
	end

	local key = action .. ":" .. (itemId or "")
	if self._pendingByKey[key] ~= nil then
		return self:_reject("DUPLICATE")
	end
	if self._pendingCount >= MAX_PENDING then
		return self:_reject("RATE_LIMITED")
	end

	local requestId = self:_allocateRequestId()
	if requestId == nil then
		return self:_reject("UNAVAILABLE")
	end

	local clockOk, sentAt = pcall(self._clock)
	if not clockOk or type(sentAt) ~= "number" or sentAt ~= sentAt then
		return self:_reject("UNAVAILABLE")
	end

	local entry = {
		key = key,
		action = action,
		itemId = itemId,
		targetUserId = targetUserId,
		requestId = requestId,
		sentAt = sentAt,
	}
	self._pendingByKey[key] = entry
	self._pendingByRequestId[requestId] = entry
	self._pendingCount += 1
	self:_notifyChange()

	local payload: any = {
		requestId = requestId,
		action = action,
	}
	if itemId ~= nil then
		payload.itemId = itemId
	end
	if targetUserId ~= nil then
		payload.targetUserId = targetUserId
	end

	local fireOk = pcall(self._fire, payload)
	if not fireOk then
		self:_removeEntry(entry)
		self:_notifyChange()
		return self:_reject("UNAVAILABLE")
	end

	return requestId, nil
end

function Requests:handle(result: any): boolean
	if self._destroyed or type(result) ~= "table" then
		return false
	end
	for field in pairs(result) do
		if field ~= "requestId" and field ~= "ok" and field ~= "code" then
			return false
		end
	end
	if not isNonEmptyString(result.requestId) or #result.requestId > MAX_REQUEST_ID_LENGTH then
		return false
	end
	if type(result.ok) ~= "boolean" or not isNonEmptyString(result.code) then
		return false
	end
	if result.ok ~= (result.code == "OK") then return false end

	local entry = self._pendingByRequestId[result.requestId]
	if entry == nil then
		return false
	end
	if not self:_removeEntry(entry) then
		return false
	end

	self:_notifyChange()
	local message = RESULT_MESSAGES[result.code] or UNKNOWN_RESULT_MESSAGE
	local tone = if result.ok then "success" else "error"
	-- Enrich only the local callback, never the v1 remote payload.
	self:_feedback(message, tone, { requestId = result.requestId, ok = result.ok, code = result.code,
		action = entry.action, itemId = entry.itemId })
	return true
end

function Requests:getPending(): any
	return self:_pendingSnapshot()
end

function Requests:sweep()
	if self._destroyed or self._pendingCount == 0 then
		return
	end

	local clockOk, now = pcall(self._clock)
	if not clockOk or type(now) ~= "number" or now ~= now then
		return
	end

	local expired = {}
	for key, entry in pairs(self._pendingByKey) do
		if now - entry.sentAt >= REQUEST_TIMEOUT_SECONDS then
			table.insert(expired, key)
		end
	end
	table.sort(expired)

	for _, key in ipairs(expired) do
		local entry = self._pendingByKey[key]
		if entry ~= nil and self:_removeEntry(entry) then
			self:_feedback(TIMEOUT_MESSAGE, "warning", nil)
		end
	end
	if #expired > 0 then
		self:_notifyChange()
	end
end

function Requests:destroy()
	if self._destroyed then
		return
	end

	local hadPending = self._pendingCount > 0
	self._destroyed = true
	for key in pairs(self._pendingByKey) do
		self._pendingByKey[key] = nil
	end
	for requestId in pairs(self._pendingByRequestId) do
		self._pendingByRequestId[requestId] = nil
	end
	self._pendingCount = 0

	if hadPending then
		callSafely(self._onChange, {})
	end
end

return Requests
