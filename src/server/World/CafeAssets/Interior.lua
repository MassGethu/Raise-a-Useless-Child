--!strict
-- Café-owned furnishings. Native seats provide sitting; all service props are scenery.
local P = require(script.Parent.Parent.Primitives)
local Staff = require(script.Parent.Staff)
local Interior = {}
local CREAM = Color3.fromRGB(255, 240, 207)
local COFFEE = Color3.fromRGB(83, 54, 42)
local SAGE = Color3.fromRGB(111, 139, 105)
local RUST = Color3.fromRGB(191, 103, 76)
local GOLD = Color3.fromRGB(222, 171, 90)
local METAL = Color3.fromRGB(174, 188, 188)

local function box(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, solid: boolean?, material: Enum.Material?, transparency: number?): Part
	local p = P.part(parent, name, size, cf, color, material or Enum.Material.SmoothPlastic, transparency, solid == true)
	p.CanTouch = false
	p.CanQuery = solid == true
	return p
end
local function cylinder(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, solid: boolean?): Part
	local p = P.cylinder(parent, name, size, cf, color, Enum.Material.SmoothPlastic, nil, solid == true)
	p.CanTouch = false
	p.CanQuery = solid == true
	return p
end
local function lettering(p: BasePart, value: string, face: Enum.NormalId?, color: Color3?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "CafeLettering"
	gui.Face = face or Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 45
	gui.LightInfluence = 0
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.9)
	label.Position = UDim2.fromScale(0.03, 0.05)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = color or CREAM
	label.TextScaled = true
	label.Text = value
	label.Parent = gui
end
local function cup(parent: Instance, cf: CFrame, color: Color3)
	cylinder(parent, "Cup", Vector3.new(0.48, 0.6, 0.48), cf * CFrame.new(0, 0.3, 0), color)
	cylinder(parent, "CoffeeSurface", Vector3.new(0.36, 0.035, 0.36), cf * CFrame.new(0, 0.61, 0), COFFEE)
	box(parent, "CupHandle", Vector3.new(0.15, 0.3, 0.22), cf * CFrame.new(0.3, 0.32, 0), color)
end

