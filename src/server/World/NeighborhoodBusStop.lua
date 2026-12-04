--!strict
-- West Park / Route 01. Local -Z is the curb; the origin is the top of the pad.
-- No service dependencies, external artwork, or work at require time.
local Stop = {}
Stop.Placement = CFrame.new(-43.9, 0.63, 12) * CFrame.Angles(0, -math.pi / 2, 0)

local v = Vector3.new
local rgb = Color3.fromRGB
local ink, enamel, cream = rgb(23, 54, 59), rgb(24, 93, 92), rgb(255, 246, 220)
local brass, glass, cedar = rgb(255, 187, 64), rgb(151, 211, 208), rgb(184, 116, 69)
local metal, wood = Enum.Material.Metal, Enum.Material.Wood
local bold, medium = Enum.Font.GothamBold, Enum.Font.GothamMedium

-- Wayfinding uses fixed, face-mounted canvases, not through-wall billboards.
local function canvas(board: BasePart, face: Enum.NormalId, width: number, height: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "EnamelPrint" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(width, height)
	gui.LightInfluence = 0.12
	gui.MaxDistance = 150
	gui.Parent = board
	return gui
end

local function rect(p: Instance, x: number, y: number, w: number, h: number, color: Color3, radius: number?): Frame
	local f = Instance.new("Frame")
	f.Name = "Ink"
	f.BorderSizePixel = 0
	f.Position, f.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3 = color
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = f
	end
	f.Parent = p
	return f
end

local function text(p: Instance, value: string, x: number, y: number, w: number, h: number, size: number, color: Color3, font: Enum.Font, center: boolean?)
	local label = Instance.new("TextLabel")
	label.Name = value
	label.BackgroundTransparency = 1
	label.Position, label.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	label.TextXAlignment = if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
	label.Font, label.TextSize, label.TextColor3, label.Text = font, size, color, value
	label.Parent = p
end

local function flag(board: BasePart, face: Enum.NormalId)
	local g = canvas(board, face, 256, 304)
	rect(g, 0, 0, 256, 304, ink)
	-- Bus pictogram: glazed body, destination strip, twin lamps and wheels.
	rect(g, 85, 36, 86, 95, cream, 14)
	rect(g, 101, 45, 54, 7, ink, 3)
	rect(g, 94, 61, 68, 36, enamel, 5)
	for _, x in {96, 147} do
		rect(g, x, 109, 12, 10, ink, 4)
		rect(g, x, 127, 12, 12, cream, 4)
	end
	text(g, "BUS STOP", 4, 144, 248, 62, 44, cream, bold, true)
	rect(g, 0, 221, 256, 83, brass)
	text(g, "ROUTE  01", 0, 223, 256, 76, 37, ink, bold, true)
end

local function routeMap(board: BasePart)
	local g = canvas(board, Enum.NormalId.Front, 432, 448)
	rect(g, 0, 0, 432, 448, cream)
	rect(g, 0, 0, 432, 94, ink)
	text(g, "PENCILBROOK TRANSIT", 19, 9, 390, 25, 17, brass, bold)
	text(g, "Park loop", 17, 31, 280, 55, 44, cream, bold)
	rect(g, 341, 26, 70, 44, brass, 9)
	text(g, "01", 341, 26, 70, 44, 32, ink, bold, true)
	-- A four-stop circuit. Direction is schematic, not a street-scale map.
	rect(g, 39, 140, 7, 207, enamel)
	rect(g, 39, 139, 51, 6, enamel)
	rect(g, 39, 343, 51, 6, enamel)
	rect(g, 86, 140, 8, 207, enamel)
	local names = {"West Park", "High Street", "Pencilbrook High", "Neon Arcade"}
	for i, name in names do
		local y = 142 + (i - 1) * 68
		local r = if i == 1 then 17 else 11
		rect(g, 90-r, y-r, 2*r, 2*r, ink, r)
		rect(g, 96-r, y-r+6, 2*r-12, 2*r-12, if i == 1 then brass else cream, r)
		text(g, name, 126, y-19, 301, 37, 29, ink, bold)
		if i == 1 then text(g, "YOU ARE HERE", 127, y+13, 240, 25, 17, enamel, bold) end
	end
	rect(g, 18, 394, 396, 2, rgb(192, 192, 166))
	text(g, "ROUTE DIAGRAM   /   NOT TO SCALE", 19, 400, 400, 33, 16, ink, medium)
end

function Stop.build(parent: Instance, placement: CFrame?): Model
	local existing = parent:FindFirstChild("NeighborhoodBusStop")
	if existing then
		assert(existing:IsA("Model"), "NeighborhoodBusStop must be a Model")
		return existing
	end
	local origin = placement or Stop.Placement
	local model = Instance.new("Model")
	model.Name = "NeighborhoodBusStop"
	model.WorldPivot = origin
	model:SetAttribute("StopName", "West Park")
	model:SetAttribute("Route", "01")
	local function part(name: string, size: Vector3, pos: Vector3, color: Color3, mat: Enum.Material, solid: boolean?, angle: CFrame?): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = name, size, origin * CFrame.new(pos) * (angle or CFrame.identity)
		p.Anchored, p.CanCollide, p.CanTouch = true, solid == true, false
		p.CanQuery = p.CanCollide
		p.Material, p.Color = mat, color
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local function pane(name: string, size: Vector3, pos: Vector3)
		local p = part(name, size, pos, glass, Enum.Material.Glass, true)
		p.Transparency, p.Reflectance, p.CastShadow = 0.55, 0.035, false
	end

	-- Sidewalk-height landing; no curb lip between asphalt and boarding lane.
	part("BoardingPad", v(23, 0.64, 9.8), v(0,-0.32,0), rgb(198,191,172), Enum.Material.Concrete, true)
	part("CurbBand", v(22.6,0.025,0.25), v(0,0.014,-4.45), brass, Enum.Material.SmoothPlastic)
	-- Three rear posts carry a cantilever canopy; both ends and the entire front aisle are open.
	for _, x in {-6.8, 0, 6.8} do
		part("PostShoe", v(0.66,0.23,0.68), v(x,0.115,3.16), ink, metal)
		part("RearStanchion", v(0.32,7.95,0.38), v(x,3.975,3.16), enamel, metal, true)
		part("Outrigger", v(0.23,0.30,6.65), v(x,7.72,0.23), ink, metal, true)
		part("KneeBrace", v(0.21,0.24,2.68), v(x,7.23,2.08), enamel, metal, true, CFrame.Angles(math.rad(27),0,0))
	end
	for _, x in {-3.4, 3.4} do
		pane("RearGlazing", v(6.44,6.75,0.14), v(x,4.05,3.16))
		-- Narrow opaque safety bands make the continuous glass visible at avatar eye level.
		for _, y in {2.93,3.15} do part("GlassBand", v(6.42,0.075,0.18), v(x,y,3.16), cream, metal) end
	end
	part("Sill",v(13.9,0.20,0.32),v(0,0.6,3.16),enamel,metal,true)
	part("Canopy", v(15.5,0.25,7.18), v(0,7.99,0.12), rgb(152,172,165), metal, true)
	part("Soffit", v(15.22,0.08,6.99), v(0,7.825,0.12), cream, metal)
	for _, z in {-3.40,3.65} do part("FoldedFascia",v(15.56,0.65,0.19),v(0,7.98,z),enamel,metal,true) end
	for _, x in {-7.69,7.69} do part("EndFascia",v(0.19,0.65,7.08),v(x,7.98,0.12),enamel,metal,true) end
	part("LeadingEdge",v(15.55,0.11,0.11),v(0,8.25,-3.52),brass,metal)
	local header = part("StationName",v(13.55,1.10,0.15),v(0,7.72,-3.55),ink,metal)
	local g = canvas(header,Enum.NormalId.Front,1084,88)
	rect(g,0,0,1084,88,ink); rect(g,0,0,114,88,brass)
	text(g,"01",0,0,114,87,66,ink,bold,true)
	text(g,"WEST PARK",144,0,730,86,66,cream,bold)
	text(g,"PT  /  01",863,0,199,87,29,cream,medium,true)

	-- Cedar seat and back slats on two steel brackets; two working seat positions.
	local seatX = -2.45
	for _, dx in {-2.27,2.27} do
		part("BenchFoot",v(0.48,0.15,1.78),v(seatX+dx,0.075,1.66),ink,metal)
		part("BenchBracket",v(0.27,1.52,1.26),v(seatX+dx,0.80,1.66),enamel,metal,true)
		part("BackSupport",v(0.23,2.65,0.24),v(seatX+dx,1.66,2.43),enamel,metal,true)
	end
	for i=0,3 do part("SeatSlat",v(6.40,0.18,0.37),v(seatX,1.56,0.92+i*0.43),cedar,wood,true) end
	for _, y in {2.21,2.79} do part("BackSlat",v(6.4,0.46,0.21),v(seatX,y,2.38),cedar,wood,true) end
	for _, dx in {-1.60,1.60} do
		local s = Instance.new("Seat")
		s.Name, s.Size, s.CFrame = "BenchSeat", v(2.36,0.15,1.43), origin*CFrame.new(seatX+dx,1.59,1.55)
		s.Anchored, s.Transparency, s.CastShadow, s.Parent = true, 1, false, model
	end
	local frame = part("MapCase",v(4.52,4.68,0.25),v(3.55,4.40,2.96),ink,metal,true)
	local map = part("RouteDiagram",v(4.32,4.48,0.07),v(3.55,4.40,2.79),cream,metal)
	routeMap(map)
	part("RainHood",v(frame.Size.X+0.20,0.14,0.60),v(3.55,6.78,2.83),enamel,metal)

	local poleX, poleZ = -9.50,-1.05
	part("PoleBase",v(0.66,0.22,0.66),v(poleX,0.11,poleZ),ink,metal)
	part("StopPole",v(0.27,7.9,0.27),v(poleX,3.95,poleZ),enamel,metal,true)
	local board = part("StopFlag",v(2.64,3.12,0.21),v(poleX,7.8,poleZ),cream,metal,true)
	flag(board,Enum.NormalId.Front); flag(board,Enum.NormalId.Back)
	model.Parent = parent
	return model
end

return Stop
