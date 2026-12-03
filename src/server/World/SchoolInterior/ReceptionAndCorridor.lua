--!strict
-- Hollow exterior shell (preserving exact d1c21e9 brick silhouette & footprint),
-- Burges High School reception lobby, and St. Bede Academy locker corridor.

local P = require(script.Parent.Parent.Primitives)
local S = require(script.Parent.Shared)

local ReceptionAndCorridor = {}

local Y0 = S.FLOOR_Y

-- Build hollow brick perimeter walls matching the EXACT outer bounds of the baseline
-- SchoolBody (X:48.5..93.5, Z:-69..-51, Y:0..14) and wings (X:38..52 & 90..104, Z:-69..-47, Y:0..11).
function ReceptionAndCorridor.buildHollowShell(school: Model)
	local shell = P.model(school, "InteriorShell")
	local wallT = 0.8

	-- Continuous solid floor slab across entire school footprint (top = Y0 = 0.9)
	S.box(shell, "MainFloorSlab", Vector3.new(45.0, Y0, 18.0), CFrame.new(71, Y0 * 0.5, -60), S.TERRAZZO_BASE, Enum.Material.Marble, nil, true)
	S.box(shell, "LeftWingFloorSlab", Vector3.new(14.0, Y0, 22.0), CFrame.new(45, Y0 * 0.5, -58), S.TERRAZZO_BASE, Enum.Material.Marble, nil, true)
	S.box(shell, "RightWingFloorSlab", Vector3.new(14.0, Y0, 22.0), CFrame.new(97, Y0 * 0.5, -58), S.TERRAZZO_BASE, Enum.Material.Marble, nil, true)

	-- Exterior brick walls of Central Body (X:48.5..93.5, Z:-69..-51, Y:0..14)
	-- Rear north wall (Z = -68.6)
	S.box(shell, "BodyBackWall", Vector3.new(45.0, 14.0, wallT), CFrame.new(71, 7.0, -68.6), S.BRICK, Enum.Material.Brick, nil, true)
	-- Front south wall flanking the 10-stud clear entrance opening (X: 66..76)
	S.box(shell, "BodyFrontLeft", Vector3.new(17.5, 14.0, wallT), CFrame.new(57.25, 7.0, -51.4), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "BodyFrontRight", Vector3.new(17.5, 14.0, wallT), CFrame.new(84.75, 7.0, -51.4), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "BodyFrontHeader", Vector3.new(10.2, 5.2, wallT), CFrame.new(71.0, 11.4, -51.4), S.BRICK, Enum.Material.Brick, nil, true)
	-- Upper side walls of central body above the 11-stud wing roofs (Y: 10.6..14.0)
	S.box(shell, "BodyUpperLeft", Vector3.new(wallT, 3.6, 18.0), CFrame.new(48.9, 12.2, -60.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "BodyUpperRight", Vector3.new(wallT, 3.6, 18.0), CFrame.new(93.1, 12.2, -60.0), S.BRICK, Enum.Material.Brick, nil, true)

	-- Exterior brick walls of Left Wing (X:38..52, Z:-69..-47, Y:0..11)
	S.box(shell, "LeftWingRoofSlab", Vector3.new(14.0, 0.7, 22.0), CFrame.new(45, 10.65, -58), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "LeftWingBack", Vector3.new(14.0, 11.0, wallT), CFrame.new(45, 5.5, -68.6), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "LeftWingFront", Vector3.new(14.0, 11.0, wallT), CFrame.new(45, 5.5, -47.4), S.BRICK, Enum.Material.Brick, nil, true)
	-- West outer wall with two real daylight window openings (Z = -54.0 and -62.0)
	S.box(shell, "LeftOuterLow", Vector3.new(wallT, 3.6, 22.0), CFrame.new(38.4, 1.8, -58.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "LeftOuterHigh", Vector3.new(wallT, 3.6, 22.0), CFrame.new(38.4, 9.2, -58.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "LeftOuterPierS", Vector3.new(wallT, 3.8, 4.8), CFrame.new(38.4, 5.5, -49.4), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "LeftOuterPierM", Vector3.new(wallT, 3.8, 3.6), CFrame.new(38.4, 5.5, -58.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "LeftOuterPierN", Vector3.new(wallT, 3.8, 4.8), CFrame.new(38.4, 5.5, -66.6), S.BRICK, Enum.Material.Brick, nil, true)
	-- Inner east wall of Left Wing protruding south of main body (Z: -51.4..-47.0)
	S.box(shell, "LeftWingInnerFront", Vector3.new(wallT, 11.0, 4.6), CFrame.new(51.6, 5.5, -49.3), S.BRICK, Enum.Material.Brick, nil, true)

	-- Exterior brick walls of Right Wing (X:90..104, Z:-69..-47, Y:0..11)
	S.box(shell, "RightWingRoofSlab", Vector3.new(14.0, 0.7, 22.0), CFrame.new(97, 10.65, -58), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "RightWingBack", Vector3.new(14.0, 11.0, wallT), CFrame.new(97, 5.5, -68.6), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "RightWingFront", Vector3.new(14.0, 11.0, wallT), CFrame.new(97, 5.5, -47.4), S.BRICK, Enum.Material.Brick, nil, true)
	-- East outer wall with two real daylight window openings (Z = -54.0 and -62.0)
	S.box(shell, "RightOuterLow", Vector3.new(wallT, 3.6, 22.0), CFrame.new(103.6, 1.8, -58.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "RightOuterHigh", Vector3.new(wallT, 3.6, 22.0), CFrame.new(103.6, 9.2, -58.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "RightOuterPierS", Vector3.new(wallT, 3.8, 4.8), CFrame.new(103.6, 5.5, -49.4), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "RightOuterPierM", Vector3.new(wallT, 3.8, 3.6), CFrame.new(103.6, 5.5, -58.0), S.BRICK, Enum.Material.Brick, nil, true)
	S.box(shell, "RightOuterPierN", Vector3.new(wallT, 3.8, 4.8), CFrame.new(103.6, 5.5, -66.6), S.BRICK, Enum.Material.Brick, nil, true)
	-- Inner west wall of Right Wing protruding south of main body (Z: -51.4..-47.0)
	S.box(shell, "RightWingInnerFront", Vector3.new(wallT, 11.0, 4.6), CFrame.new(90.4, 5.5, -49.3), S.BRICK, Enum.Material.Brick, nil, true)

	-- Glazing + warm wood sills on the 4 real wing daylight windows
	for _, wx in { 38.4, 103.6 } do
		for _, wz in { -54.0, -62.0 } do
			local glass = S.trim(shell, "SideWindowGlass", Vector3.new(0.14, 3.6, 4.2), CFrame.new(wx, 5.5, wz), S.GLASS, Enum.Material.Glass, 0.55)
			glass.CanQuery = false
			S.trim(shell, "SideWindowMullion", Vector3.new(0.2, 3.6, 0.14), CFrame.new(wx, 5.5, wz), S.WHITE)
			S.trim(shell, "SideWindowSill", Vector3.new(1.05, 0.22, 4.4), CFrame.new(wx, 3.65, wz), S.WOOD_LIGHT, Enum.Material.Wood)
		end
	end

	-- Interior acoustic ceiling planes + interior bright plaster wall liners (St. Bede clean interior finish)
	S.box(shell, "MainCeiling", Vector3.new(37.6, 0.35, 16.6), CFrame.new(71.0, 13.4, -60.0), S.CEILING, Enum.Material.SmoothPlastic, nil, false)
	S.box(shell, "LeftWingCeiling", Vector3.new(13.2, 0.35, 20.6), CFrame.new(45.2, 10.15, -58.0), S.CEILING, Enum.Material.SmoothPlastic, nil, false)
	S.box(shell, "RightWingCeiling", Vector3.new(13.2, 0.35, 20.6), CFrame.new(96.8, 10.15, -58.0), S.CEILING, Enum.Material.SmoothPlastic, nil, false)

	-- Interior plaster liners along back/front corridor walls (prevents raw exterior brick inside the modern corridor)
	S.trim(shell, "BackCorridorPlaster", Vector3.new(37.4, 12.2, 0.16), CFrame.new(71.0, Y0 + 6.1, -68.12), S.WALL_PLASTER)
	S.trim(shell, "FrontLeftPlaster", Vector3.new(13.6, 12.2, 0.16), CFrame.new(59.0, Y0 + 6.1, -51.88), S.WALL_PLASTER)
	S.trim(shell, "FrontRightPlaster", Vector3.new(13.6, 12.2, 0.16), CFrame.new(83.0, Y0 + 6.1, -51.88), S.WALL_PLASTER)

	-- Partition walls separating Central Reception/Corridor from Left Maths Classroom (X = 52.0) and Right Library (X = 90.0)
	-- Wide 7.4-stud open doorways centered at Z = -64.2 (corridor axis) for unobstructed R15 navigation!
	for _, px in { 52.0, 90.0 } do
		S.box(shell, "PartSouth", Vector3.new(0.7, 12.6, 9.2), CFrame.new(px, Y0 + 6.3, -56.0), S.WALL_PLASTER, Enum.Material.SmoothPlastic, nil, true)
		S.box(shell, "PartNorth", Vector3.new(0.7, 12.6, 0.9), CFrame.new(px, Y0 + 6.3, -68.15), S.WALL_PLASTER, Enum.Material.SmoothPlastic, nil, true)
		S.box(shell, "PartDoorHeader", Vector3.new(0.75, 4.6, 7.6), CFrame.new(px, Y0 + 10.4, -64.2), S.WALL_PLASTER, Enum.Material.SmoothPlastic, nil, false)
	end

	-- St. Bede warm wood door frames + room plaques on corridor side
	S.addWoodDoorFrame(shell, 52.0, -64.2, 7.2, 8.0, "ROOM 101 · MATHS", Enum.NormalId.Right)
	S.addWoodDoorFrame(shell, 90.0, -64.2, 7.2, 8.0, "SCHOOL LIBRARY", Enum.NormalId.Left)
end

-- Build Burges High School-inspired Reception Lobby (X: 52.5..89.5, Z: -60.5..-51.8).
function ReceptionAndCorridor.buildReception(parent: Model)
	local rec = P.model(parent, "Reception")

	-- Terrazzo floor accent inlay framing the reception zone + entrance welcome mat
	S.trim(rec, "ReceptionInlayOuter", Vector3.new(16.0, 0.04, 7.6), CFrame.new(71.0, Y0 + 0.02, -56.2), S.TERRAZZO_BAND, Enum.Material.Marble)
	S.trim(rec, "ReceptionInlayBorder", Vector3.new(16.4, 0.02, 8.0), CFrame.new(71.0, Y0 + 0.01, -56.2), S.TERRAZZO_INLAY, Enum.Material.Marble)
	S.trim(rec, "WelcomeMat", Vector3.new(7.4, 0.06, 2.8), CFrame.new(71.0, Y0 + 0.03, -53.2), S.LOCKER_DARK, Enum.Material.Fabric)

	-- Staffed-looking Burges front reception desk (positioned cleanly at X=71, Z=-57.8, leaving wide 6+ stud paths on both sides)
	local desk = P.model(rec, "ReceptionDesk")
	S.box(desk, "DeskBase", Vector3.new(9.6, 3.1, 2.4), CFrame.new(71.0, Y0 + 1.55, -57.8), S.WOOD_DARK, Enum.Material.Wood, nil, true)
	S.trim(desk, "DeskToeKick", Vector3.new(9.4, 0.35, 2.52), CFrame.new(71.0, Y0 + 0.18, -57.8), S.COVE_BASE)
	-- Warm vertical wood slat accent panels along the front (+Z) face of the desk (Burges signature look)
	for i = -4, 4 do
		S.trim(desk, "WoodSlat", Vector3.new(0.75, 2.5, 0.16), CFrame.new(71.0 + i * 1.0, Y0 + 1.65, -56.55), S.WOOD_FRAME, Enum.Material.WoodPlanks)
	end
	-- Transaction counter ledge + recessed work surface
	S.trim(desk, "CounterTop", Vector3.new(10.0, 0.24, 2.8), CFrame.new(71.0, Y0 + 3.18, -57.8), S.WHITE, Enum.Material.Marble)
	S.trim(desk, "TransactionLedge", Vector3.new(6.8, 0.22, 0.95), CFrame.new(71.0, Y0 + 3.85, -56.85), S.WOOD_LIGHT, Enum.Material.Wood)
	S.trim(desk, "LedgeSupportL", Vector3.new(0.24, 0.58, 0.6), CFrame.new(67.9, Y0 + 3.5, -56.85), S.CHROME, Enum.Material.Metal)
	S.trim(desk, "LedgeSupportR", Vector3.new(0.24, 0.58, 0.6), CFrame.new(74.1, Y0 + 3.5, -56.85), S.CHROME, Enum.Material.Metal)

	-- Desktop workstation on reception desk (monitor, keyboard, mouse, phone, inbox, desk chair)
	S.trim(desk, "MonitorStand", Vector3.new(0.85, 0.55, 0.45), CFrame.new(68.2, Y0 + 3.52, -57.9), S.INK)
	S.trim(desk, "MonitorFrame", Vector3.new(2.2, 1.35, 0.16), CFrame.new(68.2, Y0 + 4.35, -57.9), S.INK)
	S.trim(desk, "MonitorScreen", Vector3.new(2.0, 1.15, 0.18), CFrame.new(68.2, Y0 + 4.35, -57.98), S.SCREEN_BLUE, Enum.Material.Neon)
	S.trim(desk, "Keyboard", Vector3.new(1.5, 0.08, 0.55), CFrame.new(68.2, Y0 + 3.34, -58.55), S.INK)
	S.trim(desk, "DeskPhone", Vector3.new(0.65, 0.28, 0.72), CFrame.new(72.6, Y0 + 3.42, -58.2), S.INK)
	S.trim(desk, "SignInBinder", Vector3.new(1.1, 0.14, 0.85), CFrame.new(73.2, Y0 + 4.02, -56.85), S.LOCKER_STEEL)
	S.trim(desk, "InboxTray", Vector3.new(1.1, 0.26, 0.9), CFrame.new(74.4, Y0 + 3.4, -57.9), S.CHROME)
	-- Staff chair tucked behind reception desk
	S.trim(desk, "StaffChairBase", Vector3.new(1.4, 0.16, 1.4), CFrame.new(70.5, Y0 + 0.18, -59.6), S.INK)
	P.cylinder(desk, "StaffChairStem", Vector3.new(0.22, 1.3, 0.22), CFrame.new(70.5, Y0 + 0.85, -59.6), S.CHROME, Enum.Material.Metal, nil, false)
	S.trim(desk, "StaffChairSeat", Vector3.new(1.65, 0.24, 1.55), CFrame.new(70.5, Y0 + 1.55, -59.6), S.LOCKER_STEEL, Enum.Material.Fabric)
	S.trim(desk, "StaffChairBack", Vector3.new(1.6, 1.75, 0.24), CFrame.new(70.5, Y0 + 2.55, -60.28), S.LOCKER_STEEL, Enum.Material.Fabric)

	-- Hanging wood-slatted school identity bulkhead above reception (visible immediately from the entrance!)
	local signPanel = S.trim(rec, "SchoolIdentityPanel", Vector3.new(13.6, 2.4, 0.42), CFrame.new(71.0, Y0 + 8.5, -58.2), S.LOCKER_STEEL, Enum.Material.SmoothPlastic)
	S.trim(rec, "SchoolIdentityTrim", Vector3.new(14.0, 2.7, 0.32), CFrame.new(71.0, Y0 + 8.5, -58.26), S.WOOD_FRAME, Enum.Material.WoodPlanks)
	S.trim(rec, "IdentityRodL", Vector3.new(0.14, 2.7, 0.14), CFrame.new(65.4, Y0 + 11.0, -58.2), S.CHROME, Enum.Material.Metal)
	S.trim(rec, "IdentityRodR", Vector3.new(0.14, 2.7, 0.14), CFrame.new(76.6, Y0 + 11.0, -58.2), S.CHROME, Enum.Material.Metal)
	S.surfaceText(signPanel, Enum.NormalId.Back, "PENCILBROOK SCHOOL · RECEPTION", S.WHITE, 46, S.INK)

	-- Visitor seating benches flanking the reception walls (clear of main traffic)
	for _, bx in { 57.6, 84.4 } do
		S.box(rec, "VisitorBenchSeat", Vector3.new(5.6, 0.3, 1.7), CFrame.new(bx, Y0 + 1.45, -53.1), S.WOOD_FRAME, Enum.Material.Wood, nil, true)
		for _, dx in { -2.3, 2.3 } do
			S.trim(rec, "VisitorBenchLeg", Vector3.new(0.24, 1.38, 1.4), CFrame.new(bx + dx, Y0 + 0.7, -53.1), S.COVE_BASE, Enum.Material.Metal)
		end
	end

	-- Potted lobby plants framing the entrance interior
	for _, px in { 64.2, 77.8 } do
		P.cylinder(rec, "PlanterPot", Vector3.new(1.5, 1.7, 1.5), CFrame.new(px, Y0 + 0.85, -53.0), S.TERRAZZO_BAND, Enum.Material.Concrete, nil, true)
		P.ball(rec, "PlantFoliage", 2.1, CFrame.new(px, Y0 + 2.5, -53.0), Color3.fromRGB(76, 148, 80), Enum.Material.Grass, nil, false)
	end

	-- Clean linear ceiling lights over reception
	S.addLinearLight(rec, Vector3.new(63.0, 13.15, -55.8), Vector3.new(6.8, 0.14, 1.3), 24, 0.9)
	S.addLinearLight(rec, Vector3.new(79.0, 13.15, -55.8), Vector3.new(6.8, 0.14, 1.3), 24, 0.9)
end

-- Build St. Bede Academy-inspired Locker Corridor (X: 52.5..89.5, Z: -68.0..-60.8).
function ReceptionAndCorridor.buildLockerCorridor(parent: Model)
	local corr = P.model(parent, "LockerCorridor")

	-- Terrazzo floor runner band running cleanly from Maths Classroom doorway to Library doorway
	S.trim(corr, "CorridorTerrazzoBand", Vector3.new(36.6, 0.04, 3.6), CFrame.new(71.0, Y0 + 0.02, -64.2), S.TERRAZZO_BAND, Enum.Material.Marble)
	S.trim(corr, "CorridorInlayN", Vector3.new(36.6, 0.04, 0.22), CFrame.new(71.0, Y0 + 0.025, -62.35), S.TERRAZZO_INLAY, Enum.Material.Marble)
	S.trim(corr, "CorridorInlayS", Vector3.new(36.6, 0.04, 0.22), CFrame.new(71.0, Y0 + 0.025, -66.05), S.TERRAZZO_INLAY, Enum.Material.Marble)

	-- Institutional recessed locker banks along the North Corridor Wall (Z = -67.3)
	-- Left bank (X: 54.5..66.5, 8 lockers) and Right bank (X: 75.5..87.5, 8 lockers), flanking a central bulletin & trophy display!
	local function addLockerBank(bankName: string, startX: number, count: number, startNum: number)
		local bank = P.model(corr, bankName)
		local lockerW = 1.48
		local totalW = count * lockerW
		local midX = startX + totalW * 0.5
		-- Dark recessed cove base + clean wood-trimmed soffit top bulkhead
		S.box(bank, "LockerBase", Vector3.new(totalW + 0.2, 0.45, 1.45), CFrame.new(midX, Y0 + 0.225, -67.35), S.COVE_BASE, Enum.Material.SmoothPlastic, nil, true)
		S.box(bank, "LockerBody", Vector3.new(totalW, 6.4, 1.4), CFrame.new(midX, Y0 + 3.65, -67.35), S.LOCKER_STEEL, Enum.Material.Metal, nil, true)
		S.trim(bank, "LockerTopTrim", Vector3.new(totalW + 0.3, 0.32, 1.55), CFrame.new(midX, Y0 + 7.0, -67.35), S.WOOD_FRAME, Enum.Material.Wood)

		for i = 0, count - 1 do
			local lx = startX + (i + 0.5) * lockerW
			-- Door seam divider, louvered vent, recessed handle, and crisp locker number plate
			S.trim(bank, "Seam", Vector3.new(0.05, 6.3, 0.06), CFrame.new(lx - lockerW * 0.5, Y0 + 3.65, -66.63), S.LOCKER_DARK)
			S.trim(bank, "VentTop", Vector3.new(0.88, 0.38, 0.06), CFrame.new(lx, Y0 + 5.95, -66.63), S.LOCKER_DARK)
			S.trim(bank, "VentLow", Vector3.new(0.88, 0.32, 0.06), CFrame.new(lx, Y0 + 1.35, -66.63), S.LOCKER_DARK)
			S.trim(bank, "Handle", Vector3.new(0.14, 0.52, 0.12), CFrame.new(lx + 0.46, Y0 + 3.8, -66.6), S.CHROME, Enum.Material.Metal)
			local plate = S.trim(bank, "NumPlate", Vector3.new(0.46, 0.24, 0.05), CFrame.new(lx, Y0 + 6.42, -66.63), S.WHITE)
			if i % 2 == 0 then
				S.surfaceText(plate, Enum.NormalId.Back, tostring(startNum + i), S.INK, 64)
			end
		end
	end

	addLockerBank("LockerBankWest", 54.4, 8, 101)
	addLockerBank("LockerBankEast", 75.7, 8, 109)

	-- Central Corridor Bulletin & Maths Exam Notice Board between the two locker banks (X = 71, Z = -67.85)
	S.trim(corr, "NoticeFrame", Vector3.new(7.4, 4.4, 0.24), CFrame.new(71.0, Y0 + 4.8, -67.92), S.WOOD_FRAME, Enum.Material.Wood)
	local cork = S.trim(corr, "NoticeBoard", Vector3.new(6.8, 3.8, 0.2), CFrame.new(71.0, Y0 + 4.8, -67.82), Color3.fromRGB(186, 148, 102), Enum.Material.Fabric)
	S.surfaceText(cork, Enum.NormalId.Back, "PENCILBROOK NOTICE BOARD\nMATHS EXAM · ROOM 101\nLIBRARY OPEN ALL DAY", S.WHITE, 34, S.INK)

	-- Clean St. Bede architectural linear ceiling troffers along the corridor axis
	for _, lx in { 59.0, 71.0, 83.0 } do
		S.addLinearLight(corr, Vector3.new(lx, 13.15, -64.2), Vector3.new(7.4, 0.14, 1.35), 24, 0.92)
	end
end

return ReceptionAndCorridor
