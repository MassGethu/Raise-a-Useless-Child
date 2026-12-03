--!strict

local P = require(script.Parent.Parent.Primitives)

local FurnitureAndPlanting = {}

local IRON_BLACK = Color3.fromRGB(28, 32, 40)
local LAMP_GLASS = Color3.fromRGB(255, 244, 214)
local LAMP_GLOW = Color3.fromRGB(255, 224, 138)
local BENCH_WOOD = Color3.fromRGB(142, 92, 54)
local BENCH_DARK = Color3.fromRGB(112, 72, 44)
local STONE_PIER = Color3.fromRGB(214, 210, 198)
local STONE_CAP = Color3.fromRGB(178, 178, 172)
local TRUNK_BROWN = Color3.fromRGB(108, 72, 45)
local LEAF_PALETTE = {
	Color3.fromRGB(72, 158, 84),
	Color3.fromRGB(88, 174, 92),
	Color3.fromRGB(62, 142, 76),
	Color3.fromRGB(104, 182, 96),
}
local FLOWER_PALETTE = {
	Color3.fromRGB(246, 98, 118),
	Color3.fromRGB(252, 212, 82),
	Color3.fromRGB(176, 122, 238),
	Color3.fromRGB(255, 146, 86),
	Color3.fromRGB(250, 248, 236),
}

function FurnitureAndPlanting.addLamp(parent: Instance, position: Vector3): Model
	local lamp = P.model(parent, "ParkLamp")
	-- Cast-iron pedestal base, tapered column, decorative collar, lantern head, and finial.
	P.cylinder(lamp, "BasePlinth", Vector3.new(1.15, 0.5, 1.15), CFrame.new(position + Vector3.new(0, 0.9, 0)), IRON_BLACK, Enum.Material.Metal, nil, true)
	P.cylinder(lamp, "BaseTaper", Vector3.new(0.75, 1.2, 0.75), CFrame.new(position + Vector3.new(0, 1.7, 0)), IRON_BLACK, Enum.Material.Metal, nil, true)
	P.cylinder(lamp, "Post", Vector3.new(0.34, 6.8, 0.34), CFrame.new(position + Vector3.new(0, 5.5, 0)), IRON_BLACK, Enum.Material.Metal, nil, true)
	P.cylinder(lamp, "Collar", Vector3.new(0.62, 0.28, 0.62), CFrame.new(position + Vector3.new(0, 8.7, 0)), IRON_BLACK, Enum.Material.Metal, nil, false)
	P.part(lamp, "LanternBase", Vector3.new(1.1, 0.2, 1.1), CFrame.new(position + Vector3.new(0, 8.95, 0)), IRON_BLACK, Enum.Material.Metal, nil, false)
	P.part(lamp, "LanternGlass", Vector3.new(1.0, 1.25, 1.0), CFrame.new(position + Vector3.new(0, 9.65, 0)), LAMP_GLASS, Enum.Material.Glass, 0.25, false)
	P.ball(lamp, "LampGlow", 0.68, CFrame.new(position + Vector3.new(0, 9.65, 0)), LAMP_GLOW, Enum.Material.Neon, nil, false)
	P.part(lamp, "LanternRoof", Vector3.new(1.35, 0.24, 1.35), CFrame.new(position + Vector3.new(0, 10.35, 0)), IRON_BLACK, Enum.Material.Metal, nil, false)
	P.ball(lamp, "LanternFinial", 0.38, CFrame.new(position + Vector3.new(0, 10.65, 0)), IRON_BLACK, Enum.Material.Metal, nil, false)
	return lamp
end

function FurnitureAndPlanting.addBench(parent: Instance, position: Vector3, yawDeg: number): Model
	-- Slatted wood and cast-iron bench inspired by the SuburbanStudy donor silhouette.
	local bench = P.model(parent, "ParkBench")
	local cf = CFrame.new(position) * CFrame.Angles(0, math.rad(yawDeg), 0)

	-- Slatted seat planks (3 slats for crisp light gaps).
	for i = -1, 1 do
		P.part(bench, "SeatSlat", Vector3.new(5.6, 0.16, 0.46), cf * CFrame.new(0, 1.85, i * 0.52), BENCH_WOOD, Enum.Material.WoodPlanks, nil, true)
	end
	-- Slatted angled backrest (2 slats).
	for _, dy in { 0.55, 1.18 } do
		P.part(bench, "BackSlat", Vector3.new(5.6, 0.42, 0.16), cf * CFrame.new(0, 2.0 + dy, -0.82 - dy * 0.12) * CFrame.Angles(math.rad(-12), 0, 0), BENCH_WOOD, Enum.Material.WoodPlanks, nil, true)
	end
	-- Cast-iron leg frames & armrests.
	for _, dx in { -2.35, 2.35 } do
		P.part(bench, "FrontLeg", Vector3.new(0.22, 1.25, 0.24), cf * CFrame.new(dx, 1.25, 0.65), IRON_BLACK, Enum.Material.Metal, nil, true)
		P.part(bench, "BackLeg", Vector3.new(0.22, 2.55, 0.24), cf * CFrame.new(dx, 1.9, -0.78), IRON_BLACK, Enum.Material.Metal, nil, true)
		P.part(bench, "LegRail", Vector3.new(0.22, 0.22, 1.55), cf * CFrame.new(dx, 1.55, -0.05), IRON_BLACK, Enum.Material.Metal, nil, true)
		P.part(bench, "Armrest", Vector3.new(0.26, 0.18, 1.45), cf * CFrame.new(dx, 2.45, -0.05), BENCH_DARK, Enum.Material.Wood, nil, true)
	end
	return bench
end

