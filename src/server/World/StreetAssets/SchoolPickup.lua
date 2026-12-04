--!strict
local P = require(script.Parent.Parent.Primitives)
local D = require(script.Parent.Details)

local Pickup = {}
local BASE = Color3.fromRGB(199, 188, 165)
local BRICK = Color3.fromRGB(160, 82, 65)
local IRON = Color3.fromRGB(46, 55, 65)
local CREAM = Color3.fromRGB(255, 239, 198)

function Pickup.build(parent: Instance)
	local model = P.model(parent, "SchoolPickupShelter")
	local floor = CFrame.new(24, 0.64, -52.3)
	local function part(name: string, size: Vector3, at: Vector3, color: Color3, material: Enum.Material, solid: boolean?)
		return D.part(model, floor, name, size, at, color, material, solid == true)
	end
	part("PavedBay", Vector3.new(10.8, 0.2, 5.1), Vector3.new(0, -0.1, 0), BASE, Enum.Material.Concrete, true)
	part("SidewalkLink", Vector3.new(6.6, 0.2, 0.45), Vector3.new(0, -0.1, 2.77), BASE, Enum.Material.Concrete, true)
	part("BrickBack", Vector3.new(10.2, 2.2, 0.35), Vector3.new(0, 1.1, -2.19), BRICK, Enum.Material.Brick, true)
	part("StoneCap", Vector3.new(10.3, 0.2, 0.54), Vector3.new(0, 2.2, -2.19), CREAM, Enum.Material.Concrete)
	for _, side in {-1, 1} do
		for _, z in {-2.18, 1.9} do
			part("BrickFoot", Vector3.new(0.6, 0.9, 0.6), Vector3.new(side * 4.85, 0.45, z), BRICK, Enum.Material.Brick, true)
			part("RoofPost", Vector3.new(0.24, 5.6, 0.24), Vector3.new(side * 4.85, 3.6, z), IRON, Enum.Material.Metal, true)
		end
	end
	part("Canopy", Vector3.new(11.1, 0.32, 5.6), Vector3.new(0, 6.4, -0.2), IRON, Enum.Material.Metal, true)
	for x = -4, 4, 2 do
		part("StandingSeam", Vector3.new(0.065, 0.09, 5.35), Vector3.new(x, 6.58, -0.2), Color3.fromRGB(66, 79, 91), Enum.Material.Metal)
	end
	local sign = part("PickupSign", Vector3.new(9.6, 0.85, 0.18), Vector3.new(0, 5.93, 2.53), IRON, Enum.Material.Metal)
	D.sign(sign, "PENCILBROOK  /  SCHOOL PICKUP", CREAM)
	part("WaitingBench", Vector3.new(6.25, 0.22, 1.2), Vector3.new(0, 1.65, -1.32), CREAM, Enum.Material.WoodPlanks, true)
	for _, x in {-2.45, 2.45} do
		part("BenchSupport", Vector3.new(0.3, 1.54, 1), Vector3.new(x, 0.77, -1.32), IRON, Enum.Material.Metal, true)
	end
	return model
end

return Pickup
