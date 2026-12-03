--!strict
-- Shared palette and construction helpers for Pencilbrook School interior.
-- Primary palette & materials follow the St. Bede Academy corridor reference.

local P = require(script.Parent.Parent.Primitives)

local Shared = {}

-- St. Bede corridor + Burges reception + Dougherty Valley + Roosevelt library palette
Shared.BRICK = Color3.fromRGB(177, 83, 72)
Shared.TERRAZZO_BASE = Color3.fromRGB(236, 229, 214)
Shared.TERRAZZO_BAND = Color3.fromRGB(198, 188, 170)
Shared.TERRAZZO_INLAY = Color3.fromRGB(118, 126, 138)
Shared.WALL_PLASTER = Color3.fromRGB(246, 242, 232)
Shared.WAINSCOT = Color3.fromRGB(218, 210, 194)
Shared.CEILING = Color3.fromRGB(242, 240, 234)
Shared.WOOD_FRAME = Color3.fromRGB(168, 118, 72)
Shared.WOOD_DARK = Color3.fromRGB(114, 76, 46)
Shared.WOOD_LIGHT = Color3.fromRGB(198, 154, 106)
Shared.LOCKER_STEEL = Color3.fromRGB(58, 82, 114)
Shared.LOCKER_DARK = Color3.fromRGB(38, 52, 74)
Shared.COVE_BASE = Color3.fromRGB(52, 56, 64)
Shared.WHITE = Color3.fromRGB(252, 250, 245)
Shared.INK = Color3.fromRGB(34, 40, 52)
Shared.CHROME = Color3.fromRGB(204, 210, 218)
Shared.SCREEN_BLUE = Color3.fromRGB(86, 174, 228)
Shared.GLASS = Color3.fromRGB(154, 212, 234)
Shared.ROOSEVELT_YELLOW = Color3.fromRGB(246, 200, 48)
Shared.ROOSEVELT_CARPET = Color3.fromRGB(114, 134, 152)
Shared.ACCENT_BLUE = Color3.fromRGB(54, 96, 158)
Shared.ACCENT_GOLD = Color3.fromRGB(234, 188, 66)

Shared.FLOOR_Y = 0.9

function Shared.box(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	return P.part(parent, name, size, cf, colour, material, transparency, canCollide)
end

function Shared.trim(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	colour: Color3,
	material: Enum.Material?,
	transparency: number?
): Part
	return P.part(parent, name, size, cf, colour, material or Enum.Material.SmoothPlastic, transparency, false)
end

function Shared.surfaceText(
	part: BasePart,
	face: Enum.NormalId,
	text: string,
	textColor: Color3,
	pixelsPerStud: number,
	strokeColor: Color3?,
	alignment: Enum.TextXAlignment?
): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "InteriorText"
	gui.Face = face
	gui.LightInfluence = 0
	gui.AlwaysOnTop = false
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.86)
	label.Position = UDim2.fromScale(0.04, 0.07)
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = textColor
	label.TextScaled = true
	label.TextWrapped = true
	if alignment then
		label.TextXAlignment = alignment
	end
	if strokeColor then
		label.TextStrokeColor3 = strokeColor
		label.TextStrokeTransparency = 0.55
	end
	label.Parent = gui
	return gui
end

function Shared.addLinearLight(parent: Instance, pos: Vector3, size: Vector3, range: number, brightness: number)
	local housing = Shared.trim(parent, "LightHousing", size + Vector3.new(0.24, 0.08, 0.24), CFrame.new(pos + Vector3.new(0, 0.06, 0)), Shared.CHROME, Enum.Material.Metal)
	local panel = Shared.trim(parent, "LightPanel", size, CFrame.new(pos), Color3.fromRGB(255, 250, 238), Enum.Material.Neon)
	local pt = Instance.new("PointLight")
	pt.Color = Color3.fromRGB(255, 248, 232)
	pt.Brightness = brightness
	pt.Range = range
	pt.Shadows = true
	pt.Parent = panel
	return housing, panel
end

-- Warm St. Bede natural wood door frame spanning an open doorway along the X-normal plane (facing +/-X).
function Shared.addWoodDoorFrame(parent: Instance, x: number, zCenter: number, openWidth: number, openHeight: number, plaqueText: string, plaqueFace: Enum.NormalId)
	local m = P.model(parent, "WoodDoorFrame")
	local y0 = Shared.FLOOR_Y
	local jambThick = 0.34
	local depth = 0.92
	Shared.trim(m, "JambSouth", Vector3.new(depth, openHeight, jambThick), CFrame.new(x, y0 + openHeight * 0.5, zCenter + openWidth * 0.5), Shared.WOOD_FRAME, Enum.Material.Wood)
	Shared.trim(m, "JambNorth", Vector3.new(depth, openHeight, jambThick), CFrame.new(x, y0 + openHeight * 0.5, zCenter - openWidth * 0.5), Shared.WOOD_FRAME, Enum.Material.Wood)
	Shared.trim(m, "Header", Vector3.new(depth, 0.38, openWidth + jambThick * 2), CFrame.new(x, y0 + openHeight + 0.19, zCenter), Shared.WOOD_FRAME, Enum.Material.Wood)

	-- Room signage plaque mounted cleanly on the corridor side of the transom header
	local offsetX = if plaqueFace == Enum.NormalId.Right then 0.5 else -0.5
	local plaque = Shared.trim(m, "RoomPlaque", Vector3.new(0.14, 1.05, 4.6), CFrame.new(x + offsetX, y0 + openHeight + 1.15, zCenter), Shared.LOCKER_STEEL)
	Shared.surfaceText(plaque, plaqueFace, plaqueText, Shared.WHITE, 48, Shared.INK)
end

return Shared
