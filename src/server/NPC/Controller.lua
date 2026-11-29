--!nonstrict
-- NPC/Controller.lua
-- One instance per spawned child: picks activities, moves the rig inside the
-- plot bounds, plays reactions, ages temporary effects and reports growth.
--
-- Everything here is synchronous and non-yielding. Time is advanced only by
-- update(dt), so DevTests can step a child deterministically in Studio Edit
-- mode without a running Heartbeat.

local Activities = require(script.Parent.Activities)
local Reactions = require(script.Parent.Reactions)
local Rig = require(script.Parent.Rig)
local StateMachine = require(script.Parent.StateMachine)
local Config = require(script.Parent.Config)

local Controller = {}
Controller.__index = Controller

local function clamp01(value)
	return math.clamp(value, 0, 1)
end

function Controller.new(opts)
	local cfg = opts.cfg
	local stats = Config.sanitizeStats(opts.baseStats, cfg)

	local self = setmetatable({}, Controller)

	self.session = opts.session
	self.plot = opts.plot
	self.cfg = cfg
	self.rig = opts.rig
	self.bounds = opts.bounds
	self.callbacks = opts.callbacks or {}

	self.stats = stats
	self.baseStats = Config.sanitizeStats(opts.baseStats, cfg)
	self.activeItemId = opts.activeItemId

	self.rng = Random.new(opts.seed or 1)
	self.clock = 0
	self.removed = false

	self.activity = Activities.get("idle")
	self.activityId = self.activity.id
	self.activityStartedAt = 0
	self.activityEndsAt = 0
	self.moving = false
	self.speed = 0

	self.disruption = nil
	self.disruptedUntil = 0
	self.disruptedAt = 0
	self.resumeActivityId = nil

	self.benefit = nil
	self.benefitUntil = 0
	self.benefitAt = 0

	self.spawnPosition = self.rig.root.Position
	self.wanderTarget = nil
	self.nextWaypointAt = 0

	self.tintColor = Color3.new(1, 1, 1)
	self.tintAlpha = 0

	self:_beginActivity(self.activity)
	return self
end

--------------------------------------------------------------------------
-- Stats
--------------------------------------------------------------------------

function Controller:_addStat(key, delta)
	if type(key) ~= "string" or type(delta) ~= "number" then
		return
	end
	local current = self.stats[key]
	if type(current) ~= "number" then
		return
	end

	self.stats[key] = math.clamp(current + delta, self.cfg.statMin, self.cfg.statMax)

	-- Only permanent, positive growth is forwarded; Economy owns the stored copy.
	if delta > 0 and self.cfg.persistGrowth and self.callbacks.onGrowth then
		self.callbacks.onGrowth(self, key, delta)
	end
end

function Controller:getStats()
	local copy = {}
	for key, value in self.stats do
		copy[key] = value
	end
	return copy
end

--------------------------------------------------------------------------
-- Activities
--------------------------------------------------------------------------

function Controller:_setLabel(text)
	if self.cfg.labelEnabled then
		Rig.setLabel(self.rig, text)
	end
end

function Controller:_beginActivity(activity)
	self.activity = activity
	self.activityId = activity.id
	self.activityStartedAt = self.clock
	self.activityEndsAt = self.clock + StateMachine.durationFor(self.rng, activity, self.cfg)
	self.wanderTarget = nil
	self.nextWaypointAt = 0
	self.moving = false

	Rig.setProp(self.rig, activity.prop)
	self:_setLabel(activity.label)

	if self.cfg.publishOnActivityChange and self.callbacks.onActivityChanged then
		self.callbacks.onActivityChanged(self, activity.id)
	end
end

function Controller:_finishActivity()
	local activity = self.activity
	if activity.stats then
		for key, delta in activity.stats do
			self:_addStat(key, delta)
		end
	end
	if activity.chaos then
		self:_addStat("chaos", activity.chaos)
	end

	local nextActivity = StateMachine.choose(self.rng, self.stats, self.activeItemId, self.cfg)
	self:_beginActivity(nextActivity)
end

-- Called by Integration after a successful purchase or restore.
function Controller:equip(itemId)
	if self.removed then
		return false
	end
	if type(itemId) ~= "string" then
		return false
	end

	local activity = Activities.forItem(itemId)
	if not activity then
		-- Unknown items never replace the equipped item.
		return false
	end

	self.activeItemId = itemId

	if activity and not self.disruption and self.activityId ~= activity.id then
		-- Switch immediately so a neighbour watching the plot sees the purchase land.
		self:_beginActivity(activity)
	end

	return true
end

--------------------------------------------------------------------------
-- Temporary effects
--------------------------------------------------------------------------

