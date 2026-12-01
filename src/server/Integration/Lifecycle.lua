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

local playerAddedConnection = nil
local playerRemovingConnection = nil
local started = false
local joinCounter = 0
local shuttingDown = false
-- Held from join admission until the join task and all leave cleanup,
-- including a yielding profile close, have completed.
local userFences = {}
local inFlight = {} -- includes invalid sessions whose load or close is still running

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

local function removeRecord(record)
	local session = record.session
	if records[session.player] == record then
		records[session.player] = nil
	end
	if recordsById[session.id] == record then
		recordsById[session.id] = nil
	end
end

local function disconnect(connection)
	if connection ~= nil and type(connection.Disconnect) == "function" then
		pcall(connection.Disconnect, connection)
	end
end

local function releaseFenceIfComplete(record)
	if record.fenceReleased or not record.joinTaskDone or not record.cleanupDone then
		return
	end

	record.fenceReleased = true
	inFlight[record] = nil
	local fence = record.userFence
	if fence ~= nil then
		fence.released = true
		if userFences[record.session.userId] == fence then
			userFences[record.session.userId] = nil
		end
	end
end

local function finishCleanup(record)
	if not record.invalidated
		or record.cleanupRunning
		or record.cleanupPending
		or record.cleanupDone
		or not record.joinTaskDone then
		return
	end

	record.phase = "left"
	record.cleanupDone = true
	removeRecord(record)

	if not record.ended then
		record.ended = true
		if deps and type(deps.onSessionEnded) == "function" then
			pcall(deps.onSessionEnded, record.session)
		end
	end

	releaseFenceIfComplete(record)
end

local function waitForPredecessor(record)
	local predecessor = record.predecessor
	-- Even an aborted middle join must wait for the original close before
	-- it can release the next generation.
	while predecessor ~= nil and predecessor.released ~= true do
		waitTick(0.05)
	end
	return not record.leaving and not shuttingDown and isCurrent(record)
end

