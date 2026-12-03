--!strict

local P = require(script.Parent.Parent.Primitives)

local PavilionAndStage = {}

local STONE_PATIO = Color3.fromRGB(214, 206, 186)
local STONE_PLINTH = Color3.fromRGB(186, 184, 178)
local TIMBER_DARK = Color3.fromRGB(108, 69, 44)
local TIMBER_WARM = Color3.fromRGB(150, 99, 60)
local TIMBER_LIGHT = Color3.fromRGB(182, 134, 88)
local STAGE_SHELL = Color3.fromRGB(198, 152, 102)
local STAGE_ROOF = Color3.fromRGB(82, 74, 68)
local STAGE_DECK = Color3.fromRGB(142, 92, 56)
local STAGE_BACK = Color3.fromRGB(122, 82, 54)
local WARM_LIGHT = Color3.fromRGB(255, 226, 146)
local HEDGE_GREEN = Color3.fromRGB(76, 152, 82)
local FLOWER_PINK = Color3.fromRGB(246, 118, 144)
local FLOWER_YELLOW = Color3.fromRGB(252, 212, 88)

local function addPicnicTable(parent: Instance, origin: Vector3)
	local tableModel = P.model(parent, "PicnicTable")
	P.part(tableModel, "TableTop", Vector3.new(4.8, 0.24, 2.3), CFrame.new(origin + Vector3.new(0, 2.65, 0)), TIMBER_WARM, Enum.Material.WoodPlanks, nil, true)
	for _, dz in { -1.9, 1.9 } do
		P.part(tableModel, "BenchPlank", Vector3.new(4.8, 0.2, 0.85), CFrame.new(origin + Vector3.new(0, 1.65, dz)), TIMBER_WARM, Enum.Material.WoodPlanks, nil, true)
	end
	for _, dx in { -1.6, 1.6 } do
		P.part(tableModel, "LegCross", Vector3.new(0.28, 0.28, 4.1), CFrame.new(origin + Vector3.new(dx, 1.45, 0)), TIMBER_DARK, Enum.Material.Wood, nil, true)
		for _, dz in { -0.8, 0.8 } do
			local legCF = CFrame.new(origin + Vector3.new(dx, 1.7, dz)) * CFrame.Angles(math.rad(dz > 0 and 18 or -18), 0, 0)
			P.part(tableModel, "TableLeg", Vector3.new(0.28, 1.9, 0.28), legCF, TIMBER_DARK, Enum.Material.Wood, nil, true)
		end
	end
end

