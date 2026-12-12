--!nonstrict
-- Main.server.lua
-- Production composition root for Raise a Useless Child.
--
-- Boot order (docs/ARCHITECTURE.md):
--   1. load Config, Transport and Lifecycle
--   2. resolve the four services and check their v1 call surface
--   3. Lifecycle.init(deps), then transport:start() creates GameRemotes
--   4. initialise World and Economy, then NPC and Multiplayer
--   5. start the bounded Multiplayer timers once
--   6. register player listeners, then sweep existing players
--
-- Production composes only when every service module is present. A partial
-- merge stops here with an explicit list of missing modules and calls, so a
-- half-wired game never starts. The scratch harness supplies contract-shaped
-- doubles outside production source when B's services are absent.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Server = script.Parent
local Integration = Server:WaitForChild("Integration")
local Config = require(Integration.Config)
local Transport = require(Integration.Transport)
local Lifecycle = require(Integration.Lifecycle)

-- Service key, module name, supplying branch and the v1 calls Integration uses.
local REQUIRED_SERVICES = {
	{
		key = "world",
		module = "WorldService",
		source = "B work/world",
		calls = { "init", "claim", "release", "placePlayer", "restoreHouse", "prepareHouseUpgrade" },
	},
	{
		key = "economy",
		module = "EconomyService",
		source = "A work/economy",
		calls = {
			"init", "load", "close", "getPublic", "getProgress", "buyItem", "equipItem", "buyCharge",
			"spendDefence", "consumeCharge", "grant", "increaseBaseStat", "commitSabotage", "commitHouseUpgrade",
		},
	},
	{
		key = "npc",
		module = "NPCService",
		source = "A work/npc",
		calls = {
			"init", "spawn", "remove", "getChild", "getState", "equip",
			"applyDisruption", "clearDisruption", "applyBenefit",
		},
	},
	{
		key = "multiplayer",
		module = "MultiplayerService",
		source = "B work/multiplayer",
		calls = { "init", "start", "practice", "attempt", "activateDefence", "getProtection", "getCompetition", "onLeave" },
	},
}

local function resolveServices()
	local services = {}
	local problems = {}
	for _, spec in REQUIRED_SERVICES do
		local module = Server:FindFirstChild(spec.module)
		if module == nil or not module:IsA("ModuleScript") then
			table.insert(problems, ("%s (from %s) is missing"):format(spec.module, spec.source))
		else
			local ok, service = pcall(require, module)
			if not ok or type(service) ~= "table" then
				table.insert(problems, ("%s (from %s) failed to load: %s"):format(spec.module, spec.source, tostring(service)))
			else
				local absent = {}
				for _, call in spec.calls do
					if type(service[call]) ~= "function" then
						table.insert(absent, call)
					end
				end
				if #absent > 0 then
					table.insert(problems, ("%s (from %s) lacks %s"):format(spec.module, spec.source, table.concat(absent, ", ")))
				else
					services[spec.key] = service
				end
			end
		end
	end
	return services, problems
end

local services, problems = resolveServices()
if #problems > 0 then
	error("[Main] production composition incomplete: " .. table.concat(problems, "; "), 0)
end

local WorldService = services.world
local EconomyService = services.economy
local NPCService = services.npc
local MultiplayerService = services.multiplayer

-- deps.publish and deps.notify are deliberately NOT passed to Transport:
-- with them unset, Transport sends the snapshot and notice itself. The
-- callbacks below are the single path Lifecycle and the services use.
local transport = Transport.new({
	services = services,
	getSession = Lifecycle.getSession,
	getReadySessions = Lifecycle.getReadySessions,
	getSessionByUserId = Lifecycle.getSessionByUserId,
	remotesParent = ReplicatedStorage,
	config = Config,
	players = Players,
	warn = warn,
})

local function publish(session)
	transport:publish(session)
end

local function notify(session, notice)
	transport:notify(session, notice)
end

local lifecycleConfig = Config.lifecycle or {}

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
	shutdownTimeout = lifecycleConfig.shutdownTimeoutSeconds,
	isStudio = function()
		return RunService:IsStudio()
	end,
}

Lifecycle.init(deps)

-- Create the remotes and connect ActionRequest/PlayerRemoving before any
-- service starts. Requests before readiness still receive a zeroed Sync.
transport:start()

local function assertBootCall(serviceName, methodName, fn, ...)
	local result, reason = fn(...)
	if result == false then
		error(("[Main] %s.%s returned false: %s"):format(serviceName, methodName, tostring(reason)), 0)
	end
end

assertBootCall("WorldService", "init", WorldService.init, deps)
assertBootCall("EconomyService", "init", EconomyService.init, deps)
assertBootCall("NPCService", "init", NPCService.init, deps)
assertBootCall("MultiplayerService", "init", MultiplayerService.init, deps)
assertBootCall("MultiplayerService", "start", MultiplayerService.start)

-- Listeners first, existing players second; Lifecycle deduplicates by player.
Lifecycle.start()

-- Only server-built, anchored practice stations can award preparation points.
local competitionArea = workspace.Neighbourhood.CompetitionArea
local practiceConnection = game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "PracticePrompt" or not prompt.Enabled or not prompt:IsDescendantOf(competitionArea) then return end
	local station = prompt.Parent
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not station or not station:IsA("BasePart") or not station.Anchored then return end
	if not root or not humanoid or humanoid.Health <= 0 then return end
	if (root.Position - station.Position).Magnitude <= prompt.MaxActivationDistance then
		MultiplayerService.practice(Lifecycle.getSession(player), prompt:GetAttribute("CompetitionId"))
	end
end)

game:BindToClose(function()
	practiceConnection:Disconnect()
	Lifecycle.shutdown()
	transport:stop()
end)
