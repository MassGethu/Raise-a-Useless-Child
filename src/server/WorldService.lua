--!strict

local Players = game:GetService("Players")
local Builder = require(script.Parent.World.Builder)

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

local function getDirectBasePart(parent: Instance, name: string): BasePart
	local child = parent:FindFirstChild(name)
	assert(child and child:IsA("BasePart"), string.format("%s.%s must be a direct BasePart", parent:GetFullName(), name))
	return child :: BasePart
end

local function setPlotSign(plot: Plot, status: string)
	local sign = getDirectBasePart(plot.model, "PlotSign")
	local labelGui = sign:FindFirstChild("WorldLabel")
	assert(labelGui and labelGui:IsA("BillboardGui"), string.format("%s.PlotSign.WorldLabel is missing", plot.model.Name))
	local label = labelGui:FindFirstChild("Label")
	assert(label and label:IsA("TextLabel"), string.format("%s.PlotSign.WorldLabel.Label is missing", plot.model.Name))
	local textLabel = label :: TextLabel
	textLabel.Text = string.format("HOME %02d\n%s", plot.id, status)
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
		local plotModel = model :: Model
		assert(plotModel:GetAttribute("PlotId") == id, string.format("Invalid PlotId on %s", modelName))

		discovered[id] = {
			id = id,
			model = plotModel,
			playerSpawn = getDirectBasePart(plotModel, "PlayerSpawn"),
			childSpawn = getDirectBasePart(plotModel, "ChildSpawn"),
			bounds = getDirectBasePart(plotModel, "Bounds"),
		}
	end

	plotsById = discovered
	ownersByPlotId = {}
	for id = 1, PLOT_COUNT do
		local plot = plotsById[id]
		plot.model:SetAttribute("OwnerUserId", nil)
		setPlotSign(plot, "AVAILABLE")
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
			local plot = plotsById[id]
			ownersByPlotId[id] = nil
			plot.model:SetAttribute("OwnerUserId", nil)
			setPlotSign(plot, "AVAILABLE")
		end
	end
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

	character:PivotTo(plot.playerSpawn.CFrame)
	return true
end

return WorldService
