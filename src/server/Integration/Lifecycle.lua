--!nonstrict
-- Lifecycle.lua
-- Server-side player sessions: join, respawn, readiness and leave cleanup.
--
-- The entry point injects every dependency through init(deps):
--   players       Players service (or a fake with PlayerAdded/PlayerRemoving/GetPlayers)
--   world         World service (claim/release/placePlayer)
--   economy       Economy service (load/close/getProgress)
--   npc           NPC service (spawn/remove/equip)
--   multiplayer   Multiplayer service (onLeave)
--   publish       function(session), never yields
--   notify        function(session, notice), never yields
--   onSessionEnded optional function(session), never yields
--   spawn/wait    optional scheduler overrides for deterministic tests
--
-- A session is exactly {player, userId, id, active, ready}. Everything else
-- (join phase, rollback flags, connections) lives on a private record, so the
-- services never see lifecycle bookkeeping. The record is the identity token:
-- a stale join task can never clean up a newer session for the same user.

local Lifecycle = {}

-- Roblox supplies warn; the Luau CLI test harness does not.
local warnFn = if type(warn) == "function" then warn else print

local deps = nil

-- records[player] = record; recordsById[session.id] = record
local records = {}
local recordsById = {}
-- Tracks active yielding Economy.close calls per userId so a fast rejoin
-- waits for the prior profile close to finish before opening a new session.
local closingByUserId = {}

local playerAddedConnection = nil
local playerRemovingConnection = nil
local started = false
local joinCounter = 0
local shuttingDown = false

--------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------

local function newSessionId(userId, counter)
	local stamp = math.floor(os.clock() * 1000)
	return string.format("u%d-%d-%d-%d", userId or 0, counter, os.time(), stamp)
end

local function spawnTask(fn)
	local scheduler = deps and deps.spawn
	if type(scheduler) == "function" then
		return scheduler(fn)
	end
	return task.spawn(fn)
end

local function waitTick(seconds)
	local waiter = deps and deps.wait
	if type(waiter) == "function" then
		return waiter(seconds)
	end
	return task.wait(seconds)
end

local function isCurrent(record)
	if record == nil or record.session == nil then
		return false
	end
	local session = record.session
	return session.active == true
		and records[session.player] == record
		and recordsById[session.id] == record
end

local function callService(service, method, ...)
	if service == nil or type(service[method]) ~= "function" then
		return false, nil
	end
	local results = table.pack(pcall(service[method], ...))
	if not results[1] then
		warnFn(("[Lifecycle] %s failed: %s"):format(method, tostring(results[2])))
		return false, nil
	end
	return true, results[2], results[3]
end

local function publish(session)
	if deps and type(deps.publish) == "function" then
		-- Publishing is best-effort: a broken snapshot must not break a join.
		pcall(deps.publish, session)
	end
end

local function placeCharacter(session, character)
	if character == nil then
		return
	end
	if not isCurrent(recordsById[session.id]) or session.ready ~= true then
		return
	end
	if type(character) ~= "userdata" or character.Parent ~= nil then
		callService(deps.world, "placePlayer", session, character)
		return
	end
	-- CharacterAdded fires before the engine parents the character and applies
	-- its default spawn position. Place the character after that, then
	-- recheck the session and the current character after the yields.
		spawnTask(function()
			local waited = 0
			while character.Parent == nil and waited < 5 do
				waited += waitTick(0.05) or 0.05
				local currentPlayer = session.player
				if not isCurrent(recordsById[session.id]) or session.ready ~= true then
					return
				end
				if currentPlayer == nil or (currentPlayer.Character ~= nil and currentPlayer.Character ~= character) then
					return
				end
			end
			waitTick()
			local player = session.player
		if character.Parent == nil or player == nil or player.Character ~= character then
			return
		end
		if not isCurrent(recordsById[session.id]) or session.ready ~= true then
			return
		end
		callService(deps.world, "placePlayer", session, character)
	end)
end

local function placeCurrentCharacter(record)
	local player = record.session.player
	local character = player and player.Character
	if character ~= nil then
		placeCharacter(record.session, character)
	end
end

