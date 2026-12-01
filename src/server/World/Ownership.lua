--!strict

local Ownership = {}

type Plot = {
	id: number,
	model: Instance,
	playerSpawn: BasePart,
	childSpawn: BasePart,
	bounds: BasePart,
}

type Session = {
	player: Player,
	userId: number,
	id: string,
	active: boolean,
	ready: boolean,
}

type Claim = {
	session: Session,
	player: Player,
	userId: number,
	plot: Plot,
}

type Registry = {
	claim: (session: Session) -> Plot?,
	release: (session: Session) -> (),
	get: (session: Session) -> Plot?,
}

local function setOwnerUserId(plot: Plot, userId: number?): ()
	-- Plot models are supplied by WorldService. This is the only runtime state
	-- Ownership writes on a model; no Instances are looked up at require time.
	plot.model:SetAttribute("OwnerUserId", userId)
end

function Ownership.new(plots: { Plot }): Registry
	-- The registry is deliberately bounded by the supplied plot array. It keeps
	-- one record per slot rather than retaining session history indefinitely.
	local claims: { [number]: Claim? } = {}

	-- OwnerUserId is runtime-only. A newly constructed server registry has no
	-- live claims; discard any attribute left on an imported/saved map.
	for _, plot in ipairs(plots) do
		setOwnerUserId(plot, nil)
	end
	local registry = {} :: Registry

	registry.claim = function(session: Session): Plot?
		-- A session may claim only while active. In particular, an old session
		-- cannot reclaim its former slot after Integration marks it inactive.
		if type(session) ~= "table" or session.active ~= true or session.player == nil
			or type(session.id) ~= "string" or session.id == ""
			or type(session.userId) ~= "number" or session.userId ~= session.userId
			or math.abs(session.userId) == math.huge or session.userId % 1 ~= 0
		then
			return nil
		end

		local availableIndex: number? = nil
		local emptyIndex: number? = nil

		-- First scan every slot for identity conflicts. This must happen before
		-- choosing a free slot so a duplicate Player/userId cannot take a second
		-- plot merely because the first slot is occupied by another session.
		for index = 1, #plots do
			local claim = claims[index]
			if claim ~= nil then
				if claim.session == session then
					-- Exact active-session retries are idempotent. An exact inactive
					-- session is never allowed to claim again.
					if session.active == true then
						return claim.plot
					end
					return nil
				end

				if claim.session.active == true then
					if claim.player == session.player or claim.userId == session.userId then
						return nil
					end
				else
					-- An inactive record is reclaimable, but only after all active
					-- duplicate checks above have completed.
					if availableIndex == nil then
						availableIndex = index
					end
				end
			elseif availableIndex == nil then
				if emptyIndex == nil then
					emptyIndex = index
				end
			end
		end
		if availableIndex == nil then
			availableIndex = emptyIndex
		end

		if availableIndex == nil then
			return nil
		end

		local plot = plots[availableIndex]
		local previousClaim = claims[availableIndex]
		if previousClaim ~= nil then
			-- Clear only the stale claim being replaced. A later stale release
			-- cannot reach this slot because its exact record is discarded now.
			setOwnerUserId(previousClaim.plot, nil)
		end

		claims[availableIndex] = {
			session = session,
			player = session.player,
			userId = session.userId,
			plot = plot,
		}
		setOwnerUserId(plot, session.userId)
		return plot
	end

	registry.release = function(session: Session): ()
		if type(session) ~= "table" then
			return
		end

		-- Release compares the session table itself, not id/user fields. It is
		-- valid after active=false, which is the normal leave cleanup order.
		for index = 1, #plots do
			local claim = claims[index]
			if claim ~= nil and claim.session == session then
				setOwnerUserId(claim.plot, nil)
				claims[index] = nil
				return
			end
		end
	end

	registry.get = function(session: Session): Plot?
		if type(session) ~= "table" or session.active ~= true then
			return nil
		end

		for index = 1, #plots do
			local claim = claims[index]
			if claim ~= nil and claim.session == session then
				return claim.plot
			end
		end
		return nil
	end

	return registry
end

return Ownership