function PavilionAndStage.buildPavilion(park: Model, centre: Vector3): Model
	local pavilion = P.model(park, "TimberPavilion")
	local padW = 15.6
	local padD = 10.6

	-- Stone patio base + walkway spur connecting east toward MainWalk.
		P.part(pavilion, "PatioBorder", Vector3.new(padW + 0.8, 0.2, padD + 0.8), CFrame.new(centre + Vector3.new(0, 0.68, 0)), STONE_PLINTH, Enum.Material.Cobblestone, nil, true)
		P.part(pavilion, "PatioFloor", Vector3.new(padW, 0.22, padD), CFrame.new(centre + Vector3.new(0, 0.72, 0)), STONE_PATIO, Enum.Material.Concrete, nil, true)
		-- Butt PatioSpur cleanly between PatioBorder east edge and MainWalk west edge (X = 16.2) with zero overlap.
		local spurStartX = centre.X + padW * 0.5 + 0.4
		local spurEndX = 16.2
		local spurLen = spurEndX - spurStartX
		if spurLen > 0.5 then
			P.part(pavilion, "PatioSpur", Vector3.new(spurLen, 0.16, 4.4), CFrame.new((spurStartX + spurEndX) * 0.5, 0.67, centre.Z), STONE_PATIO, Enum.Material.Concrete, nil, true)
		end

	-- Six stone plinths, dark timber posts, and angled knee braces.
	local postXs = { -6.4, 0, 6.4 }
	local postZs = { -4.2, 4.2 }
	local beamY = 8.4
	for _, px in ipairs(postXs) do
		for _, pz in ipairs(postZs) do
			P.part(pavilion, "StonePlinth", Vector3.new(1.15, 1.3, 1.15), CFrame.new(centre + Vector3.new(px, 1.45, pz)), STONE_PLINTH, Enum.Material.Cobblestone, nil, true)
			P.part(pavilion, "TimberPost", Vector3.new(0.65, 6.6, 0.65), CFrame.new(centre + Vector3.new(px, 5.2, pz)), TIMBER_DARK, Enum.Material.Wood, nil, true)
			-- Diagonal knee brace toward the center along Z.
			local dirZ = pz > 0 and -1 or 1
			P.part(
				pavilion,
				"KneeBrace",
				Vector3.new(0.32, 1.8, 0.32),
				CFrame.new(centre + Vector3.new(px, beamY - 0.9, pz + dirZ * 0.65)) * CFrame.Angles(math.rad(dirZ * 42), 0, 0),
				TIMBER_WARM,
				Enum.Material.Wood,
				nil,
				false
			)
		end
	end

	-- Main longitudinal beams along north & south rows.
	for _, pz in ipairs(postZs) do
		P.part(pavilion, "MainBeam", Vector3.new(14.8, 0.65, 0.65), CFrame.new(centre + Vector3.new(0, beamY, pz)), TIMBER_DARK, Enum.Material.Wood, nil, true)
	end

	-- Slatted overhead cross-rafters + top purlins for crisp sunlight shadow rhythm.
	for x = -7.0, 7.0, 1.75 do
		P.part(pavilion, "PergolaRafter", Vector3.new(0.36, 0.52, 10.2), CFrame.new(centre + Vector3.new(x, beamY + 0.55, 0)), TIMBER_WARM, Enum.Material.Wood, nil, true)
	end
	for _, pz in { -3.2, 0, 3.2 } do
		P.part(pavilion, "TopPurlin", Vector3.new(15.2, 0.24, 0.28), CFrame.new(centre + Vector3.new(0, beamY + 0.92, pz)), TIMBER_LIGHT, Enum.Material.Wood, nil, false)
	end

	-- Planted flower and hedge border along the north and west edges of the pergola.
	for x = -6.0, 6.0, 2.4 do
		P.ball(pavilion, "PergolaHedge", 1.5, CFrame.new(centre + Vector3.new(x, 1.45, -5.8)), HEDGE_GREEN, Enum.Material.Grass, nil, false)
		P.ball(pavilion, "PergolaBloom", 0.55, CFrame.new(centre + Vector3.new(x + 0.3, 2.05, -5.6)), (math.floor(x) % 2 == 0) and FLOWER_PINK or FLOWER_YELLOW, Enum.Material.SmoothPlastic, nil, false)
	end
	for z = -3.6, 3.6, 2.4 do
		P.ball(pavilion, "PergolaHedgeWest", 1.45, CFrame.new(centre + Vector3.new(-8.4, 1.45, z)), HEDGE_GREEN, Enum.Material.Grass, nil, false)
	end

	-- Two timber picnic tables underneath the pergola shade.
	addPicnicTable(pavilion, centre + Vector3.new(-3.2, 0, 0))
	addPicnicTable(pavilion, centre + Vector3.new(3.2, 0, 0))

	return pavilion
end

