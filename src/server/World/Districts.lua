--!strict
-- Walking loop outside the original downtown. All attractions are free play.
local P = require(script.Parent.Primitives)
local D = require(script.Parent.StreetAssets.Details)
local Districts = {}
local v = Vector3.new
local rgb = Color3.fromRGB
local stone = rgb(222,209,179)
local pine = rgb(52,118,89)
local cream = rgb(255,240,197)
local oak = rgb(145,92,60)
local navy = rgb(35,69,88)
local gold = rgb(255,192,67)
local coral = rgb(220,87,81)
local mint = rgb(64,168,146)

local function sign(parent: Instance, x: number, z: number, yaw: number, caption: string)
	local frame = CFrame.new(x,0,z)*CFrame.Angles(0,math.rad(yaw),0)
	for _, side in {-1,1} do
		P.part(parent,"Post",v(.35,6,.35),frame*CFrame.new(side*5.4,3,0),oak,Enum.Material.Wood)
	end
	local board = P.part(parent,"TrailSign",v(11.8,3,.4),frame*CFrame.new(0,4.7,0),navy,Enum.Material.Wood)
	D.sign(board,caption,cream)
	-- The trail runs both ways. Give the reverse side a direction-neutral caption.
	local front = board:FindFirstChildOfClass("SurfaceGui")
	if front then
		local reverse = front:Clone()
		reverse.Face = Enum.NormalId.Front
		local label = reverse:FindFirstChildOfClass("TextLabel")
		if label then label.Text = caption:gsub("→",""):gsub("↑",""):gsub("STRAIGHT AHEAD","") end
		reverse.Parent = board
	end
	P.part(parent,"Cap",v(12.3,.32,.85),frame*CFrame.new(0,6.25,0),gold,Enum.Material.Wood,nil,false)
end

local function paths(world: Model)
	local roads = P.model(world,"GardenLoop")
	local function walk(x: number,z: number,w: number,d: number)
		P.part(roads,"Trail",v(w,.4,d),CFrame.new(x,.13,z),stone,Enum.Material.Concrete)
	end
	-- Closed circuit with four links into town and spurs to the venues.
	for _,x in {-213,188} do walk(x,16,10,272) end
	for _,z in {-120,152} do walk(-12.5,z,411,10) end
	walk(-123,-10,176,9)
	walk(-132,-33,8,40)
	walk(-132,10,8,34)
	walk(-25,119,10,66)
	walk(-25,-114,10,14)
	walk(166,-38,44,10)
	walk(165,47,46,10)
	walk(147,102,9,100)
	walk(156,0,7,51)
	walk(174,33,36,7)
	walk(156,29,7,8)
	walk(140,66,13,6)
	walk(-25,-140,10,40)
	walk(220,0,64,9)
	walk(-224,-10,23,9)
	walk(0,170,9,36)
	for _,x in {-186,-143,-100,-57} do
		walk(x,30,6,5)
		walk(x,-56,6,5)
	end
	sign(roads,-42,-20,90,"HOMES  •  MAZE\nWEST GREEN")
	sign(roads,-14,-92,0,"LAKE WALK\nSTRAIGHT AHEAD")
	sign(roads,-14,80,180,"HIGH STREET  →\nFAIR  ↑")
	sign(roads,173,9,-90,"EAST TRAIL\nJUMP COURSE")
	sign(roads,-42,15,-90,"CENTRAL PARK\nSCHOOL  •  ARCADE")
	sign(roads,1,75,-90,"TOYS   SAFEHOME\nCAFÉ   PRANKS")
end

local function mound(parent: Instance, center: Vector3, size: Vector3, color: Color3)
	local hill = P.ball(parent,"Hill",size.X,CFrame.new(center),color,Enum.Material.Grass,nil,false)
	hill.Size = size
	hill.CanTouch = false
	hill.CanQuery = false
end

