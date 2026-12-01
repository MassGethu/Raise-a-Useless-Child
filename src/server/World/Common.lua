--!strict

-- Shared, side-effect-free Roblox primitive helpers for the world reducer.
-- The helpers only create instances under the supplied parent; they never touch
-- Workspace, Lighting, or other services during require.
local Common = {}

local DEFAULT_MATERIAL = Enum.Material.SmoothPlastic
local DEFAULT_COLOUR = Color3.fromRGB(255, 255, 255)

local function setSmoothSurfaces(part: BasePart)
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
end

function Common.model(parent: Instance, name: string): Model
	assert(parent ~= nil, "Common.model requires a parent")
	assert(type(name) == "string" and name ~= "", "Common.model requires a non-empty name")
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end

function Common.folder(parent: Instance, name: string): Folder
	assert(parent ~= nil, "Common.folder requires a parent")
	assert(type(name) == "string" and name ~= "", "Common.folder requires a non-empty name")
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

function Common.part(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3?,
	material: Enum.Material?,
	transparency: number?,
	collide: boolean?
): Part
	assert(parent ~= nil, "Common.part requires a parent")
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Color = colour or DEFAULT_COLOUR
	part.Material = material or DEFAULT_MATERIAL
	part.Transparency = transparency or 0
	part.CanCollide = if collide == nil then true else collide
	part.Anchored = true
	setSmoothSurfaces(part)
	part.Parent = parent
	return part
end

function Common.wedge(
	parent: Instance,
	name: string,
	size: Vector3,
	frame: CFrame,
	colour: Color3?,
	material: Enum.Material?
): WedgePart
	assert(parent ~= nil, "Common.wedge requires a parent")
	local wedge = Instance.new("WedgePart")
	wedge.Name = name
	wedge.Size = size
	wedge.CFrame = frame
	wedge.Color = colour or DEFAULT_COLOUR
	wedge.Material = material or DEFAULT_MATERIAL
	wedge.CanCollide = true
	wedge.Anchored = true
	setSmoothSurfaces(wedge)
	wedge.Parent = parent
	return wedge
end

function Common.marker(parent: Instance, name: string, size: Vector3, frame: CFrame): Part
	local marker = Common.part(parent, name, size, frame, DEFAULT_COLOUR, DEFAULT_MATERIAL, 1, false)
	marker.CanTouch = false
	marker.CanQuery = false
	return marker
end

function Common.label(
	part: BasePart,
	text: string,
	colour: Color3?,
	maxDistance: number?
): BillboardGui
	assert(part ~= nil, "Common.label requires a BasePart")
	local gui = Instance.new("BillboardGui")
	gui.Name = "WorldLabel"
	gui.Adornee = part
	gui.Size = UDim2.fromOffset(220, 58)
	gui.StudsOffset = Vector3.new(0, 2.4, 0)
	gui.MaxDistance = maxDistance or 120
	gui.AlwaysOnTop = true
	gui.ResetOnSpawn = false
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = colour or DEFAULT_COLOUR
	label.TextStrokeColor3 = Color3.fromRGB(22, 38, 55)
	label.TextStrokeTransparency = 0.12
	label.TextScaled = true
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBlack
	label.Parent = gui
	return gui
end

function Common.panelPrompt(
	part: BasePart,
	name: string,
	panel: string,
	actionText: string,
	objectText: string
): ProximityPrompt
	assert(part ~= nil, "Common.panelPrompt requires a BasePart")
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = name
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.ClickablePrompt = true
	prompt:SetAttribute("UiPanel", panel)
	prompt.Parent = part
	return prompt
end

function Common.segment(
	parent: Instance,
	name: string,
	a: Vector3,
	b: Vector3,
	width: number,
	thickness: number,
	colour: Color3?,
	material: Enum.Material?
): Part
	assert(math.abs(a.Y - b.Y) <= 0.001, "Common.segment endpoints must share Y")
	local direction = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	assert(direction.Magnitude > 0.001, "Common.segment endpoints must differ in XZ")
	local midpoint = (a + b) / 2
	local frame = CFrame.lookAt(midpoint, midpoint + direction, Vector3.new(0, 1, 0))
	return Common.part(parent, name, Vector3.new(width, thickness, direction.Magnitude), frame, colour, material)
end

return Common
