--!strict
-- Presentation only: the server owns currency, inventory, target checks and outcomes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local Controller = require(script.Parent.UI.Controller)

local player = Players.LocalPlayer
local controller = Controller.new({
	player = player,
	playerGui = player:WaitForChild("PlayerGui"),
	players = Players,
	workspace = workspace,
	replicatedStorage = ReplicatedStorage,
	httpService = HttpService,
	runService = RunService,
})
controller:start()
local cleanupConnection: RBXScriptConnection?
cleanupConnection = script.Destroying:Connect(function()
	controller:destroy()
	if cleanupConnection then cleanupConnection:Disconnect() end
end)
