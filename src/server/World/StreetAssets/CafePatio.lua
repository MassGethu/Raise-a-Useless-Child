--!strict
local P = require(script.Parent.Parent.Primitives)
local D = require(script.Parent.Details)

local Patio = {}
local CREAM = Color3.fromRGB(255, 240, 207)
local RUST = Color3.fromRGB(193, 111, 75)
local STEEL = Color3.fromRGB(71, 61, 57)
local LEAF = Color3.fromRGB(91, 131, 85)

function Patio.build(cafe: Instance)
	local model = P.model(cafe, "CafePatio")
	local floor = CFrame.new(98.55, 0.74, 71.2)
	local function part(name: string, size: Vector3, at: Vector3, color: Color3, material: Enum.Material, solid: boolean?)
		return D.part(model, floor, name, size, at, color, material, solid == true)
	end
	part("PatioPavers", Vector3.new(9.2, 0.18, 4.45), Vector3.new(0, -0.09, 0), CREAM, Enum.Material.Pavement, true)
	for _, x in {-4.25, 4.25} do
		part("LowPlanter", Vector3.new(0.65, 0.55, 1.3), Vector3.new(x, 0.275, 1.3), RUST, Enum.Material.Concrete, true)
		for _, z in {0.92, 1.42, 1.65} do
			local leaf = P.ball(model, "PlanterLeaves", 0.53, floor * CFrame.new(x, 0.71, z), LEAF, Enum.Material.Grass, nil, false)
			leaf.CanQuery = false
			leaf.CanTouch = false
		end
	end
	for _, x in {-2.15, 2.15} do
		local z = 0.95
		local tableTop = P.cylinder(model, "BistroTable", Vector3.new(1.5, 0.17, 1.5), floor * CFrame.new(x, 2.55, z), CREAM, Enum.Material.WoodPlanks)
		tableTop.CanTouch = false
		part("TableStem", Vector3.new(0.18, 2.45, 0.18), Vector3.new(x, 1.22, z), STEEL, Enum.Material.Metal, true)
		for _, side in {-1, 1} do
			local seatX = x + side * 1.33
			local from = Vector3.new(seatX, 1.65, z)
			D.seat(model, floor * CFrame.lookAt(from, Vector3.new(x, from.Y, z)), Vector3.new(1.05, 0.2, 1), RUST, Enum.Material.Wood, "Bistro chair")
			part("ChairBase", Vector3.new(0.55, 1.55, 0.55), Vector3.new(seatX, 0.775, z), STEEL, Enum.Material.Metal, true)
		end
	end
	part("UmbrellaPole", Vector3.new(0.13, 6.65, 0.13), Vector3.new(2.15, 3.325, 0.95), STEEL, Enum.Material.Metal, true)
	for strip = -3, 3 do
		local halfLength = math.sqrt(2.18 ^ 2 - (strip * 0.61) ^ 2)
		part("UmbrellaStripe", Vector3.new(0.61, 0.13, halfLength * 2), Vector3.new(2.15 + strip * 0.61, 6.54 + (3 - math.abs(strip)) * 0.065, 0.48), if strip % 2 == 0 then RUST else CREAM, Enum.Material.Fabric)
	end
	return model
end

return Patio
