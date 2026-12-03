--!strict
-- Manual-only fixture. Never required or called by Builder/Main.
local A=require(script.Parent.Architecture)
local H=require(script.Parent)
local HouseDetail=require(script.Parent.Parent.HouseDetail)
local Preview={}
local CENTRES={Vector3.new(-130,0,-72),Vector3.new(-90,0,-72),Vector3.new(-50,0,-72),Vector3.new(-10,0,-72),Vector3.new(-112,0,48),Vector3.new(-70,0,48)}
local function lot(parent: Instance, frame: CFrame)
	A.part(parent,"PreviewLot",Vector3.new(38,1,34),frame*CFrame.new(0,0,0),Color3.fromRGB(104,181,108),true,Enum.Material.Grass)
end
function Preview.build(parent: Instance, placement: CFrame): Model
	local root=A.model(parent,"HouseUpgradeComparison_PREVIEW_ONLY")
	root:SetAttribute("NonProductionPreview",true)
	for level=1,3 do
		local frame=placement*CFrame.new((level-2)*43,0,0)
		local fixture=A.model(root,"Level"..tostring(level))
		lot(fixture,frame)
		if level==1 then
			HouseDetail.build(fixture,frame,3,Color3.fromRGB(137,174,197),3)
		else
			H.build(fixture,frame,level,Color3.fromRGB(137,174,197))
		end
	end
	return root
end
function Preview.buildOrientations(parent: Instance, placement: CFrame): Model
	local root=A.model(parent,"HouseUpgradeOrientations_PREVIEW_ONLY")
	root:SetAttribute("NonProductionPreview",true)
	for level=2,3 do
		local group=A.model(root,"Level"..tostring(level))
		for id,centre in CENTRES do
			local frame=placement*CFrame.new((level-2)*300,0,0)*CFrame.new(centre)*CFrame.Angles(0,if id<=4 then math.pi else 0,0)
			local fixture=A.model(group,string.format("Plot%02d",id))
			fixture:SetAttribute("PreviewPlotId",id)
			lot(fixture,frame)
			H.build(fixture,frame,level)
			-- Scratch-only copies record the frozen expressions, never live markers.
			for name,offset in {PlayerSpawn=Vector3.new(-4,3.8,-8),ChildSpawn=Vector3.new(4,3,-8)} do
				local p=A.part(fixture,"Preview"..name,Vector3.new(2,1,2),frame*CFrame.new(offset),A.trim)
				p.Transparency=1
			end
			local b=A.part(fixture,"PreviewBounds",Vector3.new(16,12,10),CFrame.new((frame*CFrame.new(0,6,-8)).Position),A.trim)
			b.Transparency=1
		end
	end
	return root
end
return Preview
