--!strict
-- Explicit construction only. frame origin is the finished floor surface.
local P=require(script.Parent.Parent.Primitives)
local Stock=require(script.Parent.Stock)
local Staff=require(script.Parent.Staff)
local I={}
local WHITE=Color3.fromRGB(255,250,232)
local GOLD=Color3.fromRGB(244,178,53)
local PINK=Color3.fromRGB(234,93,121)
local BLUE=Color3.fromRGB(62,122,172)
local INK=Color3.fromRGB(48,42,55)
local MINT=Color3.fromRGB(100,193,151)

local function box(parent: Instance,name: string,size: Vector3,cf: CFrame,colour: Color3,solid: boolean?): Part
	local p=P.part(parent,name,size,cf,colour,Enum.Material.SmoothPlastic,nil,solid==true)
	p.CanTouch=false;p.CanQuery=solid==true
	return p
end
local function lettering(p: BasePart,text: string,face: Enum.NormalId?,colour: Color3?)
	local gui=Instance.new("SurfaceGui")
	gui.Name="StoreLettering";gui.Face=face or Enum.NormalId.Back
	gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=45
	gui.LightInfluence=0;gui.Parent=p
	local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Size=UDim2.fromScale(1,1)
	l.Font=Enum.Font.GothamBold;l.TextScaled=true;l.TextColor3=colour or WHITE
	l.Text=text;l.Parent=gui
end

local function station(parent: Instance,frame: CFrame,x: number,role: string,colour: Color3): Attachment?
	local m=P.model(parent,role)
	local desk=frame*CFrame.new(x,0,10.5)
	box(m,"CounterBase",Vector3.new(8,2.7,2.2),desk*CFrame.new(0,1.35,0),colour,true)
	box(m,"CounterTop",Vector3.new(8.35,.25,2.5),desk*CFrame.new(0,2.85,0),WHITE)
	local board=box(m,"RoleSign",Vector3.new(6.6,1.05,.12),desk*CFrame.new(0,1.65,1.16),colour:Lerp(INK,.24))
	lettering(board,if role=="Reception" then "RECEPTION  /  ASK US" else "CHECKOUT  /  BUY ITEMS")
	local overhead=box(m,"StationHeader",Vector3.new(7.5,1.1,.16),frame*CFrame.new(x,7.1,10.1),colour)
	lettering(overhead,if role=="Reception" then "WELCOME & HELP" else "PAY HERE")
	Staff.build(m,frame*CFrame.new(x,0,7.7)*CFrame.Angles(0,math.pi,0),if role=="Reception" then "Receptionist" else "Cashier",colour)
	if role=="Reception" then
		box(m,"DesktopStand",Vector3.new(.3,.85,.3),desk*CFrame.new(0,3.45,0),INK)
		box(m,"DesktopMonitor",Vector3.new(2.4,1.55,.2),desk*CFrame.new(0,4.25,0),INK)
		local screen=box(m,"ComputerScreen",Vector3.new(2.12,1.27,.04),desk*CFrame.new(0,4.25,-.13),BLUE)
		lettering(screen,"TOYS\nWELCOME",Enum.NormalId.Front)
		box(m,"Keyboard",Vector3.new(2,.12,.65),desk*CFrame.new(0,3.04,-.75),INK)
		for row=0,2 do for key=0,6 do box(m,"KeyboardKey",Vector3.new(.19,.035,.12),desk*CFrame.new(-.72+key*.24,3.12,-.95+row*.18),WHITE) end end
		box(m,"ComputerTower",Vector3.new(.7,1.5,1.1),desk*CFrame.new(2.7,3.73,0),INK)
		box(m,"Mouse",Vector3.new(.3,.15,.45),desk*CFrame.new(1.5,3.1,-.7),WHITE)
		return nil
	end
	box(m,"RegisterDrawer",Vector3.new(2.25,.45,1.6),desk*CFrame.new(0,3.2,0),INK)
	box(m,"CashRegister",Vector3.new(1.65,.6,1),desk*CFrame.new(0,3.72,-.15),BLUE)
	local display=box(m,"RegisterDisplay",Vector3.new(1.45,.75,.12),desk*CFrame.new(0,4.25,.2),INK)
	lettering(display,"ITEMS\nSHOP")
	box(m,"RegisterKeypad",Vector3.new(1.2,.12,.6),desk*CFrame.new(0,3.94,-.75),WHITE)
	box(m,"Scanner",Vector3.new(.55,.3,.8),desk*CFrame.new(2.6,3.12,.2),INK)
	local queue=box(m,"QueueFloorMark",Vector3.new(4.5,.025,3),frame*CFrame.new(x,.025,14),colour:Lerp(WHITE,.4))
	lettering(queue,"QUEUE HERE",Enum.NormalId.Top,INK)
	local anchor=Instance.new("Attachment")
	anchor.Name="TownPromptAnchor";anchor.Position=Vector3.new(x,3.1,13)
	-- The root anchor host inherits frame; the existing TownPrompt instance moves here.
	local host=box(m,"CheckoutPromptHost",Vector3.new(.15,.15,.15),frame,WHITE)
	host.Transparency=1;anchor.Parent=host
	return anchor
end

