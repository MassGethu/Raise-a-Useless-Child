--!strict
-- Raise a Useless Child: client entry point.
--
-- This script builds the interface and wires it to the frozen remotes. The
-- client only sends intent ({requestId, action, itemId?, targetUserId?}) and
-- renders server snapshots. It never changes Cash, Menace, items or rewards.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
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
local CompetitionPanel = require(UI.CompetitionPanel)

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

local notices
local hud
local controls
local shop
local targeting
local competition

local function isPortrait(viewport: Vector2): boolean
	return viewport.X < viewport.Y or viewport.X < 700
end

local function resize()
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(Config.DesignWidth, Config.DesignHeight)
	local factor = math.min(viewport.X / Config.DesignWidth, viewport.Y / Config.DesignHeight)
	canvasScale.Scale = math.clamp(factor, Config.ScaleMin, Config.ScaleMax)
	local portrait = isPortrait(viewport)
	if controls then
		controls:setPortrait(portrait)
	end
	if shop then
		shop:setPortrait(portrait)
	end
	if targeting then
		targeting:setPortrait(portrait)
	end
	if hud then
		hud:setPortrait(portrait)
	end
	if notices then
		notices:setPortrait(portrait)
	end
	if competition then
		competition:setPortrait(portrait)
	end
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
shop = Shop.new(canvas, store, net, function(message, tone)
	notices:toast(message, tone)
end)
targeting = Targeting.new(canvas, store, net, function(message, tone)
	notices:toast(message, tone)
end)
hud = Hud.new(canvas, store)
notices = Notices.new(canvas, net, player.UserId)
controls = Controls.new(canvas, shop, targeting)
competition = CompetitionPanel.new(canvas, store, player.UserId)
resize()

-- While a full panel is open, the HUD, action bar and ambient notices step
-- aside so the panel has the screen to itself. Alerts stay on top.
local function refreshChrome()
	local panelOpen = shop.isOpen or targeting.isOpen or competition.isOpen
	hud:setVisible(not panelOpen)
	controls:setBarVisible(not panelOpen)
	notices:setAmbient(not panelOpen)
end
shop.onOpen = refreshChrome
shop.onClose = refreshChrome
targeting.onOpen = refreshChrome
targeting.onClose = refreshChrome
competition.onOpen = refreshChrome
competition.onClose = refreshChrome

-- World ProximityPrompts (Workspace.Neighbourhood.Shop.Counter.ShopPrompt and
-- CompetitionArea.EntryBoard.CompetitionPrompt) carry a UiPanel attribute.
-- The engine supplies keyboard (E), gamepad (ButtonX) and touch activation;
-- prompts only open local panels, and every mutation still goes through
-- ActionRequest.
ProximityPromptService.PromptTriggered:Connect(function(prompt, triggeringPlayer)
	if triggeringPlayer ~= player then
		return
	end
	local panel = prompt:GetAttribute("UiPanel")
	if panel == "Shop" then
		targeting:close()
		competition:close()
		shop:open()
	elseif panel == "Competition" then
		shop:close()
		targeting:close()
		competition:open()
	end
end)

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

	-- Fixture mode only: preview feedback states without a live server.
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not net.fixture then
			return
		end
		if not net.fixtureSim then
			return
		elseif input.KeyCode == Enum.KeyCode.T then
			net.fixtureSim:simulateIncoming()
			elseif input.KeyCode == Enum.KeyCode.P then
				net:request("BuyItem", { itemId = Config.FirstPurchaseId })
		elseif input.KeyCode == Enum.KeyCode.D then
			net.fixtureSim:simulateOutcome("disruption")
		elseif input.KeyCode == Enum.KeyCode.B then
			net.fixtureSim:simulateOutcome("minor_benefit")
		elseif input.KeyCode == Enum.KeyCode.M then
			net.fixtureSim:simulateOutcome("major_benefit")
		elseif input.KeyCode == Enum.KeyCode.C then
			net.fixtureSim:simulateCompetition("announced")
		elseif input.KeyCode == Enum.KeyCode.R then
			net.fixtureSim:simulateCompetition("resolved")
		end
	end)
