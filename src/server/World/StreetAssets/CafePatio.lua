--!strict
local P = require(script.Parent.Parent.Primitives)
local D = require(script.Parent.Details)

local Patio = {}
local CREAM = Color3.fromRGB(255, 240, 207)
local RUST = Color3.fromRGB(193, 111, 75)
local STEEL = Color3.fromRGB(71, 61, 57)
local LEAF = Color3.fromRGB(91, 131, 85)

local function canopyPanel(model: Model, floor: CFrame, apex: Vector3, left: Vector3, right: Vector3, color: Color3)
	local edge = right - left
	local normal = (apex - left):Cross(edge).Unit
	local back = edge.Unit
	local up = back:Cross(normal)
	local height = (apex - left):Dot(up)
	for _, corner in {left, right} do
		local direction = if corner == left then 1 else -1
		local panel = P.wedge(
			model, "FabricPanel",
			Vector3.new(0.065, height, math.abs((apex - corner):Dot(back))),
			floor * CFrame.fromMatrix((apex + corner) / 2, normal * direction, up, back * direction),
			color, Enum.Material.Fabric, nil, false
		)
		panel.CanTouch = false
		panel.CanQuery = false
	end
end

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
	part("UmbrellaPole", Vector3.new(0.13, 7.1, 0.13), Vector3.new(2.15, 3.55, 0.95), STEEL, Enum.Material.Metal, true)
	local apex = Vector3.new(2.15, 7.1, 0.95)
	for segment = 0, 7 do
		local a = segment * math.pi / 4
		local b = (segment + 1) * math.pi / 4
		local left = Vector3.new(2.15 + 2.15 * math.cos(a), 6.35, 0.95 + 1.45 * math.sin(a))
		local right = Vector3.new(2.15 + 2.15 * math.cos(b), 6.35, 0.95 + 1.45 * math.sin(b))
		canopyPanel(model, floor, apex, left, right, if segment % 2 == 0 then RUST else CREAM)
	end
	return model
end

return Patio
