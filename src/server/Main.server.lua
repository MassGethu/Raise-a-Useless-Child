--!nonstrict
-- Main.server.lua
-- Server entry point: config, services, transport, sessions and player actions.
--
-- Boot order:
--   1. load Config and the five service modules
--   2. create session lifecycle state and the transport boundary
--   3. initialise World and Economy, then NPC and Multiplayer
--   4. start Multiplayer timers
--   5. register player listeners (Lifecycle.start does the sweep last)
--
-- The lifecycle owns session identity and join/leave. This file owns the
-- snapshot, the action handlers and the service wiring. Every mutation is
-- refused until Lifecycle marks the session ready.

local Players = game:GetService("Players")

local Integration = script.Parent.Integration
local Config = require(Integration.Config)
local Transport = require(Integration.Transport)
local Lifecycle = require(Integration.Lifecycle)

local WorldService = require(script.Parent.WorldService)
local EconomyService = require(script.Parent.EconomyService)
local NPCService = require(script.Parent.NPCService)
local MultiplayerService = require(script.Parent.MultiplayerService)

local ZERO_PUBLIC = {
	cash = 0,
	menace = 0,
	ownedItems = {},
	sabotageCharges = {},
}

-- Per-session StateUpdate revision. Removed when the session ends.
local revisions = {}
local transportReady = false

--------------------------------------------------------------------------
-- Small helpers
--------------------------------------------------------------------------

local function warnCall(label, err)
	warn(("[Main] %s failed: %s"):format(label, tostring(err)))
end

-- Returns ok, firstResult, secondResult. Service errors become ok=false.
local function callService(label, fn, ...)
	if type(fn) ~= "function" then
		return false, "UNAVAILABLE", nil
	end
	local results = table.pack(pcall(fn, ...))
	if not results[1] then
		warnCall(label, results[2])
		return false, "UNAVAILABLE", nil
	end
	return true, results[2], results[3]
end

local function copyMap(source)
	if type(source) ~= "table" then
		return {}
	end
	local copy = {}
	for key, value in source do
		copy[key] = value
	end
	return copy
end

--------------------------------------------------------------------------
-- Snapshot and callbacks
--------------------------------------------------------------------------

local function buildSnapshot(session)
	local revision = (revisions[session.id] or 0) + 1
	revisions[session.id] = revision

	local public = ZERO_PUBLIC
	local publicOk, publicValue = callService("Economy.getPublic", EconomyService.getPublic, session)
	if publicOk and type(publicValue) == "table" then
		public = publicValue
	end

	local progress = nil
	local progressOk, progressValue = callService("Economy.getProgress", EconomyService.getProgress, session)
	if progressOk and type(progressValue) == "table" then
		progress = progressValue
	end

	local npcState = nil
	if session.ready then
		local stateOk, stateValue = callService("NPC.getState", NPCService.getState, session)
		if stateOk and type(stateValue) == "table" then
			npcState = stateValue
		end
	end

	local plot = Lifecycle.getPlot(session)

	local protection = nil
	local protectionOk, protectionValue = callService(
		"Multiplayer.getProtection", MultiplayerService.getProtection, session
	)
	if protectionOk and type(protectionValue) == "table" then
		protection = protectionValue
	end

	local competition = { phase = "idle" }
	local competitionOk, competitionValue = callService(
		"Multiplayer.getCompetition", MultiplayerService.getCompetition
	)
	if competitionOk and type(competitionValue) == "table" then
		competition = competitionValue
	end

	return {
		revision = revision,
		ready = session.ready == true,
		plotId = if session.ready and plot ~= nil then plot.id else nil,
		cash = public.cash or 0,
		menace = public.menace or 0,
		ownedItems = copyMap(public.ownedItems),
		sabotageCharges = copyMap(public.sabotageCharges),
		activityId = if session.ready and npcState ~= nil then npcState.activityId else nil,
		activeItemId = if session.ready and progress ~= nil then progress.activeItemId else nil,
		protection = protection,
		competition = competition,
	}
end

local function publish(session)
	if not transportReady or session == nil or session.active ~= true then
		return
	end
	local ok, snapshot = pcall(buildSnapshot, session)
	if not ok then
		warnCall("buildSnapshot", snapshot)
		return
	end
	local sent, err = pcall(Transport.sendState, session, snapshot)
	if not sent then
		warnCall("Transport.sendState", err)
	end
end

local function notify(session, notice)
	if not transportReady or session == nil or session.active ~= true then
		return
	end
	local ok, err = pcall(Transport.sendNotice, session, notice)
	if not ok then
		warnCall("Transport.sendNotice", err)
	end
end

local function sendResult(session, requestId, ok, code)
	if not transportReady then
		return
	end
	local sent, err = pcall(
		Transport.sendResult,
		session,
		requestId,
		ok == true,
		code or (ok == true and "OK" or "UNAVAILABLE")
	)
	if not sent then
		warnCall("Transport.sendResult", err)
	end
end

local function sendFailure(session, requestId, code)
	sendResult(session, requestId, false, code)
end

--------------------------------------------------------------------------
-- Actions
--------------------------------------------------------------------------

