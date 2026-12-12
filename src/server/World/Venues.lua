--!strict
-- Generic shop bays face local +Z. Art and prompts share the same transform.
local P = require(script.Parent.Primitives)
local D = require(script.Parent.StreetAssets.Details)
local Venues = {}
local v = Vector3.new
local cream = Color3.fromRGB(255,244,211)
local ink = Color3.fromRGB(33,38,64)
local ice = Color3.fromRGB(99,233,247)
local pink = Color3.fromRGB(252,93,169)
local gold = Color3.fromRGB(255,189,73)

function Venues.training(parent: Model, gaming: boolean)
	local location = if gaming then CFrame.new(132,3,-65) else CFrame.new(72,3,-49.5)
	local board = P.part(parent,"TrainingStation",v(4,2.5,.45),location,if gaming then ink else Color3.fromRGB(32,81,76),Enum.Material.Wood)
	D.sign(board,if gaming then "TRAINING\nPRESS START" else "PRACTICE\n7 × 8 = ?",cream)
	for _, side in {-1,1} do
		P.part(parent,"Frame",v(.27,4.5,.55),location*CFrame.new(side*2,-.77,0),gold,Enum.Material.Wood,nil,false)
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PracticePrompt"
	prompt:SetAttribute("CompetitionId",if gaming then "gaming_tournament" else "maths_exam")
	prompt.ActionText = "Practice +3"
	prompt.ObjectText = if gaming then "Next Gaming Tournament" else "Next Maths Exam"
	prompt.KeyboardKeyCode = Enum.KeyCode.T
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = board
end

