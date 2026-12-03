--!strict
-- Original native art only. No runtime asset loading or donor script execution.
local P = require(script.Parent.Primitives)
local Polish = {}
local WHITE=Color3.fromRGB(251,245,226)
local DARK=Color3.fromRGB(42,51,66)
local function face(part: BasePart, text: string, color: Color3)
 local old=part:FindFirstChild("WorldLabel");if old then old:Destroy() end
 local gui=Instance.new("SurfaceGui");gui.Name="FacadeLettering";gui.Face=Enum.NormalId.Back;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=34;gui.Parent=part
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=UDim2.fromScale(1,1);t.Font=Enum.Font.GothamBlack;t.Text=text;t.TextScaled=true;t.TextColor3=color;t.Parent=gui
end
local function bench(parent: Instance, x: number,z: number)
 local m=P.model(parent,"ParkBench")
 P.part(m,"Seat",Vector3.new(6,.4,1.8),CFrame.new(x,1.8,z),Color3.fromRGB(153,103,62),Enum.Material.WoodPlanks)
 P.part(m,"Back",Vector3.new(6,1.8,.3),CFrame.new(x,2.6,z+.8),Color3.fromRGB(153,103,62),Enum.Material.WoodPlanks)
 for _,dx in {-2.2,2.2} do P.part(m,"Leg",Vector3.new(.3,1.8,1.5),CFrame.new(x+dx,.9,z),DARK,Enum.Material.Metal) end
end
local function pitched(parent: Instance, x:number,y:number,z:number,width:number,depth:number,color:Color3)
 local rise=width*.16
 for _,side in {-1,1} do
  P.part(parent,"PitchedRoof",Vector3.new(width*.55,.5,depth),CFrame.new(x+side*width*.24,y+rise*.5,z)*CFrame.Angles(0,0,math.rad(-side*19)),color,Enum.Material.Slate)
 end