local function lake(world: Model)
	local model = P.model(world,"LakeWalk")
	-- Shallow beach over continuous walkable ground. Two independent docks
	-- lead to an island with a lookout and seats facing the water.
	local water = rgb(68,165,202)
	P.part(model,"Lake",v(296,.22,98),CFrame.new(-25,.09,-205),water,Enum.Material.SmoothPlastic,nil,false)
	for _,side in {-1,1} do
		P.cylinder(model,"Bay",v(98,.2,98),CFrame.new(-25+side*148,.1,-205),water,Enum.Material.SmoothPlastic,nil,false)
	end
	P.cylinder(model,"Island",v(52,.55,52),CFrame.new(-25,.22,-205),rgb(125,180,105),Enum.Material.Grass)
	for _,z in {-244,-166} do
		P.part(model,"Boardwalk",v(11,.6,44),CFrame.new(-25,.3,z),oak,Enum.Material.WoodPlanks)
		for _,x in {-30, -20} do
			P.part(model,"Handrail",v(.3,.3,44),CFrame.new(x,3.3,z),cream,Enum.Material.Wood)
			for i=-2,2 do
				P.cylinder(model,"Pile",v(.75,3.5,.75),CFrame.new(x,1.75,z+i*10),oak,Enum.Material.Wood)
			end
		end
	end
	for i=1,2 do
		local frame = CFrame.new(-39,2,-215+i*6)*CFrame.Angles(0,math.pi/2,0)
		D.seat(model,frame,v(3,.45,2),oak,Enum.Material.Wood,"Lake overlook")
		for _,side in {-1,1} do
			P.part(model,"Support",v(.35,1.7,1.8),frame*CFrame.new(side,-.85,0),navy,Enum.Material.Metal)
		end
	end
	P.tree(model,v(-12,0,-212),1.8,pine)
	sign(model,-12,-185,0,"PENCILBROOK\nLAKE")
	local random = Random.new(12)
	for i=1,38 do
		local x = random:NextNumber(-166,116)
		if math.abs(x+25)>26 then
			local z = if i%2==0 then -258 else -152
			mound(model,v(x,-1,z),v(random:NextNumber(14,34),random:NextNumber(4,7),random:NextNumber(15,35)),rgb(104,170,103))
			if i%4<2 then P.tree(model,v(x,0,z),random:NextNumber(1.1,1.8),pine) end
		end
	end
	for x=-196,147,16 do
		if math.abs(x+25)>12 then
			P.part(model,"Ripple",v(7,.05,.35),CFrame.new(x,.22,-205+math.sin(x)*30),cream,Enum.Material.SmoothPlastic,.5,false)
		end
	end
end

local function maze(world: Model)
	local model = P.model(world,"HedgeMaze")
	-- Deterministic depth-first spanning tree, entrance east and exit west.
	local random = Random.new(551)
	local seen: {[number]: boolean} = {}
	local openings: {[number]: boolean} = {}
	local function visit(id: number)
		seen[id] = true
		local choices = {-1,1,-7,7}
		random:Shuffle(choices)
		for _,step in choices do
			local other = id+step
			if other>=0 and other<49 and not seen[other] and math.abs(other%7-id%7)<=1 then
				openings[math.min(id,other)*50+math.max(id,other)] = true
				visit(other)
			end
		end
	end
	visit(27)
	local function hedge(x: number,z: number,horizontal: boolean)
		local size = if horizontal then v(12,7,2) else v(2,7,12)
		P.part(model,"Hedge",size,CFrame.new(x,3.5,z),pine,Enum.Material.Grass)
	end
	for id=0,48 do
		local x,z = -308+12*(id%7),-46+12*math.floor(id/7)
		if id<7 then hedge(x,z-6,true) end
		if id%7==0 and id~=21 then hedge(x-6,z,false) end
		if id~=27 and not openings[id*51+1] then hedge(x+6,z,false) end
		if not openings[id*51+7] then hedge(x,z+6,true) end
	end
	sign(model,-224,-22,90,"HEDGE MAZE\nFIND THE RED FLAG")
	P.cylinder(model,"Flagpole",v(.33,16,.33),CFrame.new(-320,8,-15),cream,Enum.Material.Metal)
	P.part(model,"FinishFlag",v(.25,4,7),CFrame.new(-320,14,-18.5),coral,Enum.Material.Fabric,nil,false)
end

local function jumps(world: Model)
	local model = P.model(world,"EastJumpCourse")
	sign(model,204,-9,-90,"SKY STEPS\nJUMP TO THE STAR")
	for i=0,19 do
		local x = 225+math.min(i,9)*9
		local z = if i<=9 then math.sin(i)*3 else -(i-9)*9
		local height = 1+i*1.25
		P.part(model,"Pier",v(4,height,4),CFrame.new(x,height/2,z),oak,Enum.Material.Wood)
		P.part(model,"JumpPad",v(6,.6,6),CFrame.new(x,height,z),({mint,gold,coral})[i%3+1],Enum.Material.SmoothPlastic)
	end
	local finish = P.part(model,"Finish",v(5,5,.55),CFrame.new(306,29,-92),navy,Enum.Material.Metal)
	D.sign(finish,"★",gold)
	P.part(model,"FinishPost",v(.5,3,.5),CFrame.new(306,26,-92),gold,Enum.Material.Metal)
