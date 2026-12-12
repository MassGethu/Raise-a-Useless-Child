--!strict

local Primitives = {}

function Primitives.part(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = colour
	part.Material = material
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if transparency ~= nil then
		part.Transparency = transparency
	end
	if canCollide ~= nil then
		part.CanCollide = canCollide
	end
	part.Parent = parent
	return part
end

function Primitives.wedge(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Name = name
	wedge.Size = size
	wedge.CFrame = frame
	wedge.Color = colour
	wedge.Material = material
	wedge.Anchored = true
	wedge.TopSurface = Enum.SurfaceType.Smooth
	wedge.BottomSurface = Enum.SurfaceType.Smooth
	if transparency ~= nil then
		wedge.Transparency = transparency
	end
	if canCollide ~= nil then
		wedge.CanCollide = canCollide
	end
	wedge.Parent = parent
	return wedge
end

function Primitives.cylinder(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	-- Public dimensions are world-style diameter/height/diameter. Roblox's
	-- Cylinder length is local X, so swap X/Y before rotating it upright.
	local nativeSize = Vector3.new(size.Y, size.X, size.Z)
	local cylinder = Primitives.part(parent, name, nativeSize, frame * CFrame.Angles(0, 0, math.rad(90)), colour, material, transparency, canCollide)
	cylinder.Shape = Enum.PartType.Cylinder
	return cylinder
end

function Primitives.ball(
	parent: Instance,
	name: string,
	diameter: number,
	frame: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	local ball = Primitives.part(parent, name, Vector3.new(diameter, diameter, diameter), frame, colour, material, transparency, canCollide)
	ball.Shape = Enum.PartType.Ball
	return ball
end

function Primitives.model(parent: Instance, name: string): Model
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

function Primitives.marker(parent: Instance, name: string, size: Vector3, frame: CFrame): Part
	local marker = Primitives.part(parent, name, size, frame, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, 1, false)
	marker.CanTouch = false
	marker.CanQuery = false
	return marker
end

function Primitives.label(adornee: BasePart, text: string, colour: Color3, width: number?, height: number?): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Name = "WorldLabel"
	gui.Adornee = adornee
	gui.CanvasSize = Vector2.new(width or 220, height or 54)
	gui.Face = Enum.NormalId.Front
	gui.LightInfluence = .15
	gui.MaxDistance = if adornee.Name == "HouseUpgradeStation" then 22 else 76
	gui.AlwaysOnTop = false
	gui.Parent = adornee

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Position = UDim2.fromScale(.04, .06)
	label.Size = UDim2.fromScale(.92, .88)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = colour
	label.TextStrokeColor3 = Color3.fromRGB(25, 31, 45)
	label.TextStrokeTransparency = 0.12
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = gui
	return label
end

function Primitives.prompt(parent: Instance, destination: string, objectText: string, actionText: string): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TownPrompt"
	prompt:SetAttribute("TownDestination", destination)
	prompt.ObjectText = objectText
	prompt.ActionText = actionText
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	-- Rooftop signs are visual landmarks, not usable interaction origins.
	-- Anchor the native touch/keyboard prompt at avatar height on the frontage.
	local host = parent
	if parent:IsA("BasePart") then
		local anchor = Instance.new("Attachment")
		anchor.Name = "TownPromptAnchor"
		anchor.Position = parent.CFrame:PointToObjectSpace(Vector3.new(parent.Position.X, 3.5, parent.Position.Z))
		anchor.Parent = parent
		host = anchor
	end
	prompt.Parent = host
	return prompt
end

function Primitives.yardSign(parent: Model, name: string, frame: CFrame, paint: Color3): Part
	local wood = Color3.fromRGB(247,234,212)
	for _,side in {-1,1} do
		Primitives.part(parent,"SignPost",Vector3.new(.35,4,.35),frame*CFrame.new(side*2.65,-.55,.24),wood,Enum.Material.Wood,nil,false)
	end
	Primitives.part(parent,"SignTrim",Vector3.new(7.35,.24,.58),frame*CFrame.new(0,1.4,0),wood,Enum.Material.Wood,nil,false)
	return Primitives.part(parent,name,Vector3.new(7,2.7,.4),frame,paint,Enum.Material.SmoothPlastic,nil,false)
end

function Primitives.tree(parent: Instance, position: Vector3, scale: number, leafColour: Color3)
	local tree = Primitives.model(parent, "Tree")
	Primitives.cylinder(tree, "Trunk", Vector3.new(1.4 * scale, 5 * scale, 1.4 * scale), CFrame.new(position + Vector3.new(0, 2.5 * scale, 0)), Color3.fromRGB(117, 78, 48), Enum.Material.Wood, nil, true)
	Primitives.ball(tree, "Canopy", 7 * scale, CFrame.new(position + Vector3.new(0, 7 * scale, 0)), leafColour, Enum.Material.Grass, nil, true)
	return tree
end

-- Run once before parenting a district or replacement house. Siding,
-- mullions and small props share the shadow of their enclosing shell.
function Primitives.optimizeDetails(model: Instance)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and not part.CanCollide and part.Anchored then
			local size = part.Size
			if math.min(size.X, size.Y, size.Z) < 0.4 then
				part.CastShadow = false
			end
		end
	end
end

return Primitives
