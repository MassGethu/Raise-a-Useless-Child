--!strict

-- Plot marker geometry is deliberately independent of WorldService. The reducer
-- supplies the common primitive helpers and the map-plan frames through ctx.
local PlotMarkers = {}

type PlotMarkerContext = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

local PLOT_COUNT = 6
local LOT_SIZE = Vector3.new(48, 1, 48)
local SPAWN_SIZE = Vector3.new(2, 1, 2)
local BOUNDS_SIZE = Vector3.new(16, 12, 12)

local LOT_COLOUR = Color3.fromRGB(104, 181, 108)
local SIGN_COLOUR = Color3.fromRGB(52, 83, 123)

local function expectedPlotName(id: number): string
	return string.format("Plot%02d", id)
end

local function addPlotMarkers(ctx: PlotMarkerContext, plotData: any): Model
	local id = plotData.id
	assert(type(id) == "number" and id % 1 == 0 and id >= 1 and id <= PLOT_COUNT, "plot id must be an integer from 1 to 6")
	local name = expectedPlotName(id)
	assert(type(plotData.name) == "string", string.format("plot %d is missing its layout display name", id))
	assert(typeof(plotData.frame) == "CFrame", string.format("%s is missing a CFrame frame", name))

	local plot = ctx.common.model(ctx.plots, name)
	plot:SetAttribute("PlotId", id)

	-- The lot is centred on the map-plan frame. Its top is Y=0.5 because the
	-- frozen layout places plot frames at Y=0.
	ctx.common.part(plot, "Lot", LOT_SIZE, plotData.frame, LOT_COLOUR, Enum.Material.Grass)

	-- The inherited spawn marker dimensions are retained for NPC/player code;
	-- the v1 contract fixes their names/types and these baseline dimensions are
	-- intentionally kept here, without treating dimensions as schema identity.
	ctx.common.marker(
		plot,
		"PlayerSpawn",
		SPAWN_SIZE,
		plotData.frame * CFrame.new(-4, 3, -12)
	)
	ctx.common.marker(
		plot,
		"ChildSpawn",
		SPAWN_SIZE,
		plotData.frame * CFrame.new(4, 3, -12)
	)

	-- Bounds must remain world-axis-aligned because the NPC controller clamps
	-- world X/Z. The centre is still frame-relative, so it follows a rotated
	-- lot without inheriting the lot's yaw.
	local boundsCentre = (plotData.frame * CFrame.new(0, 6, -12)).Position
	ctx.common.marker(plot, "Bounds", BOUNDS_SIZE, CFrame.new(boundsCentre))

	-- Keep the sign outside the central +/-4 local-X approach. It is a direct
	-- BasePart child so WorldService can find PlotSign.WorldLabel.Label.
	local sign = ctx.common.part(
		plot,
		"PlotSign",
		Vector3.new(10, 3, 0.6),
		plotData.frame * CFrame.new(-12, 3.4, -18),
		SIGN_COLOUR,
		Enum.Material.SmoothPlastic
	)
	ctx.common.label(sign, string.format("HOME %02d\nAVAILABLE", id), Color3.new(1, 1, 1), 120)

	return plot
end

function PlotMarkers.build(ctx: PlotMarkerContext)
	assert(ctx ~= nil, "PlotMarkers.build requires a context")
	assert(ctx.plots ~= nil and ctx.common ~= nil and ctx.layout ~= nil, "PlotMarkers.build received an incomplete context")

	local plotEntries = ctx.layout.plots
	assert(type(plotEntries) == "table" and #plotEntries == PLOT_COUNT, "layout.plots must contain exactly six plots")

	local seenIds: { [number]: boolean } = {}
	for _, plotData in ipairs(plotEntries) do
		local id = plotData.id
		assert(not seenIds[id], string.format("layout contains duplicate plot id %s", tostring(id)))
		seenIds[id] = true
		addPlotMarkers(ctx, plotData)
	end

	for id = 1, PLOT_COUNT do
		assert(seenIds[id], string.format("layout is missing plot id %d", id))
		assert(ctx.plots:FindFirstChild(expectedPlotName(id)) ~= nil, string.format("failed to create %s", expectedPlotName(id)))
	end
end

return PlotMarkers