function PavilionAndStage.buildStage(park: Model, centre: Vector3): Model
	local stage = P.model(park, "ParkStage")

	-- Raised timber amphitheatre deck facing south (+Z) toward the central lawn and fountain.
	local deckW = 17.5
	local deckD = 8.4
	P.part(stage, "StagePlinth", Vector3.new(deckW + 1.0, 1.4, deckD + 1.0), CFrame.new(centre + Vector3.new(0, 1.35, 0)), STONE_PLINTH, Enum.Material.Cobblestone, nil, true)
	P.part(stage, "Deck", Vector3.new(deckW, 0.32, deckD), CFrame.new(centre + Vector3.new(0, 2.15, 0)), STAGE_DECK, Enum.Material.WoodPlanks, nil, true)

	-- Wide front steps (+Z side) with gentle risers for R15 walk-up.
	P.part(stage, "StepLower", Vector3.new(10.5, 0.55, 1.4), CFrame.new(centre + Vector3.new(0, 1.0, deckD * 0.5 + 1.55)), STONE_PATIO, Enum.Material.Concrete, nil, true)
	P.part(stage, "StepUpper", Vector3.new(10.5, 0.55, 1.4), CFrame.new(centre + Vector3.new(0, 1.55, deckD * 0.5 + 0.55)), STONE_PATIO, Enum.Material.Concrete, nil, true)

	-- Acoustic wood back wall and flanking side pilasters.
		local backZ = -deckD * 0.5 + 0.4
		P.part(stage, "BackWall", Vector3.new(deckW - 0.5, 6.4, 0.65), CFrame.new(centre + Vector3.new(0, 5.35, backZ)), STAGE_BACK, Enum.Material.WoodPlanks, nil, true)
		for _, side in { -1, 1 } do
			P.part(stage, "SideWall", Vector3.new(0.75, 6.4, deckD - 0.8), CFrame.new(centre + Vector3.new(side * (deckW * 0.5 - 0.55), 5.35, -0.15)), STAGE_BACK, Enum.Material.Wood, nil, true)
			P.part(stage, "FrontColumn", Vector3.new(0.95, 6.6, 0.95), CFrame.new(centre + Vector3.new(side * (deckW * 0.5 - 0.55), 5.45, deckD * 0.5 - 0.6)), TIMBER_DARK, Enum.Material.Wood, nil, true)
		end

	-- Curved barrel-vault acoustic shell roof built from 7 angled timber segments + dark shingle cap.
	local archSegments = 7
	local spanW = deckW + 1.2
	local archRadius = spanW * 0.52
	local archBaseY = 8.4
	for i = 0, archSegments - 1 do
		local t0 = (i / archSegments) - 0.5
		local t1 = ((i + 1) / archSegments) - 0.5
		local tMid = (t0 + t1) * 0.5
		local a0 = t0 * math.rad(110)
		local a1 = t1 * math.rad(110)
		local aMid = tMid * math.rad(110)
		local x0 = math.sin(a0) * archRadius
		local y0 = (math.cos(a0) - math.cos(math.rad(55))) * archRadius * 0.55
		local x1 = math.sin(a1) * archRadius
		local y1 = (math.cos(a1) - math.cos(math.rad(55))) * archRadius * 0.55
		local segW = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) + 0.18
		local midX = (x0 + x1) * 0.5
		local midY = archBaseY + (y0 + y1) * 0.5
		local roll = math.atan2(y1 - y0, x1 - x0)

		local segCF = CFrame.new(centre + Vector3.new(midX, midY, 0.25)) * CFrame.Angles(0, 0, roll)
			P.part(stage, "ShellInner" .. tostring(i + 1), Vector3.new(segW, 0.35, deckD + 1.2), segCF, STAGE_SHELL, Enum.Material.WoodPlanks, nil, true)
			P.part(stage, "ShellRoof" .. tostring(i + 1), Vector3.new(segW + 0.1, 0.3, deckD + 1.6), segCF * CFrame.new(0, 0.32, 0), STAGE_ROOF, Enum.Material.Slate, nil, true)

			-- Seal the arched back tympanum between BackWall top (Y = 8.2) and the curved shell roof.
			local tympBot = 8.2
			local tympTop = midY + 0.12
			local tympH = math.max(0.3, tympTop - tympBot)
			local tympW = math.abs(x1 - x0) + 0.35
			P.part(stage, "BackTympanum" .. tostring(i + 1), Vector3.new(tympW, tympH, 0.65), CFrame.new(centre + Vector3.new(midX, (tympBot + tympTop) * 0.5, backZ)), STAGE_BACK, Enum.Material.WoodPlanks, nil, true)
		end

	-- Warm stage footlights & acoustic header sign.
	for x = -5.5, 5.5, 2.75 do
		P.part(stage, "StageFootlight", Vector3.new(0.8, 0.22, 0.45), CFrame.new(centre + Vector3.new(x, 2.38, deckD * 0.5 - 0.3)), WARM_LIGHT, Enum.Material.Neon, nil, false)
	end

	local stageSign = P.part(stage, "StageSign", Vector3.new(9.2, 1.5, 0.35), CFrame.new(centre + Vector3.new(0, 9.2, deckD * 0.5 + 0.35)), TIMBER_DARK, Enum.Material.Wood, nil, false)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "StageLettering"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 34
	gui.Parent = stageSign
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = "PARK STAGE"
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextColor3 = Color3.fromRGB(255, 241, 198)
	lbl.Parent = gui

	-- Paved apron in front of the stage with two curved-arrangement viewing benches.
	P.part(stage, "AudienceApron", Vector3.new(16, 0.16, 6.2), CFrame.new(centre + Vector3.new(0, 0.72, deckD * 0.5 + 4.8)), STONE_PATIO, Enum.Material.Concrete, nil, true)
	for _, bx in { -4.4, 4.4 } do
		local bcf = CFrame.new(centre + Vector3.new(bx, 0, deckD * 0.5 + 6.4))
		P.part(stage, "AudienceBenchSeat", Vector3.new(5.6, 0.3, 1.35), bcf * CFrame.new(0, 1.65, 0), TIMBER_WARM, Enum.Material.WoodPlanks, nil, true)
		for _, lx in { -2.1, 2.1 } do
			P.part(stage, "AudienceBenchLeg", Vector3.new(0.35, 0.9, 1.1), bcf * CFrame.new(lx, 1.15, 0), TIMBER_DARK, Enum.Material.Metal, nil, true)
		end
	end

	return stage
end

return PavilionAndStage
