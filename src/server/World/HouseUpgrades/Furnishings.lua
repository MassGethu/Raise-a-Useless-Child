--!strict
local A = require(script.Parent.Architecture)
local F = {}

function F.bed(room: Model, cf: CFrame, accent: Color3)
	A.part(room,"BedFrame",Vector3.new(4, .65, 5.4),cf*CFrame.new(0,1.03,0),A.wood,true,Enum.Material.Wood)
	A.part(room,"Mattress",Vector3.new(3.85,.4,5.15),cf*CFrame.new(0,1.55,0),A.trim)
	A.part(room,"Duvet",Vector3.new(3.9,.18,3.7),cf*CFrame.new(0,1.85,-.65),accent)
	A.part(room,"Pillow",Vector3.new(3.05,.3,.85),cf*CFrame.new(0,1.88,1.8),A.trim)
	A.part(room,"Headboard",Vector3.new(4.2,2.2,.3),cf*CFrame.new(0,1.8,2.65),A.wood)
	A.part(room,"Nightstand",Vector3.new(1.3,1.6,1.3),cf*CFrame.new(3.1,1.5,1.6),A.wood,true)
	A.lamp(room,cf*CFrame.new(3.1,2.3,1.6))
end

function F.shelf(room: Model, cf: CFrame, wide: boolean)
	local width=if wide then 4.8 else 3
	A.part(room,"BookcaseBack",Vector3.new(width,5,.2),cf*CFrame.new(0,3.2,.45),A.wood)
	for _, x in {-width/2,width/2} do
		A.part(room,"BookcaseSide",Vector3.new(.18,5,1),cf*CFrame.new(x,3.2,0),A.wood)
	end
	for row=0,3 do
		A.part(room,"BookShelf",Vector3.new(width,.15,1),cf*CFrame.new(0,.8+row*1.5,0),A.wood)
		if row<3 then
			for book=0,5 do
				local colour=({Color3.fromRGB(123,160,173),Color3.fromRGB(183,123,119),Color3.fromRGB(201,175,110)})[(book+row)%3+1]
				A.part(room,"Book",Vector3.new(.3,.7+(book%2)*.2,.65),cf*CFrame.new(-width/2+.45+book*(width-.9)/6,1.3+row*1.5,-.05),colour)
			end
		end
	end
end

function F.study(room: Model, cf: CFrame, library: boolean): Vector3
	A.part(room,"StudyDesk",Vector3.new(4.8,.22,2.1),cf*CFrame.new(0,2.65,0),A.wood,true,Enum.Material.Wood)
	for _, x in {-2.1,2.1} do
		A.part(room,"DeskLeg",Vector3.new(.25,1.9,1.6),cf*CFrame.new(x,1.65,0),A.trim)
	end
	A.part(room,"ChairSeat",Vector3.new(1.8,.2,1.8),cf*CFrame.new(0,1.65,2.1),Color3.fromRGB(128,163,159))
	A.part(room,"ChairBack",Vector3.new(1.8,1.7,.18),cf*CFrame.new(0,2.4,2.9),Color3.fromRGB(128,163,159))
	for _, x in {-.65,.65} do
		for _, z in {1.45,2.75} do
			A.part(room,"ChairLeg",Vector3.new(.14,.9,.14),cf*CFrame.new(x,1.15,z),A.wood)
		end
	end
	A.part(room,"OpenBookLeft",Vector3.new(.7,.08,1),cf*CFrame.new(-.38,2.81,.15)*CFrame.Angles(0,0,.08),A.trim)
	A.part(room,"OpenBookRight",Vector3.new(.7,.08,1),cf*CFrame.new(.38,2.81,.15)*CFrame.Angles(0,0,-.08),A.trim)
	A.part(room,"Pencil",Vector3.new(.07,.07,.8),cf*CFrame.new(.9,2.83,.1)*CFrame.Angles(0,.3,0),Color3.fromRGB(227,179,76))
	A.lamp(room,cf*CFrame.new(-1.65,2.76,-.15))
	if library then
		A.part(room,"ReadingBench",Vector3.new(3,.5,1.8),cf*CFrame.new(-4.4,1.4,0),Color3.fromRGB(157,143,172),true)
	end
	local point=(cf*CFrame.new(0,2.8,3.5)).Position
	local marker=A.part(room,"ProposedStudyPoint",Vector3.new(.2,.2,.2),CFrame.new(point),A.trim)
	marker.Transparency=1
	marker:SetAttribute("ProposalOnly",true)
	return point
end

function F.living(room: Model, cf: CFrame)
	A.part(room,"SofaBase",Vector3.new(5,.7,2.4),cf*CFrame.new(0,1.25,0),Color3.fromRGB(137,169,162),true)
	A.part(room,"SofaBack",Vector3.new(5,1.7,.5),cf*CFrame.new(0,2.1,-1),Color3.fromRGB(137,169,162))
	for _, x in {-2.3,2.3} do
		A.part(room,"SofaArm",Vector3.new(.4,1.1,2.4),cf*CFrame.new(x,1.8,0),Color3.fromRGB(137,169,162))
	end
	A.part(room,"FamilyRug",Vector3.new(5,.045,2),cf*CFrame.new(0,.735,2.4),Color3.fromRGB(201,163,143))
end

function F.kitchen(room: Model, cf: CFrame)
	A.part(room,"KitchenCabinet",Vector3.new(4.5,2,1.8),cf*CFrame.new(0,1.7,0),A.trim,true)
	A.part(room,"KitchenCounter",Vector3.new(4.7,.2,2),cf*CFrame.new(0,2.8,0),Color3.fromRGB(99,110,115))
	A.part(room,"SinkRim",Vector3.new(1.4,.06,1.15),cf*CFrame.new(.7,2.94,0),Color3.fromRGB(184,195,196))
	A.part(room,"SinkBasin",Vector3.new(1.15,.07,.9),cf*CFrame.new(.7,2.98,0),Color3.fromRGB(61,76,85))
	A.part(room,"Tap",Vector3.new(.12,.55,.12),cf*CFrame.new(.7,3.2,-.6),Color3.fromRGB(184,195,196))
	for _, x in {-1.1,1.1} do
		A.part(room,"CupboardInset",Vector3.new(1.9,1.6,.06),cf*CFrame.new(x,1.7, -.94),Color3.fromRGB(223,221,205))
		A.part(room,"CabinetHandle",Vector3.new(.45,.1,.1),cf*CFrame.new(x,2.1,-1),A.wood)
	end
end
return F
