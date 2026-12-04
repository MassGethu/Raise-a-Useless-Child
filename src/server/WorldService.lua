--!strict

local Players = game:GetService("Players")
local Builder = require(script.Parent.World.Builder)
local HouseGeometry = require(script.Parent.World.HouseGeometry)
local P = require(script.Parent.World.Primitives)

local WorldService = {}

local PLOT_COUNT = 6

type Session = {
	player: Player,
	userId: number,
	id: string,
	active: boolean,
	ready: boolean,
}

type Plot = {
	id: number,
	model: Model,
	playerSpawn: BasePart,
	childSpawn: BasePart,
	bounds: BasePart,
}

local plotsById: { [number]: Plot } = {}
local ownersByPlotId: { [number]: Session } = {}
local initialized = false
local houses: { [number]: any } = {}
local pending: { [number]: any } = {}

local function setPlotSign(plot: Plot, status: string)
	local sign = plot.model:FindFirstChild("PlotSign")
	local labelGui = sign and sign:FindFirstChild("WorldLabel")
	local label = labelGui and labelGui:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.Text = string.format("HOME %02d\n%s", plot.id, status)
	end
end

local function isActivePlayerSession(session: Session): boolean
	return session ~= nil
		and session.active == true
		and session.player ~= nil
		and session.player.Parent == Players
		and session.userId == session.player.UserId
end

local function findOwnedPlot(session: Session): Plot?
	for id = 1, PLOT_COUNT do
		if ownersByPlotId[id] == session then
			return plotsById[id]
		end
	end
	return nil
end

function WorldService.init(_deps: any)
	if initialized then
		return
	end

	local neighbourhood = Builder.build()
	local plotsFolder = neighbourhood:FindFirstChild("Plots")
	assert(plotsFolder and plotsFolder:IsA("Folder"), "World builder did not provide a Plots folder")

	local discovered: { [number]: Plot } = {}
	for id = 1, PLOT_COUNT do
		local modelName = string.format("Plot%02d", id)
		local model = plotsFolder:FindFirstChild(modelName)
		assert(model and model:IsA("Model"), string.format("Missing plot model %s", modelName))
		assert(model:GetAttribute("PlotId") == id, string.format("Invalid PlotId on %s", modelName))

		local playerSpawn = model:FindFirstChild("PlayerSpawn")
		local childSpawn = model:FindFirstChild("ChildSpawn")
		local bounds = model:FindFirstChild("Bounds")
		assert(playerSpawn and playerSpawn:IsA("BasePart"), string.format("%s.PlayerSpawn must be a BasePart", modelName))
		assert(childSpawn and childSpawn:IsA("BasePart"), string.format("%s.ChildSpawn must be a BasePart", modelName))
		assert(bounds and bounds:IsA("BasePart"), string.format("%s.Bounds must be a BasePart", modelName))

		discovered[id] = {
			id = id,
			model = model,
			playerSpawn = playerSpawn,
			childSpawn = childSpawn,
			bounds = bounds,
		}
	end

	plotsById = discovered
	for id = 1, PLOT_COUNT do houses[id] = HouseGeometry.new(plotsById[id]) end
	ownersByPlotId = {}
	for id = 1, PLOT_COUNT do
		plotsById[id].model:SetAttribute("OwnerUserId", nil)
		setPlotSign(plotsById[id], "AVAILABLE")
	end
	local price = _deps and _deps.config and _deps.config.houseUpgradeCostCash
	assert(type(price) == "number" and price > 0 and price < 2^53 and price == math.floor(price), "Invalid house upgrade price")
	for id = 1, PLOT_COUNT do
		local plot = plotsById[id]
		local frame = houses[id].current:GetPivot()
		-- Recover unchanged local frame from Lot rather than a model auto-pivot.
		local lot = plot.model:FindFirstChild("Lot") :: BasePart
		frame = CFrame.new(lot.Position.X, 0, lot.Position.Z) * CFrame.Angles(0, if id <= 4 then math.pi else 0, 0)
		local station = plot.model:FindFirstChild("HouseUpgradeStation")
		if not station then
			station = P.part(plot.model, "HouseUpgradeStation", Vector3.new(7, 2.7, .4), frame * CFrame.new(-11, 3, -5), Color3.fromRGB(52, 83, 90), Enum.Material.SmoothPlastic, nil, false)
			P.label(station, "LEVEL 2 HOUSE\n" .. tostring(price) .. " Cash", Color3.fromRGB(249, 246, 232), 220, 60)
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "HouseUpgradePrompt"
			prompt.ObjectText = "Level 2 house • " .. tostring(price) .. " Cash"
			prompt.ActionText = "Review upgrade"
			prompt.HoldDuration = 0
			-- E already toggles Shop in UI.Controls; keep house review independent.
			prompt.KeyboardKeyCode = Enum.KeyCode.R
			prompt.MaxActivationDistance = 10
			prompt.RequiresLineOfSight = false
			prompt.Parent = station
		end
		local prompt = station:FindFirstChild("HouseUpgradePrompt") :: ProximityPrompt
		prompt:SetAttribute("PlotId", id)
		prompt:SetAttribute("HouseUpgradeCostCash", price)
		local function update()
			prompt.Enabled = plot.model:GetAttribute("OwnerUserId") ~= nil and plot.model:GetAttribute("HouseLevel") ~= 2
			local gui = station:FindFirstChild("WorldLabel")
			local label = gui and gui:FindFirstChild("Label")
			if label and label:IsA("TextLabel") then label.Text = if plot.model:GetAttribute("HouseLevel") == 2 then "LEVEL 2 HOUSE\nOWNED" else "LEVEL 2 HOUSE\n" .. tostring(price) .. " Cash" end
		end
		plot.model:GetAttributeChangedSignal("HouseLevel"):Connect(update)
		plot.model:GetAttributeChangedSignal("OwnerUserId"):Connect(update)
		update()
	end
	initialized = true