local function kick(player, message)
	if player == nil or type(player.Kick) ~= "function" then
		return
	end
	pcall(player.Kick, player, message)
end

--------------------------------------------------------------------------
-- Cleanup / rollback
--------------------------------------------------------------------------

-- Idempotent and safe to call more than once. Resources are released in the
-- reverse order they were acquired: NPC, plot, profile. A join task may add a
-- resource after an earlier cleanup ran (for example when a yielding claim
-- returns after the player left); calling cleanup again releases that resource.
local function cleanup(record, reason)
	local session = record.session

	if record.cleanupRunning then
		-- Another cleanup is mid-flight (likely inside a yielding save). Ask it
		-- to run another pass so late resources from a join task are released.
		record.cleanupPending = true
		return
	end

	record.cleanupRunning = true
	repeat
		record.cleanupPending = false

		-- Mark inactive before cancelling effects, competitions or anything else.
		session.active = false
		session.ready = false
		record.phase = "cleaning"
		record.leaving = true

		if record.characterConnection ~= nil then
			pcall(record.characterConnection.Disconnect, record.characterConnection)
			record.characterConnection = nil
		end

		if not record.multiplayerCleaned then
			record.multiplayerCleaned = true
			callService(deps.multiplayer, "onLeave", session)
		end

		if record.npcSpawned then
			record.npcSpawned = false
			callService(deps.npc, "remove", session)
		end

		if record.plotClaimed then
			record.plotClaimed = false
			record.plot = nil
			session.plot = nil
			callService(deps.world, "release", session)
		end

			if record.loaded then
				record.loaded = false
				-- close may yield (save); serialize per userId here in addition to
				-- Economy's internal lock so fast rejoins never race an in-flight close.
				local userId = session.userId
				if userId ~= nil then
					closingByUserId[userId] = (closingByUserId[userId] or 0) + 1
				end
				local called, closeOk, closeCode = callService(deps.economy, "close", session)
				if userId ~= nil then
					local remaining = (closingByUserId[userId] or 1) - 1
					if remaining <= 0 then
						closingByUserId[userId] = nil
					else
						closingByUserId[userId] = remaining
					end
				end
				if called and closeOk == false then
					warnFn(("[Lifecycle] economy.close returned false for user %s: %s"):format(
						tostring(userId), tostring(closeCode)
					))
				end
			end
		until not record.cleanupPending

	record.phase = "left"
	record.cleanupRunning = false
	record.cleanupDone = true

	if records[session.player] == record then
		records[session.player] = nil
	end
	if recordsById[session.id] == record then
		recordsById[session.id] = nil
	end

	if not record.ended then
		record.ended = true
		if deps and type(deps.onSessionEnded) == "function" then
			pcall(deps.onSessionEnded, session)
		end
	end

	if reason == "join_failed" then
		warnFn(("[Lifecycle] join rolled back for user %s"):format(tostring(session.userId)))
	end
end

local function failJoin(record, message)
	local session = record.session
	local player = session.player
	-- A PlayerRemoving event means the player is gone; never kick a departed player.
	local disconnected = record.leaving or records[player] ~= record or session.active ~= true
	cleanup(record, "join_failed")
	if not disconnected then
		kick(player, message)
	end
end

--------------------------------------------------------------------------
-- Join
--------------------------------------------------------------------------

