--!strict
-- HouseUpgrades.build(parent, placement, level [, colour]) -> Model
-- placement is the existing plot-local frame (origin at lot centre, front is -Z).
-- Only this explicit call creates instances, all rooted in the returned model.
-- No plot markers, ownership, economy, NPC logic or production wiring are changed.
local A = require(script.Architecture)
local F = require(script.Furnishings)
local H = {}

local function window(x: number): A.Opening
	return {x=x,width=3.8,sill=3.7,top=7.4,window=true}
end
local DOOR: A.Opening={x=0,width=5,sill=.6,top=8.6}

local function shell(model: Model, frame: CFrame, width: number, colour: Color3, level: number)
	local exterior=A.model(model,"Exterior")
	local foundation=A.part(exterior,"Foundation",Vector3.new(width+.6,.6,15.6),frame*CFrame.new(0,.3,7.5),Color3.fromRGB(119,111,101),true,Enum.Material.Concrete)
	model.PrimaryPart=foundation
	A.wall(exterior,"FrontWall",frame,width,colour,{window(-width/2+5),DOOR,window(width/2-5)})
	A.wall(exterior,"BackWall",frame*CFrame.new(0,0,15)*CFrame.Angles(0,math.pi,0),width,colour,
		if level==2 then {window(-8.2),window(8.2)} else {window(-11.3),window(0),window(11.3)})
	for _, side in {-1,1} do
		A.wall(exterior,"SideWall",frame*CFrame.new(side*width/2,0,7.5)*CFrame.Angles(0,-side*math.pi/2,0),15,colour,{window(-3.5),window(3.5)})
		for _, z in {-.15,15.15} do
			A.part(exterior,"CornerTrim",Vector3.new(.3,10,.35),frame*CFrame.new(side*(width/2+.33),5.6,z),A.trim)
		end
	end
	-- Always-open doorway; no fake closed-door panel across the entry.
	A.part(exterior,"OpenDoorLeaf",Vector3.new(.16,7.6,2.2),frame*CFrame.new(-2.8,4.4,-1.2),Color3.fromRGB(84,113,114))
	A.part(exterior,"EntryThreshold",Vector3.new(5,.1,1),frame*CFrame.new(0,.65,-.3),A.trim)
	A.part(exterior,"Porch",Vector3.new(if level==2 then 10 else 14,.2,2.1),frame*CFrame.new(0,.5,-1.55),A.floor,true,Enum.Material.WoodPlanks)
	for _, x in {if level==2 then -4.6 else -6.4,if level==2 then 4.6 else 6.4} do
		A.part(exterior,"PorchPost",Vector3.new(.35,8.4,.35),frame*CFrame.new(x,4.8,-2.35),A.trim,true)
		A.part(exterior,"PostFoot",Vector3.new(.65,.6,.65),frame*CFrame.new(x,.9,-2.35),A.trim)
	end
	-- Porch stops at Z=-2.6: entire frozen child rectangle ends at Z=-3.
	A.part(exterior,"EntryCanopy",Vector3.new(if level==2 then 10.7 else 14.7,.4,3.2),frame*CFrame.new(0,9,-1.1)*CFrame.Angles(.08,0,0),A.roof,false,Enum.Material.Slate)
	A.part(exterior,"CanopyFascia",Vector3.new(if level==2 then 10.7 else 14.7,.4,.25),frame*CFrame.new(0,8.88,-2.7),A.trim)
	for _, x in {-3.5,3.5} do
		local lantern=A.part(exterior,"EntranceLantern",Vector3.new(.45,.7,.45),frame*CFrame.new(x,6.2,-.7),A.trim)
		local light=Instance.new("PointLight"); light.Brightness=.5; light.Range=8; light.Shadows=false; light.Parent=lantern
	end
	if level==2 then
		A.gable(model,frame,0,7.5,width+1.4,16.1,10.6,5.8,colour)
	else
		-- Transverse main ridge + front-facing library gable: a new silhouette,
		-- not a scaled Level 2. Solid overlapping roofs seal the valley.
		A.gable(model,frame*CFrame.new(0,0,7.5)*CFrame.Angles(0,math.pi/2,0),0,0,16.4,width+1.2,10.6,6,colour)
		A.gable(model,frame,10.6,3.4,12.8,8.4,10.6,5.2,colour:Lerp(A.trim,.12))
		local detail=A.model(exterior,"EntranceDetail")
		for _, x in {-7.4,7.4} do
			A.part(detail,"Pilaster",Vector3.new(.4,9.8,.5),frame*CFrame.new(x,5.6,-.4),A.trim)
		end
		A.part(detail,"LibraryGableBand",Vector3.new(12.6,.3,.3),frame*CFrame.new(10.6,10.6,-.95),A.trim)
	end
	-- White continuous belt overlaps shell edges deliberately, not coplanarly.
	A.part(exterior,"FrontBelt",Vector3.new(width+.6,.3,.18),frame*CFrame.new(0,10.35,-.39),A.trim)
	A.part(exterior,"BackBelt",Vector3.new(width+.6,.3,.18),frame*CFrame.new(0,10.35,15.39),A.trim)
