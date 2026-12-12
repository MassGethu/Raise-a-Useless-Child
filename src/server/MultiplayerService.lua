--!nonstrict

local Runtime = require(script.Parent.Multiplayer.Runtime)

local MultiplayerService = {}
local runtime = nil

function MultiplayerService.init(deps)
	runtime = Runtime.new(deps)
end

local function getRuntime()
	assert(runtime ~= nil, "MultiplayerService.init(deps) must run before use")
	return runtime
end

function MultiplayerService.attempt(session, targetSession, sabotageId, requestId)
	return getRuntime():attempt(session, targetSession, sabotageId, requestId)
end

function MultiplayerService.activateDefence(session, defenceId)
	return getRuntime():activateDefence(session, defenceId)
end

function MultiplayerService.getProtection(session)
	return getRuntime():getProtection(session)
end

function MultiplayerService.practice(session, typeId)
	return getRuntime():practice(session, typeId)
end

function MultiplayerService.getCompetition()
	return getRuntime():getCompetition()
end

function MultiplayerService.onLeave(session)
	if runtime ~= nil then
		runtime:onLeave(session)
	end
end

function MultiplayerService.start()
	return getRuntime():start()
end

return MultiplayerService
