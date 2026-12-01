--!nonstrict
-- Main.server.lua
-- Production composition entry point. All module loading, dependency validation,
-- startup ordering, and bounded shutdown live in Integration.Bootstrap.

local Bootstrap = require(script.Parent.Integration.Bootstrap)

Bootstrap.start({
	game = game,
	moduleParent = script.Parent,
	players = game:GetService("Players"),
	remotesParent = game:GetService("ReplicatedStorage"),
	runService = game:GetService("RunService"),
})