local function venue(parent: Model, gaming: boolean, frame: CFrame)
	local venueModel = P.model(parent, if gaming then "Arcade" else "Safehome")
	local destination = if gaming then "gaming_tournament" else "defence"
	venueModel:SetAttribute("TownDestination",destination)
	local paint = if gaming then Color3.fromRGB(74,54,122) else Color3.fromRGB(45,108,154)
	local accent = if gaming then pink else gold
	local trim = if gaming then ice else cream
	local function box(name: string, size: Vector3, offset: Vector3, color: Color3, solid: boolean?, mat: Enum.Material?)
		return D.part(venueModel,frame,name,size,offset,color,mat or Enum.Material.SmoothPlastic,solid == true)
	end
	box("Floor",v(30,.6,26),v(0,-.3,0),if gaming then ink else cream,true,Enum.Material.WoodPlanks)
	box("BackWall",v(30,11,.5),v(0,5.5,-12.75),paint,true)
	box("Roof",v(31,.65,27),v(0,11.3,0),ink,true,Enum.Material.Slate)
	box("Ceiling",v(29,.2,25),v(0,10.93,0),cream)
	box("Cornice",v(30.5,.35,26.5),v(0,10.85,0),trim)
	box("Lintel",v(30,2,.6),v(0,10,12.7),paint,true)
	box("Canopy",v(30,.4,3.8),v(0,10.55,14.2),accent)
	for i=-7,7 do
		box("Valance",v(1.98,.8,.3),v(i*2,10,16),if i%2==0 then trim else accent)
	end
	for _, side in {-1,1} do
		box("Wall",v(.5,11,26),v(14.75*side,5.5,0),paint,true)
		box("Sill",v(11,1.5,.7),v(9.5*side,.75,12.7),paint,true)
		local pane = box("Glazing",v(11,7.5,.22),v(9.5*side,5.25,12.7),ice,true,Enum.Material.Glass)
		pane.Transparency = .72
		for _, x in {4,9.5,14.7} do
			box("Mullion",v(.45,9,.7),v(x*side,4.5,12.7),trim)
		end
		box("StripLight",v(.55,.15,19),v(7*side,10.7,0),cream,false,Enum.Material.Neon)
		box("Runner",v(.4,.04,23),v(4*side,.025,0),accent)
		if gaming then
			for i=-1,1 do
				local x,z = side*(9+i*4.3),-9
				local color = if i==0 then ice else pink
				box("Cabinet",v(4,7,3),v(x,3.5,z),ink,true)
				box("Screen",v(3.4,2.6,.2),v(x,4.7,z+1.52),paint)
				box("Controls",v(4,.45,1.4),v(x,3.1,z+2),color)
				box("Stick",v(.17,.65,.17),v(x-.9,3.58,z+2),ink)
				P.ball(venueModel,"Knob",.48,frame*CFrame.new(x-.9,3.98,z+2),color,Enum.Material.Neon,nil,false)
				for j=1,3 do
					box("Button",v(.28,.16,.28),v(x+.3*j,3.4,z+2),cream)
					box("Pixel",v(.45,.45,.08),v(x-2+j,4.3+j%2*.8,z+1.66),color,false,Enum.Material.Neon)
				end
				D.sign(box("Marquee",v(4,.85,.18),v(x,6.53,z+1.55),color),({"RUSH","ORBIT","JUMP"})[i+2],ink)
			end
			for i=1,3 do
				box("Beat",v(.22,i*1.5,.22),v(14.35*side,5,i*2),if i==2 then ice else pink,false,Enum.Material.Neon)
			end
		else
			box("Display",v(6,2,13),v(10*side,1,1),paint,true)
			box("DisplayTop",v(6.4,.32,13.4),v(10*side,2.15,1),gold)
			for i=-1,1 do
				local x,z = 10*side,1+i*4
				box("Lock",v(2.6,1.8,1),v(x,3.2,z),gold)
				box("Keyhole",v(.4,.8,.12),v(x,3.2,z+.51),ink)
				for _, arm in {-1,1} do box("Shackle",v(.28,1.5,.3),v(x+arm*.8,4.55,z),ink) end
				box("ShackleTop",v(1.85,.32,.3),v(x,5.2,z),ink)
			end
		end
	end
	local board = box(if gaming then "ArcadeSign" else "StoreSign",v(23,3.3,.7),v(0,12.8,12.85),ink)
	D.sign(board,if gaming then "NEON ARCADE" else "SAFEHOME",trim)
	P.prompt(board,destination,if gaming then "Gaming Tournament" else "Safehome",if gaming then "View" else "Open")
	if gaming then
		Venues.training(venueModel,true)
		box("Controller",v(10,3.6,2),v(0,16,12.7),ink)
		for _, x in {-4,4} do P.ball(venueModel,"Grip",4,frame*CFrame.new(x,15.6,12.7),ink,Enum.Material.SmoothPlastic,nil,false) end
		for _, size in {v(.5,2,.2),v(2,.5,.2)} do box("DPad",size,v(-3.5,16,14.7),ice,false,Enum.Material.Neon) end
		for i=1,4 do
			local angle = i*math.pi/2
			P.ball(venueModel,"Button",.63,frame*CFrame.new(3.5+math.cos(angle)*.85,16+math.sin(angle)*.85,14.65),pink,Enum.Material.Neon,nil,false)
		end
	else
		box("ServiceCounter",v(12,3,3),v(0,1.5,-8),paint,true)
		box("CounterTop",v(12.5,.35,3.5),v(0,3.15,-8),gold)
		D.sign(box("ServiceMenu",v(23,4,.4),v(0,6.5,-12.2),ink),"DOOR LOCK   /   GUARD DOG   /   SHIELD\nShield clears active disruption",cream)
		box("Approach",v(12,.35,5),v(0,-.175,15.5),cream,true,Enum.Material.Concrete)
	end
end

function Venues.arcade(parent: Model)
	venue(parent,true,CFrame.new(132,.6,-60))
end

function Venues.safehome(parent: Model)
	venue(parent,false,CFrame.new(55,.74,86.5)*CFrame.Angles(0,math.pi,0))
end

return Venues
