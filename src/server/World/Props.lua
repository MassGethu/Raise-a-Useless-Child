--!strict

-- Source-reproducible props derived from the Suburban Study donor package.
--
-- Props.create(name, options?) returns a fresh anchored Model with a
-- PrimaryPart and a `PropSource` attribute. Nothing here yields or touches
-- Workspace, so it is safe to call at require time or from any service.
--
-- Supported names: "Book", "Blender", "Bench", "Bookshelf", "BrickMailbox".
-- options.primitive = true skips legacy file meshes (the Book) and produces a
-- plain-block fallback; options.anchored = false leaves parts unanchored for
-- welding to a character or NPC.

local PropData = require(script.Parent.PropData)

local Props = {}

Props.NAMES = { "Book", "Blender", "Bench", "Bookshelf", "BrickMailbox" }

export type Options = {
	primitive: boolean?,
	anchored: boolean?,
}

local function vector(values: { number }): Vector3
	return Vector3.new(values[1], values[2], values[3])
end

local function material(name: string): Enum.Material
	local ok, value = pcall(function()
		return (Enum.Material :: any)[name]
	end)
	if ok and value ~= nil then
		return value
	end
	return Enum.Material.SmoothPlastic
end

local function applyMesh(part: BasePart, spec: { [string]: any }, primitive: boolean)
	local kind = spec.kind
	if kind == "SpecialMesh" then
		if primitive then
			return
		end
		local mesh = Instance.new("SpecialMesh")
		local ok = pcall(function()
			mesh.MeshType = (Enum.MeshType :: any)[spec.meshType or "FileMesh"]
		end)
		if not ok then
			mesh.MeshType = Enum.MeshType.FileMesh
		end
		mesh.MeshId = spec.meshId or ""
		mesh.TextureId = spec.textureId or ""
		mesh.Scale = vector(spec.scale)
		mesh.Offset = vector(spec.offset)
		mesh.Parent = part
	elseif kind == "BlockMesh" then
		local mesh = Instance.new("BlockMesh")
		mesh.Scale = vector(spec.scale)
		mesh.Offset = vector(spec.offset)
		mesh.Parent = part
	elseif kind == "CylinderMesh" then
		local mesh = Instance.new("CylinderMesh")
		mesh.Scale = vector(spec.scale)
		mesh.Offset = vector(spec.offset)
		mesh.Parent = part
	end
end

function Props.has(name: string): boolean
	return (PropData :: any)[name] ~= nil
end

function Props.create(name: string, options: Options?): Model
	local spec = (PropData :: any)[name]
	assert(spec ~= nil, "Unknown prop " .. tostring(name))
	local primitive = options ~= nil and options.primitive == true
	local anchored = options == nil or options.anchored ~= false

	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("PropSource", "SuburbanStudy_Donor:108421953981709")
	model:SetAttribute("PropFallback", primitive)

	local root = Instance.new("Part")
	root.Name = "PropRoot"
	root.Size = vector(spec.size)
	root.CFrame = CFrame.new()
	root.Transparency = 1
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.Anchored = anchored
	root.Parent = model
	model.PrimaryPart = root

	for _, partSpec in spec.parts do
		local part: BasePart
		if partSpec.className == "WedgePart" then
			part = Instance.new("WedgePart")
		elseif partSpec.className == "Seat" then
			part = Instance.new("Seat")
		else
			part = Instance.new("Part")
		end
		part.Name = partSpec.name
		part.Size = vector(partSpec.size)
		part.CFrame = CFrame.new(table.unpack(partSpec.cframe))
		part.Color = Color3.fromRGB(partSpec.colour[1], partSpec.colour[2], partSpec.colour[3])
		part.Material = material(partSpec.material)
		part.Transparency = partSpec.transparency
		part.CanCollide = partSpec.canCollide and partSpec.transparency < 1
		part.Anchored = anchored
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		local shape = (partSpec :: any).shape
		if shape ~= nil and part:IsA("Part") then
			pcall(function()
				(part :: Part).Shape = (Enum.PartType :: any)[shape]
			end)
		end
		if partSpec.mesh ~= nil then
			applyMesh(part, partSpec.mesh, primitive)
		end
		if name == "Book" and primitive then
			part.Color = Color3.fromRGB(176, 62, 54)
			part.Material = Enum.Material.SmoothPlastic
		end
		part.Parent = model
		if not anchored then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = root
			weld.Part1 = part
			weld.Parent = part
		end
	end

	return model
end

-- Places a freshly created prop with its bounding-box bottom resting at
-- `frame`, so callers can position props on floors and counters directly.
function Props.place(name: string, parent: Instance, frame: CFrame, options: Options?): Model
	local model = Props.create(name, options)
	local spec = (PropData :: any)[name]
	model:PivotTo(frame * CFrame.new(0, spec.size[2] / 2, 0))
	model.Parent = parent
	return model
end

return Props
