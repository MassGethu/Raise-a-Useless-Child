--!nonstrict
-- NPC/Walk.lua
-- Bounded, non-yielding motion for an anchored NPC root.
--
-- The Controller owns waypoint selection and writes the returned position to the
-- anchored root. Walk owns only one small movement step and obstruction policy.
-- Set `isObstructed` to a synchronous callback for deterministic tests or custom
-- collision policy. Without it, Walk uses Workspace:Blockcast (or Raycast when
-- Blockcast is unavailable) against the supplied root.
--
-- isObstructed(fromPosition, toPosition) -> boolean
--   true means the candidate segment is obstructed; false means it is clear.
-- A callback error is treated as obstructed. The callback must not yield.

local Walk = {}
Walk.__index = Walk

local DEFAULTS = {
	speed = 7,
	maxStep = 0.5,
	maxDeltaTime = 0.1,
	arrivalDistance = 0.35,
	progressEpsilon = 0.05,
	stallTimeout = 2,
	maxAlternates = 6,
	alternateAngles = {
		math.rad(45),
		math.rad(-45),
		math.rad(90),
		math.rad(-90),
		math.rad(135),
		math.rad(-135),
	},
}

local function positive(value, fallback)
	if type(value) ~= "number" or value ~= value or value <= 0 or value == math.huge then
		return fallback
	end
	return value
end

local function nonNegative(value, fallback)
	if type(value) ~= "number" or value ~= value or value < 0 or value == math.huge then
		return fallback
	end
	return value
end

local function isVector3(value)
	return typeof(value) == "Vector3"
end

local function horizontalUnit(delta)
	local horizontal = Vector3.new(delta.X, 0, delta.Z)
	local magnitude = horizontal.Magnitude
	if magnitude <= 1e-5 then
		return nil
	end
	return horizontal / magnitude
end

local function rotateY(direction, angle)
	local cosine = math.cos(angle)
	local sine = math.sin(angle)
	return Vector3.new(
		direction.X * cosine - direction.Z * sine,
		0,
		direction.X * sine + direction.Z * cosine
	)
end

local function moveCandidate(position, direction, distance)
	return Vector3.new(
		position.X + direction.X * distance,
		position.Y,
		position.Z + direction.Z * distance
	)
end

local function result(position, facing, reason, moved, obstructed, usedAlternate, stalled, distanceMoved, target)
	return {
		position = position,
		facing = facing,
		reason = reason,
		moved = moved,
		obstructed = obstructed,
		usedAlternate = usedAlternate,
		stalled = stalled,
		distanceMoved = distanceMoved,
		target = target,
	}
end

function Walk.new(options)
	options = options or {}

	local self = setmetatable({}, Walk)
	self.speed = positive(options.speed, DEFAULTS.speed)
	self.maxStep = positive(options.maxStep, DEFAULTS.maxStep)
	self.maxDeltaTime = positive(options.maxDeltaTime, DEFAULTS.maxDeltaTime)
	self.arrivalDistance = nonNegative(options.arrivalDistance, DEFAULTS.arrivalDistance)
	self.progressEpsilon = nonNegative(options.progressEpsilon, DEFAULTS.progressEpsilon)
	self.stallTimeout = positive(options.stallTimeout, DEFAULTS.stallTimeout)
	self.maxAlternates = math.max(0, math.floor(tonumber(options.maxAlternates) or DEFAULTS.maxAlternates))
	self.alternateAngles = options.alternateAngles or DEFAULTS.alternateAngles

	self.isObstructed = options.isObstructed
	self.isPositionAllowed = options.isPositionAllowed
	self.root = options.root
	self.rootSize = options.rootSize
	self.raycastParams = options.raycastParams
	self.workspace = options.workspace

	self.elapsed = 0
	self.target = nil
	self.bestDistance = nil
	self.lastProgressAt = 0
	self.stallCount = 0

	return self
end

-- Forget the current route after the Controller drops a waypoint.
-- This does not yield and is safe to call during an update.
function Walk:reset(position, target)
	self.target = target
	self.bestDistance = if isVector3(position) and isVector3(target)
		then (target - position).Magnitude
		else nil
	self.lastProgressAt = self.elapsed
	self.stallCount = 0
end

function Walk:_syncTarget(position, target)
	if not isVector3(self.target) or (target - self.target).Magnitude > 1e-4 then
		self:reset(position, target)
	end
end

function Walk:_allowed(position)
	if type(self.isPositionAllowed) ~= "function" then
		return true
	end

	local ok, allowed = pcall(self.isPositionAllowed, position)
	return ok and allowed == true
end

