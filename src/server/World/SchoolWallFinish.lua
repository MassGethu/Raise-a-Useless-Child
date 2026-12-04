--!strict
-- The paper replaces the inner 0.1 studs of the wall, not the air in the room.
-- Brick backing and paper meet at a butt joint. Their combined physical envelope
-- is exactly that of the original wall. No decal, floating liner, or raised trim.
local P = require(script.Parent.Primitives)
local Finish = {}
local depth = 0.10
local skirting = Color3.fromRGB(104,110,113)
local ash = Color3.fromRGB(189,193,193)
local chalk = Color3.fromRGB(240,239,234)
local rule = Color3.fromRGB(144,151,152)
local linen = Color3.fromRGB(246,245,241)

-- Global world-space heights keep the stripe level across separate brick piers,
-- internal partitions, both orientations of corner, and all door reveals.
local function bands(y0: number, y1: number, emit: (number,number,Color3,string)->())
	for _,floor in {2.0,14.5} do
		local cuts = {floor,floor+0.34,floor+2.37,floor+2.45,floor+2.56,floor+2.64,if floor==2.0 then 14.5 else 30}
		local colors = {skirting,ash,rule,chalk,rule,linen}
		local names = {"Base","Ash","LowerRule","Border","UpperRule","Linen"}
		for i=1,#colors do
			local a,b=math.max(y0,cuts[i]),math.min(y1,cuts[i+1])
			if b-a>0.001 then emit(a,b,colors[i],names[i]) end
		end
	end
end

local function piece(model: Instance, n: string, size: Vector3, pos: Vector3, color: Color3, mat: Enum.Material): Part
	local p=P.part(model,n,size,CFrame.new(pos),color,mat,nil,true)
	p.CanTouch=false
	return p
end

-- inward is a horizontal unit normal; clipped spans hide paper at an exposed exterior corner.
local function face(p: BasePart, inward: Vector3, clipLo: number?, clipHi: number?)
	local sz,pos=p.Size,p.Position
	local alongX=inward.Z~=0
	local span=if alongX then sz.X else sz.Z
	local mid=if alongX then pos.X else pos.Z
	local thick=if alongX then sz.Z else sz.X
	local outerLo,outerHi=mid-span/2,mid+span/2
	local lo,hi=math.max(outerLo,clipLo or outerLo),math.min(outerHi,clipHi or outerHi)
	local srcMat,srcColor=p.Material,p.Color
	local f=P.model(p.Parent :: Instance,p.Name.."Finish")
	local shell=pos+inward*((thick-depth)/2)
	local function sliver(a: number,b: number,bot: number,top: number,col: Color3,n: string,mat: Enum.Material)
		if b-a<0.001 then return end
		local v=if alongX then Vector3.new(b-a,top-bot,depth) else Vector3.new(depth,top-bot,b-a)
		local c=if alongX then Vector3.new((a+b)/2,(bot+top)/2,shell.Z) else Vector3.new(shell.X,(bot+top)/2,(a+b)/2)
		piece(f,n,v,c,col,mat)
	end
	p.Size=if alongX then Vector3.new(sz.X,sz.Y,thick-depth) else Vector3.new(thick-depth,sz.Y,sz.Z)
	p.CFrame=CFrame.new(pos-inward*(depth/2))
	local bot,top=pos.Y-sz.Y/2,pos.Y+sz.Y/2
	sliver(outerLo,lo,bot,top,srcColor,"BrickReturn",srcMat)
	sliver(hi,outerHi,bot,top,srcColor,"BrickReturn",srcMat)
	bands(bot,top,function(a,b,c,n) sliver(lo,hi,a,b,c,"Paper"..n,Enum.Material.SmoothPlastic) end)
end

