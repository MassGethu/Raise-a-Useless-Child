--!strict
-- Raise a Useless Child: client entry point.
--
-- This script builds the interface and wires it to the frozen remotes. The
-- client only sends intent ({requestId, action, itemId?, targetUserId?}) and
-- renders server snapshots. It never changes Cash, Menace, items or rewards.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local UI = script.Parent:WaitForChild("UI")
local Config = require(UI.Config)
local Util = require(UI.Util)
local Catalog = require(UI.Catalog)
local StateStore = require(UI.StateStore)
local Net = require(UI.Net)
local Hud = require(UI.Hud)
local Notices = require(UI.Notices)
local Shop = require(UI.Shop)
local Targeting = require(UI.Targeting)
local Controls = require(UI.Controls)

local screen = Instance.new("ScreenGui")
screen.Name = "RaiseAUselessChildUI"
screen.ResetOnSpawn = false
screen.DisplayOrder = 20
screen.IgnoreGuiInset = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
end)
screen.Parent = playerGui

local canvas = Util.create("Frame", {
	Name = "Canvas",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(Config.DesignWidth, Config.DesignHeight),
	Parent = screen,
})
local canvasScale = Instance.new("UIScale")
canvasScale.Parent = canvas

local function resize()
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(Config.DesignWidth, Config.DesignHeight)
	local factor = math.min(viewport.X / Config.DesignWidth, viewport.Y / Config.DesignHeight)
	canvasScale.Scale = math.clamp(factor, Config.ScaleMin, Config.ScaleMax)
end

resize()
task.spawn(function()
	while true do
		local camera = workspace.CurrentCamera
		if camera then
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
			resize()
			break
		end
		task.wait(0.5)
	end
end)

local store = StateStore.new()
local net = Net.new(store)

-- Created in draw order: panels first, then HUD, then notices and controls.
local notices
local shop = Shop.new(canvas, store, net, function(message, tone)
	notices:toast(message, tone)
end)
local targeting = Targeting.new(canvas, store, net, function(message, tone)
	notices:toast(message, tone)
end)
local hud = Hud.new(canvas, store)
hud.root.Position = UDim2.fromOffset(0, Config.TopBarClearance)
notices = Notices.new(canvas, net, player.UserId)
local controls = Controls.new(canvas, shop, targeting)

-- While a full panel is open, the HUD, action bar and ambient notices step
-- aside so the panel has the screen to itself. Alerts stay on top.
local function refreshChrome()
	local panelOpen = shop.isOpen or targeting.isOpen
	hud:setVisible(not panelOpen)
	controls:setBarVisible(not panelOpen)
	notices:setAmbient(not panelOpen)
end
shop.onOpen = refreshChrome
shop.onClose = refreshChrome
targeting.onOpen = refreshChrome
targeting.onClose = refreshChrome

task.spawn(function()
	net:start()
	local catalog
	if net.fixture then
		catalog = Catalog.fixture()
	else
		catalog = Catalog.load(15)
	end
	shop:setCatalog(catalog)
	targeting:setCatalog(catalog)
	notices:setCatalog(catalog)
end)

-- Fixture mode only: press T to preview the victim alert.
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not net.fixture then
		return
	end
	if input.KeyCode == Enum.KeyCode.T and net.fixtureSim then
		net.fixtureSim:simulateIncoming()
	end
end)
