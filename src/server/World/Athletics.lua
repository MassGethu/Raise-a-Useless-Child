--!strict
-- East-side athletics lot. Native, static geometry only; no competition rules.
local P = require(script.Parent.Primitives)
local Athletics = {}
local WHITE = Color3.fromRGB(247, 246, 233)
local RED = Color3.fromRGB(176, 65, 58)
local GREEN = Color3.fromRGB(79, 145, 79)
local STONE = Color3.fromRGB(213, 211, 197)
local NAVY = Color3.fromRGB(36, 58, 86)
local STEEL = Color3.fromRGB(170, 183, 192)
local CX, CZ = 134, 4
local SURFACE = 0.64

local function solid(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?): Part
	local p = P.part(parent, name, size, CFrame.new(position), color, material or Enum.Material.SmoothPlastic)
	p.CanTouch = false
	return p
end

local function paint(parent: Instance, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local p = solid(parent, name, size, position, color)
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

local function capsule(parent: Instance, name: string, radius: number, top: number, color: Color3)
	local group = P.model(parent, name)
	solid(group, "Straight", Vector3.new(radius * 2, 0.24, 14), Vector3.new(CX, top - 0.12, CZ), color)
	for _, dz in { -7, 7 } do
		local cap = P.cylinder(group, "Curve", Vector3.new(radius * 2, 0.24, radius * 2), CFrame.new(CX, top - 0.12, CZ + dz), color, Enum.Material.SmoothPlastic)
		cap.CanTouch = false
	end
end

local function walk(parent: Instance, name: string, x: number, z: number, w: number, d: number)
	return solid(parent, name, Vector3.new(w, 0.24, d), Vector3.new(x, 0.52, z), STONE, Enum.Material.Concrete)
end

local function access(site: Model)
	local route = P.model(site, "SchoolApproach")
	-- Retain the existing school/park approach. Cross the two existing roads visibly.
	walk(route, "SchoolLandingLink", 63, -48.5, 8, 7)
	walk(route, "ForecourtEastWalk", 70.5, -47.4, 23, 2.4)
	walk(route, "SchoolCrossing", 78, -38, 8, 18)
	walk(route, "SouthSchoolSidewalk", 80, -25, 42, 6)
	walk(route, "CrossingSidewalkJoin", 78, -28.5, 8, 1.2)
	walk(route, "EastStreetCrossing", 92, -25, 18, 6)
	walk(route, "GateApproach", 104, -25, 12, 6)
	-- Asphalt crossing surfaces preserve the road identity; stripes are non-colliding.
	for _, crossing in { { 78, -38, 8, 18 }, { 92, -25, 18, 6 } } do
		local x, z, w, d = crossing[1], crossing[2], crossing[3], crossing[4]
		solid(route, "CrossingSurface", Vector3.new(w, 0.05, d), Vector3.new(x, 0.665, z), Color3.fromRGB(67, 75, 88), Enum.Material.Asphalt)
		if d > w then
			for dz = -7, 7, 2 do paint(route, "CrosswalkPaint", Vector3.new(7, 0.02, 0.8), Vector3.new(x, 0.701, z + dz), WHITE) end
		else
			for dx = -7, 7, 2 do paint(route, "CrosswalkPaint", Vector3.new(0.8, 0.02, 5), Vector3.new(x + dx, 0.701, z), WHITE) end
		end
	end
	-- Four open pedestrian edges. No kerbs obstruct entry onto the track.
	walk(site, "PerimeterWalk", 136.5, 4, 65, 66)
	for _, z in { -29, 37 } do
		solid(site, "BoundaryRail", Vector3.new(65, 0.2, 0.2), Vector3.new(136.5, 3.4, z), NAVY, Enum.Material.Metal)
		for x = 104, 169, 13 do solid(site, "BoundaryPost", Vector3.new(0.25, 3, 0.25), Vector3.new(x, 2.14, z), NAVY, Enum.Material.Metal) end
	end
	-- West rail splits around a ten-stud entrance facing the school approach.
	solid(site, "WestRail", Vector3.new(0.2, 0.2, 57), Vector3.new(104, 3.4, 8.5), NAVY, Enum.Material.Metal)
	for _, z in { -29, -20, -7, 7, 20, 37 } do
		if z ~= -29 then solid(site, "WestPost", Vector3.new(0.25, 3, 0.25), Vector3.new(104, 2.14, z), NAVY, Enum.Material.Metal) end
	end
	for _, z in { -29, -20 } do solid(site, "GatePier", Vector3.new(0.7, 8, 0.7), Vector3.new(104, 4.64, z), NAVY, Enum.Material.Metal) end
	local gate = solid(site, "EntranceHeader", Vector3.new(0.6, 2.2, 10), Vector3.new(104, 8.7, -24.5), NAVY)
	gate:SetAttribute("AthleticsEntrance", true)
end


-- SurfaceGui paint uses smooth native UI outlines instead of segmented part rings.
local function surface(part: BasePart, face: Enum.NormalId, width: number, height: number): SurfaceGui
	-- Top-face U runs along local Z. Rotate its carrier, not the finished site.
	-- Swapping X/Z before rotating preserves the exact world footprint.
	if face == Enum.NormalId.Top and not part:GetAttribute("PlanUVFixed") then
		part.Size = Vector3.new(part.Size.Z, part.Size.Y, part.Size.X)
		part.CFrame *= CFrame.Angles(0, math.pi / 2, 0)
		part:SetAttribute("PlanUVFixed", true)
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "AthleticsPaint"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(width * 40, height * 40)
	gui.LightInfluence = 1
	gui.AlwaysOnTop = false
	gui.Parent = part
	return gui
end

local function frame(gui: Instance, name: string, x: number, y: number, w: number, h: number, radius: number?, fill: Color3?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.BorderSizePixel = 0
	f.BackgroundColor3 = fill or WHITE
	f.BackgroundTransparency = if fill then 0 else 1
	f.Parent = gui
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius * 40)
		corner.Parent = f
	end
	if not fill then
		local stroke = Instance.new("UIStroke")
		stroke.Color = WHITE
		stroke.Thickness = 8
		stroke.Parent = f
	end
	return f
end

local function lettering(part: BasePart, face: Enum.NormalId, text: string, color: Color3, w: number, h: number)
	local gui = surface(part, face, w, h)
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Name = "Lettering"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.94, 0.9)
	label.Position = UDim2.fromScale(0.03, 0.05)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = color
	label.TextScaled = true
	label.TextWrapped = true
	label.Parent = gui