-- Partition faces and the narrow jamb ends get the same color at the same level.
-- Use solid slices here: a doorway cannot acquire a new collision lip or a skin across its opening.
local function partition(p: BasePart)
	local sz,pos=p.Size,p.Position
	local parent=p.Parent :: Instance
	local name=p.Name
	local f=P.model(parent,name.."Finish")
	bands(pos.Y-sz.Y/2,pos.Y+sz.Y/2,function(a,b,c,n)
		piece(f,"Paper"..n,Vector3.new(sz.X,b-a,sz.Z),Vector3.new(pos.X,(a+b)/2,pos.Z),c,Enum.Material.SmoothPlastic)
	end)
	p:Destroy()
end

function Finish.apply(school: Model)
	local ext=school:FindFirstChild("ExteriorShell") :: Model
	local west,east=14+0.575,112-0.575
	for _,wall in ext:GetChildren() do
		if wall:IsA("Model") then
			local u: Vector3?=nil
			if string.find(wall.Name,"Front") then u=Vector3.new(0,0,-1)
			elseif string.find(wall.Name,"Back") then u=Vector3.new(0,0,1)
			elseif wall.Name=="LeftOuterWall" then u=Vector3.new(1,0,0)
			elseif wall.Name=="RightOuterWall" then u=Vector3.new(-1,0,0) end
			if u then
				for _,p in wall:GetChildren() do
					if p:IsA("BasePart") and p.Material==Enum.Material.Brick then
						if u.Z~=0 then face(p,u,west,east) else face(p,u) end
					end
				end
			end
		elseif wall:IsA("BasePart") and (wall.Name=="CenterUpperLeft" or wall.Name=="CenterUpperRight") then
			face(wall,Vector3.new(if wall.Name=="CenterUpperLeft" then 1 else -1,0,0))
		end
	end
	local entrance=school:FindFirstChild("EntrancePavilion") :: Model
	for _,p in entrance:GetChildren() do
		if p:IsA("BasePart") and (string.find(p.Name,"^PorticoWall") or string.find(p.Name,"^PorticoHeader")) then
			if p.Name=="PorticoWallLeft" or p.Name=="PorticoWallRight" then
				-- Wrap the deep entrance jamb up to the outer door frame, while keeping the street face brick.
				local dir=if p.Name=="PorticoWallLeft" then 1 else -1
				local sz,pos=p.Size,p.Position
				local x=pos.X+dir*(sz.X-depth)/2
				p.Size=Vector3.new(sz.X-depth,sz.Y,sz.Z)
				p.CFrame=CFrame.new(pos-Vector3.new(dir*depth/2,0,0))
				local f=P.model(entrance,"PortalReturn")
				bands(pos.Y-sz.Y/2,pos.Y+sz.Y/2,function(a,b,c,n)
					piece(f,"Paper"..n,Vector3.new(depth,b-a,sz.Z-depth),Vector3.new(x,(a+b)/2,pos.Z-depth/2),c,Enum.Material.SmoothPlastic)
				end)
				piece(f,"OuterBrickEdge",Vector3.new(depth,sz.Y,depth),Vector3.new(x,pos.Y,pos.Z+(sz.Z-depth)/2),p.Color,p.Material)
			elseif p.Name=="PorticoHeaderLow" then
				local sz,pos=p.Size,p.Position
				local f=P.model(entrance,"PortalSoffit")
				p.Size=Vector3.new(sz.X,sz.Y-depth,sz.Z)
				p.CFrame=CFrame.new(pos+Vector3.new(0,depth/2,0))
				piece(f,"PaperLinen",Vector3.new(sz.X,depth,sz.Z-depth),Vector3.new(pos.X,pos.Y-(sz.Y-depth)/2,pos.Z-depth/2),linen,Enum.Material.SmoothPlastic)
				piece(f,"OuterBrickEdge",Vector3.new(sz.X,depth,depth),Vector3.new(pos.X,pos.Y-(sz.Y-depth)/2,pos.Z+(sz.Z-depth)/2),p.Color,p.Material)
			end
			face(p,Vector3.new(0,0,-1))
		end
	end
	local interior=school:FindFirstChild("Interior") :: Model
	for _,room in interior:GetChildren() do
		if string.find(room.Name,"^Partitions_") then
			for _,p in room:GetChildren() do if p:IsA("BasePart") then partition(p) end end
		end
	end
end
return Finish