end

function WorldService.claim(session: Session): Plot?
	assert(initialized, "WorldService.init must run before claim")
	if not isActivePlayerSession(session) then
		return nil
	end

	local current = findOwnedPlot(session)
	if current then
		return current
	end

	for id = 1, PLOT_COUNT do
		if ownersByPlotId[id] == nil then
			local plot = plotsById[id]
			ownersByPlotId[id] = session
			plot.model:SetAttribute("OwnerUserId", session.userId)
			setPlotSign(plot, session.player.DisplayName)
			return plot
		end
	end

	return nil
end

function WorldService.release(session: Session)
	assert(initialized, "WorldService.init must run before release")
	if session == nil then
		return
	end
	-- Compare the session table itself, not just UserId: a stale leave callback
	-- must not release a plot already reclaimed by a newer join session.
	for id = 1, PLOT_COUNT do
			if ownersByPlotId[id] == session then
				if pending[id] then pending[id].rollback(); pending[id] = nil end
				if houses[id].level ~= 1 then
					local tx = houses[id].prepare(1, function() return ownersByPlotId[id] == session end)
					assert(tx and tx.apply(), "Could not reset released house")
					tx.finalize()
				end
				ownersByPlotId[id] = nil
				plotsById[id].model:SetAttribute("OwnerUserId", nil)
				setPlotSign(plotsById[id], "AVAILABLE")
			end
	end
end

-- Server-only additive transaction API. Integration owns wallet orchestration.
function WorldService.prepareHouseUpgrade(session: Session, plotId: number): (any?, string)
	if not initialized or not isActivePlayerSession(session) or not session.ready then return nil, "NOT_READY" end
	local plot = findOwnedPlot(session)
	if not plot or plot.id ~= plotId or plot.model:GetAttribute("OwnerUserId") ~= session.userId then return nil, "INVALID_TARGET" end
	local tx, code = houses[plot.id].prepare(2, function()
		return isActivePlayerSession(session) and session.ready and findOwnedPlot(session) == plot
			and plot.model:GetAttribute("OwnerUserId") == session.userId
	end)
	if not tx then return nil, code end
	pending[plot.id] = tx
	local finalize, rollback = tx.finalize, tx.rollback
	tx.finalize = function()
		local result = finalize()
		if pending[plot.id] == tx then pending[plot.id] = nil end
		return result
	end
	tx.rollback = function()
		rollback()
		if pending[plot.id] == tx then pending[plot.id] = nil end
	end
	return tx, "OK"
end

-- Restore before readiness/NPC spawn; no purchasing and no currency mutation.
function WorldService.restoreHouse(session: Session, level: number): (boolean, string)
	if not initialized or not isActivePlayerSession(session) then return false, "NOT_READY" end
	local plot = findOwnedPlot(session)
	if not plot then return false, "INVALID_TARGET" end
	if level ~= 1 and level ~= 2 then return false, "INVALID_REQUEST" end
	if houses[plot.id].level == level then return true, "OK" end
	local tx, code = houses[plot.id].prepare(level, function() return isActivePlayerSession(session) and findOwnedPlot(session) == plot end)
	if not tx then return false, code end
	local ok, applyCode = tx.apply()
	if not ok then tx.rollback(); return false, applyCode end
	tx.finalize()
	return true, "OK"
end

function WorldService.placePlayer(session: Session, character: Model): boolean
	assert(initialized, "WorldService.init must run before placePlayer")
	if not isActivePlayerSession(session) or character == nil or not character:IsA("Model") then
		return false
	end

	local plot = findOwnedPlot(session)
	if not plot then
		return false
	end

	-- CharacterAdded can precede HumanoidRootPart assembly and Roblox's own
	-- spawn placement. Keep the API non-yielding and fence the bounded deferred
	-- placement against leave, respawn and plot reuse.
	local function placeIfCurrent()
		if isActivePlayerSession(session)
			and session.player.Character == character
			and findOwnedPlot(session) == plot
			and character:FindFirstChild("HumanoidRootPart") then
			character:PivotTo(plot.playerSpawn.CFrame)
		end
	end
	placeIfCurrent()
	task.spawn(function()
		local root = character:WaitForChild("HumanoidRootPart", 5)
		if root then
			task.wait(0.15)
			placeIfCurrent()
		end
	end)
	return true
end

return WorldService
