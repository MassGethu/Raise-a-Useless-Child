--!strict
-- Dougherty Valley High School-inspired Maths Classroom (Left Wing)
-- and Roosevelt High School-inspired Compact Library (Right Wing).

local P = require(script.Parent.Parent.Primitives)
local S = require(script.Parent.Shared)

local ClassroomAndLibrary = {}

local Y0 = S.FLOOR_Y

-- Individual student desk + chair unit matched to verified R15 scale (~3.0 x 3.2 studs)
-- Facing local -Z (toward the north whiteboard).
local function addClassroomDesk(parent: Instance, pos: Vector3)
	local m = P.model(parent, "StudentDesk")
	local cf = CFrame.new(pos)
	-- Desk top & steel frame
	S.box(m, "DeskTop", Vector3.new(2.7, 0.18, 1.75), cf * CFrame.new(0, 2.35, 0), S.WOOD_LIGHT, Enum.Material.Wood, nil, true)
	S.trim(m, "DeskBasket", Vector3.new(2.2, 0.36, 1.3), cf * CFrame.new(0, 2.02, 0), S.CHROME, Enum.Material.Metal)
	for _, dx in { -1.1, 1.1 } do
		for _, dz in { -0.68, 0.68 } do
			S.trim(m, "DeskLeg", Vector3.new(0.14, 2.28, 0.14), cf * CFrame.new(dx, 1.14, dz), S.COVE_BASE, Enum.Material.Metal)
		end
	end
	S.trim(m, "ExamSheet", Vector3.new(0.88, 0.04, 0.68), cf * CFrame.new(-0.15, 2.47, 0.05), S.WHITE)

	-- Individual moulded student chair tucked cleanly behind desk (+Z)
	S.trim(m, "ChairSeat", Vector3.new(1.45, 0.16, 1.35), cf * CFrame.new(0, 1.35, 1.18), S.LOCKER_STEEL)
	S.trim(m, "ChairBack", Vector3.new(1.45, 1.15, 0.16), cf * CFrame.new(0, 2.02, 1.78), S.LOCKER_STEEL)
	for _, dx in { -0.58, 0.58 } do
		S.trim(m, "ChairLegF", Vector3.new(0.12, 1.32, 0.12), cf * CFrame.new(dx, 0.66, 0.64), S.CHROME, Enum.Material.Metal)
		S.trim(m, "ChairLegB", Vector3.new(0.12, 2.45, 0.12), cf * CFrame.new(dx, 1.24, 1.74), S.CHROME, Enum.Material.Metal)
	end
end

