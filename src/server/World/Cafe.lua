--!strict
-- Native Café scenery and seats only. No purchases, buffs, currency, or shared UI.
local P = require(script.Parent.Primitives)
local Interior = require(script.Parent.CafeAssets.Interior)
local Cafe = {}
local FLOOR = CFrame.new(88, 0.74, 89.5) * CFrame.Angles(0, math.pi, 0)
local CREAM = Color3.fromRGB(255, 240, 207)
local TERRACOTTA = Color3.fromRGB(220, 149, 91)
local COFFEE = Color3.fromRGB(83, 54, 42)
local SAGE = Color3.fromRGB(111, 139, 105)

local function box(parent: Instance, name: string, size: Vector3, at: Vector3, color: Color3, collidable: boolean?, material: Enum.Material?, transparency: number?): Part
	local p = P.part(parent, name, size, FLOOR * CFrame.new(at), color, material or Enum.Material.SmoothPlastic, transparency, collidable == true)
	p.CanTouch = false
	p.CanQuery = collidable == true
	return p
end

local function text(p: BasePart, value: string)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "CafeLettering"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 45
	gui.LightInfluence = 0
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.96, 0.9)
	label.Position = UDim2.fromScale(0.02, 0.05)
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = CREAM
	label.TextScaled = true
	label.Text = value
	label.Parent = gui
end

local function shell(stage: Model)
	box(stage, "CafeFloor", Vector3.new(30.5, 0.3, 32.1), Vector3.new(0, -0.15, 0), Color3.fromRGB(188, 156, 125), true, Enum.Material.WoodPlanks)
	box(stage, "BackWall", Vector3.new(30.5, 10.8, 0.55), Vector3.new(0, 5.4, -15.775), CREAM, true)
	for _, side in {-1, 1} do
		box(stage, "SideWall", Vector3.new(0.75, 10.8, 31.55), Vector3.new(side * 14.875, 5.4, 0), TERRACOTTA, true)
		box(stage, "WallFinish", Vector3.new(0.08, 10.2, 30.7), Vector3.new(side * 14.45, 5.4, 0), CREAM)
		box(stage, "Skirting", Vector3.new(0.12, 0.6, 31), Vector3.new(side * 14.38, 0.3, 0), COFFEE)
		box(stage, "WindowPlinth", Vector3.new(11.4, 1.2, 0.55), Vector3.new(side * 8.8, 0.6, 15.75), TERRACOTTA, true)
		local pane = box(stage, "DisplayGlass", Vector3.new(10.6, 7.1, 0.12), Vector3.new(side * 8.8, 4.75, 15.75), Color3.fromRGB(186, 221, 221), true, Enum.Material.Glass, 0.76)
		pane.CastShadow = false
		for _, y in {1.2, 8.3} do
			box(stage, "WindowRail", Vector3.new(11.1, 0.22, 0.3), Vector3.new(side * 8.8, y, 15.78), CREAM)
		end
		for _, dx in {-5.35, 0, 5.35} do
			box(stage, "WindowMullion", Vector3.new(0.2, 7.3, 0.28), Vector3.new(side * 8.8 + dx, 4.75, 15.78), CREAM)
		end
		box(stage, "CornerPilaster", Vector3.new(0.65, 10.5, 0.7), Vector3.new(side * 14.3, 5.25, 15.7), CREAM)
		box(stage, "DoorJamb", Vector3.new(0.3, 8.8, 0.45), Vector3.new(side * 3.1, 4.4, 15.75), COFFEE)
	end
	box(stage, "DoorHeader", Vector3.new(6.5, 0.35, 0.45), Vector3.new(0, 8.8, 15.75), COFFEE)
	-- The open leaf stays outside the six-stud gap and does not collide.
	local leaf = box(stage, "OpenDoor", Vector3.new(3, 8.2, 0.12), Vector3.new(4.6, 4.2, 14.6), SAGE, false, Enum.Material.Glass, 0.65)
	leaf.CFrame *= CFrame.Angles(0, math.rad(-60), 0)
	box(stage, "DoorHandle", Vector3.new(0.14, 0.6, 0.14), Vector3.new(3.9, 4.2, 14), COFFEE)
	box(stage, "FrontFascia", Vector3.new(29.5, 1.8, 0.7), Vector3.new(0, 9.7, 15.7), TERRACOTTA)
	box(stage, "RoofCornice", Vector3.new(31.1, 0.6, 32.7), Vector3.new(0, 11.5, 0), CREAM, true)
	box(stage, "Awning", Vector3.new(29, 0.3, 3.8), Vector3.new(0, 10.9, 17.2), TERRACOTTA)
	for n = -6, 6 do
		local color = if n % 2 == 0 then CREAM else TERRACOTTA
		box(stage, "AwningStripe", Vector3.new(2.14, 0.05, 3.8), Vector3.new(n * 2.15, 11.08, 17.2), color)
		box(stage, "AwningValanceStripe", Vector3.new(2.12, 0.8, 0.16), Vector3.new(n * 2.15, 10.55, 19.08), color)
	end
	box(stage, "SignFrame", Vector3.new(23.5, 3.1, 0.3), Vector3.new(0, 13.1, 15.1), CREAM)
	local sign = box(stage, "StoreSign", Vector3.new(22.8, 2.55, 0.38), Vector3.new(0, 13.1, 15.3), COFFEE)
	text(sign, "CAFÉ")
	local tagline = box(stage, "Tagline", Vector3.new(24, 0.7, 0.1), Vector3.new(0, 9.6, 16.1), TERRACOTTA)
	text(tagline, "COFFEE • PASTRIES • GOOD COMPANY")
	local welcome = box(stage, "WelcomeSign", Vector3.new(2.5, 1, 0.1), Vector3.new(-4.5, 5.7, 15.9), SAGE)
	text(welcome, "COME IN")
	local apron = P.part(stage, "CafeApproach", Vector3.new(12, 0.3, 5.5), CFrame.new(88, 0.59, 71.75), CREAM, Enum.Material.Concrete, nil, true)
	apron.CanTouch = false
end

function Cafe.rebuild(store: Model)
	assert(store:IsA("Model"), "Cafe.rebuild expects the existing Café Model")
	local stage = Instance.new("Model")
	stage.Name = "CafeBuildStage"
	shell(stage)
	Interior.build(stage, FLOOR)
	-- Retain the original cup, coffee, and handle shapes from Polish.
	for _, item in store:GetChildren() do
		if item:IsA("BasePart") and (item.Name == "RooftopCup" or item.Name == "Coffee" or item.Name == "CupHandle") then
			local clone = item:Clone()
			clone.CFrame += Vector3.new(0, -1.1, 19.5)
			clone.CanCollide = false
			clone.CanTouch = false
			clone.CanQuery = false
			clone.Parent = stage
		end
	end
	for _, item in store:GetChildren() do item:Destroy() end
	for _, item in stage:GetChildren() do item.Parent = store end
	stage:Destroy()
	store:SetAttribute("InteriorStyle", "CafeCreamCoffeeSage")
	store:SetAttribute("InteriorWidth", 29)
	store:SetAttribute("InteriorDepth", 31)
	store:SetAttribute("EntranceClearWidth", 5.9)
	store:SetAttribute("SocialSpace", true)
end

return Cafe
