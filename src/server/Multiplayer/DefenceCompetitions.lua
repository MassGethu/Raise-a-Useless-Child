--!strict
-- B3 keeps ownership of MultiplayerService.lua/attempt. Bind this inside its init.
local Defence = require(script.Parent.Defence)
local Competitions = require(script.Parent.Competitions)
local DefenceCompetitions = {}

function DefenceCompetitions.new(deps: any, runtime: any?): any
	local defence = Defence.new(deps, runtime)
	local competitionRuntime = table.clone(runtime or {})
	local beforeStep = competitionRuntime.beforeStep
	competitionRuntime.beforeStep = function()
		defence.step()
		if beforeStep ~= nil then beforeStep() end
	end
	local competitions = Competitions.new(deps, competitionRuntime)
	return {
		activateDefence = defence.activateDefence,
		getProtection = defence.getProtection,
		blockEligibleAttempt = defence.blockEligibleAttempt,
		getCompetition = competitions.getCompetition,
		start = competitions.start,
		step = competitions.step, -- internal, not a RemoteEvent handler
		onLeave = function(session: any)
			defence.onLeave(session)
			competitions.onLeave(session)
		end,
	}
end

return table.freeze(DefenceCompetitions)
