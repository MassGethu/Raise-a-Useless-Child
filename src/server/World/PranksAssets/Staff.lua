--!strict
-- Original static Pranks R15 staff. Adapted from Toys tip 780f28f native rig pattern.
-- No NPCService coupling, assets, require-time effects or scheduled work.
local P=require(script.Parent.Parent.Primitives)
local Staff={}
local SKIN=Color3.fromRGB(227,174,132)
local INK=Color3.fromRGB(45,49,65)

function Staff.build(parent: Instance, feet: CFrame, role: string, shirt: Color3): Model
	local model=P.model(parent,role.."NPC")
	model:SetAttribute("StaffRole",role)
	model:SetAttribute("DecorativeStaff",true)
	local skin=if role=="PrankAdvisor" then Color3.fromRGB(158,105,74) else SKIN
	local root=feet*CFrame.new(0,3,0)
	local parts: {[string]: BasePart}={}
	local function body(name: string,size: Vector3,offset: Vector3,colour: Color3): BasePart
		local p=P.part(model,name,size,root*CFrame.new(offset),colour,Enum.Material.SmoothPlastic,nil,false)
		p.CanTouch=false;p.CanQuery=false
		parts[name]=p
		return p
	end
	local hrp=body("HumanoidRootPart",Vector3.new(2,2,1),Vector3.zero,INK)
	hrp.Transparency=1;model.PrimaryPart=hrp
	body("LowerTorso",Vector3.new(2,.6,1),Vector3.new(0,-.7,0),INK)
	body("UpperTorso",Vector3.new(2,1.4,1),Vector3.new(0,.3,0),shirt)
	local head=body("Head",Vector3.new(1.35,1.3,1.2),Vector3.new(0,1.65,0),skin)
	for _,side in {"Left","Right"} do
		local x=if side=="Left" then -1.5 else 1.5
		body(side.."UpperArm",Vector3.new(1,1,1),Vector3.new(x,.3,0),shirt)
		body(side.."LowerArm",Vector3.new(1,.75,1),Vector3.new(x,-.575,0),skin)
		body(side.."Hand",Vector3.new(1,.25,1),Vector3.new(x,-1.075,0),skin)
		local lx=if side=="Left" then -.5 else .5
		body(side.."UpperLeg",Vector3.new(1,1,1),Vector3.new(lx,-1.5,0),INK)
		body(side.."LowerLeg",Vector3.new(1,.75,1),Vector3.new(lx,-2.375,0),INK)
		body(side.."Foot",Vector3.new(1,.25,1.25),Vector3.new(lx,-2.875,-.1),Color3.fromRGB(236,230,211))
	end
	local function joint(name: string,a: string,b: string)
		local motor=Instance.new("Motor6D")
		motor.Name=name;motor.Part0=parts[a];motor.Part1=parts[b]
		motor.C0=parts[a].CFrame:ToObjectSpace(parts[b].CFrame)
		motor.C1=CFrame.identity;motor.Parent=parts[b]
	end
	joint("Root","HumanoidRootPart","LowerTorso")
	joint("Waist","LowerTorso","UpperTorso")
	joint("Neck","UpperTorso","Head")
	for _,side in {"Left","Right"} do
		joint(side.."Shoulder","UpperTorso",side.."UpperArm")
		joint(side.."Elbow",side.."UpperArm",side.."LowerArm")
		joint(side.."Wrist",side.."LowerArm",side.."Hand")
		joint(side.."Hip","LowerTorso",side.."UpperLeg")
		joint(side.."Knee",side.."UpperLeg",side.."LowerLeg")
		joint(side.."Ankle",side.."LowerLeg",side.."Foot")
	end
	local humanoid=Instance.new("Humanoid")
	humanoid.RigType=Enum.HumanoidRigType.R15
	humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.RequiresNeck=false;humanoid.BreakJointsOnDeath=false
	humanoid.WalkSpeed=0;humanoid.AutoRotate=false
	pcall(function() humanoid.EvaluateStateMachine=false end)
	humanoid.Parent=model
	Instance.new("Animator").Parent=humanoid
	local function detail(name: string,size: Vector3,cf: CFrame,colour: Color3)
		local p=P.part(model,name,size,cf,colour,Enum.Material.SmoothPlastic,nil,false)
		p.CanTouch=false;p.CanQuery=false
	end
	for _,x in {-.3,.3} do detail("Eye",Vector3.new(.13,.17,.07),head.CFrame*CFrame.new(x,.12,-.64),INK) end
	detail("Smile",Vector3.new(.35,.08,.07),head.CFrame*CFrame.new(0,-.28,-.64),INK)
	detail("HairCap",Vector3.new(1.42,.4,1.3),head.CFrame*CFrame.new(0,.55,.03),if role=="PrankAdvisor" then Color3.fromRGB(39,29,53) else Color3.fromRGB(128,67,46))
	detail("Apron",Vector3.new(1.65,1.6,.08),root*CFrame.new(0,-.12,-.55),Color3.fromRGB(255,230,176))
	detail("NameBadge",Vector3.new(.62,.28,.09),root*CFrame.new(-.35,.5,-.61),shirt)
	if role=="PrankAdvisor" then
		for _,x in {-.3,.3} do detail("NoveltyFrames",Vector3.new(.49,.36,.09),head.CFrame*CFrame.new(x,.12,-.69),Color3.fromRGB(244,191,78)) end
		for _,x in {-.3,.3} do detail("ClearLens",Vector3.new(.31,.2,.04),head.CFrame*CFrame.new(x,.12,-.75),INK) end
	else
		detail("CashierCap",Vector3.new(1.6,.25,1.5),head.CFrame*CFrame.new(0,.77,0),shirt)
		detail("CapBrim",Vector3.new(1.6,.12,.6),head.CFrame*CFrame.new(0,.68,-.7),Color3.fromRGB(255,230,176))
	end
	return model
end
return Staff