local function counter(parent: Model, floor: CFrame)
	local root = P.model(parent, "CoffeeCounter")
	local f = floor * CFrame.new(4.5, 0, -9.5)
	box(root, "CounterBase", Vector3.new(16, 2.8, 3), f * CFrame.new(0, 1.4, 0), SAGE, true)
	box(root, "CounterTop", Vector3.new(16.4, 0.3, 3.35), f * CFrame.new(0, 2.95, 0), CREAM, true)
	box(root, "CounterKick", Vector3.new(15.8, 0.3, 0.12), f * CFrame.new(0, 0.22, 1.53), COFFEE)
	for i = -7, 7, 2 do
		box(root, "CounterFluting", Vector3.new(0.09, 2.1, 0.07), f * CFrame.new(i, 1.55, 1.54), CREAM)
	end
	local front = box(root, "CounterIdentity", Vector3.new(8.5, 0.8, 0.08), f * CFrame.new(0, 1.7, 1.61), SAGE)
	lettering(front, "PENCILBROOK CAFÉ")
	-- Customer circulation stops in front; a separate rear passage serves the barista.
	box(root, "BackWorktop", Vector3.new(17.8, 0.25, 1.6), floor * CFrame.new(3.5, 3, -14), COFFEE, true)
	box(root, "BackCabinet", Vector3.new(17.4, 2.7, 1.4), floor * CFrame.new(3.5, 1.35, -14), CREAM, true)
	for _, x in {-3.5, 0, 3.5, 7, 10.5} do
		box(root, "CabinetHandle", Vector3.new(0.5, 0.09, 0.1), floor * CFrame.new(x, 1.5, -13.25), COFFEE)
	end
	Staff.build(root, floor * CFrame.new(2.5, 0, -12) * CFrame.Angles(0, math.pi, 0), "Barista", SAGE)
	local role = box(root, "StaffBadge", Vector3.new(2.2, 0.5, 0.1), floor * CFrame.new(2.5, 6, -12), COFFEE)
	lettering(role, "BARISTA")

	local register = P.model(root, "Register")
	local r = f * CFrame.new(-1.9, 3.1, 0)
	box(register, "CashDrawer", Vector3.new(2.3, 0.4, 1.5), r * CFrame.new(0, 0.2, 0), COFFEE)
	box(register, "RegisterBody", Vector3.new(1.9, 0.65, 1.2), r * CFrame.new(0, 0.7, -0.1), METAL)
	local display = box(register, "RegisterScreen", Vector3.new(1.7, 0.9, 0.16), r * CFrame.new(0, 1.3, 0.28), COFFEE)
	lettering(display, "WELCOME")
	box(register, "Keypad", Vector3.new(1.4, 0.12, 0.55), r * CFrame.new(0, 1.09, 0.75), COFFEE)
	for row = 0, 1 do for n = 0, 3 do
		box(register, "RegisterKey", Vector3.new(0.18, 0.03, 0.16), r * CFrame.new(-0.42 + n * 0.28, 1.17, 0.6 + row * 0.24), CREAM)
	end end

	local machine = P.model(root, "EspressoMachine")
	local e = floor * CFrame.new(9, 3.15, -14)
	box(machine, "MachineBody", Vector3.new(4.5, 1.6, 1.35), e * CFrame.new(0, 0.9, 0), METAL)
	box(machine, "MachineTop", Vector3.new(4.7, 0.2, 1.5), e * CFrame.new(0, 1.8, 0), SAGE)
	box(machine, "MachineFace", Vector3.new(4.1, 0.7, 0.1), e * CFrame.new(0, 1.2, 0.72), COFFEE)
	box(machine, "DripTray", Vector3.new(4.5, 0.15, 1.5), e * CFrame.new(0, 0.15, 0.1), METAL)
	for _, x in {-1, 1} do
		box(machine, "GroupHead", Vector3.new(0.6, 0.25, 0.5), e * CFrame.new(x, 0.8, 0.7), COFFEE)
		box(machine, "Portafilter", Vector3.new(0.16, 0.15, 0.65), e * CFrame.new(x, 0.7, 1), COFFEE)
		cup(machine, e * CFrame.new(x, 0.24, 0.5), CREAM)
	end
	box(machine, "SteamWand", Vector3.new(0.09, 0.7, 0.09), e * CFrame.new(1.95, 0.7, 0.8), METAL)
	for _, x in {-1.8, 0, 1.8} do cup(machine, e * CFrame.new(x, 1.92, 0), CREAM) end
	local grinder = floor * CFrame.new(5.7, 3.15, -14)
	cylinder(root, "Grinder", Vector3.new(0.8, 1.1, 0.8), grinder * CFrame.new(0, 0.55, 0), COFFEE)
	cylinder(root, "BeanHopper", Vector3.new(1.1, 0.8, 1.1), grinder * CFrame.new(0, 1.5, 0), GOLD)

	local pastry = P.model(root, "PastryCase")
	local p = f * CFrame.new(-5.5, 3.1, 0)
	box(pastry, "CaseBase", Vector3.new(4.5, 0.25, 2.4), p * CFrame.new(0, 0.125, 0), COFFEE)
	box(pastry, "CaseShelf", Vector3.new(4.3, 0.09, 2.2), p * CFrame.new(0, 0.95, 0), CREAM)
	for _, side in {-1, 1} do
		box(pastry, "CaseGlassSide", Vector3.new(0.08, 1.9, 2.3), p * CFrame.new(side * 2.2, 1.15, 0), CREAM, false, Enum.Material.Glass, 0.8)
		box(pastry, "CaseUpright", Vector3.new(0.1, 1.9, 0.1), p * CFrame.new(side * 2.2, 1.15, 1.12), GOLD)
	end
	box(pastry, "CaseGlassFront", Vector3.new(4.4, 1.9, 0.08), p * CFrame.new(0, 1.15, 1.1), CREAM, false, Enum.Material.Glass, 0.8)
	box(pastry, "CaseGlassTop", Vector3.new(4.5, 0.09, 2.4), p * CFrame.new(0, 2.1, 0), CREAM, false, Enum.Material.Glass, 0.8)
	for row = 0, 1 do for n = -1, 1 do
		local at = p * CFrame.new(n * 1.25, 0.27 + row * 0.8, 0)
		box(pastry, "PastryPlate", Vector3.new(1.1, 0.07, 1.1), at, CREAM)
		if row == 0 then
			local bun = P.ball(pastry, "GoldenBun", 0.65, at * CFrame.new(0, 0.3, 0), GOLD, Enum.Material.SmoothPlastic, nil, false)
			bun.CanTouch = false; bun.CanQuery = false
		else
			cylinder(pastry, "Cupcake", Vector3.new(0.55, 0.35, 0.55), at * CFrame.new(0, 0.23, 0), RUST)
			local icing = P.ball(pastry, "CupcakeIcing", 0.55, at * CFrame.new(0, 0.48, 0), CREAM, Enum.Material.SmoothPlastic, nil, false)
			icing.CanTouch = false; icing.CanQuery = false
		end
	end end
	local label = box(pastry, "PastryLabel", Vector3.new(3.9, 0.4, 0.08), p * CFrame.new(0, 0.4, 1.16), COFFEE)
	lettering(label, "FRESH BAKES")
	local pickup = box(root, "PickupSign", Vector3.new(3.6, 0.8, 0.1), f * CFrame.new(6.4, 3.55, 1.2), COFFEE)
	lettering(pickup, "PICKUP")
	box(root, "PickupTray", Vector3.new(3.2, 0.08, 1.8), f * CFrame.new(6.4, 3.14, 0), GOLD)
	for _, x in {5.6, 6.7} do cup(root, f * CFrame.new(x, 3.2, 0), CREAM) end
	local napkins = box(root, "NapkinHolder", Vector3.new(0.6, 0.6, 0.6), f * CFrame.new(8, 3.4, 0), COFFEE)
	box(root, "Napkins", Vector3.new(0.5, 0.25, 0.5), napkins.CFrame * CFrame.new(0, 0.34, 0), CREAM)
	local menu = box(root, "MenuBoard", Vector3.new(11, 4.7, 0.15), floor * CFrame.new(-0.4, 7.5, -15.4), COFFEE)
	lettering(menu, "PENCILBROOK CAFÉ\nCOFFEE\nESPRESSO  •  LATTE  •  CAPPUCCINO\nPASTRIES\nGOLDEN BUNS  •  CUPCAKES\nSTAY A WHILE")