function FurnitureAndPlanting.addTree(parent: Instance, position: Vector3, scale: number, tintIndex: number): Model
	-- Multi-canopy organic park tree with root flare, tapered trunk, and layered bright foliage puffs.
	local tree = P.model(parent, "ParkTree")
	local mainGreen = LEAF_PALETTE[((tintIndex - 1) % #LEAF_PALETTE) + 1]
	local brightGreen = LEAF_PALETTE[(tintIndex % #LEAF_PALETTE) + 1]

	P.cylinder(tree, "RootFlare", Vector3.new(1.85 * scale, 1.1 * scale, 1.85 * scale), CFrame.new(position + Vector3.new(0, 1.0 * scale, 0)), TRUNK_BROWN, Enum.Material.Wood, nil, true)
	P.cylinder(tree, "Trunk", Vector3.new(1.25 * scale, 5.4 * scale, 1.25 * scale), CFrame.new(position + Vector3.new(0, 3.3 * scale, 0)), TRUNK_BROWN, Enum.Material.Wood, nil, true)

	-- Layered canopy cluster for a rich organic silhouette instead of a single sphere.
	local puffs = {
		{ offset = Vector3.new(0, 7.2, 0), d = 6.2, col = mainGreen },
		{ offset = Vector3.new(2.0, 6.4, 1.2), d = 4.4, col = brightGreen },
		{ offset = Vector3.new(-2.1, 6.3, -1.0), d = 4.5, col = mainGreen },
		{ offset = Vector3.new(0.6, 8.6, -1.1), d = 4.2, col = brightGreen },
		{ offset = Vector3.new(-1.0, 6.7, 1.9), d = 4.0, col = brightGreen },
	}
	for i, puff in ipairs(puffs) do
		P.ball(tree, "Canopy" .. tostring(i), puff.d * scale, CFrame.new(position + puff.offset * scale), puff.col, Enum.Material.Grass, nil, i == 1)
	end
	return tree
end

function FurnitureAndPlanting.addFlowerBed(parent: Instance, position: Vector3, size: Vector3): Model
	local bed = P.model(parent, "FlowerBed")
	P.part(bed, "BedCurb", Vector3.new(size.X + 0.5, 0.55, size.Z + 0.5), CFrame.new(position + Vector3.new(0, 0.9, 0)), STONE_CAP, Enum.Material.Cobblestone, nil, true)
	P.part(bed, "BedSoil", Vector3.new(size.X, 0.35, size.Z), CFrame.new(position + Vector3.new(0, 1.08, 0)), Color3.fromRGB(94, 67, 48), Enum.Material.Pebble, nil, false)
	local countX = math.max(2, math.floor(size.X / 1.8))
	local countZ = math.max(1, math.floor(size.Z / 1.8))
	local idx = 1
	for ix = 1, countX do
		for iz = 1, countZ do
			local fx = -size.X * 0.5 + (ix - 0.5) * (size.X / countX)
			local fz = -size.Z * 0.5 + (iz - 0.5) * (size.Z / countZ)
			P.ball(bed, "ShrubBase", 1.15, CFrame.new(position + Vector3.new(fx, 1.48, fz)), LEAF_PALETTE[1], Enum.Material.Grass, nil, false)
			P.ball(bed, "Bloom", 0.52, CFrame.new(position + Vector3.new(fx, 1.92, fz)), FLOWER_PALETTE[((idx - 1) % #FLOWER_PALETTE) + 1], Enum.Material.SmoothPlastic, nil, false)
			idx += 1
		end
	end
	return bed
end

function FurnitureAndPlanting.addEntranceArch(parent: Instance, centre: Vector3): Model
	local arch = P.model(parent, "ParkSign")
	local halfSpan = 5.8

	-- Twin stone-and-iron gate piers straddling MainWalk cleanly (10-stud clear opening).
	for _, side in { -1, 1 } do
		local px = centre.X + side * halfSpan
		P.part(arch, "GatePier", Vector3.new(1.8, 5.4, 1.8), CFrame.new(px, 3.3, centre.Z), STONE_PIER, Enum.Material.Cobblestone, nil, true)
		P.part(arch, "PierCap", Vector3.new(2.2, 0.45, 2.2), CFrame.new(px, 6.2, centre.Z), STONE_CAP, Enum.Material.Concrete, nil, true)
		P.cylinder(arch, "ArchPost", Vector3.new(0.42, 3.2, 0.42), CFrame.new(px, 7.9, centre.Z), IRON_BLACK, Enum.Material.Metal, nil, true)
		P.ball(arch, "PierLamp", 0.72, CFrame.new(px, 6.75, centre.Z), LAMP_GLOW, Enum.Material.Neon, nil, false)
	end

	-- Overhead dark-iron arch lintel and warm wooden plaque.
	P.part(arch, "ArchBeam", Vector3.new(halfSpan * 2 + 1.4, 0.5, 0.5), CFrame.new(centre.X, 9.5, centre.Z), IRON_BLACK, Enum.Material.Metal, nil, true)
	local plaque = P.part(arch, "SignPlaque", Vector3.new(10.8, 2.1, 0.45), CFrame.new(centre.X, 10.7, centre.Z), Color3.fromRGB(64, 118, 174), Enum.Material.SmoothPlastic, nil, false)
	P.part(arch, "PlaqueFrame", Vector3.new(11.3, 2.45, 0.35), CFrame.new(centre.X, 10.7, centre.Z), IRON_BLACK, Enum.Material.Metal, nil, false)

	-- Readable signage on both north and south faces.
	for _, faceId in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "ParkTitle_" .. faceId.Name
		gui.Face = faceId
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 34
		gui.Parent = plaque
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Text = "PENCIL PARK"
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.TextColor3 = Color3.fromRGB(255, 252, 240)
		lbl.Parent = gui
	end

	return arch
end

return FurnitureAndPlanting
