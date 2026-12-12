--!strict
local P = require(script.Parent.Parent.Primitives)
local D = require(script.Parent.Details)

local BusStop = {}
local STEEL = Color3.fromRGB(45, 62, 72)
local BLUE = Color3.fromRGB(48, 102, 124)
local CREAM = Color3.fromRGB(244, 235, 218)
local GLASS = Color3.fromRGB(180, 217, 222)

function BusStop.build(parent: Instance)
	local model = P.model(parent, "NeighborhoodBusStop")
	local floor = CFrame.new(-53.5, 0.68, 20.95)
	local function part(name: string, size: Vector3, at: Vector3, color: Color3, material: Enum.Material, solid: boolean?, transparency: number?)
		return D.part(model, floor, name, size, at, color, material, solid == true, transparency)
	end
	part("ShelterPad", Vector3.new(12, 0.18, 6.1), Vector3.new(0, -0.09, 0), CREAM, Enum.Material.Concrete, true)
	part("Roof", Vector3.new(11.05, 0.29, 4.6), Vector3.new(-0.4, 8.35, -0.75), STEEL, Enum.Material.Metal, true)
	for _, x in {-5.2, 4.4} do
		for _, z in {-2.6, 1.25} do
			part("ShelterPost", Vector3.new(0.24, 8.2, 0.24), Vector3.new(x, 4.1, z), STEEL, Enum.Material.Metal, true)
		end
		part("SideGlass", Vector3.new(0.1, 6.5, 3.4), Vector3.new(x, 4.15, -0.68), GLASS, Enum.Material.Glass, true, 0.72)
	end
	part("RearGlass", Vector3.new(9.55, 6.5, 0.1), Vector3.new(-0.4, 4.15, -2.6), GLASS, Enum.Material.Glass, true, 0.72)
	part("BenchSlat", Vector3.new(5.4, 0.22, 1.15), Vector3.new(-1.5, 1.62, -1.87), CREAM, Enum.Material.WoodPlanks, true)
	for _, x in {-3.55, 0.55} do
		part("BenchSupport", Vector3.new(0.27, 1.52, 1), Vector3.new(x, 0.76, -1.87), STEEL, Enum.Material.Metal, true)
	end
	local route = part("RouteMap", Vector3.new(2.35, 2.8, 0.12), Vector3.new(2.7, 3.7, -2.47), BLUE, Enum.Material.Metal)
	D.sign(route, "01  PENCILBROOK LOOP\n● HOMES\n│ CENTRAL PARK\n● HIGH STREET", CREAM)
	local fascia = part("TransitFascia", Vector3.new(9.15, 0.52, 0.16), Vector3.new(-0.4, 7.95, 1.48), BLUE, Enum.Material.Metal)
	D.sign(fascia, "PENCILBROOK TRANSIT  •  PARK WEST", CREAM)
	part("StopPole", Vector3.new(0.16, 6.9, 0.16), Vector3.new(5.5, 3.45, 1.75), STEEL, Enum.Material.Metal, true)
	local flag = part("StopSign", Vector3.new(1.45, 1.15, 0.16), Vector3.new(5.5, 6.25, 1.85), BLUE, Enum.Material.Metal)
	D.sign(flag, "BUS\n01", CREAM)
	return model
end

return BusStop
