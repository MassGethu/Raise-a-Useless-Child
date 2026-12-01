--!nonstrict
-- Main.server.lua
-- Server entry point: assemble services, transport and session lifecycle.
--
-- Boot order:
--   1. load Config, Transport, Lifecycle and the four service modules
--   2. create the transport boundary and the shared publish/notify callbacks
--   3. Lifecycle.init(deps), then transport:start() creates GameRemotes
--   4. initialise World and Economy, then NPC and Multiplayer
--   5. start Multiplayer timers
--   6. register player listeners (Lifecycle.start sweeps last)
--
-- Transport owns request validation, rate limits, deduplication, snapshot
-- revisions, routing and the post-purchase equip. Lifecycle owns session
-- identity, readiness and join/leave. This file only wires them together, so
-- purchases are never equipped twice and cleanup has one owner per callback.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Integration = script.Parent.Integration
local Config = require(Integration.Config)
local Transport = require(Integration.Transport)
local Lifecycle = require(Integration.Lifecycle)
local MultiplayerBindings = require(Integration.MultiplayerBindings)

local WorldService = require(script.Parent.WorldService)
local EconomyService = require(script.Parent.EconomyService)
local NPCService = require(script.Parent.NPCService)
local MultiplayerService = require(script.Parent.MultiplayerService)

-- deps.publish and deps.notify are deliberately NOT passed to Transport:
-- with them unset, Transport sends the snapshot and notice itself. The
-- callbacks below are the single path Lifecycle and Multiplayer use.
local transport = Transport.new({
	services = {
		world = WorldService,
		economy = EconomyService,
		npc = NPCService,
		multiplayer = MultiplayerService,
	},
	getSession = Lifecycle.getSession,
	getReadySessions = Lifecycle.getReadySessions,
	getSessionByUserId = Lifecycle.getSessionByUserId,
	remotesParent = ReplicatedStorage,
	config = Config,
	players = Players,
})

local function publish(session)
	transport:publish(session)
end

local function notify(session, notice)
	transport:notify(session, notice)
end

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
	isStudio = function()
		return RunService:IsStudio()
	end,
}

Lifecycle.init(deps)

-- Create the remotes and connect ActionRequest/PlayerRemoving before any
-- service starts. Requests before readiness still receive a zeroed Sync.
transport:start()

WorldService.init(deps)
EconomyService.init(deps)
NPCService.init(deps)
MultiplayerService.init(MultiplayerBindings.resolve(deps, RunService:IsStudio()))
MultiplayerService.start()

-- Listeners first, existing players second; Lifecycle deduplicates by player.
Lifecycle.start()

game:BindToClose(function()
	Lifecycle.shutdown()
	transport:stop()
end)