function Controller:applyDisruption(effectId, duration)
	if self.removed then
		return false
	end
	if type(duration) ~= "number" or duration ~= duration or duration <= 0 then
		return false
	end

	duration = math.min(duration, self.cfg.maxDisruption)
	local effect = Reactions.disruption(effectId)

	if not self.disruption then
		self.resumeActivityId = self.activityId
	end

	self.disruption = effect
	self.disruptionId = effectId
	self.disruptedAt = self.clock
	self.disruptedUntil = self.clock + duration

	if effect.chaos then
		self:_addStat("chaos", effect.chaos)
	end
	if effect.stats then
		for key, delta in effect.stats do
			self:_addStat(key, delta)
		end
	end

	-- Drop whatever the child was holding: the interruption is visible at range.
	Rig.clearProp(self.rig)
	self:_setLabel(effect.label)
	self.wanderTarget = nil
	self.moving = false

	if self.cfg.publishOnActivityChange and self.callbacks.onActivityChanged then
		self.callbacks.onActivityChanged(self, self.activityId)
	end

	return true
end

function Controller:clearDisruption()
	if self.removed or not self.disruption then
		return false
	end

	self.disruption = nil
	self.disruptionId = nil
	self.disruptedUntil = 0
	self.tintAlpha = 0
	Rig.tint(self.rig, Color3.new(1, 1, 1), 0)

	-- Resume the equipped item first. It may have changed during the disruption.
	local equipped = self.activeItemId and Activities.forItem(self.activeItemId)
	local resume = equipped or (self.resumeActivityId and Activities.get(self.resumeActivityId))
	self.resumeActivityId = nil

	if resume then
		self:_beginActivity(resume)
	else
		self:_beginActivity(StateMachine.choose(self.rng, self.stats, self.activeItemId, self.cfg))
	end

	return true
end

-- Backfire: the victim permanently improves and visibly enjoys it.
function Controller:applyBenefit(benefitId, statKey, newBaseValue)
	if self.removed then
		return false
	end

	local benefit = Reactions.benefit(benefitId)

	if type(statKey) == "string" and type(newBaseValue) == "number" and newBaseValue == newBaseValue then
		if self.stats[statKey] ~= nil then
			self.stats[statKey] = math.clamp(newBaseValue, self.cfg.statMin, self.cfg.statMax)
			self.baseStats[statKey] = math.clamp(newBaseValue, self.cfg.statMin, self.cfg.statMax)
		end
	end

	self.benefit = benefit
	self.benefitAt = self.clock
	self.benefitUntil = self.clock + self.cfg.benefitHold

	local unlock = benefit.unlockActivityId and Activities.get(benefit.unlockActivityId)
	if unlock and not self.disruption then
		self:_beginActivity(unlock)
	end

	self:_setLabel(benefit.label)

	if self.cfg.publishOnActivityChange and self.callbacks.onActivityChanged then
		self.callbacks.onActivityChanged(self, self.activityId)
	end

	return true
end

--------------------------------------------------------------------------
-- Motion
--------------------------------------------------------------------------

local function boundsHalf(bounds, pad)
	local size = bounds.Size
	return math.max(size.X / 2 - pad, 0), math.max(size.Z / 2 - pad, 0)
end

local function hasBounds(bounds)
	return bounds ~= nil and bounds.Parent ~= nil
end

-- Waypoints are chosen in the local space of the plot Bounds part, so a
-- rotated plot still keeps the child inside its own lot.
function Controller:_pickWaypoint()
	local pos = self.spawnPosition

	if hasBounds(self.bounds) then
		local halfX, halfZ = boundsHalf(self.bounds, self.cfg.wanderPadding)
		local localPoint = Vector3.new(self.rng:NextNumber(-halfX, halfX), 0, self.rng:NextNumber(-halfZ, halfZ))
		local world = self.bounds.CFrame:PointToWorldSpace(localPoint)
		return Vector3.new(world.X, pos.Y, world.Z)
	end

	local angle = self.rng:NextNumber(0, math.pi * 2)
	local radius = self.rng:NextNumber(0.5, self.cfg.defaultWanderRadius)
	return Vector3.new(pos.X + math.cos(angle) * radius, pos.Y, pos.Z + math.sin(angle) * radius)
end

function Controller:_clampToBounds(position)
	local bounds = self.bounds
	if not hasBounds(bounds) then
		local offset = Vector3.new(position.X - self.spawnPosition.X, 0, position.Z - self.spawnPosition.Z)
		local radius = self.cfg.defaultWanderRadius
		if offset.Magnitude > radius then
			offset = offset.Unit * radius
		end
		return Vector3.new(self.spawnPosition.X + offset.X, position.Y, self.spawnPosition.Z + offset.Z)
	end

	local halfX, halfZ = boundsHalf(bounds, self.cfg.wanderPadding)
	local localPoint = bounds.CFrame:PointToObjectSpace(position)
	local clamped = Vector3.new(
		math.clamp(localPoint.X, -halfX, halfX),
		localPoint.Y,
		math.clamp(localPoint.Z, -halfZ, halfZ)
	)
	local world = bounds.CFrame:PointToWorldSpace(clamped)
	return Vector3.new(world.X, position.Y, world.Z)
