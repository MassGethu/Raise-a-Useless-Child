--!strict
-- Streetscape between the home rows and the park, plus the high street.
local P = require(script.Parent.Primitives)
local D = require(script.Parent.StreetAssets.Details)
local V, C, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local cream, slate, glass = rgb(250,244,220), rgb(43,57,73), rgb(97,155,172)
local coral, amber, mint = rgb(227,93,80), rgb(255,183,63), rgb(76,177,149)
local foliage = {rgb(88,147,88),rgb(121,166,83),rgb(65,128,90)}
local pavement = rgb(220,213,198)
local Boulevard = {}

local function tree(parent: Model, x: number, z: number, variant: number)
	local m = P.model(parent,"StreetTree")
	local h = 7 + variant
	P.cylinder(m,"Bark",V(1,h,1),C(x,h*.5,z),rgb(111,80,57),Enum.Material.Wood)
	for i = 1,3 do
		local angle = variant + 2.1*i
		local p = C(x+math.cos(angle)*2,h+1+i*.86,z+math.sin(angle)*2)
		local leaves = P.ball(m,"Leaves",6+i*.5,p,foliage[(variant+i)%3+1],Enum.Material.Grass,nil,false)
		leaves.CanTouch = false
		leaves.CanQuery = false
	end
end

local function planter(parent: Model, x: number, z: number, paint: Color3)
	local m = P.model(parent,"FlowerBox")
	P.part(m,"Stone",V(6,1.4,1.8),C(x,1.4,z),cream,Enum.Material.Concrete,nil,false)
	for i=-2,2 do
		P.ball(m,"Leaves",1.6,C(x+i*1.1,2.1,z),foliage[3],Enum.Material.Grass,nil,false)
		P.ball(m,"Bloom",.64,C(x+i*1.1,2.75,z-.46),if i%2==0 then paint else cream,Enum.Material.SmoothPlastic,nil,false)
	end
end

local function car(parent: Model, x: number, color: Color3)
	local m = P.model(parent,"ParkedCar")
	local function part(name: string,size: Vector3,offset: Vector3,paint: Color3,solid: boolean?)
		return P.part(m,name,size,C(x,.65,58)*C(offset),paint,Enum.Material.SmoothPlastic,nil,solid==true)
	end
	part("Body",V(6,2,11),V(0,1.8,0),color,true)
	part("Glass",V(5.5,2.1,6),V(0,3.75,.6),glass,true)
	part("Roof",V(5.7,.35,6.2),V(0,4.86,.6),color)
	for _,side in {-1,1} do
		part("Pillar",V(.22,2.1,.32),V(2.72*side,3.75,.5),color)
		part("Light",V(1.2,.6,.14),V(1.96*side,2.12,-5.5),cream)
		part("TailLight",V(1.2,.65,.14),V(1.96*side,2.1,5.5),coral)
		for _,z in {-3.52,3.52} do
			local frame=C(x+side*2.91,1.72,58+z)*CFrame.Angles(0,0,math.pi/2)
			P.cylinder(m,"Tyre",V(2.15,.65,2.15),frame,slate,Enum.Material.Rubber,nil,false)
			P.cylinder(m,"Rim",V(1.24,.69,1.24),frame,cream,Enum.Material.Metal,nil,false)
		end
	end
end

