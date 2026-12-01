--!strict

-- Placement is intentionally a small, synchronous helper.  The World service owns
-- plot claiming and passes a contract-shaped plot record into place().
--
-- Marker convention: PlayerSpawn's top face is the walkable floor.  The marker's
-- rotation supplies spawn yaw; its thickness is not treated as avatar clearance.
-- R15 note: respawn can briefly produce a Model without HumanoidRootPart or with
-- incomplete body parts.  Those calls return false and are retried by lifecycle
-- code after the character is complete.

local Placement = {}

local MIN_CLEARANCE = 0.5
local MAX_CLEARANCE = 16
local MAX_AVATAR_DIMENSION = 64
local MAX_BOUNDS_DIMENSION = 4096
local MIN_HORIZONTAL_MAGNITUDE = 0.001
local BOUNDS_EPSILON = 0.05
local OVERLAP_PADDING = 0.08
local MAX_SUPPORT_VARIANCE = 2
local MAX_FLOAT_ABOVE_FLOOR = 4
local MAX_OFFSET = 4
local MAX_OVERLAP_PARTS = 128

local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < 1e6
end

local function isFiniteVector3(value: any): boolean
	return typeof(value) == "Vector3"
		and isFiniteNumber(value.X)
		and isFiniteNumber(value.Y)
		and isFiniteNumber(value.Z)
end

local function isFiniteCFrame(value: any): boolean
	if typeof(value) ~= "CFrame" then
		return false
	end
	local position = value.Position
	local look = value.LookVector
	return isFiniteVector3(position) and isFiniteVector3(look)
end

local function isBasePart(value: any): boolean
	return typeof(value) == "Instance" and value:IsA("BasePart")
end

local function clamp(value: number, minimum: number, maximum: number): number
	return math.max(minimum, math.min(maximum, value))
end

local function getHumanoid(character: Model): Humanoid?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		local named = character:FindFirstChild("Humanoid")
		if named ~= nil and named:IsA("Humanoid") then
			humanoid = named
		end
	end
	return humanoid
end

local function addExcluded(excluded: { Instance }, value: any)
	if typeof(value) == "Instance" then
		table.insert(excluded, value)
	end
end

local function isExcludedPart(part: Instance, excluded: { Instance }, character: Model): boolean
	for _, instance in ipairs(excluded) do
		if part == instance then
			return true
		end
	end
	local ok, descendant = pcall(function()
		return part:IsDescendantOf(character)
	end)
	return ok and descendant
end

local function makeOverlapParams(excluded: { Instance }): OverlapParams?
	local ok, params = pcall(function()
		return OverlapParams.new()
	end)
	if not ok or params == nil then
		return nil
	end

	local configured = pcall(function()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = excluded
		params.MaxParts = MAX_OVERLAP_PARTS
		-- RespectCanCollide is available in current Roblox servers.  Keep the
		-- assignment guarded so the helper remains usable in older test doubles.
		params.RespectCanCollide = true
	end)
	if not configured then
		return nil
	end
	return params
end

local function makeRaycastParams(excluded: { Instance }): RaycastParams?
	local ok, params = pcall(function()
		return RaycastParams.new()
	end)
	if not ok or params == nil then
		return nil
	end

	local configured = pcall(function()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = excluded
		params.RespectCanCollide = true
	end)
	if not configured then
		return nil
	end
	return params
end

local function boxCorners(boxCFrame: CFrame, boxSize: Vector3): { Vector3 }
	local half = boxSize * 0.5
	local corners = {}
	for _, x in ipairs({ -half.X, half.X }) do
		for _, y in ipairs({ -half.Y, half.Y }) do
			for _, z in ipairs({ -half.Z, half.Z }) do
				table.insert(corners, boxCFrame:PointToWorldSpace(Vector3.new(x, y, z)))
			end
		end
	end
	return corners
end

local function isInsideBounds(bounds: BasePart, boxCFrame: CFrame, boxSize: Vector3): boolean
	local boundsSize = bounds.Size
	if not isFiniteVector3(boundsSize)
		or boundsSize.X <= 0
		or boundsSize.Z <= 0
		or boundsSize.X > MAX_BOUNDS_DIMENSION
		or boundsSize.Z > MAX_BOUNDS_DIMENSION
	then
		return false
	end

	local halfX = boundsSize.X * 0.5 + BOUNDS_EPSILON
	local halfZ = boundsSize.Z * 0.5 + BOUNDS_EPSILON
	for _, worldPoint in ipairs(boxCorners(boxCFrame, boxSize)) do
		local localPoint = bounds.CFrame:PointToObjectSpace(worldPoint)
		if math.abs(localPoint.X) > halfX or math.abs(localPoint.Z) > halfZ then
			return false
		end
	end
	return true
end

local function boxVerticalExtents(boxCFrame: CFrame, boxSize: Vector3): (number, number)
	local minimum = math.huge
	local maximum = -math.huge
	for _, point in ipairs(boxCorners(boxCFrame, boxSize)) do
		minimum = math.min(minimum, point.Y)
		maximum = math.max(maximum, point.Y)
	end
	return minimum, maximum