local function handleBuyItem(session, requestId, request)
	if type(request.itemId) ~= "string" then
		sendFailure(session, requestId, "INVALID_REQUEST")
		return
	end

	local ok, bought, code = callService(
		"Economy.buyItem", EconomyService.buyItem, session, request.itemId
	)
	if not ok or bought ~= true then
		sendFailure(session, requestId, code or "UNAVAILABLE")
		return
	end

	-- Each successful purchase stores activeItemId. Equip it immediately;
	-- a visual failure must not undo the authoritative purchase.
	local equipped, equipOk, equipCode = callService(
		"NPC.equip", NPCService.equip, session, request.itemId
	)
	if not equipped or equipOk == false then
		warn(("[Main] equipped item %s could not be shown: %s"):format(
			request.itemId, tostring(equipCode)
		))
	end

	sendResult(session, requestId, true, "OK")
	publish(session)
end

local function handleBuyCharge(session, requestId, request)
	if type(request.itemId) ~= "string" then
		sendFailure(session, requestId, "INVALID_REQUEST")
		return
	end
	local ok, bought, code = callService(
		"Economy.buyCharge", EconomyService.buyCharge, session, request.itemId
	)
	if not ok or bought ~= true then
		sendFailure(session, requestId, code or "UNAVAILABLE")
		return
	end
	sendResult(session, requestId, true, "OK")
	publish(session)
end

local function handleBuyDefence(session, requestId, request)
	if type(request.itemId) ~= "string" then
		sendFailure(session, requestId, "INVALID_REQUEST")
		return
	end
	-- Multiplayer owns the full defence purchase transaction.
	local ok, activated, code = callService(
		"Multiplayer.activateDefence", MultiplayerService.activateDefence, session, request.itemId
	)
	if not ok or activated ~= true then
		sendFailure(session, requestId, code or "UNAVAILABLE")
		return
	end
	sendResult(session, requestId, true, "OK")
	publish(session)
end

local function handleSabotage(session, requestId, request)
	if type(request.itemId) ~= "string" then
		sendFailure(session, requestId, "INVALID_REQUEST")
		return
	end
	local targetUserId = request.targetUserId
	if type(targetUserId) ~= "number" or targetUserId ~= math.floor(targetUserId) then
		sendFailure(session, requestId, "INVALID_REQUEST")
		return
	end

	-- Targets resolve only from active ready sessions.
	local target = Lifecycle.getSessionByUserId(targetUserId)
	if target == nil or target == session then
		sendFailure(session, requestId, "INVALID_TARGET")
		return
	end

	local ok, accepted, code = callService(
		"Multiplayer.attempt",
		MultiplayerService.attempt,
		session,
		target,
		request.itemId,
		requestId
	)
	if not ok or accepted ~= true then
		sendFailure(session, requestId, code or "UNAVAILABLE")
		publish(session)
		return
	end

	sendResult(session, requestId, true, "OK")
	publish(session)
	publish(target)
end

local function handleRequest(session, request)
	if type(session) ~= "table" or type(request) ~= "table" then
		return
	end
	local requestId = request.requestId
	if type(requestId) ~= "string" then
		return
	end
	local action = request.action
	if type(action) ~= "string" then
		sendFailure(session, requestId, "INVALID_REQUEST")
		return
	end

	if not Lifecycle.isCurrent(session) then
		sendFailure(session, requestId, "NOT_READY")
		return
	end

	-- Sync is the one action allowed before readiness; it returns a
	-- ready=false snapshot with zero balances.
	if action == "Sync" then
		sendResult(session, requestId, true, "OK")
		publish(session)
		return
	end

	if session.ready ~= true then
		sendFailure(session, requestId, "NOT_READY")
		return
	end

	if action == "BuyItem" then
		handleBuyItem(session, requestId, request)
	elseif action == "BuyCharge" then
		handleBuyCharge(session, requestId, request)
	elseif action == "BuyDefence" then
		handleBuyDefence(session, requestId, request)
	elseif action == "Sabotage" then
		handleSabotage(session, requestId, request)
	else
		sendFailure(session, requestId, "INVALID_REQUEST")
	end
end

--------------------------------------------------------------------------
-- Boot
--------------------------------------------------------------------------

local deps = {
	players = Players,
	config = Config,
	world = WorldService,
	economy = EconomyService,
	npc = NPCService,
	multiplayer = MultiplayerService,
	publish = publish,
	notify = notify,
	getReadySessions = Lifecycle.getReadySessions,
	getSession = Lifecycle.getSession,
	getSessionByUserId = Lifecycle.getSessionByUserId,
	onSessionEnded = function(session)
		revisions[session.id] = nil
	end,
}

Lifecycle.init(deps)

local transportOk = Transport.init({
	getSession = Lifecycle.getSession,
	onRequest = handleRequest,
})
transportReady = transportOk ~= false
if not transportReady then
	warn("[Main] Transport.init returned false; client requests will not be served")
end

-- Initialise dependencies in contract order.
WorldService.init(deps)
EconomyService.init(deps)
NPCService.init(deps)
MultiplayerService.init(deps)

-- Start bounded server timers only after every service has its dependencies.
if type(MultiplayerService.start) == "function" then
	MultiplayerService.start()
end

-- Listeners first, existing players second; Lifecycle deduplicates by player.
Lifecycle.start()

game:BindToClose(function()
	Lifecycle.shutdown()
end)
