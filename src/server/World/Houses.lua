--!strict

local P = require(script.Parent.Primitives)
local HouseDetail = require(script.Parent.HouseDetail)

local Houses = {}

-- Muted pastel paints keep the six homes distinct without competing with gameplay UI.
local HOUSE_COLOURS: { Color3 } = {
	Color3.fromRGB(194, 139, 136),
	Color3.fromRGB(210, 184, 125),
	Color3.fromRGB(137, 174, 197),
	Color3.fromRGB(166, 147, 190),
	Color3.fromRGB(135, 174, 151),
	Color3.fromRGB(198, 153, 173),
}

local TRIM = Color3.fromRGB(249, 246, 232)
local GRASS = Color3.fromRGB(104, 181, 108)

function Houses.buildPlot(plotsFolder: Folder, id: number, centre: Vector3): Model
	local plot = P.model(plotsFolder, string.format("Plot%02d", id))
	plot:SetAttribute("PlotId", id)

	-- These centre/orientation calculations are part of the released world layout.
	-- Homes 01-04 face the northwest street; homes 05-06 face the bend.
	local horizontalCentre = Vector3.new(centre.X, 0, centre.Z)
	local frame = CFrame.new(horizontalCentre) * CFrame.Angles(0, if id <= 4 then math.pi else 0, 0)
	local colour = HOUSE_COLOURS[id]
	local variant = ((id - 1) % 3) + 1

	-- Lot dimensions and the approach-side yard remain unchanged from baseline.
	P.part(plot, "Lot", Vector3.new(38, 1, 34), CFrame.new(centre.X, 0, centre.Z), GRASS, Enum.Material.Grass)
	HouseDetail.build(plot, frame, id, colour, variant)

	local sign = P.part(plot, "PlotSign", Vector3.new(9, 2.5, 0.6), frame * CFrame.new(0, 16, 8), colour, Enum.Material.SmoothPlastic, nil, false)
	P.label(sign, string.format("HOME %02d\nAVAILABLE", id), TRIM, 190, 50)
	P.part(plot, "PlotAccent", Vector3.new(13, 0.3, 0.7), frame * CFrame.new(0, 1.35, -16.2), colour, Enum.Material.Neon, nil, false)

	-- Markers are intentionally unchanged: integrations use these exact sizes and
	-- CFrames for character placement, NPC spawn, and X/Z wandering bounds.
	P.marker(plot, "PlayerSpawn", Vector3.new(2, 1, 2), frame * CFrame.new(-4, 3.8, -8))
	P.marker(plot, "ChildSpawn", Vector3.new(2, 1, 2), frame * CFrame.new(4, 3, -8))
	P.marker(plot, "Bounds", Vector3.new(16, 12, 10), CFrame.new((frame * CFrame.new(0, 6, -8)).Position))
	return plot
end

return Houses
