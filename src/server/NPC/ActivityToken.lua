--!nonstrict
-- NPC/ActivityToken.lua
-- Small, synchronous cancellation-token registry for action contexts.
--
-- A context can have one current token. Issuing a replacement invalidates the
-- previous token. Invalidating with an expected token is compare-and-swap safe:
-- a stale action cannot invalidate a newer replacement.

local ActivityToken = {}

local currentByContext = setmetatable({}, {__mode="k"})
local nextGeneration = 0
local TOKEN_MARKER = {}

local function isToken(value)
	return type(value) == "table" and value._marker == TOKEN_MARKER
end

local function validContext(context)
	return context ~= nil
end

local function markInvalid(token)
	if token then
		token.cancelled = true
	end
end

function ActivityToken.issue(context, actionId)
	if not validContext(context) then
		return nil
	end

	local previous = currentByContext[context]
	markInvalid(previous)

	nextGeneration = nextGeneration + 1
	local token = {
		_marker = TOKEN_MARKER,
		context = context,
		actionId = actionId,
		generation = nextGeneration,
		cancelled = false,
	}

	currentByContext[context] = token
	return token
end

function ActivityToken.current(context)
	if not validContext(context) then
		return nil
	end

	local token = currentByContext[context]
	if token and not token.cancelled then
		return token
	end

	return nil
end

function ActivityToken.isCurrent(token)
	if not isToken(token) or token.cancelled then
		return false
	end

	return currentByContext[token.context] == token
end

function ActivityToken.isCancelled(token)
	return not ActivityToken.isCurrent(token)
end

function ActivityToken.invalidate(context, expectedToken)
	-- Also accept invalidate(token) for action code that already holds only its
	-- own token. The explicit (context, token) form is preferred at boundaries.
	if expectedToken == nil and isToken(context) then
		expectedToken = context
		context = expectedToken.context
	end

	if not validContext(context) then
		return false
	end

	local current = currentByContext[context]
	if not current then
		return false
	end

	-- A stale token may never cancel its replacement.
	if expectedToken ~= nil and current ~= expectedToken then
		return false
	end

	markInvalid(current)
	currentByContext[context] = nil
	return true
end

function ActivityToken.reset()
	-- Test/support hook for a fresh deterministic registry. Runtime code should
	-- invalidate action contexts explicitly instead of calling this.
	for context, token in currentByContext do
		markInvalid(token)
		currentByContext[context] = nil
	end
end

return ActivityToken