end

local function fair(world: Model)
	local model = P.model(world,"MarketSquare")
	P.part(model,"Plaza",v(148,.38,61),CFrame.new(0,.14,187),stone,Enum.Material.Cobblestone)
	for i,entry in {{"TOYS","items",coral},{"SAFEHOME","defence",mint},{"PRANKS","sabotage",navy}} do
		local x = (i-2)*44
		local frame = CFrame.new(x,0,204)*CFrame.Angles(0,math.pi,0)
		local stall = P.model(model,entry[1]::string)
		for _,side in {-1,1} do
			for _,z in {-3,3} do
				P.part(stall,"Frame",v(.45,9,.45),frame*CFrame.new(side*7,4.5,z),oak,Enum.Material.Wood)
			end
		end
		for stripe=-4,4 do
			P.part(stall,"Canopy",v(2,.42,11),frame*CFrame.new(stripe*2,9,0)*CFrame.Angles(.17,0,0),if stripe%2==0 then entry[3]::Color3 else cream,Enum.Material.Fabric)
		end
		local counter = P.part(stall,"Counter",v(14,3.5,3),frame*CFrame.new(0,2,3),entry[3]::Color3,Enum.Material.WoodPlanks)
		D.sign(counter,entry[1]::string,cream)
		P.prompt(counter,entry[2]::string,entry[1]::string,"Open")
		for n=-2,2 do
			P.part(stall,"Parcel",v(2,1.8,2),frame*CFrame.new(n*2.5,4.65,3),if n%2==0 then mint else coral,Enum.Material.Wood)
			P.part(stall,"Ribbon",v(.32,1.85,2.05),frame*CFrame.new(n*2.5,4.65,3),gold,Enum.Material.Fabric,nil,false)
		end
	end
	sign(model,14,163,180,"SUNDAY MARKET\nSHOP THE STALLS")
end

