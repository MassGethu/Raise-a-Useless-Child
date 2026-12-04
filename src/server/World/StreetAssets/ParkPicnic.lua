--!strict
local P = require(script.Parent.Parent.Primitives)
local D = require(script.Parent.Details)

local Picnic = {}
local ROOF = Color3.fromRGB(60, 62, 62)
local TRIM = Color3.fromRGB(116, 77, 52)

function Picnic.finish(pavilion: Model)
	if pavilion:GetAttribute("PicnicSeatsInstalled") then
		return
	end

	local floor = pavilion:FindFirstChild("PatioFloor")
	assert(floor and floor:IsA("BasePart"), "The park pavilion needs its existing patio floor")
	local center = floor.Position
	local roof = P.model(pavilion, "PicnicCanopy")
	local pitch = math.rad(17)
	local halfSpan = 5.4
	for _, side in {-1, 1} do
		local frame = CFrame.new(center.X, 9.62 + halfSpan * math.tan(pitch) / 2, center.Z + side * halfSpan / 2)
			* CFrame.Angles(side * pitch, 0, 0)
		P.part(roof, "RoofPanel", Vector3.new(16.3, 0.22, halfSpan / math.cos(pitch)), frame, ROOF, Enum.Material.Slate, nil, false)
		P.part(roof, "EaveEdge", Vector3.new(16.4, 0.22, 0.16), CFrame.new(center.X, 9.62, center.Z + side * halfSpan), TRIM, Enum.Material.Wood, nil, false)
	end
	P.part(roof, "RidgeCap", Vector3.new(16.42, 0.24, 0.38), CFrame.new(center.X, 9.74 + halfSpan * math.tan(pitch), center.Z), ROOF, Enum.Material.Metal, nil, false)

	for _, tableModel in pavilion:GetChildren() do
		if tableModel:IsA("Model") and tableModel.Name == "PicnicTable" then
			for _, plank in tableModel:GetChildren() do
				if plank:IsA("BasePart") and plank.Name == "BenchPlank" then
					local at = plank.Position
					local face = CFrame.lookAt(at, Vector3.new(at.X, at.Y, center.Z))
					D.seat(tableModel, face, plank.Size, plank.Color, plank.Material, "Picnic bench")
					plank:Destroy()
				end
			end
		end
	end
	pavilion:SetAttribute("PicnicSeatsInstalled", true)
end

return Picnic