local function invalidateRecord(record)
	if record.invalidated then
		return
	end

	local session = record.session
	record.invalidated = true
	session.active = false
	session.ready = false
	record.phase = "cleaning"
	record.leaving = true
	removeRecord(record)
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
	if character == nil or session.player.Character ~= character then
		return
	end
	if not isCurrent(recordsById[session.id]) or session.ready ~= true then
		return
	end
	local injected = deps
	if injected == nil then
		return
	end
	if type(character) ~= "userdata" or character.Parent ~= nil then
		callService(injected.world, "placePlayer", session, character)
		return
	end
	-- CharacterAdded fires before the engine parents the character and applies
	-- its default spawn position. Place the character after that, then
	-- recheck the session and the current character after the yields.
	spawnTask(function()
		local waited = 0
		while character.Parent == nil and waited < 5 do
			waited += waitTick(0.05) or 0.05
		end
		waitTick()
		local player = session.player
		if character.Parent == nil or player == nil or player.Character ~= character then
			return
		end
			if not isCurrent(recordsById[session.id]) or session.ready ~= true then
				return
			end
			local currentDeps = deps
			if currentDeps ~= nil then
				callService(currentDeps.world, "placePlayer", session, character)
			end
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

	-- Invalidate before any service call. Queued joins, mutations, and avatar
	-- callbacks must reject this identity even while Economy.close yields.
	invalidateRecord(record)

	if record.cleanupDone then
		return
	end

	-- A yielding acquisition may still commit after invalidation. Wait for
	-- its result before releasing earlier resources, preserving reverse order.
	if record.acquiring then
		record.cleanupPending = true
		return
	end

	if record.cleanupRunning then
		-- Another cleanup is mid-flight (likely inside a yielding save). Ask it
		-- to run another pass so late resources from a join task are released.
		record.cleanupPending = true
		return
	end

	record.cleanupRunning = true
	repeat
		record.cleanupPending = false

		if record.characterConnection ~= nil then
			disconnect(record.characterConnection)
			record.characterConnection = nil
		end

		local injected = deps or {}
		if not record.multiplayerCleaned then
			record.multiplayerCleaned = true
			callService(injected.multiplayer, "onLeave", session)
		end

		if record.npcSpawned then
			record.npcSpawned = false
			callService(injected.npc, "remove", session)
		end

		if record.plotClaimed then
			record.plotClaimed = false
			record.plot = nil
			session.plot = nil
			callService(injected.world, "release", session)
		end

		if record.loaded then
			record.loaded = false
			-- close may yield (save); the per-user lock inside Economy serialises it.
			callService(injected.economy, "close", session)
		end
	until not record.cleanupPending

	record.cleanupRunning = false
	finishCleanup(record)

	if reason == "join_failed" then
		warnFn(("[Lifecycle] join rolled back for user %s"):format(tostring(session.userId)))
	end
end

local function claimPlot(callSucceeded, firstResult, secondResult)
	-- World.claim returns the plot directly. Accept the equivalent
	-- (true, plot) shape for isolated contract doubles, but never treat a
	-- truthy non-plot value as an acquired resource.
	if not callSucceeded then
		return nil
	end
	local plot = if type(firstResult) == "table" then firstResult
		elseif firstResult == true and type(secondResult) == "table" then secondResult else nil
	if plot == nil or type(plot.id) ~= "number" or plot.id % 1 ~= 0
		or plot.id < 1 or plot.id > 6 or plot.model == nil then
		return nil
	end
	for _, field in { "playerSpawn", "childSpawn", "bounds" } do
		local marker = plot[field]
		-- Tables are permitted for isolated contract doubles; runtime markers
		-- must be actual BaseParts, never scalars or arbitrary Instances.
		if typeof(marker) == "Instance" then
			if not marker:IsA("BasePart") then return nil end
		elseif type(marker) ~= "table" then
			return nil
		end
	end
	return plot
end

local function failJoin(record, message)
	if record == nil or record.cleanupDone then
		return
	end

	local session = record.session
	local player = session.player
	-- A PlayerRemoving event means the player is gone; never kick a departed player.
	local disconnected = record.leaving or records[player] ~= record or session.active ~= true
	cleanup(record, "join_failed")
	-- cleanup may yield in Economy.close; departure can happen during it.
	if not disconnected and not record.playerDeparted and not shuttingDown then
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

	record.acquiring = true
	local loaded, loadOk, loadCode = callService(deps.economy, "load", session)
	record.acquiring = false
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

	record.acquiring = true
	local claimCallSucceeded, claimResult, claimAlternateResult = callService(deps.world, "claim", session)
	record.acquiring = false
	local plot = claimPlot(claimCallSucceeded, claimResult, claimAlternateResult)
	if plot == nil then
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
	if not progressOk or type(progress) ~= "table" or type(progress.baseStats) ~= "table" then
		failJoin(record, "Your saved progress could not be restored. Please rejoin.")
		return
	else
		baseStats = progress.baseStats
		activeItemId = progress.activeItemId
	end

	if not isCurrent(record) then
		cleanup(record, "aborted")
		return
	end

	record.acquiring = true
	local spawnCallSucceeded, spawnResult = callService(deps.npc, "spawn", session, plot, baseStats)
	record.acquiring = false
	if not spawnCallSucceeded or spawnResult ~= true then
		failJoin(record, "Your child could not be spawned. Please rejoin.")
		return
	end
	record.npcSpawned = true

	if not isCurrent(record) then
		cleanup(record, "aborted")
		return
	end

	-- Restore the equipped item only after a successful spawn. A failed
	-- restore must not expose a ready session with missing saved equipment.
	if type(activeItemId) == "string" and activeItemId ~= "" then
		local equipped, equipOk = callService(deps.npc, "equip", session, activeItemId)
		if not equipped or equipOk == false then
			failJoin(record, "Your equipped item could not be restored. Please rejoin.")
			return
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
		invalidated = false,
		joinTaskDone = false,
		fenceReleased = false,
		predecessor = userFences[session.userId],
		userFence = {
			released = false,
		},
	}
	userFences[session.userId] = record.userFence

	inFlight[record] = true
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
		local ok, err
		if waitForPredecessor(record) then
			ok, err = pcall(runJoin, record)
		else
			cleanup(record, "aborted")
			ok = true
		end
		if not ok then
			warnFn(("[Lifecycle] join crashed for user %s: %s"):format(
				tostring(session.userId), tostring(err)
			))
			failJoin(record, "Your session could not be started. Please rejoin.")
		end
		if not isCurrent(record) and not record.cleanupDone then
			cleanup(record, "aborted")
		end
		record.joinTaskDone = true
		finishCleanup(record)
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
		-- A failed join is removed from public lookups before its close yields.
		-- Keep observing PlayerRemoving until that in-flight cleanup finishes.
		for pending in inFlight do
			if pending.session.player == player and not pending.cleanupDone then
				record = pending
				break
			end
		end
	end
	if record == nil then
		return
	end
	record.playerDeparted = true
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
	Lifecycle.stop()

	local snapshot = {}
	for record in inFlight do
		table.insert(snapshot, record)
	end
	for _, record in snapshot do
		invalidateRecord(record)
		spawnTask(function()
			cleanup(record, "shutdown")
		end)
	end

	local timeout = math.clamp(tonumber(deps.shutdownTimeout) or 10, 0, 25)
	local clock = deps.clock or os.clock
	local deadline = clock() + timeout
	while clock() < deadline do
		local pending = false
		for _, record in snapshot do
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
		-- stop() disconnects avatar listeners without closing admitted sessions.
		-- Rearm existing sessions when restarting; join() itself deduplicates them.
		local record = records[player]
		if record ~= nil and record.characterConnection == nil
			and player.CharacterAdded ~= nil and type(player.CharacterAdded.Connect) == "function" then
			record.characterConnection = player.CharacterAdded:Connect(function(character)
				if isCurrent(record) then
					placeCharacter(record.session, character)
				end
			end)
		end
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
	for _, record in records do
		if record.characterConnection ~= nil then
			disconnect(record.characterConnection)
			record.characterConnection = nil
		end
	end
	started = false
end

-- Test-only reset. Production code never needs to call this.
function Lifecycle._reset()
	Lifecycle.stop()
	for player in records do
		local record = records[player]
		if record.characterConnection ~= nil then
			disconnect(record.characterConnection)
			record.characterConnection = nil
		end
		record.session.active = false
		record.session.ready = false
	end
	records = {}
	recordsById = {}
	userFences = {}
	inFlight = {}
	deps = nil
	started = false
	joinCounter = 0
	shuttingDown = false
end

return Lifecycle
