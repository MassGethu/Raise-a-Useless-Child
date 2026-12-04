--!strict
local P = require(script.Parent.Parent.Primitives)
local D = require(script.Parent.Details)

local Shed = {}
local BRICK = Color3.fromRGB(155, 82, 69)
local TRIM = Color3.fromRGB(244, 232, 201)
local NAVY = Color3.fromRGB(42, 57, 73)

function Shed.build(site: Instance)
	local model = P.model(site, "FootballEquipmentShed")
	local floor = CFrame.new(163, 0.66, 25.5) * CFrame.Angles(0, -math.pi / 2, 0)
	local function part(name: string, size: Vector3, at: Vector3, color: Color3, material: Enum.Material, solid: boolean?)
		return D.part(model, floor, name, size, at, color, material, solid == true)
	end
	part("Foundation", Vector3.new(9.5, 0.2, 7.4), Vector3.new(0, -0.1, 0), TRIM, Enum.Material.Concrete, true)
	part("DoorLanding", Vector3.new(5.6, 0.18, 2.4), Vector3.new(0, -0.09, 4.85), TRIM, Enum.Material.Concrete, true)
	part("BrickBack", Vector3.new(9.5, 7.5, 0.35), Vector3.new(0, 3.75, -3.52), BRICK, Enum.Material.Brick, true)
	for _, side in {-1, 1} do
		part("BrickSide", Vector3.new(0.35, 7.5, 6.95), Vector3.new(side * 4.575, 3.75, 0), BRICK, Enum.Material.Brick, true)
		part("FrontPier", Vector3.new(1.95, 7.5, 0.44), Vector3.new(side * 3.78, 3.75, 3.48), BRICK, Enum.Material.Brick, true)
		part("DoorTrack", Vector3.new(0.18, 6.35, 0.18), Vector3.new(side * 2.77, 3.175, 3.74), NAVY, Enum.Material.Metal)
	end
	part("OpenRollUpDoor", Vector3.new(5.62, 0.65, 0.32), Vector3.new(0, 6.63, 3.52), NAVY, Enum.Material.Metal)
	part("Roof", Vector3.new(10.1, 0.32, 8), Vector3.new(0, 7.61, 0), NAVY, Enum.Material.Slate, true)
	local sign = part("EquipmentSign", Vector3.new(8.6, 0.85, 0.18), Vector3.new(0, 7.08, 3.77), NAVY, Enum.Material.Metal)
	D.sign(sign, "PENCILBROOK EQUIPMENT", TRIM)

	local rack = P.model(model, "BallRack")
	for _, height in {1.1, 2.75} do
		D.part(rack, floor, "Shelf", Vector3.new(6.7, 0.18, 1.46), Vector3.new(0, height, -2.52), NAVY, Enum.Material.Metal, true)
		for _, x in {-2.2, -0.8, 0.8, 2.2} do
			local ball = P.ball(rack, "PracticeBall", 0.88, floor * CFrame.new(x, height + 0.55, -2.5), TRIM, Enum.Material.SmoothPlastic, nil, false)
			ball.CanTouch = false
			ball.CanQuery = false
		end
	end
	for _, side in {-1, 1} do
		part("RackUpright", Vector3.new(0.21, 3.25, 1.25), Vector3.new(side * 3.25, 1.625, -2.52), NAVY, Enum.Material.Metal, true)
		part("ConeBase", Vector3.new(0.85, 0.14, 0.85), Vector3.new(side * 3.2, 0.07, 0.55), BRICK, Enum.Material.SmoothPlastic)
		local cone = Instance.new("CornerWedgePart")
		cone.Name = "TrainingCone"
		cone.Anchored = true
		cone.CanCollide = false
		cone.CanTouch = false
		cone.CanQuery = false
		cone.Color = Color3.fromRGB(237, 139, 59)
		cone.Size = Vector3.new(0.64, 0.85, 0.64)
		cone.CFrame = floor * CFrame.new(side * 3.2, 0.565, 0.55)
		cone.Parent = model
	end
	return model
end

return Shed
