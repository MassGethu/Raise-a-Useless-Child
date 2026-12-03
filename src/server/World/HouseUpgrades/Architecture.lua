--!strict
-- Pure construction helpers: no services, timers, assets or require-time instances.
local A = {}
A.trim = Color3.fromRGB(249, 246, 232)
A.roof = Color3.fromRGB(48, 55, 67)
A.wood = Color3.fromRGB(179, 148, 113)
A.floor = Color3.fromRGB(221, 205, 176)
A.glass = Color3.fromRGB(70, 113, 136)

function A.model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

function A.part(parent: Instance, name: string, size: Vector3, cf: CFrame, colour: Color3, solid: boolean?, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Color, p.Material = colour, material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanTouch = false
	p.CanQuery = solid == true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Every wall is oriented along local X; outward face is local -Z.
-- Opening coordinates are relative to the wall centre, measured from floor Y=.6.
export type Opening = { x: number, width: number, sill: number, top: number, window: boolean? }
function A.wall(parent: Instance, name: string, cf: CFrame, width: number, colour: Color3, openings: {Opening}?)
	local cursor = -width / 2
	local function panel(x0: number, x1: number, y0: number, y1: number)
		if x1 - x0 > 0.01 and y1 - y0 > 0.01 then
			A.part(parent, name, Vector3.new(x1-x0, y1-y0, .6), cf * CFrame.new((x0+x1)/2, (y0+y1)/2, 0), colour, true, Enum.Material.Wood)
		end
	end
	for _, o in openings or {} do
		local l, r = o.x-o.width/2, o.x+o.width/2
		assert(l >= cursor and r <= width/2, "Overlapping or out-of-wall opening")
		panel(cursor, l, .6, 10.6)
		panel(l, r, .6, o.sill)
		panel(l, r, o.top, 10.6)
		local mid = (o.sill+o.top)/2
		for _, x in {l, r} do
			A.part(parent, "OpeningJamb", Vector3.new(.18, o.top-o.sill, .82), cf*CFrame.new(x, mid, 0), A.trim)
		end
		A.part(parent, "OpeningHeader", Vector3.new(o.width+.3, .18, .82), cf*CFrame.new(o.x, o.top, 0), A.trim)
		if o.window then
			A.part(parent, "WindowSill", Vector3.new(o.width+.5, .22, 1), cf*CFrame.new(o.x, o.sill, 0), A.trim)
			local pane = A.part(parent, "WindowGlass", Vector3.new(o.width-.2, o.top-o.sill-.2, .12), cf*CFrame.new(o.x, mid, 0), A.glass, true, Enum.Material.Glass)
			pane.Transparency = .28
			A.part(parent, "WindowMullion", Vector3.new(.12, o.top-o.sill-.15, .22), cf*CFrame.new(o.x, mid, -.1), A.trim)
			A.part(parent, "WindowTransom", Vector3.new(o.width-.15, .12, .22), cf*CFrame.new(o.x, mid, -.1), A.trim)
		end
		cursor = r
	end
	panel(cursor, width/2, .6, 10.6)
	-- Thin inset courses stop at openings rather than crossing glazing or doors.
	for row = 0, 8 do
		local y = 1.1 + row * 1.05
		local last = -width/2
		local function course(l: number, r: number)
			if r-l > .05 then
				A.part(parent, "SidingCourse", Vector3.new(r-l, .055, .045), cf*CFrame.new((l+r)/2, y, -.324), colour:Lerp(A.trim,.22))
			end
		end
		for _, o in openings or {} do
			if y > o.sill-.1 and y < o.top+.1 then
				course(last, o.x-o.width/2-.12)
				last = o.x+o.width/2+.12
			end
		end
		course(last,width/2)
	end
end

function A.partition(parent: Instance, cf: CFrame, length: number, doorway: number)
	A.wall(parent, "RoomPartition", cf, length, A.trim, {{x=doorway,width=4.6,sill=.6,top=8.6}})
end

function A.gable(parent: Instance, frame: CFrame, cx: number, cz: number, width: number, depth: number, eave: number, rise: number, colour: Color3)
	local roof = A.model(parent, "Roof")
	local half = width/2
	local slope, pitch = math.sqrt(half*half+rise*rise), math.atan(rise/half)
	for _, side in {-1,1} do
		local r = frame*CFrame.new(cx+side*half/2,eave+rise/2,cz)*CFrame.Angles(0,0,-side*pitch)
		A.part(roof,"RoofSlope",Vector3.new(slope+.35,.4,depth+.4),r,A.roof,false,Enum.Material.Slate)
		for i=0,7 do
			A.part(roof,"RoofCourse",Vector3.new(.085,.09,depth+.35),r*CFrame.new(-slope/2+.3+i*(slope-.6)/7,.25,0),Color3.fromRGB(35,41,52))
		end
		for _, z in {-depth/2,depth/2} do
			A.part(roof,"WhiteRake",Vector3.new(slope+.4,.3,.3),r*CFrame.new(0,-.05,z),A.trim)
			local w=Instance.new("WedgePart")
			w.Name="SealedGable"; w.Size=Vector3.new(.3,rise,half)
			w.CFrame=frame*CFrame.new(cx+side*half/2,eave+rise/2,cz+z)*CFrame.Angles(0,-side*math.pi/2,0)
			w.Color=colour; w.Material=Enum.Material.Wood
			w.Anchored=true; w.CanCollide=false; w.CanTouch=false; w.CanQuery=false
			w.Parent=roof
		end
		A.part(roof,"EaveFascia",Vector3.new(.28,.5,depth+.5),frame*CFrame.new(cx+side*half,eave,cz),A.trim)
	end
	A.part(roof,"RidgeCap",Vector3.new(.7,.45,depth+.7),frame*CFrame.new(cx,eave+rise,cz),A.roof)
	return roof
end

function A.room(parent: Instance, frame: CFrame, name: string, x: number, z: number, width: number, depth: number, colour: Color3): Model
	local room=A.model(parent,name)
	room:SetAttribute("RoomType",name)
	A.part(room,"RoomFloor",Vector3.new(width,.08,depth),frame*CFrame.new(x,.64,z),colour,false,Enum.Material.WoodPlanks)
	return room
end

function A.lamp(parent: Instance, cf: CFrame)
	A.part(parent,"LampStem",Vector3.new(.12,1.2,.12),cf*CFrame.new(0,.6,0),A.wood)
	local shade=A.part(parent,"LampShade",Vector3.new(.7,.5,.7),cf*CFrame.new(0,1.3,0),A.trim)
	local light=Instance.new("PointLight")
	light.Color=Color3.fromRGB(255,228,187); light.Brightness=.65; light.Range=9
	light.Shadows=false; light.Parent=shade
end

return A