end

local function level2(model: Model, frame: CFrame)
	local rooms=A.model(model,"Rooms")
	local walls=A.model(model,"Partitions")
	for _, side in {-1,1} do
		for _, z in {4,11.5} do
			A.partition(walls,frame*CFrame.new(side*2.6,0,z)*CFrame.Angles(0,math.pi/2,0),if z==4 then 8 else 7,0)
		end
		A.wall(walls,"BedroomDivider",frame*CFrame.new(side*8.3,0,8),11.4,A.trim)
	end
	local living=A.room(rooms,frame,"LivingKitchen",-8.3,4,10.7,7.4,A.floor)
	F.living(living,frame*CFrame.new(-10.3,0,2.2))
	F.kitchen(living,frame*CFrame.new(-10.6,0,6.4))
	local study=A.room(rooms,frame,"ChildStudy",8.3,4,10.7,7.4,Color3.fromRGB(214,217,195))
	F.study(study,frame*CFrame.new(8.7,0,1.9),false)
	F.shelf(study,frame*CFrame.new(12.7,0,5.1)*CFrame.Angles(0,math.pi/2,0),false)
	for _, side in {-1,1} do
		local room=A.room(rooms,frame,if side==-1 then "BedroomParents" else "BedroomChild",side*8.3,11.5,10.7,6.4,Color3.fromRGB(222,210,197))
		F.bed(room,frame*CFrame.new(side*9.8,0,11.55),if side==-1 then Color3.fromRGB(169,151,179) else Color3.fromRGB(131,166,186))
	end
end

local function level3(model: Model, frame: CFrame)
	local rooms=A.model(model,"Rooms")
	local walls=A.model(model,"Partitions")
	-- Three separate rear bedrooms open into the shared front circulation band.
	A.wall(walls,"RearRoomWall",frame*CFrame.new(0,0,8),34.8,A.trim,{
		{x=-11.4,width=4.6,sill=.6,top=8.6},
		{x=0,width=4.6,sill=.6,top=8.6},
		{x=11.4,width=4.6,sill=.6,top=8.6},
	})
	for _, x in {-5.7,5.7} do
		A.wall(walls,"BedroomDivider",frame*CFrame.new(x,0,11.5)*CFrame.Angles(0,math.pi/2,0),7,A.trim)
	end
	A.partition(walls,frame*CFrame.new(4.1,0,4)*CFrame.Angles(0,math.pi/2,0),8,0)
	local living=A.room(rooms,frame,"FamilyLiving",-10.8,4,12.2,7.4,A.floor)
	F.living(living,frame*CFrame.new(-12,0,2.2))
	local kitchen=A.room(rooms,frame,"KitchenDining",-.3,4,7.8,7.4,Color3.fromRGB(216,214,201))
	F.kitchen(kitchen,frame*CFrame.new(-3.1,0,3)*CFrame.Angles(0,math.pi/2,0))
	local library=A.room(rooms,frame,"ChildLibrary",10.8,4,12.5,7.4,Color3.fromRGB(209,218,202))
	F.study(library,frame*CFrame.new(12.6,0,1.9),true)
	F.shelf(library,frame*CFrame.new(16.5,0,5.3)*CFrame.Angles(0,math.pi/2,0),true)
	for index,x in {-11.4,0,11.4} do
		local room=A.room(rooms,frame,({"BedroomParents","BedroomChild","BedroomGuest"})[index],x,11.5,10.5,6.4,Color3.fromRGB(224,214,199))
		F.bed(room,frame*CFrame.new(x-2.2,0,11.55),({Color3.fromRGB(164,148,180),Color3.fromRGB(127,167,187),Color3.fromRGB(185,154,128)})[index])
	end
end

function H.build(parent: Instance, placement: CFrame, level: number, colour: Color3?): Model
	assert(typeof(parent)=="Instance" and typeof(placement)=="CFrame", "Expected parent Instance and local placement CFrame")
	assert(level==2 or level==3,"Only levels 2 and 3 are available")
	local model=Instance.new("Model")
	model.Name="HouseLevel"..tostring(level)
	model:SetAttribute("HouseLevel",level)
	model:SetAttribute("Bedrooms",if level==2 then 2 else 3)
	model:SetAttribute("StandaloneVariant",true)
	model:SetAttribute("StudyProposalOnly",true)
	model.WorldPivot=placement
	local ok,err=pcall(function()
		shell(model,placement,if level==2 then 28 else 34.8,colour or Color3.fromRGB(137,174,197),level)
		if level==2 then level2(model,placement) else level3(model,placement) end
	end)
	if not ok then model:Destroy(); error(tostring(err),2) end
	model.Parent=parent
	return model
end
return H
