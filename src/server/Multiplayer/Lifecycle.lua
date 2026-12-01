--!strict

local MAX_ACCEPTED_REQUESTS = 256
local MAX_REQUEST_ID_LENGTH = 64

export type Session = {
	player: Player,
	userId: number,
	id: string,
	active: boolean,
	ready: boolean,
}

type Notice = {
	kind: string,
	attackerUserId: number,
	targetUserId: number,
	actorName: string,
	itemId: string,
	outcome: string,
}

type Notify = (session: Session, notice: Notice) -> ()

type Dependencies = {
	notify: Notify,
}

type AcceptedRequests = {
	ids: {[string]: boolean},
	count: number,
}

type Lifecycle = {
	seen: (session: Session, requestId: string) -> boolean,
	canAccept: (session: Session, requestId: string) -> (boolean, string),
	accept: (session: Session, requestId: string) -> boolean,
	notice: (attacker: Session, target: Session, itemId: string, outcome: string) -> (),
	remove: (session: Session) -> (),
	nextSequence: () -> number,
}

local function isValidSession(session: any): boolean
	return type(session) == "table"
end

local function isValidRequestId(requestId: any): boolean
	return type(requestId) == "string"
		and #requestId > 0
		and #requestId <= MAX_REQUEST_ID_LENGTH
end

local function new(deps: Dependencies): Lifecycle
	local acceptedBySession: {[any]: AcceptedRequests} = {}
	local sequence = 0

	local function getAccepted(session: Session): AcceptedRequests?
		return acceptedBySession[session]
	end

	local function seen(session: Session, requestId: string): boolean
		if not isValidSession(session) or not isValidRequestId(requestId) then
			return false
		end

		local accepted = getAccepted(session)
		return accepted ~= nil and accepted.ids[requestId] == true
	end

	local function canAccept(session: Session, requestId: string): (boolean, string)
		if not isValidSession(session) or not isValidRequestId(requestId) then
			return false, "INVALID_REQUEST"
		end

		local accepted = getAccepted(session)
		if accepted ~= nil then
			if accepted.ids[requestId] == true then
				return false, "DUPLICATE"
			end
			if accepted.count >= MAX_ACCEPTED_REQUESTS then
				return false, "RATE_LIMITED"
			end
		end

		return true, "OK"
	end

	local function accept(session: Session, requestId: string): boolean
		local ok = canAccept(session, requestId)
		if not ok then
			return false
		end

		local accepted = getAccepted(session)
		if accepted == nil then
			accepted = {
				ids = {},
				count = 0,
			}
			acceptedBySession[session] = accepted
		end

		accepted.ids[requestId] = true
		accepted.count += 1
		return true
	end

	local function notice(
		attacker: Session,
		target: Session,
		itemId: string,
		outcome: string
	): ()
		local payload: Notice = {
			kind = "Sabotage",
			attackerUserId = attacker.userId,
			targetUserId = target.userId,
			actorName = attacker.player.DisplayName,
			itemId = itemId,
			outcome = outcome,
		}

		deps.notify(attacker, payload)
		deps.notify(target, payload)
	end

	local function remove(session: Session): ()
		if isValidSession(session) then
			acceptedBySession[session] = nil
		end
	end

	local function nextSequence(): number
		sequence += 1
		return sequence
	end

	return {
		seen = seen,
		canAccept = canAccept,
		accept = accept,
		notice = notice,
		remove = remove,
		nextSequence = nextSequence,
	}
end

return {
	new = new,
}