end

-- True when `position` is inside the plot Bounds footprint (used by tests).
function Controller:isInsideBounds(position)
	if not hasBounds(self.bounds) then
		return true
	end
	local halfX, halfZ = boundsHalf(self.bounds, 0)
	local localPoint = self.bounds.CFrame:PointToObjectSpace(position)
	return math.abs(localPoint.X) <= halfX + 0.05 and math.abs(localPoint.Z) <= halfZ + 0.05
end

function Controller:_updateMotion(dt)
	local root = self.rig.root
	local position = root.Position

	if not self.wanderTarget or self.clock >= self.nextWaypointAt then
		self.wanderTarget = self:_clampToBounds(self:_pickWaypoint())
		self.nextWaypointAt = self.clock
			+ self.rng:NextNumber(self.cfg.waypointHold.min, self.cfg.waypointHold.max)
		self.bestDistance = nil
		self.lastProgressAt = self.clock
	end

	local target = Vector3.new(self.wanderTarget.X, position.Y, self.wanderTarget.Z)
	local delta = target - position
	local distance = delta.Magnitude

	if distance < 0.35 then
		self.moving = false
		self.speed = 0
		return
	end

	-- Time out stalled movement: drop the waypoint and pick a new one.
	if self.bestDistance == nil or distance < self.bestDistance - 0.05 then
		self.bestDistance = distance
		self.lastProgressAt = self.clock
	elseif self.clock - (self.lastProgressAt or self.clock) > self.cfg.stallTimeout then
		self.wanderTarget = nil
		self.bestDistance = nil
		self.moving = false
		self.speed = 0
		self.stallCount = (self.stallCount or 0) + 1
		return
	end

	local step = math.min(self.cfg.wanderSpeed * dt, distance)
	local newPosition = position + delta.Unit * step
	root.CFrame = CFrame.lookAt(newPosition, newPosition + delta.Unit)

	self.moving = true
	self.speed = clamp01(step / math.max(self.cfg.wanderSpeed * dt, 1e-4))
end

--------------------------------------------------------------------------
-- Tick
--------------------------------------------------------------------------

function Controller:update(dt)
	if self.removed or type(dt) ~= "number" or dt <= 0 then
		return
	end

	self.clock = self.clock + dt

	local pose
	local elapsed
	local flashing = false

	if self.disruption then
		if self.clock >= self.disruptedUntil then
			self:clearDisruption()
		else
			elapsed = self.clock - self.disruptedAt
			pose = self.disruption.pose
			self.tintColor = self.disruption.color
			self.tintAlpha = 0.25 + 0.2 * math.sin(elapsed * 10)
			flashing = true
			self.speed = 0
		end
	elseif self.benefit and self.clock < self.benefitUntil then
		elapsed = self.clock - self.benefitAt
		pose = self.benefit.pose
		self.tintColor = self.benefit.color
		self.tintAlpha = 0.18 + 0.12 * math.sin(elapsed * 8)
		flashing = true
		self.speed = 0
	else
		if self.benefit and self.clock >= self.benefitUntil then
			self.benefit = nil
			self:_setLabel(self.activity.label)
		end

		if self.clock >= self.activityEndsAt then
			self:_finishActivity()
		end

		elapsed = self.clock - self.activityStartedAt
		pose = self.activity.pose

		if self.activity.stay then
			self.moving = false
			self.speed = 0
		else
			self:_updateMotion(dt)
		end
	end

	-- Rig.setPose applies hop and spin through the Root joint, so the root
	-- never accumulates height between ticks.
	Rig.setPose(self.rig, pose, elapsed or 0, self.speed)

	if flashing then
		Rig.tint(self.rig, self.tintColor, self.tintAlpha)
	elseif self.tintAlpha > 0 then
		self.tintAlpha = math.max(self.tintAlpha - dt * 3, 0)
		Rig.tint(self.rig, self.tintColor, self.tintAlpha)
	end

	if self.cfg.happinessDecay > 0 then
		self.stats.happiness = math.clamp(
			self.stats.happiness - self.cfg.happinessDecay * dt,
			self.cfg.statMin,
			self.cfg.statMax
		)
	end
	if self.cfg.chaosDecay > 0 then
		self.stats.chaos = math.clamp(
			self.stats.chaos - self.cfg.chaosDecay * dt,
			self.cfg.statMin,
			self.cfg.statMax
		)
	end
end

function Controller:destroy()
	if self.removed then
		return
	end
	self.removed = true
	self.disruption = nil
	self.benefit = nil
	self.activity = nil
	self.wanderTarget = nil
	Rig.destroy(self.rig)
	self.rig = nil
end

return Controller
