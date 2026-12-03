-- Internal to ItemEffects. One scope owns one folder and only the motors it poses.
local Scope = {}
Scope.__index = Scope

local aliases = { RightHand = {"RightLowerArm", "Right Arm"}, LeftHand = {"LeftLowerArm", "Left Arm"}, UpperTorso = {"Torso"} }
local jointAlias = { ["Right Shoulder"]="RightShoulder", ["Left Shoulder"]="LeftShoulder", ["Right Hip"]="RightHip", ["Left Hip"]="LeftHip", RootJoint="Root" }

function Scope.new(model, bounds, itemId, donor)
	local self = setmetatable({model=model, root=model.PrimaryPart, bounds=bounds, donor=donor, joints={}, rest={}}, Scope)
	for _, obj in model:GetDescendants() do
		if obj:IsA("Motor6D") and obj.Part0 and obj.Part1 and obj.Part0:IsDescendantOf(model) and obj.Part1:IsDescendantOf(model) then
			self.joints[jointAlias[obj.Name] or obj.Name] = obj
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "ItemEffect_" .. itemId
	folder.Parent = model
	self.folder = folder
	return self
end

function Scope:body(name)
	local p = self.model:FindFirstChild(name)
	if p and p:IsA("BasePart") then return p end
	for _, alias in aliases[name] or {} do
		p = self.model:FindFirstChild(alias)
		if p and p:IsA("BasePart") then return p end
	end
	return nil
end

function Scope:part(name, size, color, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = name, size, color
	p.Shape, p.Material = shape or Enum.PartType.Block, Enum.Material.SmoothPlastic
	p.Anchored, p.Massless = true, true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CFrame = self.root.CFrame
	p.Parent = self.folder
	return p
end

function Scope:place(part, worldCF)
	part.CFrame = worldCF
end

function Scope:grip(part, mount, localCF)
	-- Keep the weld under the prop, never under the live hand.
	part.CFrame = mount.CFrame * localCF
	local weld = Instance.new("Weld")
	weld.Name, weld.Part0, weld.Part1, weld.C0 = "ItemGrip", mount, part, localCF
	weld.C1 = CFrame.new()
	part.Anchored = false
	weld.Parent = part
	return weld
end

function Scope:pose(name, delta)
	local joint = self.joints[name]
	if not joint or not joint.Parent then return end
	local rest = self.rest[joint]
	if not rest then
		rest = joint.C0
		self.rest[joint] = rest
	end
	joint.C0 = rest * delta
end

function Scope:bounded(worldCF, radius)
	local bounds = self.bounds
	if not bounds or not bounds.Parent then return nil end
	local halfX, halfZ = bounds.Size.X * 0.5 - radius, bounds.Size.Z * 0.5 - radius
	if halfX < 0 or halfZ < 0 then return nil end
	local point = bounds.CFrame:PointToObjectSpace(worldCF.Position)
	local world = bounds.CFrame:PointToWorldSpace(Vector3.new(math.clamp(point.X,-halfX,halfX), point.Y, math.clamp(point.Z,-halfZ,halfZ)))
	return worldCF + (world - worldCF.Position)
end

function Scope:close()
	-- May also run after the model or the individual joint has been destroyed.
	for joint, rest in self.rest do
		if joint.Parent and joint:IsDescendantOf(self.model) then joint.C0 = rest end
	end
	table.clear(self.rest)
	table.clear(self.joints)
	self.folder:Destroy()
end

return Scope