end
function Polish.apply(world: Model)
 local detail=P.model(world,"ReferenceDetail")
 -- Add repeated native details after assembling the primary layout.
 for _,plot in world.Plots:GetChildren() do
  local id=plot:GetAttribute("PlotId") :: number
  local centre=plot.Lot.Position
  local frame=CFrame.new(centre.X,0,centre.Z)*CFrame.Angles(0,if id<=4 then math.pi else 0,0)
  P.part(plot,"Chimney",Vector3.new(1.8,5,1.8),frame*CFrame.new(5,14,10),Color3.fromRGB(171,108,86),Enum.Material.Brick)
  for _,x in {-4.7,4.7} do P.part(plot,"PorchColumn",Vector3.new(.45,7.1,.45),frame*CFrame.new(x,4.4,-3.1),WHITE,Enum.Material.SmoothPlastic) end
  P.part(plot,"PorchCanopy",Vector3.new(11.8,.4,5.4),frame*CFrame.new(0,8,-1.7),DARK,Enum.Material.Slate)
  for _,x in {-5.2,5.2} do
   P.part(plot,"WindowMullion",Vector3.new(.16,2.8,.15),frame*CFrame.new(x,7,.48),WHITE,Enum.Material.SmoothPlastic,nil,false)
   P.part(plot,"WindowCrossbar",Vector3.new(3.4,.16,.15),frame*CFrame.new(x,7,.48),WHITE,Enum.Material.SmoothPlastic,nil,false)
  end
  for x=-16,16,2 do if math.abs(x)>4 then
   P.part(plot,"Picket",Vector3.new(.5,2.2,.35),frame*CFrame.new(x,1.2,-15),WHITE,Enum.Material.Wood)
  end end
  P.part(plot,"FrontWalk",Vector3.new(6,.12,12),frame*CFrame.new(0,.56,-9),Color3.fromRGB(227,215,186),Enum.Material.Concrete,nil,false)
  P.tree(detail,Vector3.new(centre.X-16,0,centre.Z+1),.85,Color3.fromRGB(76,150,85))
 end
 -- Shops face the foreground street rather than the back of the park.
 for _,store in world.Shop:GetChildren() do if store:IsA("Model") then
  local wall=store:FindFirstChild("StoreWall") :: BasePart
  if wall then
   local pivot=Vector3.new(wall.Position.X,0,57)
   for _,o in store:GetDescendants() do if o:IsA("BasePart") then o.CFrame=CFrame.new(pivot)*CFrame.Angles(0,math.pi,0)*CFrame.new(-pivot)*o.CFrame end end
   local sign=store:FindFirstChild("StoreSign") :: BasePart
   -- Its old sign-front is rotated; choose the actual outward (+Z) lettering face.
   sign.CFrame=CFrame.new(sign.Position)
   face(sign,string.upper(store.Name),WHITE)
   local anchor=sign:FindFirstChild("TownPromptAnchor") :: Attachment?
   if anchor then anchor.Position=sign.CFrame:PointToObjectSpace(Vector3.new(sign.Position.X,3.5,63)) end
   for stripe=-6,6 do
    P.part(store,"AwningStripe",Vector3.new(1.15,.12,4.8),CFrame.new(pivot.X+stripe*2.15,11.13,61.6),WHITE,Enum.Material.SmoothPlastic,nil,false)
   end
   for _,dx in {-10,10} do
    P.part(store,"WindowTrim",Vector3.new(.45,8,.5),CFrame.new(pivot.X+dx,5.2,60.8),WHITE,Enum.Material.SmoothPlastic,nil,false)
   end
  end
 end end
 local toys=world.Shop.Toys
 P.ball(toys,"TeddyBody",3.5,CFrame.new(24,19,57),Color3.fromRGB(189,133,77),Enum.Material.SmoothPlastic,nil,false)
 for _,dx in {-1.4,1.4} do P.ball(toys,"TeddyPaw",1.4,CFrame.new(24+dx,17.7,58.1),Color3.fromRGB(208,151,91),Enum.Material.SmoothPlastic,nil,false) end
 for _,dx in {-.5,.5} do P.ball(toys,"TeddyEye",.24,CFrame.new(22+dx,20.7,58.4),DARK,Enum.Material.SmoothPlastic,nil,false) end
 P.ball(toys,"TeddyMuzzle",1.1,CFrame.new(22,20,58.4),WHITE,Enum.Material.SmoothPlastic,nil,false)
 for _,pos in {Vector3.new(16,17,57),Vector3.new(18,20,56)} do P.part(toys,"ToyBlock",Vector3.new(3,3,3),CFrame.new(pos),Color3.fromRGB(98,193,151),Enum.Material.SmoothPlastic) end
 local cafe=world.Shop.Cafe
 P.cylinder(cafe,"RooftopCup",Vector3.new(5,4.4,5),CFrame.new(88,16,57),WHITE,Enum.Material.SmoothPlastic)
 P.cylinder(cafe,"Coffee",Vector3.new(4.4,.15,4.4),CFrame.new(88,18.25,57),Color3.fromRGB(74,45,30),Enum.Material.SmoothPlastic,nil,false)
 for i=0,7 do local a=i*math.pi/4;P.ball(cafe,"CupHandle",.65,CFrame.new(91,16+math.sin(a)*1.3,57+math.cos(a)*1.3),WHITE,Enum.Material.SmoothPlastic,nil,false) end
 local school=world.CompetitionArea.School
 pitched(school,71,14.7,-60,51,22,Color3.fromRGB(151,70,62))
 local clock=school.ClockTower.ClockFace :: BasePart
 clock.Size=Vector3.new(.45,5.6,5.6);clock.CFrame=CFrame.new(71,24,-54.7)*CFrame.Angles(0,math.pi/2,0)
 for _,o in clock:GetChildren() do if o:IsA("BasePart") then o:Destroy() end end
 P.part(school.ClockTower,"ClockMinute",Vector3.new(.18,2,.16),CFrame.new(71,24.8,-54.35),DARK,Enum.Material.SmoothPlastic,nil,false)
 P.part(school.ClockTower,"ClockHour",Vector3.new(1.5,.18,.16),CFrame.new(71.6,24,-54.35),DARK,Enum.Material.SmoothPlastic,nil,false)
 face(school.SchoolSign,"SCHOOL",WHITE)
 for _,x in {46,57,85,96} do for _,y in {4,10} do
  P.part(school,"SchoolWindow",Vector3.new(4,3,.2),CFrame.new(x,y,-46.7),Color3.fromRGB(152,205,229),Enum.Material.Glass,.1,false)
  P.part(school,"WhiteWindowBar",Vector3.new(.15,3,.25),CFrame.new(x,y,-46.5),WHITE,Enum.Material.SmoothPlastic,nil,false)
 end end
 local arcade=world.CompetitionArea.Arcade
 for _,o in arcade:GetDescendants() do if o:IsA("BasePart") then o.CFrame+=Vector3.new(24,0,0) end end
 face(arcade.ArcadeSign,"ARCADE",Color3.fromRGB(105,237,255))
 for _,dx in {-13,13} do P.part(arcade,"NeonPillar",Vector3.new(.6,10,.6),CFrame.new(132+dx,6,-47.4),Color3.fromRGB(187,92,255),Enum.Material.Neon,nil,false) end
 P.ball(arcade,"ControllerGrip",4,CFrame.new(128,16,-57),DARK,Enum.Material.SmoothPlastic)
 P.ball(arcade,"ControllerGrip",4,CFrame.new(136,16,-57),DARK,Enum.Material.SmoothPlastic)
 P.part(arcade,"ControllerBody",Vector3.new(8,3,2.7),CFrame.new(132,17,-57),DARK,Enum.Material.SmoothPlastic)
 for i=0,3 do local a=i*math.pi/2;P.ball(arcade,"ControllerButton",.7,CFrame.new(135+math.cos(a)*.7,17+math.sin(a)*.7,-55.4),Color3.fromRGB(111,126+i*30,244),Enum.Material.Neon,nil,false) end
 -- Paths connect the west homes and the high street without mandatory pond crossing.
 P.part(detail,"NorthwestStreet",Vector3.new(142,.2,14),CFrame.new(-80,.56,-46),Color3.fromRGB(68,75,86),Enum.Material.Asphalt)
 P.part(detail,"NorthSidewalk",Vector3.new(142,.25,5),CFrame.new(-80,.62,-55),Color3.fromRGB(218,217,202),Enum.Material.Concrete)
 P.part(detail,"SouthwestWalk",Vector3.new(100,.2,6),CFrame.new(-98,.57,27),Color3.fromRGB(218,217,202),Enum.Material.Concrete)
 P.part(detail,"HighStreetSidewalk",Vector3.new(135,.2,6),CFrame.new(73,.64,66),Color3.fromRGB(218,217,202),Enum.Material.Concrete)
 for _,x in {-130,-90,-50,-10} do P.part(detail,"RoadCentreDash",Vector3.new(8,.1,.35),CFrame.new(x,.72,-46),WHITE,Enum.Material.SmoothPlastic,nil,false) end
 for _,x in {16,49,82,115} do for z=39,45,2 do P.part(detail,"ZebraCrossing",Vector3.new(6,.1,.8),CFrame.new(x,.73,z),WHITE,Enum.Material.SmoothPlastic,nil,false) end end
	 -- Park trees and benches are owned symmetrically by Park.lua; keep only west-lawn trees and Plot 05 roadside bench here.
	 for _,pos in {Vector3.new(-113,0,-25),Vector3.new(-76,0,14),Vector3.new(-49,0,-10)} do
	  P.tree(detail,pos,.85,Color3.fromRGB(77,154,88))
	 end
	 for _,xz in {{-128,22}} do bench(detail,xz[1],xz[2]) end
	 -- Skyline trees are deliberately outside the walkable play district.
 for x=-151,158,15 do
  P.tree(detail,Vector3.new(x,0,-100-(x%3)*3),1.25,Color3.fromRGB(54,123,76))
 end
 for _,o in world.DistantBackdrop:GetChildren() do if o:IsA("BasePart") and o.Name=="WoodedHill" then o.Size=Vector3.new(43,23,30) end end
end
return Polish
