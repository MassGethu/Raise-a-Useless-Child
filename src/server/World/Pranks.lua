--!strict
-- Independent Pranks expansion. No dependency on the Toys review branch.
-- Invoked explicitly after Civic/Polish by Builder; existing gameplay stays owned
-- by the client shop and server economy/multiplayer services.
local P = require(script.Parent.Primitives)
local Interior = require(script.Parent.PranksAssets.Interior)
local Stock = require(script.Parent.PranksAssets.Stock)
local Pranks = {}

-- South-side envelope keeps the original high street and park road untouched.
-- Finished floor is level with the public sidewalk; local +Z faces the road.
local FLOOR = CFrame.new(121, .74, 91.5) * CFrame.Angles(0, math.pi, 0)
local PURPLE = Color3.fromRGB(137, 88, 180)
local PLUM = Color3.fromRGB(85, 43, 100)
local CREAM = Color3.fromRGB(255, 240, 207)
local GOLD = Color3.fromRGB(242, 187, 66)
local MINT = Color3.fromRGB(108, 199, 165)

local function part(parent: Instance, name: string, size: Vector3, offset: Vector3, colour: Color3, solid: boolean?, material: Enum.Material?, transparency: number?): Part
	local p = P.part(parent, name, size, FLOOR * CFrame.new(offset), colour, material or Enum.Material.SmoothPlastic, transparency, solid == true)
	p.CanTouch = false
	p.CanQuery = solid == true
	return p