end

local function seat(parent: Instance, name: string, cf: CFrame, color: Color3, width: number): Seat
	local s = Instance.new("Seat")
	s.Name = name
	s.Size = Vector3.new(width, 0.3, 1.9)
	s.CFrame = cf * CFrame.new(0, 1.85, 0)
	s.Color = color
	s.Material = Enum.Material.SmoothPlastic
	s.Anchored = true
	s.CanCollide = true
	-- Touch seating can pull a passing R15 avatar out of the circulation aisle.
	s.CanTouch = false
	s.CanQuery = true
	s.TopSurface = Enum.SurfaceType.Smooth
	s.BottomSurface = Enum.SurfaceType.Smooth
	s:SetAttribute("CafeSeat", true)
	s.Parent = parent
	local anchor = Instance.new("Attachment")
	anchor.Name = "SeatPromptAnchor"
	anchor.Position = Vector3.new(0, 0.65, 0)
	anchor.Parent = s
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CafeSitPrompt"
	prompt.ActionText = "Sit"
	prompt.ObjectText = if name == "WindowSeat" then "Window seat" else "Booth seat"
	prompt.MaxActivationDistance = 5
	prompt.RequiresLineOfSight = true
	prompt.HoldDuration = 0
	prompt.Parent = anchor
	prompt.Triggered:Connect(function(player: Player)
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if not humanoid or not root or not root:IsA("BasePart") then return end
		if humanoid.Health <= 0 or humanoid.Sit or s.Occupant then return end
		if (root.Position - s.Position).Magnitude > 5.5 then return end
		s:Sit(humanoid)
	end)
	s:GetPropertyChangedSignal("Occupant"):Connect(function()
		prompt.Enabled = s.Occupant == nil
	end)
	return s