local function runJoin(record)
	local session = record.session

	if not isCurrent(record) then
		return
	end

	local userId = session.userId
	if userId ~= nil and closingByUserId[userId] ~= nil then
		local maxWait = tonumber(deps and deps.shutdownTimeout) or 10
		local waited = 0
		while closingByUserId[userId] ~= nil and waited < maxWait do
			waited += waitTick(0.05) or 0.05
			if not isCurrent(record) then
				cleanup(record, "aborted")
				return
			end
		end
		if closingByUserId[userId] ~= nil then
			warnFn(("[Lifecycle] timed out waiting for prior close for user %s"):format(tostring(userId)))
			failJoin(record, "Your previous session is still saving. Please rejoin.")
			return
		end
	end

	local loaded, loadOk, loadCode = callService(deps.economy, "load", session)
	if not loaded or loadOk ~= true then
		if record.leaving or not isCurrent(record) then
			-- Disconnect (or a newer session) during the yielding load.
			cleanup(record, "aborted")
			return
		end
		warnFn(("[Lifecycle] economy.load failed for user %s: %s"):format(
			tostring(session.userId), tostring(loadCode)
		))
		failJoin(record, "Your profile could not be loaded. Please rejoin.")
		return
	end
	record.loaded = true

	if not isCurrent(record) then
		-- Economy.load re-checks the session after its yield; if it still
		-- committed, close the profile so it cannot leak.
		cleanup(record, "aborted")
		return
	end

	local claimed, plot = callService(deps.world, "claim", session)
	if not claimed or plot == nil then
		failJoin(record, "No plot is available right now. Please rejoin.")
		return
	end
	record.plot = plot
	record.plotClaimed = true
	-- Transport reads session.plot for the StateUpdate plotId.
	session.plot = plot

	if not isCurrent(record) then
		cleanup(record, "aborted")
		return
	end

	local progressOk, progress = callService(deps.economy, "getProgress", session)
	local baseStats = nil
	local activeItemId = nil
	if progressOk and type(progress) == "table" then
		baseStats = progress.baseStats
		activeItemId = progress.activeItemId
	end

	local houseLevel = if progressOk and type(progress) == "table" and progress.houseLevel == 2 then 2 else 1
	local restored, restoreOk = callService(deps.world, "restoreHouse", session, houseLevel)
	if not restored or restoreOk ~= true then
		failJoin(record, "Your house could not be restored. Please rejoin.")
		return
	end

	local spawned, spawnOk = callService(deps.npc, "spawn", session, plot, baseStats)
	if not spawned or spawnOk ~= true then
		failJoin(record, "Your child could not be spawned. Please rejoin.")
		return
	end
	record.npcSpawned = true

	if not isCurrent(record) then
		cleanup(record, "aborted")
		return
	end

	-- Restore the equipped item only after a successful spawn. A failed
	-- cosmetic restore must not block a playable session.
	if type(activeItemId) == "string" and activeItemId ~= "" then
		local equipped, equipOk = callService(deps.npc, "equip", session, activeItemId)
		if not equipped or equipOk == false then
			warnFn(("[Lifecycle] could not restore item %s for user %s"):format(
				activeItemId, tostring(session.userId)
			))
		end
	end

	if not isCurrent(record) then
		cleanup(record, "aborted")
		return
	end

	-- Readiness is the last step: mutations are refused until now.
	session.ready = true
	record.phase = "ready"
	publish(session)
	placeCurrentCharacter(record)
end

function Lifecycle.join(player)
	if deps == nil or player == nil then
		return nil
	end
	if shuttingDown then
		return nil
	end

	local existing = records[player]
	if existing ~= nil then
		-- Deduplicate PlayerAdded against the initial GetPlayers() sweep.
		return existing.session
	end

	joinCounter = joinCounter + 1
	local session = {
		player = player,
		userId = player.UserId,
		id = newSessionId(player.UserId, joinCounter),
		active = true,
		ready = false,
	}

	local record = {
		session = session,
		phase = "joining",
		loaded = false,
		plotClaimed = false,
		npcSpawned = false,
		plot = nil,
		leaving = false,
		multiplayerCleaned = false,
		ended = false,
		characterConnection = nil,
		cleanupRunning = false,
		cleanupPending = false,
		cleanupDone = false,
	}

	records[player] = record
	recordsById[session.id] = record

	if player.CharacterAdded ~= nil and type(player.CharacterAdded.Connect) == "function" then
		record.characterConnection = player.CharacterAdded:Connect(function(character)
			if not isCurrent(record) then
				return
			end
			placeCharacter(record.session, character)
		end)
	end

	spawnTask(function()
		local ok, err = pcall(runJoin, record)
		if not ok then
			warnFn(("[Lifecycle] join crashed for user %s: %s"):format(
				tostring(session.userId), tostring(err)
			))
			failJoin(record, "Your session could not be started. Please rejoin.")
		end
	end)

	return session
