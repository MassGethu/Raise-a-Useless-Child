--!strict

-- Native, presentation-only toy stock for the Toys interior.
-- Every model is positioned from its bottom centre and contains only anchored,
-- non-querying primitive parts. There are no module-load instance side effects.

local Stock = {}

local COLOURS = {
	coral = Color3.fromRGB(244, 117, 105),
	yellow = Color3.fromRGB(255, 211, 92),
	mint = Color3.fromRGB(105, 214, 183),
	blue = Color3.fromRGB(92, 164, 232),
	navy = Color3.fromRGB(43, 64, 104),
	cream = Color3.fromRGB(255, 241, 202),
	brown = Color3.fromRGB(135, 84, 64),
	charcoal = Color3.fromRGB(45, 49, 64),
	white = Color3.fromRGB(247, 250, 245),
	pink = Color3.fromRGB(242, 145, 178),
}

local function scaledOffset(offset: Vector3, scale: number): Vector3
	return Vector3.new(offset.X * scale, offset.Y * scale, offset.Z * scale)
end

local function put(
	model: Model,
	name: string,
	size: Vector3,
	cf: CFrame,
	offset: Vector3,
	scale: number,
	colour: Color3,
	material: Enum.Material,
	shape: Enum.PartType?,
	rotation: CFrame?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size * scale
	part.CFrame = cf * CFrame.new(scaledOffset(offset, scale)) * (rotation or CFrame.new())
	part.Color = colour
	part.Material = material
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if shape ~= nil then
		part.Shape = shape
	end
	part.Parent = model
	return part
end

local function addTitle(box: BasePart, title: string, colour: Color3)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "OriginalTitle"
	surface.Face = Enum.NormalId.Front
	surface.CanvasSize = Vector2.new(320, 96)
	surface.LightInfluence = 0
	surface.Parent = box

	local label = Instance.new("TextLabel")
	label.Name = "Title"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = title
	label.TextColor3 = colour
	label.TextStrokeColor3 = COLOURS.navy
	label.TextStrokeTransparency = 0.15
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = surface
end

local function buildTeddy(model: Model, cf: CFrame, scale: number, primary: Color3)
	local body = put(model, "TeddyBody", Vector3.new(0.72, 0.60, 0.56), cf, Vector3.new(0, 0.34, 0), scale, primary, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "TeddyHead", Vector3.new(0.70, 0.64, 0.62), cf, Vector3.new(0, 0.86, 0), scale, primary, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "LeftEar", Vector3.new(0.27, 0.27, 0.20), cf, Vector3.new(-0.27, 1.14, 0), scale, primary, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "RightEar", Vector3.new(0.27, 0.27, 0.20), cf, Vector3.new(0.27, 1.14, 0), scale, primary, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "Muzzle", Vector3.new(0.34, 0.25, 0.22), cf, Vector3.new(0, 0.76, -0.28), scale, COLOURS.cream, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "LeftEye", Vector3.new(0.10, 0.10, 0.08), cf, Vector3.new(-0.14, 0.98, -0.31), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	put(model, "RightEye", Vector3.new(0.10, 0.10, 0.08), cf, Vector3.new(0.14, 0.98, -0.31), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	put(model, "Nose", Vector3.new(0.10, 0.08, 0.08), cf, Vector3.new(0, 0.78, -0.42), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	put(model, "LeftArm", Vector3.new(0.23, 0.23, 0.23), cf, Vector3.new(-0.45, 0.43, 0), scale, COLOURS.coral, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "RightArm", Vector3.new(0.23, 0.23, 0.23), cf, Vector3.new(0.45, 0.43, 0), scale, COLOURS.coral, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "LeftFoot", Vector3.new(0.24, 0.18, 0.28), cf, Vector3.new(-0.22, 0.10, -0.05), scale, COLOURS.coral, Enum.Material.Fabric, Enum.PartType.Ball)
	put(model, "RightFoot", Vector3.new(0.24, 0.18, 0.28), cf, Vector3.new(0.22, 0.10, -0.05), scale, COLOURS.coral, Enum.Material.Fabric, Enum.PartType.Ball)
	model.PrimaryPart = body
end

local function buildCar(model: Model, cf: CFrame, scale: number, primary: Color3)
	local body = put(model, "CarBody", Vector3.new(0.98, 0.28, 0.56), cf, Vector3.new(0, 0.23, 0), scale, primary, Enum.Material.SmoothPlastic)
	put(model, "Cabin", Vector3.new(0.58, 0.30, 0.45), cf, Vector3.new(0.04, 0.51, 0), scale, COLOURS.yellow, Enum.Material.SmoothPlastic)
	put(model, "Roof", Vector3.new(0.42, 0.08, 0.39), cf, Vector3.new(0.04, 0.70, 0), scale, primary, Enum.Material.SmoothPlastic)
	put(model, "FrontWindowLeft", Vector3.new(0.22, 0.14, 0.025), cf, Vector3.new(-0.14, 0.53, -0.23), scale, COLOURS.blue, Enum.Material.Glass)
	put(model, "FrontWindowRight", Vector3.new(0.22, 0.14, 0.025), cf, Vector3.new(0.17, 0.53, -0.23), scale, COLOURS.blue, Enum.Material.Glass)
	put(model, "LeftFrontWheel", Vector3.new(0.12, 0.25, 0.25), cf, Vector3.new(-0.51, 0.19, -0.18), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	put(model, "LeftRearWheel", Vector3.new(0.12, 0.25, 0.25), cf, Vector3.new(-0.51, 0.19, 0.18), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	put(model, "RightFrontWheel", Vector3.new(0.12, 0.25, 0.25), cf, Vector3.new(0.51, 0.19, -0.18), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	put(model, "RightRearWheel", Vector3.new(0.12, 0.25, 0.25), cf, Vector3.new(0.51, 0.19, 0.18), scale, COLOURS.charcoal, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	put(model, "FrontBumper", Vector3.new(0.88, 0.10, 0.08), cf, Vector3.new(0, 0.18, -0.31), scale, COLOURS.cream, Enum.Material.SmoothPlastic)
	put(model, "RearBumper", Vector3.new(0.88, 0.10, 0.08), cf, Vector3.new(0, 0.18, 0.31), scale, COLOURS.cream, Enum.Material.SmoothPlastic)
	model.PrimaryPart = body
end

local function buildBlocks(model: Model, cf: CFrame, scale: number, primary: Color3)
	local blockColours = { primary, COLOURS.yellow, COLOURS.mint }
	local blockOffsets = {
		Vector3.new(0, 0.14, 0),
		Vector3.new(-0.05, 0.44, 0.01),
		Vector3.new(0.03, 0.74, -0.01),
	}
	local firstBlock: Part? = nil
	for index = 1, 3 do
		local block = put(model, "Block" .. index, Vector3.new(0.62, 0.25, 0.58), cf, blockOffsets[index], scale, blockColours[index], Enum.Material.SmoothPlastic)
		if firstBlock == nil then
			firstBlock = block
		end
	end
	local studOffsets = {
		Vector3.new(-0.16, 0.30, -0.12),
		Vector3.new(0.16, 0.30, 0.12),
		Vector3.new(-0.21, 0.60, 0.10),
		Vector3.new(0.11, 0.60, -0.12),
		Vector3.new(-0.14, 0.90, -0.10),
		Vector3.new(0.15, 0.90, 0.11),
	}
	for index, offset in ipairs(studOffsets) do
		put(model, "Stud" .. index, Vector3.new(0.08, 0.14, 0.14), cf, offset, scale, COLOURS.cream, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	end
	model.PrimaryPart = firstBlock
end

local function buildGame(model: Model, cf: CFrame, scale: number, primary: Color3)
	local box = put(model, "GameBox", Vector3.new(0.86, 0.64, 0.68), cf, Vector3.new(0, 0.35, 0), scale, primary, Enum.Material.SmoothPlastic)
	put(model, "GameLid", Vector3.new(0.90, 0.07, 0.72), cf, Vector3.new(0, 0.705, 0), scale, COLOURS.yellow, Enum.Material.SmoothPlastic)
	put(model, "GameBand", Vector3.new(0.88, 0.13, 0.03), cf, Vector3.new(0, 0.40, -0.35), scale, COLOURS.mint, Enum.Material.SmoothPlastic)
	put(model, "TokenRed", Vector3.new(0.10, 0.12, 0.12), cf, Vector3.new(-0.25, 0.79, -0.12), scale, COLOURS.coral, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "TokenBlue", Vector3.new(0.10, 0.12, 0.12), cf, Vector3.new(-0.06, 0.79, 0.12), scale, COLOURS.blue, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "TokenMint", Vector3.new(0.10, 0.12, 0.12), cf, Vector3.new(0.14, 0.79, -0.11), scale, COLOURS.mint, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "TokenPink", Vector3.new(0.10, 0.12, 0.12), cf, Vector3.new(0.28, 0.79, 0.12), scale, COLOURS.pink, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "GameDie", Vector3.new(0.16, 0.16, 0.16), cf, Vector3.new(0.35, 0.81, -0.12), scale, COLOURS.blue, Enum.Material.SmoothPlastic)
	addTitle(box, "PLAY PALS", COLOURS.cream)
	model.PrimaryPart = box
end

local function buildRobot(model: Model, cf: CFrame, scale: number, primary: Color3)
	local torso = put(model, "RobotTorso", Vector3.new(0.52, 0.42, 0.36), cf, Vector3.new(0, 0.42, 0), scale, primary, Enum.Material.Metal)
	put(model, "RobotHead", Vector3.new(0.45, 0.30, 0.34), cf, Vector3.new(0, 0.86, 0), scale, COLOURS.yellow, Enum.Material.Metal)
	put(model, "LeftEye", Vector3.new(0.09, 0.09, 0.05), cf, Vector3.new(-0.11, 0.89, -0.19), scale, COLOURS.blue, Enum.Material.Neon, Enum.PartType.Ball)
	put(model, "RightEye", Vector3.new(0.09, 0.09, 0.05), cf, Vector3.new(0.11, 0.89, -0.19), scale, COLOURS.blue, Enum.Material.Neon, Enum.PartType.Ball)
	put(model, "ChestPanel", Vector3.new(0.28, 0.15, 0.03), cf, Vector3.new(0, 0.47, -0.20), scale, COLOURS.cream, Enum.Material.SmoothPlastic)
	put(model, "LeftArm", Vector3.new(0.34, 0.12, 0.12), cf, Vector3.new(-0.36, 0.45, 0), scale, COLOURS.mint, Enum.Material.Metal, Enum.PartType.Cylinder)
	put(model, "RightArm", Vector3.new(0.34, 0.12, 0.12), cf, Vector3.new(0.36, 0.45, 0), scale, COLOURS.mint, Enum.Material.Metal, Enum.PartType.Cylinder)
	put(model, "LeftLeg", Vector3.new(0.26, 0.14, 0.14), cf, Vector3.new(-0.15, 0.13, 0), scale, COLOURS.blue, Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "RightLeg", Vector3.new(0.26, 0.14, 0.14), cf, Vector3.new(0.15, 0.13, 0), scale, COLOURS.blue, Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "Antenna", Vector3.new(0.18, 0.08, 0.08), cf, Vector3.new(0, 1.10, 0), scale, COLOURS.charcoal, Enum.Material.Metal, Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90)))
	put(model, "AntennaLight", Vector3.new(0.13, 0.13, 0.13), cf, Vector3.new(0, 1.22, 0), scale, COLOURS.coral, Enum.Material.Neon, Enum.PartType.Ball)
	model.PrimaryPart = torso
end

local function buildBall(model: Model, cf: CFrame, scale: number, primary: Color3)
	local core = put(model, "BallCore", Vector3.new(0.86, 0.86, 0.86), cf, Vector3.new(0, 0.46, 0), scale, primary, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	local spots = {
		Vector3.new(0, 0.72, -0.39),
		Vector3.new(-0.29, 0.53, -0.31),
		Vector3.new(0.29, 0.53, -0.31),
		Vector3.new(0, 0.21, -0.39),
		Vector3.new(0, 0.72, 0.39),
		Vector3.new(-0.29, 0.53, 0.31),
		Vector3.new(0.29, 0.53, 0.31),
		Vector3.new(0, 0.21, 0.39),
	}
	for index, offset in ipairs(spots) do
		local spotColour = if index % 2 == 0 then COLOURS.cream else COLOURS.yellow
		put(model, "Spot" .. index, Vector3.new(0.14, 0.14, 0.08), cf, offset, scale, spotColour, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	model.PrimaryPart = core
end

local BUILDERS = {
	teddy = buildTeddy,
	car = buildCar,
	blocks = buildBlocks,
	game = buildGame,
	robot = buildRobot,
	ball = buildBall,
}

function Stock.build(parent: Instance, cf: CFrame, kind: string, scale: number?, colour: Color3?): Model
	local requestedKind = string.lower(kind)
	local builder = BUILDERS[requestedKind] or BUILDERS.ball
	local finalScale = math.clamp(scale or 1, 0.35, 2)
	local primary = colour or COLOURS.coral

	local model = Instance.new("Model")
	model.Name = "ToyStock_" .. requestedKind
	model:SetAttribute("ToyKind", requestedKind)
	model:SetAttribute("ToyScale", finalScale)
	model.Parent = parent

	builder(model, cf, finalScale, primary)
	return model
end

return Stock