end

local function markings(site: Model)
	-- Cylinder decks remain solid. Their faceted edges must not define the visible lanes.
	-- Fill and outlines share one capsule plan, below the pitch and above both decks.
	local trackPaint = paint(site, "TrackPaintCarrier", Vector3.new(50, 0.02, 64), Vector3.new(CX, 0.75, CZ), WHITE)
	trackPaint.Transparency = 1
	local gui = surface(trackPaint, Enum.NormalId.Top, 50, 64)
	-- An outside-only six-stud stroke leaves the entire infield and pitch uncovered.
	local trackFill = frame(gui, "TrackFill", 0.5, 0.5, 38 / 50, 52 / 64, 19)
	trackFill.UIStroke.Color = RED
	trackFill.UIStroke.Thickness = 6 * 40
	trackFill.UIStroke.BorderStrokePosition = Enum.BorderStrokePosition.Outer
	for radius = 19, 25, 2 do
		local boundary = frame(gui, "LaneBoundary", 0.5, 0.5, radius * 2 / 50, (radius * 2 + 14) / 64, radius)
		boundary.ZIndex = 2
	end
	paint(site, "FinishLine", Vector3.new(6, 0.02, 0.24), Vector3.new(156, 0.83, 6), WHITE)
	for lane = 1, 3 do
		local number = paint(site, "LaneNumber", Vector3.new(1.5, 0.02, 1.5), Vector3.new(152 + lane * 2, 0.83, 8), RED)
		lettering(number, Enum.NormalId.Top, tostring(lane), WHITE, 1.5, 1.5)
	end
	for stripe = 0, 7 do
		paint(site, "MowingStripe", Vector3.new(28, 0.012, 38 / 8), Vector3.new(CX, 0.787, CZ - 19 + (stripe + 0.5) * 38 / 8), if stripe % 2 == 0 then GREEN else Color3.fromRGB(88, 154, 84))
	end
	local fieldPaint = paint(site, "FieldPaintCarrier", Vector3.new(28, 0.02, 38), Vector3.new(CX, 0.81, CZ), WHITE)
	fieldPaint.Transparency = 1
	local field = surface(fieldPaint, Enum.NormalId.Top, 28, 38)
	frame(field, "Touchlines", 0.5, 0.5, 27.7 / 28, 37.7 / 38)
	frame(field, "HalfwayLine", 0.5, 0.5, 1, 0.10 / 38, nil, WHITE)
	frame(field, "CentreCircle", 0.5, 0.5, 8 / 28, 8 / 38, 4)
	frame(field, "CentreSpot", 0.5, 0.5, 0.3 / 28, 0.3 / 38, 0.15, WHITE)
	for _, sign in { -1, 1 } do
		frame(field, "PenaltyArea", 0.5, 0.5 + sign * 14.85 / 38, 18 / 28, 8 / 38)
		frame(field, "GoalArea", 0.5, 0.5 + sign * 17.35 / 38, 10 / 28, 3 / 38)
		frame(field, "PenaltySpot", 0.5, 0.5 + sign * 12 / 38, 0.25 / 28, 0.25 / 38, 0.125, WHITE)
	end