end

--------------------------------------------------------------------------
-- Leave / shutdown
--------------------------------------------------------------------------

function Lifecycle.leave(player)
	if deps == nil or player == nil then
		return
	end
	local record = records[player]
	if record == nil then
		return
	end
	record.leaving = true
	cleanup(record, "leave")
end

-- Bounded shutdown: clean every session concurrently and wait at most
-- shutdownTimeout seconds for profile saves.
function Lifecycle.shutdown()
	if deps == nil then
		return
	end

	shuttingDown = true

	local snapshot = {}
	for _, record in records do
		table.insert(snapshot, record)
	end
	for _, record in snapshot do
		record.leaving = true
		spawnTask(function()
			cleanup(record, "shutdown")
		end)
	end

	local timeout = tonumber(deps.shutdownTimeout) or 10
	local deadline = os.clock() + timeout
	while os.clock() < deadline do
		local pending = false
		for _, record in records do
			if not record.cleanupDone then
				pending = true
				break
			end
		end
		if not pending then
			break
		end
		waitTick(0.05)
	end
end

--------------------------------------------------------------------------
-- Queries
--------------------------------------------------------------------------

function Lifecycle.getSession(player)
	local record = records[player]
	if record == nil or record.session.active ~= true then
		return nil
	end
	return record.session
end

function Lifecycle.getReadySessions()
	local result = {}
	for _, record in records do
		local session = record.session
		if session.active == true and session.ready == true then
			table.insert(result, session)
		end
	end
	table.sort(result, function(a, b)
		return a.userId < b.userId
	end)
	return result
end

function Lifecycle.getSessionByUserId(userId)
	if type(userId) ~= "number" then
		return nil
	end
	for _, record in records do
		local session = record.session
		if session.active == true and session.ready == true and session.userId == userId then
			return session
		end
	end
	return nil
end

function Lifecycle.getPlot(session)
	if type(session) ~= "table" or type(session.id) ~= "string" then
		return nil
	end
	local record = recordsById[session.id]
	if record == nil or not record.plotClaimed then
		return nil
	end
	return record.plot
end

function Lifecycle.isCurrent(session)
	if type(session) ~= "table" or type(session.id) ~= "string" then
		return false
	end
	local record = recordsById[session.id]
	return record ~= nil and record.session == session and isCurrent(record)
end

function Lifecycle.getPhase(session)
	if type(session) ~= "table" or type(session.id) ~= "string" then
		return nil
	end
	local record = recordsById[session.id]
	if record == nil then
		return nil
	end
	return record.phase
end

--------------------------------------------------------------------------
-- Init / start / stop
--------------------------------------------------------------------------

function Lifecycle.init(injected)
	deps = injected or {}
	return Lifecycle
end

function Lifecycle.start()
	if started or deps == nil then
		return
	end
	local players = deps.players
	if players == nil then
		warnFn("[Lifecycle] start skipped: no Players service injected")
		return
	end
	started = true

	-- Register listeners before the sweep, then deduplicate in join().
	playerAddedConnection = players.PlayerAdded:Connect(function(player)
		Lifecycle.join(player)
	end)
	playerRemovingConnection = players.PlayerRemoving:Connect(function(player)
		Lifecycle.leave(player)
	end)

	for _, player in players:GetPlayers() do
		Lifecycle.join(player)
	end
end

function Lifecycle.stop()
	if playerAddedConnection ~= nil then
		playerAddedConnection:Disconnect()
		playerAddedConnection = nil
	end
	if playerRemovingConnection ~= nil then
		playerRemovingConnection:Disconnect()
		playerRemovingConnection = nil
	end
	started = false
end

-- Test-only reset. Production code never needs to call this.
function Lifecycle._reset()
	Lifecycle.stop()
	for player in records do
		local record = records[player]
		if record.characterConnection ~= nil then
			pcall(record.characterConnection.Disconnect, record.characterConnection)
			record.characterConnection = nil
		end
	end
	records = {}
	recordsById = {}
	closingByUserId = {}
	deps = nil
	started = false
	joinCounter = 0
	shuttingDown = false
end

return Lifecycle