-- Build Dougherty Valley High School-inspired Maths Classroom in Left Wing (X: 38.8..51.6, Z: -68.1..-47.8).
function ClassroomAndLibrary.buildMathsClassroom(parent: Model)
	local room = P.model(parent, "MathsClassroom")

	-- Clean bright plaster liners on north & south walls
	S.trim(room, "NorthPlaster", Vector3.new(12.8, 9.2, 0.14), CFrame.new(45.2, Y0 + 4.6, -68.12), S.WALL_PLASTER)
	S.trim(room, "SouthPlaster", Vector3.new(12.8, 9.2, 0.14), CFrame.new(45.2, Y0 + 4.6, -47.88), S.WALL_PLASTER)

	-- Broad framed Whiteboard on the North Wall (facing south +Z toward rows of student desks)
	local wbY = Y0 + 5.1
	S.trim(room, "WhiteboardFrame", Vector3.new(11.6, 4.4, 0.24), CFrame.new(45.2, wbY, -67.98), S.CHROME, Enum.Material.Metal)
	local board = S.trim(room, "Whiteboard", Vector3.new(11.1, 3.9, 0.2), CFrame.new(45.2, wbY, -67.88), S.WHITE)
	S.surfaceText(
		board,
		Enum.NormalId.Back,
		"MATHS EXAM  ·  ROOM 101\n2x + 6 = 14   |   A² + B² = C²\nEXAM FEEDBACK & TOP SCORES",
		S.INK,
		34
	)
	-- Marker tray & colored markers
	S.trim(room, "MarkerTray", Vector3.new(11.2, 0.16, 0.42), CFrame.new(45.2, wbY - 2.08, -67.68), S.CHROME, Enum.Material.Metal)
	for i, col in { Color3.fromRGB(214, 52, 52), S.ACCENT_BLUE, S.INK } do
		S.trim(room, "Marker", Vector3.new(0.45, 0.1, 0.12), CFrame.new(42.5 + i * 0.7, wbY - 1.96, -67.62), col)
	end

	-- Teacher's Desk & Exam Feedback Station (front-left near whiteboard, clear of corridor doorway at X=52, Z=-64.2)
	S.box(room, "TeacherDesk", Vector3.new(4.4, 2.6, 2.2), CFrame.new(42.2, Y0 + 1.3, -64.4), S.WOOD_DARK, Enum.Material.Wood, nil, true)
	S.trim(room, "TeacherDeskTop", Vector3.new(4.7, 0.2, 2.5), CFrame.new(42.2, Y0 + 2.68, -64.4), S.WOOD_FRAME, Enum.Material.Wood)
	S.trim(room, "TeacherMonitor", Vector3.new(1.6, 1.05, 0.14), CFrame.new(41.2, Y0 + 3.42, -64.6), S.INK)
	S.trim(room, "TeacherScreen", Vector3.new(1.42, 0.88, 0.16), CFrame.new(41.2, Y0 + 3.42, -64.56), S.SCREEN_BLUE, Enum.Material.Neon)
	S.trim(room, "TextbookStack", Vector3.new(0.95, 0.45, 1.2), CFrame.new(43.5, Y0 + 3.0, -64.3), S.ACCENT_BLUE)

	-- 2 Columns x 3 Rows = 6 individual student desks with a clear 4.4-stud central aisle along X = 45.2!
	for _, dx in { 41.6, 48.8 } do
		for _, dz in { -59.5, -55.0, -50.6 } do
			addClassroomDesk(room, Vector3.new(dx, Y0, dz))
		end
	end

	-- Classroom clock & maths reference poster on the south wall
	local poster = S.trim(room, "MathsPoster", Vector3.new(5.6, 3.0, 0.14), CFrame.new(45.2, Y0 + 5.6, -48.0), S.ACCENT_BLUE)
	S.surfaceText(poster, Enum.NormalId.Front, "FORMULAS\nArea = b × h\nπ ≈ 3.14159", S.WHITE, 36)

	-- Clean linear ceiling lights aligned with the central aisle
	S.addLinearLight(room, Vector3.new(45.2, 9.9, -53.0), Vector3.new(1.3, 0.14, 6.2), 20, 0.85)
	S.addLinearLight(room, Vector3.new(45.2, 9.9, -63.0), Vector3.new(1.3, 0.14, 6.2), 20, 0.85)
end