end

local function net(part: BasePart, face: Enum.NormalId, w: number, h: number)
	part.Transparency = 1
	local gui = surface(part, face, w, h)
	for x = 0, math.floor(w) do
		local line = frame(gui, "NetCord", x / w, 0.5, 0.022 / w, 1, nil, WHITE)
		line.BackgroundTransparency = 0.28
	end
	for y = 0, math.floor(h) do
		local line = frame(gui, "NetCord", 0.5, y / h, 1, 0.022 / h, nil, WHITE)
		line.BackgroundTransparency = 0.28
	end
end

local function goals(site: Model)
	for _, direction in { -1, 1 } do
		local goal = P.model(site, if direction == -1 then "NorthGoal" else "SouthGoal")
		local z = CZ + direction * 19
		for _, dx in { -4.5, 4.5 } do
			solid(goal, "GoalPost", Vector3.new(0.22, 5, 0.22), Vector3.new(CX + dx, 3.28, z), WHITE, Enum.Material.Metal)
			paint(goal, "RearSupport", Vector3.new(0.12, 4.8, 0.12), Vector3.new(CX + dx, 3.18, z + direction * 3), STEEL)
			local side = paint(goal, "SideNet", Vector3.new(0.02, 4.8, 3), Vector3.new(CX + dx, 3.18, z + direction * 1.5), WHITE)
			net(side, Enum.NormalId.Left, 3, 4.8)
			net(side, Enum.NormalId.Right, 3, 4.8)
		end
		solid(goal, "Crossbar", Vector3.new(9.22, 0.22, 0.22), Vector3.new(CX, 5.78, z), WHITE, Enum.Material.Metal)
		local back = paint(goal, "BackNet", Vector3.new(9, 4.8, 0.02), Vector3.new(CX, 3.18, z + direction * 3), WHITE)
		net(back, Enum.NormalId.Front, 9, 4.8)
		net(back, Enum.NormalId.Back, 9, 4.8)
		local roof = paint(goal, "RoofNet", Vector3.new(9, 0.02, 3), Vector3.new(CX, 5.64, z + direction * 1.5), WHITE)
		net(roof, Enum.NormalId.Top, 9, 3)
	end
end

local function bleachers(site: Model)
	local bank = P.model(site, "Bleachers")
	bank:SetAttribute("StairAisleWidth", 5)
	-- Four modest rows face west. The five-stud centre aisle has no seat or rail across it.
	for row = 1, 4 do
		local x, top = 162 + (row - 0.5) * 1.5, 0.64 + row * 1.1
		for _, dz in { -8.5, 8.5 } do
			solid(bank, "TierDeck", Vector3.new(1.5, top - 0.64, 12), Vector3.new(x, (top + 0.64) / 2, CZ + dz), STEEL, Enum.Material.Metal)
			solid(bank, "SeatPlank", Vector3.new(0.85, 0.16, 11.5), Vector3.new(x + 0.2, top + 1.05, CZ + dz), STEEL, Enum.Material.Metal)
			for _, zOffset in { -4, 4 } do solid(bank, "SeatLeg", Vector3.new(0.18, 1, 0.18), Vector3.new(x + 0.2, top + 0.5, CZ + dz + zOffset), NAVY, Enum.Material.Metal) end
		end
	end
	for step = 1, 8 do
		local top = 0.64 + step * 0.55
		solid(bank, "AisleStep", Vector3.new(0.75, top - 0.64, 5), Vector3.new(162 + (step - 0.5) * 0.75, (top + 0.64) / 2, CZ), STEEL, Enum.Material.Metal)
		paint(bank, "StepNosing", Vector3.new(0.09, 0.02, 4.8), Vector3.new(162 + (step - 1) * 0.75 + 0.05, top + 0.02, CZ), Color3.fromRGB(235, 195, 84))
	end
	for _, dz in { -14.5, 14.5 } do
		for row = 1, 4 do
			local x, top = 162 + (row - 0.5) * 1.5, 0.64 + row * 1.1
			solid(bank, "SideGuardPost", Vector3.new(0.18, 3, 0.18), Vector3.new(x, top + 1.5, CZ + dz), NAVY, Enum.Material.Metal)
			solid(bank, "SideGuardRail", Vector3.new(1.5, 0.18, 0.18), Vector3.new(x, top + 3, CZ + dz), NAVY, Enum.Material.Metal)
		end
	end
	-- A continuous rear guard contains the raised deck without blocking the pitch view.
	solid(bank, "RearGuard", Vector3.new(0.18, 2.8, 29), Vector3.new(168.1, 6.44, CZ), NAVY, Enum.Material.Metal).Transparency = 0.65
	solid(bank, "RearHandrail", Vector3.new(0.25, 0.2, 29), Vector3.new(168.1, 7.84, CZ), STEEL, Enum.Material.Metal)
	local notice = paint(site, "SpectatorSign", Vector3.new(0.18, 1.5, 6), Vector3.new(161, 2.6, -13), NAVY)
	lettering(notice, Enum.NormalId.Left, "BLEACHERS  →", WHITE, 6, 1.5)
