--!strict
-- Combined B3+B4 facade. No remotes, profile internals or sibling service imports.
local Sabotage = require(script.Parent.Multiplayer.Sabotage)
local DefenceCompetitions = require(script.Parent.Multiplayer.DefenceCompetitions)
local service = {}
local current = nil

-- Internal constructor for isolated tests/composition. Integration still calls init(deps).
function service.new(deps, runtime)
	local b4 = DefenceCompetitions.new(deps, runtime)
	local sabotageDeps = table.clone(deps)
	sabotageDeps.config = table.clone(deps.config or {})
	sabotageDeps.config.sabotage = table.clone(sabotageDeps.config.sabotage or {})
	-- One authoritative starter clock: B4 owns starter protection and expiry publication.
	sabotageDeps.config.sabotage.starterProtection = 0
	sabotageDeps.getActiveProtection = b4.getProtection
	if runtime then
		sabotageDeps.clock = runtime.now or sabotageDeps.clock
		sabotageDeps.roll = runtime.roll or sabotageDeps.roll
	end
	local b3 = Sabotage.new(sabotageDeps)
	return {
		attempt = b3.attempt,
		activateDefence = b4.activateDefence,
		getProtection = b4.getProtection,
		getCompetition = b4.getCompetition,
		start = function()
			b3.start()
			return b4.start()
		end,
		onLeave = function(session)
			b3.onLeave(session)
			b4.onLeave(session)
		end,
		step = b4.step, -- Internal deterministic test seam; never bound to a client remote.
	}
end

function service.init(deps)
	assert(current == nil, "MultiplayerService already initialized")
	current = service.new(deps, nil)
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
	if current then return current.start() end
	return false
end

function service.activateDefence(session, defenceId)
	if not current then return false, "UNAVAILABLE" end
	return current.activateDefence(session, defenceId)
end

function service.getCompetition()
	if current then return current.getCompetition() end
	return { phase = "idle" }
end

return service
