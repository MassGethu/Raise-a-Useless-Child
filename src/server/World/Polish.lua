--!strict
-- Original native art only. No runtime asset loading or donor script execution.
local P = require(script.Parent.Primitives)
local Polish = {}
local WHITE=Color3.fromRGB(251,245,226)
local DARK=Color3.fromRGB(42,51,66)
local function bench(parent: Instance, x: number,z: number)
 local m=P.model(parent,"ParkBench")
 P.part(m,"Seat",Vector3.new(6,.4,1.8),CFrame.new(x,1.8,z),Color3.fromRGB(153,103,62),Enum.Material.WoodPlanks)
 P.part(m,"Back",Vector3.new(6,1.8,.3),CFrame.new(x,2.6,z+.8),Color3.fromRGB(153,103,62),Enum.Material.WoodPlanks)
 for _,dx in {-2.2,2.2} do P.part(m,"Leg",Vector3.new(.3,1.8,1.5),CFrame.new(x+dx,.9,z),DARK,Enum.Material.Metal) end
end
function Polish.apply(world: Model)
 local detail=P.model(world,"ReferenceDetail")
 -- Add repeated native details after assembling the primary layout.
 for _,plot in world.Plots:GetChildren() do
  local id=plot:GetAttribute("PlotId") :: number
  local centre=plot.Lot.Position
  local frame=CFrame.new(centre.X,0,centre.Z)*CFrame.Angles(0,if id<=4 then math.pi else 0,0)
  -- Houses owns the complete exterior; only yard/path details remain here.
  P.part(plot,"FrontWalk",Vector3.new(6,.12,12),frame*CFrame.new(0,.56,-9),Color3.fromRGB(227,215,186),Enum.Material.Concrete,nil,false)
  P.tree(detail,Vector3.new(centre.X-18.5,0,centre.Z+1),.85,Color3.fromRGB(76,150,85))
 end
 -- Paths connect the west homes and the high street without mandatory pond crossing.
 P.part(detail,"NorthwestStreet",Vector3.new(198,.2,14),CFrame.new(-110,.56,-46),Color3.fromRGB(68,75,86),Enum.Material.Asphalt)
 P.part(detail,"NorthSidewalk",Vector3.new(198,.25,5),CFrame.new(-110,.62,-55),Color3.fromRGB(218,217,202),Enum.Material.Concrete)
 P.part(detail,"SouthwestWalk",Vector3.new(198,.2,6),CFrame.new(-110,.57,27),Color3.fromRGB(218,217,202),Enum.Material.Concrete)
 P.part(detail,"HighStreetSidewalk",Vector3.new(135,.2,6),CFrame.new(73,.64,66),Color3.fromRGB(218,217,202),Enum.Material.Concrete)
 for _,x in {-186,-143,-100,-57} do P.part(detail,"RoadCentreDash",Vector3.new(8,.1,.35),CFrame.new(x,.72,-46),WHITE,Enum.Material.SmoothPlastic,nil,false) end
 for _,x in {16,49,82,115} do for z=39,45,2 do P.part(detail,"ZebraCrossing",Vector3.new(6,.1,.8),CFrame.new(x,.73,z),WHITE,Enum.Material.SmoothPlastic,nil,false) end end
	 -- Park trees and benches are owned symmetrically by Park.lua; keep only west-lawn trees and Plot 05 roadside bench here.
	 for _,pos in {Vector3.new(-89,0,-23),Vector3.new(-151,0,-25),Vector3.new(-46,0,-17)} do
	  P.tree(detail,pos,.85,Color3.fromRGB(77,154,88))
	 end
	 for _,xz in {{-118,19}} do bench(detail,xz[1],xz[2]) end
end
return Polish