end

local function furniture(site: Model)
	local props = P.model(site, "TeamArea")
	for _, dz in { -7, 7 } do
		local x, z = 116.5, CZ + dz
		solid(props, "TeamBenchSeat", Vector3.new(1.8, 0.24, 6), Vector3.new(x, 1.85, z), STEEL, Enum.Material.Metal)
		solid(props, "TeamBenchBack", Vector3.new(0.2, 1.4, 6), Vector3.new(x - 0.8, 2.6, z), NAVY, Enum.Material.Metal)
		for _, offset in { -2.4, 2.4 } do solid(props, "BenchLeg", Vector3.new(1.4, 1.1, 0.25), Vector3.new(x, 1.19, z + offset), NAVY, Enum.Material.Metal) end
	end
	for i = 1, 3 do
		local z = -10 + i * 2
		paint(props, "ConeBase", Vector3.new(0.8, 0.08, 0.8), Vector3.new(118, 0.82, z), Color3.fromRGB(230, 119, 56))
		P.wedge(props, "TrainingCone", Vector3.new(0.55, 1, 0.55), CFrame.new(118, 1.34, z), Color3.fromRGB(244, 151, 61), Enum.Material.SmoothPlastic, nil, false)
	end
	local ball = P.ball(props, "DisplayBall", 1.2, CFrame.new(118.3, 1.38, 12), WHITE, Enum.Material.SmoothPlastic, nil, false)
	ball.CanQuery = false
	ball.CanTouch = false
	paint(props, "BallPatch", Vector3.new(0.42, 0.42, 0.08), Vector3.new(118.3, 1.45, 12.56), NAVY)
	solid(props, "WaterCooler", Vector3.new(1.2, 1.5, 1.2), Vector3.new(116.5, 2.7, 11.3), Color3.fromRGB(221, 118, 63))
	local board = solid(site, "Scoreboard", Vector3.new(12, 5, 0.4), Vector3.new(161.5, 8.5, -23.5), NAVY)
	board.CFrame *= CFrame.Angles(0, -math.pi / 4, 0)
	lettering(board, Enum.NormalId.Back, "PENCILBROOK\nHOME  00     00  GUEST\nATHLETICS", WHITE, 12, 5)
	for _, dx in { -4, 4 } do
		local pos = board.CFrame:PointToWorldSpace(Vector3.new(dx, -4.4, 0))
		solid(site, "ScoreboardSupport", Vector3.new(0.3, 7.5, 0.3), pos, STEEL, Enum.Material.Metal)
	end
	local header = site.EntranceHeader :: BasePart
	lettering(header, Enum.NormalId.Left, "PENCILBROOK\nATHLETICS", WHITE, 10, 2.2)
	lettering(header, Enum.NormalId.Right, "PENCILBROOK\nATHLETICS", WHITE, 10, 2.2)
	local wayfinding = paint(site, "SchoolWayfinding", Vector3.new(5, 1.5, 0.15), Vector3.new(77, 2.8, -28), NAVY)
	lettering(wayfinding, Enum.NormalId.Back, "ATHLETICS  →", WHITE, 5, 1.5)
	-- East boundary stays within the ground footprint and behind the bleachers.
	solid(site, "EastBoundaryRail", Vector3.new(0.2, 0.2, 66), Vector3.new(169, 3.4, CZ), NAVY, Enum.Material.Metal)
	for z = -29, 37, 11 do solid(site, "EastBoundaryPost", Vector3.new(0.2, 3, 0.2), Vector3.new(169, 2.14, z), NAVY, Enum.Material.Metal) end
end

function Athletics.build(parent: Model): Model
	local site = P.model(parent, "SportsTrack")
	site:SetAttribute("Landmark", "EastTrack")
	site:SetAttribute("Venue", "PencilbrookAthletics")
	site:SetAttribute("StaticScenery", true)
	access(site)
	-- Green backing prevents faceted cylinder edges from peeking inside the smooth ring.
	capsule(site, "RunningTrack", 25, SURFACE + 0.08, GREEN)
	capsule(site, "Infield", 19, SURFACE + 0.10, GREEN)
	solid(site, "SoccerPitch", Vector3.new(28, 0.08, 38), Vector3.new(CX, SURFACE + 0.10, CZ), GREEN, Enum.Material.Grass)
	markings(site)
	goals(site)
	bleachers(site)
	furniture(site)
	return site
end

return Athletics
