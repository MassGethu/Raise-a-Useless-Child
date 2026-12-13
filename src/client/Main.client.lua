--!strict
-- Raise a Useless Child: client entry point.
--
-- This script builds the interface and wires it to the frozen remotes. The
-- client only sends intent ({requestId, action, itemId?, targetUserId?}) and
-- renders server snapshots. It never changes Cash, Menace, items or rewards.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Respect the phone's orientation instead of inheriting LandscapeSensor.
pcall(function()
	playerGui.ScreenOrientation = Enum.ScreenOrientation.Sensor
end)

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
local Audio = require(UI.Audio)
local Responsive = require(UI.Responsive)
local HouseUpgrade = require(UI.HouseUpgrade)

local screen = Instance.new("ScreenGui")
screen.Name = "RaiseAUselessChildUI"
screen.ResetOnSpawn = false
screen.DisplayOrder = 20
screen.IgnoreGuiInset = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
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

local function resize()
 Responsive.apply(screen, canvas, canvasScale, hud, shop, targeting, controls, notices)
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
local audio = Audio.new()
net.audio = audio

-- Created in draw order: panels first, then HUD, then notices and controls.
shop = Shop.new(canvas, store, net, function(message, tone)
	notices:toast(message, tone)
end, audio)
targeting = Targeting.new(canvas, store, net, function(message, tone)
	notices:toast(message, tone)
end)
hud = Hud.new(canvas, store)
notices = Notices.new(canvas, net, player.UserId, audio)
local houseUpgrade = HouseUpgrade.new(screen, store, net, function(message, tone) notices:toast(message, tone) end)
controls = Controls.new(canvas, shop, targeting, houseUpgrade)

-- The native player list can intercept taps over a panel's upper-right corner.
-- Restore it only if this UI hid it, including transitions between two panels.
local hidList = false
local listType = Enum.CoreGuiType.PlayerList
local function updatePlayerList()
	local modal = shop.root.Visible or targeting.root.Visible or houseUpgrade.root.Visible
	if modal and not hidList and StarterGui:GetCoreGuiEnabled(listType) then
		StarterGui:SetCoreGuiEnabled(listType, false)
		hidList = true
	elseif not modal and hidList then
		StarterGui:SetCoreGuiEnabled(listType, true)
		hidList = false
	end
end
for _, panel in {shop.root, targeting.root, houseUpgrade.root} do
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		task.defer(updatePlayerList)
	end)
end
resize()
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
notices.alertFrame:GetPropertyChangedSignal("Visible"):Connect(resize)
shop.root:GetPropertyChangedSignal("Visible"):Connect(resize)
targeting.root:GetPropertyChangedSignal("Visible"):Connect(resize)
houseUpgrade.root:GetPropertyChangedSignal("Visible"):Connect(resize)
local reflowQueued = false
canvas.DescendantAdded:Connect(function()
 if reflowQueued then return end
 reflowQueued = true
 task.defer(function() reflowQueued = false; resize() end)
end)

-- Remember only acknowledged practice. Duplicate station visits do not stack.
local prepared = {}
net:onNotice(function(notice)
	if notice.kind ~= "Competition" or type(notice.itemId) ~= "string" then return end
	if notice.outcome == "prepared" then prepared[notice.itemId] = true end
	if notice.outcome == "resolved" then prepared[notice.itemId] = nil end
end)

local promptConnection = ProximityPromptService.PromptTriggered:Connect(function(prompt, triggeredPlayer)
	if triggeredPlayer ~= player or not prompt:IsA("ProximityPrompt") then return end
	if prompt.Name == "HouseUpgradePrompt" then
		shop:close()
		targeting:close()
		houseUpgrade.openPrompt(prompt)
		return
	end
	if prompt.Name == "PracticePrompt" then
		if prepared[prompt:GetAttribute("CompetitionId")] then
			notices:toast("Already practised. Your bonus counts in the next event.", "info")
		end
		houseUpgrade.close()
		shop:close()
		targeting:close()
		return
	end
	if prompt.Name ~= "TownPrompt" then return end
	houseUpgrade.close()
	targeting:close()
	local destination = prompt:GetAttribute("TownDestination")
	if type(destination) ~= "string" then
		return
	end
	if destination == "items" or destination == "defence" or destination == "sabotage" then
		shop:openDestination(destination)
	elseif destination == "maths_exam" or destination == "gaming_tournament" then
		shop:close()
		targeting:close()
		hud:showDestination(destination)
	else
		-- Presentation-only fallback keeps an unrecognised town binding useful.
		shop:openDestination("items")
	end
end)

task.spawn(function()
	net:start()
	local catalog = Catalog.load(15)
	shop:setCatalog(catalog)
	targeting:setCatalog(catalog)
	notices:setCatalog(catalog)
end)

script.Destroying:Connect(function()
	if hidList then StarterGui:SetCoreGuiEnabled(listType, true) end
	promptConnection:Disconnect()
	audio:destroy()
end)