end

local function isLivingCharacter(character: any): (Humanoid?, BasePart?)
	if typeof(character) ~= "Instance" or not character:IsA("Model") then
		return nil, nil
	end
	local humanoid = getHumanoid(character)
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or not isBasePart(root) then
		return nil, nil
	end
	if not isFiniteNumber(humanoid.Health) or humanoid.Health <= 0 then
		return nil, nil
	end
	return humanoid, root :: BasePart
end

local function getAvatarGeometry(character: Model, humanoid: Humanoid, root: BasePart): (CFrame?, Vector3?, number?)
	local ok, boundingCFrame, boundingSize = pcall(function()
		return character:GetBoundingBox()
	end)
	if not ok or not isFiniteCFrame(boundingCFrame) or not isFiniteVector3(boundingSize) then
		return nil, nil, nil
	end
	if boundingSize.X <= 0
		or boundingSize.Y <= 0
		or boundingSize.Z <= 0
		or boundingSize.X > MAX_AVATAR_DIMENSION
		or boundingSize.Y > MAX_AVATAR_DIMENSION
		or boundingSize.Z > MAX_AVATAR_DIMENSION
	then
		return nil, nil, nil
	end

	local rootPosition = root.Position
	local rootSize = root.Size
	if not isFiniteVector3(rootPosition) or not isFiniteVector3(rootSize) or rootSize.Y <= 0 then
		return nil, nil, nil
	end

	local hipHeight = humanoid.HipHeight
	if not isFiniteNumber(hipHeight) or hipHeight < 0 or hipHeight > MAX_CLEARANCE then
		return nil, nil, nil
	end
	-- The actual box is authoritative where available.  HipHeight plus half
	-- the root part is a conservative lower bound for incomplete R15 poses.
	hipHeight = clamp(hipHeight, MIN_CLEARANCE, MAX_CLEARANCE)
	local bboxBottom = boundingCFrame.Position.Y - boundingSize.Y * 0.5
	local bboxClearance = rootPosition.Y - bboxBottom
	if not isFiniteNumber(bboxClearance) then
		return nil, nil, nil
	end
	local clearance = math.max(bboxClearance, hipHeight + rootSize.Y * 0.5, MIN_CLEARANCE)
	if not isFiniteNumber(clearance) or clearance > MAX_CLEARANCE then
		return nil, nil, nil
	end
	return boundingCFrame, boundingSize, clearance
end

local function isSupported(
	boxCFrame: CFrame,
	boxSize: Vector3,
	floorY: number,
	playerSpawn: BasePart,
	character: Model,
	excluded: { Instance }
): (boolean, Instance?)
	local minimumY, maximumY = boxVerticalExtents(boxCFrame, boxSize)
	if not isFiniteNumber(minimumY) or not isFiniteNumber(maximumY) or maximumY < minimumY then
		return false, nil
	end
	if minimumY < floorY - MAX_SUPPORT_VARIANCE or minimumY > floorY + MAX_FLOAT_ABOVE_FLOOR then
		return false, nil
	end

	local raycastParams = makeRaycastParams(excluded)
	if raycastParams == nil then
		return false, nil
	end
	local origin = Vector3.new(boxCFrame.Position.X, maximumY + 0.5, boxCFrame.Position.Z)
	local direction = Vector3.new(0, -(maximumY - floorY + MAX_SUPPORT_VARIANCE + 1), 0)
	local ok, result = pcall(function()
		return workspace:Raycast(origin, direction, raycastParams)
	end)
	if not ok then
		return false, nil
	end
	if result == nil then
		-- Invisible spawn markers are not support. Never place an avatar over void.
		return false, nil
	end
	if result.Position == nil or not isFiniteVector3(result.Position) then
		return false, nil
	end
	if result.Position.Y > floorY + MAX_SUPPORT_VARIANCE
		or result.Position.Y < floorY - MAX_SUPPORT_VARIANCE
	then
		return false, nil
	end
	if result.Instance ~= playerSpawn and result.Instance.CanCollide == false then
		return false, nil
	end
	return true, result.Instance
end

local function hasBlockingOverlap(
	boxCFrame: CFrame,
	boxSize: Vector3,
	character: Model,
	excluded: { Instance },
	support: Instance?
): boolean
	local queryExcluded = table.clone(excluded)
	if support ~= nil then
		table.insert(queryExcluded, support)
	end
	local params = makeOverlapParams(queryExcluded)
	if params == nil then
		return true
	end

	-- Keep horizontal safety padding, but trim vertical contact tolerance so
	-- coplanar ground parts do not count as obstacles at the avatar's feet.
	local querySize = Vector3.new(boxSize.X + OVERLAP_PADDING, math.max(0.01, boxSize.Y - OVERLAP_PADDING), boxSize.Z + OVERLAP_PADDING)
	local ok, parts = pcall(function()
		return workspace:GetPartBoundsInBox(boxCFrame, querySize, params)
	end)
	if not ok or type(parts) ~= "table" then
		return true
	end
	for _, part in ipairs(parts) do
		if typeof(part) == "Instance" and isBasePart(part) then
			if not isExcludedPart(part, queryExcluded, character) and part.CanCollide ~= false then
				return true
			end
		end
	end
	return false
