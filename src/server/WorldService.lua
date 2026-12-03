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
	ownersByPlotId = {}
	for id = 1, PLOT_COUNT do
		plotsById[id].model:SetAttribute("OwnerUserId", nil)
		setPlotSign(plotsById[id], "AVAILABLE")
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
				ownersByPlotId[id] = nil
				plotsById[id].model:SetAttribute("OwnerUserId", nil)
				setPlotSign(plotsById[id], "AVAILABLE")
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