local function outskirts(world: Model)
	local model = P.model(world,"OrchardAndCamp")
	local random = Random.new(144)
	-- Frame the outer meadows in stands of evergreens. Keep trunks and
	-- rocks clear of the connected routes and the jump course landings.
	local function grove(x: number,z: number,radius: number)
		for i=1,9 do
			local a = i*2.4
			local r = math.sqrt(i/9)*radius
			local origin = CFrame.new(x+math.sin(a)*r,0,z+math.cos(a)*r)
			local h = random:NextNumber(11,23)
			P.cylinder(model,"Trunk",v(1.6,h*.58,1.6),origin*CFrame.new(0,h*.27,0),oak,Enum.Material.Wood)
			for j=1,2 do
				local crown = P.ball(model,"Pine",h*.58,origin*CFrame.new(0,h*(.3+j*.22),0),if j==1 then pine else rgb(68,139,96),Enum.Material.Grass,nil,false)
				crown.Size = v(h*(.74-j*.14),h*.71,h*(.74-j*.14))
				crown.CanQuery = false
				crown.CanTouch = false
			end
		end
	end
	for _,xz in {{-310,-153},{-252,142},{-222,224},{-105,232},{82,218},
		{212,219},{299,27},{285,-135},{180,-146},{202,-98},{204,86},{96,129},
		{-275,-209},{-271,-106},{-270,88},{-290,201},{-157,205},
		{144,202},{297,195},{272,75},{258,-185},{190,-255},{242,-67},
		{-60,98},{-139,-137},{96,-137}} do
		local radius = if xz[2]==-137 or xz[2]==129 then 10 else 24
		grove(xz[1],xz[2],radius)
		if radius>10 and math.abs(xz[1])>200 then
			mound(model,v(xz[1],-3,xz[2]),v(42,random:NextNumber(8,17),39),rgb(111,167,92))
		end
	end
	-- Garden rows flanking two farm lanes.
	for i=1,4 do
		for j=1,5 do
			local x,z = -215+i*23,70+j*14
			local point = v(x,0,z)
			P.tree(model,point,1,if i%2==0 then rgb(103,159,75) else rgb(139,177,74))
			for k=1,4 do
				local a = k*math.pi/2
				P.ball(model,"Fruit",.92,CFrame.new(point+v(math.cos(a)*3.25,6,math.sin(a)*3.25)),if i%2==0 then gold else coral,Enum.Material.SmoothPlastic,nil,false)
			end
		end
	end
	sign(model,-102,142,0,"PICKERS' GROVE\nAPPLE ORCHARD")
	for _,x in {-180,-134} do
		P.part(model,"FarmLane",v(7,.38,80),CFrame.new(x,.14,112),stone,Enum.Material.Sand)
	end
	-- Rainfly panels share a ridge over an open passage through each tent.
	for i=1,4 do
		local frame = CFrame.new(238,0,148)*CFrame.Angles(0,i*math.pi/2,0)*CFrame.new(0,0,24)
		for _,side in {-1,1} do
			P.part(model,"Rainfly",v(10,.32,15),frame*CFrame.new(side*3,4,0)*CFrame.Angles(0,0,-side*math.atan2(8,6)),if i%2==0 then mint else coral,Enum.Material.Fabric)
			P.part(model,"GuyRail",v(.55,.6,16),frame*CFrame.new(side*6,.3,0),oak,Enum.Material.Wood)
		end
		P.part(model,"Ridge",v(.55,.55,16),frame*CFrame.new(0,8,0),cream,Enum.Material.Wood)
		P.part(model,"Groundsheet",v(11,.18,15),frame*CFrame.new(0,.09,0),navy,Enum.Material.Fabric)
		P.part(model,"SleepingBag",v(3,.44,6),frame*CFrame.new(2,.4,1),gold,Enum.Material.Fabric)
		local seat = frame*CFrame.new(0,1.6,-15)
		D.seat(model,seat,v(6,.45,2),oak,Enum.Material.Wood,"Campfire")
		for _,side in {-1,1} do
			P.part(model,"Log",v(.6,1.55,1.7),seat*CFrame.new(side*2,-.8,0),navy,Enum.Material.Metal)
		end
	end
	P.part(model,"CampTrail",v(30,.38,7),CFrame.new(203,.14,130),stone,Enum.Material.Sand)
	sign(model,201,139,-90,"CAMP PINES\nFIRESIDE SEATS")
	for i=1,12 do
		local a = i*math.pi/6
		P.ball(model,"Stone",1.8,CFrame.new(238+3*math.cos(a),.5,148+3*math.sin(a)),rgb(109,107,95),Enum.Material.Slate)
	end
	local embers = P.cylinder(model,"Embers",v(4,.4,4),CFrame.new(238,.25,148),coral,Enum.Material.Neon)
	local fire = Instance.new("Fire")
	fire.Size = 5
	fire.Heat = 5
	fire.Parent = embers
	local title = P.part(model,"HillsideTitle",v(72,15,.8),CFrame.new(-145,21,-277),navy,Enum.Material.Wood)
	D.sign(title,"RAISE A\nUSELESS CHILD",gold)
	local gui = title:FindFirstChildOfClass("SurfaceGui")
	if gui then
		gui.MaxDistance = 550
		gui.PixelsPerStud = 12
	end
	for x=-172,-118,27 do
		P.part(model,"Support",v(1.8,26,1.8),CFrame.new(x,13,-278),oak,Enum.Material.Wood)
	end
end

function Districts.build(world: Model)
	paths(world)
	lake(world)
	maze(world)
	jumps(world)
	fair(world)
	outskirts(world)
	local trees = P.model(world,"Forest")
	local random = Random.new(133)
	for _,side in {-1,1} do
		for x=-326,326,27 do
			local z = -25+side*random:NextNumber(260,282)
			P.tree(trees,v(x,0,z),random:NextNumber(1.3,2.7),pine)
			local y = random:NextNumber(32,136)
			local offset = random:NextNumber(310,347)
			local tone = if y>80 then rgb(83,130,118) else rgb(109,162,98)
			mound(trees,v(x,-7,-25+side*offset),v(random:NextNumber(64,135),y,random:NextNumber(85,161)),tone)
		end
		for z=-270,230,24 do
			P.tree(trees,v(side*random:NextNumber(332,346),0,z),random:NextNumber(1.5,2.9),pine)
			local height = random:NextNumber(47,126)
			mound(trees,v(side*random:NextNumber(367,391),-7,z),v(random:NextNumber(90,131),height,random:NextNumber(72,128)),if height>82 then rgb(77,119,111) else rgb(104,162,102))
		end
		for _,x in {-202,176} do
			for z=-104,144,24 do
				if math.abs(z+46)>9 and math.abs(z)>13 and math.abs(z-47)>10 then
					P.tree(trees,v(x,0,z),random:NextNumber(1,1.45),if z%5==0 then mint else pine)
				end
			end
		end
	end
end

return Districts