end
local function seating(parent: Model, floor: CFrame)
	local windows = P.model(parent, "WindowSeating")
	for _, side in {-1, 1} do
		local tableFrame = floor * CFrame.new(side * 8.8, 0, 14.35)
		box(windows, "WindowCounter", Vector3.new(7.3, 0.25, 1.6), tableFrame * CFrame.new(0, 2.85, 0), COFFEE, true)
		for _, offset in {-2.6, 2.6} do
			box(windows, "WindowTableLeg", Vector3.new(0.2, 2.72, 1.2), tableFrame * CFrame.new(offset, 1.36, 0), SAGE, true)
		end
		for _, offset in {-1.8, 1.8} do
			local cf = floor * CFrame.new(side * 8.8 + offset, 0, 11.5) * CFrame.Angles(0, math.pi, 0)
			seat(windows, "WindowSeat", cf, SAGE, 2)
			box(windows, "ChairBase", Vector3.new(1.5, 1.6, 1.5), cf * CFrame.new(0, 0.8, 0), COFFEE, true)
			box(windows, "ChairBack", Vector3.new(2, 1.8, 0.2), cf * CFrame.new(0, 2.65, 0.9), SAGE, true)
		end
		cup(windows, tableFrame * CFrame.new(-1.4, 2.98, 0), CREAM)
	end
	local booths = P.model(parent, "BoothSeating")
	for i, z in {4, -7} do
		local booth = P.model(booths, "Booth" .. i)
		-- Leave over 4.6 studs between seat edges and the rear counter.
		local cf = floor * CFrame.new(-11, 0, z)
		box(booth, "BoothTable", Vector3.new(4.9, 0.25, 2.5), cf * CFrame.new(0, 2.85, 0), COFFEE, true)
		box(booth, "TablePedestal", Vector3.new(1.1, 2.7, 1.1), cf * CFrame.new(0, 1.35, 0), SAGE, true)
		for _, side in {-1, 1} do
			local bench = cf * CFrame.new(0, 0, side * 2.8) * CFrame.Angles(0, if side < 0 then math.pi else 0, 0)
			box(booth, "BoothBase", Vector3.new(5.3, 1.6, 1.9), bench * CFrame.new(0, 0.8, 0), COFFEE, true)
			box(booth, "BoothBack", Vector3.new(5.3, 2.3, 0.3), bench * CFrame.new(0, 2.65, 0.95), RUST, true)
			for _, x in {-1.35, 1.35} do seat(booth, "BoothSeat", bench * CFrame.new(x, 0, 0), RUST, 2.55) end
		end
		cup(booth, cf * CFrame.new(-1.4, 2.98, 0), CREAM)
		cup(booth, cf * CFrame.new(1.4, 2.98, 0), CREAM)
	end
end

function Interior.build(parent: Model, floor: CFrame)
	local root = P.model(parent, "CafeInterior")
	counter(root, floor)
	seating(root, floor)
	local mural = box(root, "SocialSign", Vector3.new(0.12, 2.5, 8), floor * CFrame.new(14.3, 6.5, 2), SAGE)
	lettering(mural, "GOOD COFFEE\nBETTER COMPANY", Enum.NormalId.Left)
	for _, z in {-2, 8} do
		local cf = floor * CFrame.new(13.2, 0, z)
		cylinder(root, "PlantPot", Vector3.new(1.4, 1.3, 1.4), cf * CFrame.new(0, 0.65, 0), RUST, true)
		box(root, "PlantStem", Vector3.new(0.13, 1.8, 0.13), cf * CFrame.new(0, 2, 0), COFFEE)
		for _, dx in {-0.4, 0.4} do
			local leaf = P.ball(root, "PlantLeaf", 1.2, cf * CFrame.new(dx, 2.3, 0), SAGE, Enum.Material.SmoothPlastic, nil, false)
			leaf.CanTouch = false; leaf.CanQuery = false
		end
	end
	box(root, "WelcomeMat", Vector3.new(5.4, 0.025, 3), floor * CFrame.new(0, 0.02, 13.5), SAGE)
	for _, x in {-7, 7} do for _, z in {-4, 8} do
		local f = floor * CFrame.new(x, 10.4, z)
		box(root, "PendantStem", Vector3.new(0.1, 0.65, 0.1), f, COFFEE)
		cylinder(root, "PendantShade", Vector3.new(1.6, 0.4, 1.6), f * CFrame.new(0, -0.4, 0), SAGE)
		local glow = cylinder(root, "PendantGlow", Vector3.new(1.4, 0.08, 1.4), f * CFrame.new(0, -0.64, 0), CREAM)
		glow.Material = Enum.Material.Neon
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 231, 187)
		light.Range = 22
		light.Brightness = 0.8
		light.Shadows = false
		light.Parent = glow
	end end
end
return Interior