end
local function text(p: BasePart, value: string, colour: Color3?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PranksFacadeLettering"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = p
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.TextColor3 = colour or CREAM
	l.Text = value
	l.Parent = gui
end

local function shell(stage: Model): Attachment
	part(stage, "StoreFloor", Vector3.new(30.5, .3, 36.1), Vector3.new(0, -.15, 0), Color3.fromRGB(213, 196, 182), true, Enum.Material.Concrete)
	part(stage, "StoreBackProxy", Vector3.new(30.5, 10.8, .55), Vector3.new(0, 5.4, -17.775), PLUM, true)
	for _, side in {-1, 1} do
		part(stage, if side < 0 then "StoreSideProxyLeft" else "StoreSideProxyRight", Vector3.new(.75, 10.8, 35.55), Vector3.new(side * 14.875, 5.4, 0), PURPLE, true)
		part(stage, "InteriorSkirting", Vector3.new(.12, .6, 35), Vector3.new(side * 14.44, .3, 0), CREAM)
		part(stage, "FrontPlinth", Vector3.new(11.4, 1.2, .55), Vector3.new(side * 8.8, .6, 17.75), PLUM, true)
		local glass = part(stage, if side < 0 then "LeftDisplayGlass" else "RightDisplayGlass", Vector3.new(10.1, 7.1, .12), Vector3.new(side * 8.8, 4.75, 17.56), Color3.fromRGB(182, 205, 217), true, Enum.Material.Glass, .72)
		glass.CastShadow = false
		for _, y in {1.2, 8.3} do
			part(stage, "CreamWindowRail", Vector3.new(11, .25, .3), Vector3.new(side * 8.8, y, 17.78), CREAM)
		end
		for _, dx in {-5.3, 0, 5.3} do
			part(stage, "WindowMullion", Vector3.new(.22, 7.3, .28), Vector3.new(side * 8.8 + dx, 4.75, 17.78), CREAM)
		end
		part(stage, "WindowTransom", Vector3.new(10.5, .2, .3), Vector3.new(side * 8.8, 6.9, 17.78), CREAM)
		part(stage, "CornerPilaster", Vector3.new(.65, 10.4, .7), Vector3.new(side * 14.35, 5.2, 17.65), CREAM)
		part(stage, "DoorJamb", Vector3.new(.32, 8.8, .4), Vector3.new(side * 3.1, 4.4, 17.7), CREAM)
	end
	part(stage, "DoorHeader", Vector3.new(6.5, .35, .4), Vector3.new(0, 8.8, 17.7), CREAM)
	-- Open leaf is presentation only and stays outside the six-stud walking gap.
	local door = part(stage, "OpenDoor", Vector3.new(3.2, 8, .14), Vector3.new(4.2, 4.1, 16.7), MINT, false, Enum.Material.Glass, .65)
	door.CFrame *= CFrame.Angles(0, math.rad(-34), 0)
	part(stage, "DoorHandle", Vector3.new(.15, .5, .15), Vector3.new(3.15, 4.2, 16.5), GOLD)
	part(stage, "FrontFascia", Vector3.new(29.5, 1.9, .7), Vector3.new(0, 9.75, 17.65), PLUM)
	part(stage, "AwningCanopy", Vector3.new(30.2, .3, 3), Vector3.new(0, 10.95, 18.65), PURPLE)
	for n = -7, 7 do
		local colour = if n % 2 == 0 then CREAM else PLUM
		part(stage, "AwningTopStripe", Vector3.new(2, .05, 3), Vector3.new(n * 2, 11.13, 18.65), colour)
		part(stage, "AwningValanceStripe", Vector3.new(1.97, .85, .18), Vector3.new(n * 2, 10.6, 20.1), colour)
	end
	part(stage, "StoreCornice", Vector3.new(31.1, .6, 36.7), Vector3.new(0, 11.5, 0), CREAM, true)
	part(stage, "SignFrame", Vector3.new(23.5, 3.1, .3), Vector3.new(0, 13.1, 17.05), CREAM)
	local board = part(stage, "StoreSign", Vector3.new(22.8, 2.55, .38), Vector3.new(0, 13.1, 17.25), PLUM)
	text(board, "PRANKS")
	local sub = part(stage, "ShopTagline", Vector3.new(24, .65, .1), Vector3.new(0, 9.65, 18.05), PLUM)
	text(sub, "BAD IDEAS. GREAT SERVICE.")
	part(stage, "MascotPlinth", Vector3.new(5, 2.5, 4.6), Vector3.new(4, 13.06, 12.8), PLUM)
	Stock.build(stage, FLOOR * CFrame.new(4, 14.31, 12.8) * CFrame.Angles(0, math.pi, 0), "jack", 2.4)
	for _, x in {-8, -5} do
		local block = part(stage, "RooftopConfettiBlock", Vector3.new(2.2, 2.2, 2.2), Vector3.new(x, 12.9, 15.4), if x < -6 then GOLD else MINT)
		text(block, if x < -6 then "?" else "!")
	end
	-- This local apron only overlays the flush public surface; no route is moved.
	local approach = P.part(stage, "PranksApproach", Vector3.new(12, .3, 5.5), CFrame.new(121, .59, 71.75), CREAM, Enum.Material.Concrete, nil, true)
	approach.CanTouch = false
	return Interior.build(stage, FLOOR)
end

function Pranks.rebuild(store: Model)
	assert(store:IsA("Model"), "Pranks.rebuild expects a store Model")
	local originalPrompt: ProximityPrompt? = nil
	for _, d in store:GetDescendants() do
		if d:IsA("ProximityPrompt") and d.Name == "TownPrompt" then
			originalPrompt = d
			break
		end
	end
	local stage = Instance.new("Model")
	stage.Name = "PranksBuildStage"
	-- Build before attaching, so an incomplete stage cannot replace the old shop.
	local anchor = shell(stage)
	if originalPrompt then
		originalPrompt.Parent = anchor
	else
		local fallback = Instance.new("ProximityPrompt")
		fallback.Name = "TownPrompt"
		fallback.ObjectText = "PRANKS"
		fallback.ActionText = "Open"
		fallback.MaxActivationDistance = 12
		fallback.RequiresLineOfSight = false
		fallback:SetAttribute("TownDestination", "sabotage")
		fallback.Parent = anchor
	end
	for _, child in store:GetChildren() do child:Destroy() end
	for _, child in stage:GetChildren() do child.Parent = store end
	stage:Destroy()
	store:SetAttribute("InteriorWidth", 29)
	store:SetAttribute("InteriorDepth", 35)
	store:SetAttribute("InteriorFloorArea", 1015)
	store:SetAttribute("InteriorStyle", "PranksPurplePlum")
end
return Pranks