local function gondola(parent: Instance,frame: CFrame,x: number,index: number)
	local m=P.model(parent,"StockedAisle"..index)
	local f=frame*CFrame.new(x,0,-3)
	box(m,"AisleCollisionBase",Vector3.new(2.6,.65,12),f*CFrame.new(0,.325,0),WHITE,true)
	box(m,"AisleSpine",Vector3.new(.18,5.7,11.8),f*CFrame.new(0,3,0),if index==1 then BLUE else MINT)
	for row=0,2 do
		local y=.8+row*1.65
		box(m,"Shelf",Vector3.new(2.7,.17,12),f*CFrame.new(0,y,0),WHITE)
		for _,side in {-1,1} do for item=0,4 do
			local cf=f*CFrame.new(side*.72,y+.09,-4.8+item*2.4)*CFrame.Angles(0,if side==1 then -math.pi/2 else math.pi/2,0)
			Stock.build(m,cf,if index==1 then ({"teddy","robot","game"})[row+1] else ({"car","blocks","game"})[row+1],1.1,({PINK,GOLD,MINT,BLUE,WHITE})[item+1])
		end end
	end
	local header=box(m,"AisleHeader",Vector3.new(2.8,.8,.16),f*CFrame.new(0,6.2,6),if index==1 then BLUE else MINT)
	lettering(header,if index==1 then "PLUSH & PLAY" else "BUILD & RACE")
	local endcap=box(m,"AisleEndcap",Vector3.new(2.7,1.2,.12),f*CFrame.new(0,1.5,6.08),GOLD)
	lettering(endcap,if index==1 then "HUGS" else "ZOOM",nil,INK)
end

local function wallStock(parent: Instance,frame: CFrame,side: number)
	local m=P.model(parent,if side<0 then "PlushWall" else "GamesWall")
	local f=frame*CFrame.new(side*13.2,0,-4.5)*CFrame.Angles(0,if side<0 then -math.pi/2 else math.pi/2,0)
	box(m,"WallShelfBase",Vector3.new(20,.4,1.2),f*CFrame.new(0,.2,0),WHITE,true)
	box(m,"Slatwall",Vector3.new(20,6.8,.15),f*CFrame.new(0,3.7,.6),Color3.fromRGB(248,226,204))
	for row=0,2 do
		local y=.9+row*1.7
		box(m,"WallShelf",Vector3.new(20,.18,1.35),f*CFrame.new(0,y,0),WHITE)
		for n=0,5 do Stock.build(m,f*CFrame.new(-8+n*3.2,y+.1,0),if side<0 then ({"teddy","ball","robot"})[row+1] else ({"game","car","blocks"})[row+1],1.05,({PINK,GOLD,MINT,BLUE,WHITE,PINK})[n+1]) end
	end
end

function I.build(parent: Instance,frame: CFrame): Attachment
	local root=P.model(parent,"ToysInterior")
	station(root,frame,-8,"Reception",BLUE)
	local checkout=station(root,frame,8,"Checkout",PINK)
	assert(checkout)
	gondola(root,frame,-6.3,1);gondola(root,frame,6.3,2)
	wallStock(root,frame,-1);wallStock(root,frame,1)
	local feature=P.model(root,"FeaturedDemo")
	box(feature,"FeaturedTableBase",Vector3.new(5.5,1.6,3),frame*CFrame.new(0,.8,-13),MINT,true)
	box(feature,"FeaturedTableTop",Vector3.new(5.8,.2,3.3),frame*CFrame.new(0,1.7,-13),WHITE)
	Stock.build(feature,frame*CFrame.new(-1.7,1.81,-13),"car",1.05)
	Stock.build(feature,frame*CFrame.new(0,1.81,-13),"blocks",1.1)
	Stock.build(feature,frame*CFrame.new(1.7,1.81,-13),"robot",1.05)
	local board=box(feature,"FeaturedLabel",Vector3.new(5.4,.7,.1),frame*CFrame.new(0,1.15,-11.45),MINT)
	lettering(board,"FEATURED  /  TRY THE FUN",nil,INK)
	for _,x in {-9,9} do
		local large=P.model(root,"BigToyDisplay")
		Stock.build(large,frame*CFrame.new(x,0,-14.3),if x<0 then "teddy" else "robot",2)
	end
	local mural=box(root,"PlayRoomMural",Vector3.new(14,2.1,.12),frame*CFrame.new(0,7.5,-17.25),BLUE)
	lettering(mural,"THE PLAY ROOM  /  FIND YOUR FUN")
	for _,x in {-10,10} do
		for n=0,2 do Stock.build(root,frame*CFrame.new(x-2+n*2,2.97,16.6),({"teddy","blocks","car"})[n+1],1.15,({PINK,MINT,GOLD})[n+1]) end
	end
	-- Ceiling lights are visual/environmental only; no per-frame work.
	for _,x in {-7,7} do for _,z in {-10,3} do
		local lamp=box(root,"CeilingLight",Vector3.new(4,.12,1.1),frame*CFrame.new(x,10.7,z),WHITE)
		lamp.Material=Enum.Material.Neon
		local l=Instance.new("PointLight");l.Color=Color3.fromRGB(255,237,204);l.Range=22;l.Brightness=.65;l.Shadows=false;l.Parent=lamp
	end end
	return checkout
end
return I