end

local function makeCandidateOffsets(forward: Vector3, bounds: BasePart, avatarSize: Vector3): { Vector3 }
	local right = Vector3.new(forward.Z, 0, -forward.X)
	local minimumSpan = math.min(bounds.Size.X, bounds.Size.Z)
	local step = clamp(math.max(avatarSize.X, avatarSize.Z) * 0.5 + 0.5, 1, MAX_OFFSET)
	local radius = clamp(minimumSpan * 0.25, 0, MAX_OFFSET)
	step = math.min(step, math.max(radius, 0))
	if step <= 0 then
		return { Vector3.zero }
	end

	local diagonal = (right + forward)
	if diagonal.Magnitude > MIN_HORIZONTAL_MAGNITUDE then
		diagonal = diagonal.Unit * step
	else
		diagonal = Vector3.zero
	end
	return {
		Vector3.zero,
		right * step,
		-right * step,
		forward * step,
		-forward * step,
		diagonal,
		-diagonal,
		Vector3.new(diagonal.X, 0, -diagonal.Z),
		Vector3.new(-diagonal.X, 0, diagonal.Z),
		right * radius,
		-right * radius,
		forward * radius,
		-forward * radius,
	}
end

function Placement.place(plot: any, character: any): boolean
	if type(plot) ~= "table" then
		return false
	end

	local playerSpawn = plot.playerSpawn
	local bounds = plot.bounds
	if not isBasePart(playerSpawn) or not isBasePart(bounds) then
		return false
	end
	if not isFiniteCFrame(playerSpawn.CFrame)
		or not isFiniteCFrame(bounds.CFrame)
		or not isFiniteVector3(playerSpawn.Size)
		or playerSpawn.Size.X <= 0
		or playerSpawn.Size.Y <= 0
		or playerSpawn.Size.Z <= 0
		or playerSpawn.Size.X > MAX_BOUNDS_DIMENSION
		or playerSpawn.Size.Y > MAX_BOUNDS_DIMENSION
		or playerSpawn.Size.Z > MAX_BOUNDS_DIMENSION
	then
		return false
	end

	local humanoid, root = isLivingCharacter(character)
	if humanoid == nil or root == nil then
		return false
	end
	local boundingCFrame, boundingSize, clearance = getAvatarGeometry(character :: Model, humanoid, root)
	if boundingCFrame == nil or boundingSize == nil or clearance == nil then
		return false
	end

	local floorY = playerSpawn.Position.Y + playerSpawn.Size.Y * 0.5
	if not isFiniteNumber(floorY) then
		return false
	end
	local look = playerSpawn.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if not isFiniteVector3(flatLook) or flatLook.Magnitude < MIN_HORIZONTAL_MAGNITUDE then
		return false
	end
	local forward = flatLook.Unit
	local yaw = math.atan2(forward.X, forward.Z)
	if not isFiniteNumber(yaw) then
		return false
	end

	local currentRootCFrame = root.CFrame
	local currentPivot = character:GetPivot()
	if not isFiniteCFrame(currentRootCFrame) or not isFiniteCFrame(currentPivot) then
		return false
	end

	local excluded = {}
	addExcluded(excluded, character)
	addExcluded(excluded, playerSpawn)
	addExcluded(excluded, plot.childSpawn)
	addExcluded(excluded, bounds)

	local offsets = makeCandidateOffsets(forward, bounds, boundingSize)
	for _, offset in ipairs(offsets) do
		local candidatePosition = Vector3.new(
			playerSpawn.Position.X + offset.X,
			floorY + clearance,
			playerSpawn.Position.Z + offset.Z
		)
		if isFiniteVector3(candidatePosition) then
			local targetRoot = CFrame.lookAt(candidatePosition, candidatePosition + forward, Vector3.yAxis)
			local transform = targetRoot * currentRootCFrame:Inverse()
			local targetBoxCFrame = transform * boundingCFrame
			if isFiniteCFrame(targetBoxCFrame)
				and isInsideBounds(bounds, targetBoxCFrame, boundingSize)
			then
				local supported, support = isSupported(
					targetBoxCFrame,
					boundingSize,
					floorY,
					playerSpawn,
					character :: Model,
					excluded
				)
				if supported and not hasBlockingOverlap(targetBoxCFrame, boundingSize, character :: Model, excluded, support) then
					local pivoted = pcall(function()
						character:PivotTo(transform * currentPivot)
					end)
					if pivoted then
						-- Clear the root assembly after PivotTo so stale motion from a
						-- previous spawn cannot immediately carry the avatar away.
						pcall(function()
							root.AssemblyLinearVelocity = Vector3.zero
							root.AssemblyAngularVelocity = Vector3.zero
						end)
						return true
					end
				end
			end
		end
	end
	return false
end

return Placement