-- Open-front perimeter wooden bookshelf packed with colorful library books.
local function addPerimeterBookshelf(parent: Instance, cf: CFrame, width: number, height: number)
	local m = P.model(parent, "Bookshelf")
	S.box(m, "BackPanel", Vector3.new(width, height, 0.22), cf * CFrame.new(0, height * 0.5, -0.48), S.WOOD_DARK, Enum.Material.Wood, nil, true)
	S.box(m, "SideL", Vector3.new(0.24, height, 1.15), cf * CFrame.new(-width * 0.5 + 0.12, height * 0.5, 0), S.WOOD_DARK, Enum.Material.Wood, nil, true)
	S.box(m, "SideR", Vector3.new(0.24, height, 1.15), cf * CFrame.new(width * 0.5 - 0.12, height * 0.5, 0), S.WOOD_DARK, Enum.Material.Wood, nil, true)
	S.trim(m, "TopCap", Vector3.new(width + 0.16, 0.24, 1.28), cf * CFrame.new(0, height + 0.08, 0.04), S.WOOD_DARK, Enum.Material.Wood)
	S.trim(m, "Base", Vector3.new(width, 0.45, 1.15), cf * CFrame.new(0, 0.225, 0), S.WOOD_DARK, Enum.Material.Wood)

	local palette = {
		Color3.fromRGB(212, 74, 68),
		Color3.fromRGB(64, 128, 194),
		S.ROOSEVELT_YELLOW,
		Color3.fromRGB(84, 166, 98),
		Color3.fromRGB(152, 94, 184),
	}
	for s = 1, 3 do
		local sy = 1.05 + (s - 1) * ((height - 1.55) / 3)
		S.trim(m, "Shelf", Vector3.new(width - 0.44, 0.16, 1.05), cf * CFrame.new(0, sy, 0.04), S.WOOD_LIGHT, Enum.Material.Wood)
		local cols = math.max(4, math.floor((width - 0.8) / 1.05))
		for b = 1, cols do
			local bx = -width * 0.5 + 0.48 + (b - 0.5) * ((width - 0.96) / cols)
			local bh = 0.88 + ((s + b) % 3) * 0.16
			local col = palette[((s * 3 + b) % #palette) + 1]
			S.trim(m, "Book", Vector3.new(0.76, bh, 0.78), cf * CFrame.new(bx, sy + 0.09 + bh * 0.5, 0.1), col)
		end
	end
end

-- Bright yellow Roosevelt High School library chair (grounded with 4 legs).
local function addYellowChair(parent: Instance, pos: Vector3, yawDeg: number)
	local m = P.model(parent, "YellowLibraryChair")
	local cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)
	S.trim(m, "Seat", Vector3.new(1.5, 0.18, 1.45), cf * CFrame.new(0, 1.35, 0), S.ROOSEVELT_YELLOW)
	S.trim(m, "Back", Vector3.new(1.5, 1.25, 0.18), cf * CFrame.new(0, 2.05, 0.64), S.ROOSEVELT_YELLOW)
	for _, dx in { -0.6, 0.6 } do
		for _, dz in { -0.54, 0.54 } do
			S.trim(m, "Leg", Vector3.new(0.12, 1.32, 0.12), cf * CFrame.new(dx, 0.66, dz), S.CHROME, Enum.Material.Metal)
		end
	end
end

-- Build Roosevelt High School-inspired Compact Library in Right Wing (X: 90.4..103.2, Z: -68.1..-47.8).
function ClassroomAndLibrary.buildLibrary(parent: Model)
	local lib = P.model(parent, "CompactLibrary")

	-- Clean bright plaster liners on north & south walls + acoustic reading carpet inset
	S.trim(lib, "NorthPlaster", Vector3.new(12.8, 9.2, 0.14), CFrame.new(96.8, Y0 + 4.6, -68.12), S.WALL_PLASTER)
	S.trim(lib, "SouthPlaster", Vector3.new(12.8, 9.2, 0.14), CFrame.new(96.8, Y0 + 4.6, -47.88), S.WALL_PLASTER)
	S.trim(lib, "LibraryCarpet", Vector3.new(9.2, 0.05, 15.6), CFrame.new(96.5, Y0 + 0.025, -57.2), S.ROOSEVELT_CARPET, Enum.Material.Fabric)

	-- Perimeter wooden bookshelves lining North, South, and East walls (preserving open center routes!)
	addPerimeterBookshelf(lib, CFrame.new(96.8, Y0, -67.3), 10.6, 6.8)
	addPerimeterBookshelf(lib, CFrame.new(96.8, Y0, -48.6) * CFrame.Angles(0, math.pi, 0), 10.6, 6.8)
	addPerimeterBookshelf(lib, CFrame.new(102.45, Y0, -58.0) * CFrame.Angles(0, -math.pi * 0.5, 0), 6.2, 2.5)

	-- Two low wooden study tables with bright yellow Roosevelt chairs & open perimeter routes
	for _, tz in { -53.8, -60.8 } do
		S.box(lib, "StudyTable", Vector3.new(5.2, 0.22, 2.8), CFrame.new(96.2, Y0 + 2.35, tz), S.WOOD_LIGHT, Enum.Material.Wood, nil, true)
		for _, lx in { -2.2, 2.2 } do
			for _, lz in { -1.1, 1.1 } do
				S.trim(lib, "TableLeg", Vector3.new(0.18, 2.3, 0.18), CFrame.new(96.2 + lx, Y0 + 1.15, tz + lz), S.WOOD_DARK, Enum.Material.Wood)
			end
		end
		-- Open study book on table
		S.trim(lib, "OpenBook", Vector3.new(1.05, 0.08, 0.78), CFrame.new(95.6, Y0 + 2.5, tz), S.WHITE)
		-- 2 bright yellow chairs per table (north & south sides)
		addYellowChair(lib, Vector3.new(95.1, Y0, tz + 1.75), 0)
		addYellowChair(lib, Vector3.new(97.3, Y0, tz - 1.75), 180)
	end

	-- Library banner above the north bookshelves
	local sign = S.trim(lib, "LibraryBanner", Vector3.new(6.8, 1.35, 0.14), CFrame.new(96.8, Y0 + 8.1, -68.0), S.ACCENT_BLUE)
	S.surfaceText(sign, Enum.NormalId.Back, "PENCILBROOK LIBRARY", S.WHITE, 42)

	-- Clean linear ceiling lights
	S.addLinearLight(lib, Vector3.new(96.5, 9.9, -53.0), Vector3.new(1.3, 0.14, 6.2), 20, 0.85)
	S.addLinearLight(lib, Vector3.new(96.5, 9.9, -63.0), Vector3.new(1.3, 0.14, 6.2), 20, 0.85)
end

return ClassroomAndLibrary