function Walk:_nativeObstructed(fromPosition, toPosition)
	local direction = toPosition - fromPosition
	if direction.Magnitude <= 1e-5 then
		return false
	end

	local root = self.root
	if typeof(root) ~= "Instance" or not root:IsA("BasePart") then
		-- A missing root is a configuration issue, not a reason to deadlock the
		-- child. Controller still constrains the returned point to its bounds.
		return false
	end

	local world = self.workspace
	if world == nil then
		world = game:GetService("Workspace")
	end

	local params = self.raycastParams
	if params == nil then
		params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { root.Parent or root }
		params.IgnoreWater = true
		self.raycastParams = params
	end

	-- Fixed XZ clearance covers every root heading. Rotating a rectangular cast
	-- per candidate can begin inside a thin wall; Blockcast ignores initial overlap.
	local size = self.rootSize or root.Size
	local width = math.max(size.X, size.Z)
	local footprint = Vector3.new(width, size.Y, width)
	if not self.overlap then
		local overlap = OverlapParams.new()
		overlap.FilterType = params.FilterType
		overlap.FilterDescendantsInstances = params.FilterDescendantsInstances
		overlap.RespectCanCollide = true
		overlap.MaxParts = 1
		self.overlap = overlap
	end
	if #world:GetPartBoundsInBox(CFrame.new(toPosition),footprint,self.overlap) > 0 then return true end
	-- Instances can throw on reading an unavailable member, unlike plain tables.
	local hasBlockcast, blockcast = pcall(function() return world.Blockcast end)
	if hasBlockcast and type(blockcast) == "function" then
		return blockcast(world,CFrame.new(fromPosition),footprint,direction,params) ~= nil
	end
	return world:Raycast(fromPosition,direction,params) ~= nil
end

function Walk:_obstructed(fromPosition, toPosition)
	if type(self.isObstructed) == "function" then
		local ok, blocked = pcall(self.isObstructed, fromPosition, toPosition)
		return not ok or blocked == true
	end
	-- A native query failure must not abort the shared tick or bypass collision.
	-- Treat it like a blocked route so the normal bounded stall handoff still runs.
	local ok, blocked = pcall(self._nativeObstructed, self, fromPosition, toPosition)
	return not ok or blocked == true
end

function Walk:_clear(fromPosition, toPosition)
	return self:_allowed(toPosition) and not self:_obstructed(fromPosition, toPosition)
end

-- Advance at most one bounded step. This function never waits, yields, or
-- selects a new Controller waypoint. A stalled result is the handoff point for
-- Controller to drop the unreachable target and choose another one.
function Walk:step(dt, position, target)
	if type(dt) ~= "number" or dt ~= dt or dt <= 0 or dt == math.huge or not isVector3(position) or not isVector3(target) then
		return result(position, position, "invalid", false, false, false, false, 0, target)
	end

	self.elapsed = self.elapsed + dt
	self:_syncTarget(position, target)

	local delta = target - position
	local distance = delta.Magnitude
	if distance <= self.arrivalDistance then
		self.bestDistance = distance
		self.lastProgressAt = self.elapsed
		return result(position, horizontalUnit(delta) or Vector3.new(0, 0, -1), "arrived", false, false, false, false, 0, target)
	end

	local direction = horizontalUnit(delta)
	if direction == nil then
		local stalled = self.elapsed - self.lastProgressAt >= self.stallTimeout
		if stalled then
			self.lastProgressAt = self.elapsed
			self.stallCount = self.stallCount + 1
		end
		return result(position, Vector3.new(0, 0, -1), if stalled then "stalled" else "blocked", false, true, false, stalled, 0, target)
	end

	-- Clamp both frame time and displacement. A long Heartbeat or a paused
	-- Studio frame can therefore never teleport the anchored root.
	local movementTime = math.min(dt, self.maxDeltaTime)
	local stepDistance = math.min(self.speed * movementTime, self.maxStep, distance)
	local directCandidate = moveCandidate(position, direction, stepDistance)
	local directBlocked = not self:_clear(position, directCandidate)

	local chosen = nil
	local chosenDirection = nil
	local usedAlternate = false

	if not directBlocked then
		chosen = directCandidate
		chosenDirection = direction
	else
		local chosenDistanceToTarget = math.huge
		local alternateCount = math.min(self.maxAlternates, #self.alternateAngles)
		for index = 1, alternateCount do
			local alternateDirection = rotateY(direction, self.alternateAngles[index])
			local alternateCandidate = moveCandidate(position, alternateDirection, stepDistance)
			if self:_clear(position, alternateCandidate) then
				local distanceToTarget = (target - alternateCandidate).Magnitude
				if distanceToTarget < chosenDistanceToTarget then
					chosen = alternateCandidate
					chosenDirection = alternateDirection
					chosenDistanceToTarget = distanceToTarget
				end
			end
		end
		usedAlternate = chosen ~= nil
	end

	if chosen ~= nil and chosenDirection ~= nil then
		local distanceToTarget = (target - chosen).Magnitude
		if self.bestDistance == nil or distanceToTarget <= self.bestDistance - self.progressEpsilon then
			self.bestDistance = distanceToTarget
			self.lastProgressAt = self.elapsed
		end

		if self.elapsed - self.lastProgressAt >= self.stallTimeout then
			return result(position,direction,"stalled",false,true,false,true,0,target)
		end
		return result(
			chosen,
			chosenDirection,
			if usedAlternate then "alternate" else "direct",
			true,
			directBlocked,
			usedAlternate,
			false,
			(chosen - position).Magnitude,
			target
		)
	end

	local stalled = self.elapsed - self.lastProgressAt >= self.stallTimeout
	if stalled then
		self.lastProgressAt = self.elapsed
		self.stallCount = self.stallCount + 1
	end

	return result(
		position,
		direction,
		if stalled then "stalled" else "blocked",
		false,
		true,
		false,
		stalled,
		0,
		target
	)
end

return Walk