local function roofIcons(parent: Model)
	local m=P.model(parent,"RoofIcons")
	local function detail(size: Vector3, frame: CFrame, paint: Color3)
		P.part(m,"Icon",size,frame,paint,Enum.Material.SmoothPlastic,nil,false)
	end
	-- Oversized padlock above Safehome, with a circular steel shackle.
	detail(V(7.2,4.6,2),C(55,17.4,74.4),amber)
	for i=0,8 do
		local a=i*math.pi/8
		detail(V(.85,1.05,.9),C(55+2.3*math.cos(a),20+2.3*math.sin(a),74.4)*CFrame.Angles(0,0,a),slate)
	end
	P.ball(m,"Keyhole",1.4,C(55,17.85,73.45),slate,Enum.Material.SmoothPlastic,nil,false)
	detail(V(.57,1.46,.25),C(55,17,73.35),slate)
	-- The café's ceramic cup sits on the fascia, clear of the patio.
	local base=C(88,15.56,75.2)
	P.cylinder(m,"Saucer",V(9,.42,9),base,cream,Enum.Material.SmoothPlastic,nil,false)
	P.cylinder(m,"Cup",V(6.8,5,6.8),base*C(0,2.7,0),cream,Enum.Material.SmoothPlastic,nil,false)
	P.cylinder(m,"Coffee",V(6,.1,6),base*C(0,5.2,0),rgb(90,49,34),Enum.Material.SmoothPlastic,nil,false)
	P.cylinder(m,"Stripe",V(6.85,.64,6.85),base*C(0,2.55,0),mint,Enum.Material.SmoothPlastic,nil,false)
	for i=-4,4 do
		local a=i*math.pi/8
		detail(V(.65,.85,.65),base*C(3.3+1.8*math.cos(a),2.75+1.8*math.sin(a),0)*CFrame.Angles(0,0,a),cream)
	end
end

function Boulevard.build(world: Model)
	local m=P.model(world,"Boulevard")
	roofIcons(m)
	for _,x in {7,38,70,106,137} do
		tree(m,x,63,(x%3)+1)
		P.cylinder(m,"Grate",V(4,.12,4),C(x,.7,63),slate,Enum.Material.Metal,nil,false)
	end
	for _,x in {12,32,45,65,79,111,131} do planter(m,x,63,if x%2==0 then coral else amber) end
	for _,x in {26,60,101} do
		for _,side in {-1,1} do
			P.part(m,"BayLine",V(.26,.07,12),C(x+side*4.5,.69,58),cream,Enum.Material.SmoothPlastic,nil,false)
		end
	end
	car(m,26,coral)
	car(m,60,mint)
	-- Link the southern homes to West Street without routing through the bus stop.
	P.part(m,"GardenDrive",V(174,.28,10),C(-122,.48,13),rgb(72,79,90),Enum.Material.Asphalt)
	for _,x in {-186,-143,-100,-57} do
		local crossing = if x==-57 then -65 else x
		for z=9,17,2 do
			P.part(m,"Walk",V(5,.08,1),C(crossing,.73,z),cream,Enum.Material.SmoothPlastic,nil,false)
		end
		P.part(m,"WalkLink",V(6,.3,40),C(x,.23,-19),pavement,Enum.Material.Concrete,nil,false)
		P.part(m,"WalkLink",V(6,.3,12),C(crossing,.23,3),pavement,Enum.Material.Concrete,nil,false)
	end
	P.part(m,"GardenSidewalk",V(174,.35,6),C(-122,.25,21),pavement,Enum.Material.Concrete,nil,false)
	for _,x in {-202,-164,-121,-78} do
		P.part(m,"CentreDash",V(7,.07,.36),C(x,.69,13),cream,Enum.Material.SmoothPlastic,nil,false)
		for _,z in {-34,3} do tree(m,x,z,math.abs(x+z)%3+1) end
	end
	for _,x in {-169,-111,-69} do
		local garden=P.model(m,"PocketGarden")
		P.cylinder(garden,"Terrace",V(16,.42,16),C(x,.16,-22),pavement,Enum.Material.Cobblestone)
		for _,dx in {-2,2} do
			local cf=C(x+dx,1.95,-26)*CFrame.Angles(0,math.pi,0)
			D.seat(garden,cf,V(3.8,.42,1.7),rgb(154,100,61),Enum.Material.Wood,"Garden bench")
			P.part(garden,"Support",V(.55,1.52,1.4),cf*C(0,-.87,0),slate,Enum.Material.Metal)
			P.part(garden,"Back",V(3.8,1.6,.25),cf*C(0,.9,.82),rgb(154,100,61),Enum.Material.Wood)
		end
		planter(garden,x,-17,coral)
	end
end
return Boulevard
