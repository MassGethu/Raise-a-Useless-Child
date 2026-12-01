--!strict
-- B3 facade. Integration should compose Sabotage.new(deps) with the separate B4 service.
-- This packet does not implement paid defences or competition scheduling.
local Sabotage = require(script.Parent.Multiplayer.Sabotage)
local service = {}
local current = nil

function service.init(deps)
	assert(current == nil, "MultiplayerService already initialized")
	current = Sabotage.new(deps)
end

function service.attempt(session, targetSession, sabotageId, requestId)
	if not current then return false, "UNAVAILABLE" end
	return current.attempt(session, targetSession, sabotageId, requestId)
end

function service.getProtection(session)
	if not current then return nil end
	return current.getProtection(session)
end

function service.onLeave(session)
	if current then current.onLeave(session) end
end

function service.start()
	if current then current.start() end
end

function service.activateDefence(_session, _defenceId)
	return false, "UNAVAILABLE"
end

function service.getCompetition()
	return { phase = "idle" }
end

return service
