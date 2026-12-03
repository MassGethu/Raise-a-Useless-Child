--!nonstrict
-- One controller per child. Only the shared service tick advances its state.
local Activities = require(script.Parent.Activities)
local Reactions = require(script.Parent.Reactions)
local Rig = require(script.Parent.Rig)
local StateMachine = require(script.Parent.StateMachine)
local Token = require(script.Parent.ActivityToken)
local Stats = require(script.Parent.Stats)
local Bounds = require(script.Parent.Bounds)
local Walk = require(script.Parent.Walk)
local Adapter = require(script.Parent.ActionAdapter)
local Config = require(script.Parent.Config)
local Controller = {}
Controller.__index = Controller
local WHITE = Color3.new(1,1,1)

function Controller.new(o)
	local self=setmetatable({session=o.session,plot=o.plot,rig=o.rig,bounds=o.bounds,cfg=o.cfg,
		sessionIdAtCreation=o.session.id,userIdAtCreation=o.session.userId,
		callbacks=o.callbacks or {},clock=0,removed=false,disruptedUntil=0,
		ledger=Stats.new(o.baseStats,o.cfg), adapter=Adapter.new(o.actionPack,o.actionModules),
		rng=Random.new(o.seed or 1),spawnPosition=o.rig.root.Position,stallCount=0},Controller)
	-- A constructor may fail after issuing a token or allocating visual resources.
	-- Keep the partially initialized controller reachable for synchronous rollback.
	local ok, result = xpcall(function()
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	local skip={o.rig.model}
	if o.bounds then table.insert(skip,o.bounds) end
	if o.plot.childSpawn then table.insert(skip,o.plot.childSpawn) end
	if o.plot.playerSpawn then table.insert(skip,o.plot.playerSpawn) end
	params.FilterDescendantsInstances=skip
	params.RespectCanCollide=true
	params.IgnoreWater=true
	self.walk=Walk.new({root=o.rig.root,raycastParams=params,speed=o.cfg.wanderSpeed,stallTimeout=o.cfg.stallTimeout,
		isPositionAllowed=function(pos) return (self:_clampToBounds(pos)-pos).Magnitude < 0.01 end})
	self:_recoverPosition()
	self:_beginActivity(Activities.get('idle'))
	return self
	end, function(message) return tostring(message) end)
	if not ok then
		pcall(function() self:destroy() end)
		error(result, 0)
	end
	return result
end

function Controller:getStats() return self.ledger:getSnapshot() end
function Controller:_publish()
	if self.cfg.publishOnActivityChange and self.callbacks.onActivityChanged then self.callbacks.onActivityChanged(self,self.activityId) end
end
function Controller:_label(text)
	if self.cfg.labelEnabled then Rig.setLabel(self.rig,text) end
end
function Controller:_cancel(reason)
	Token.invalidate(self,self.token)
	self.token=nil
	self.adapter:stop(reason)
	self.wanderTarget=nil
	self.noPathElapsed=0
	self.speed=0
end
function Controller:_beginActivity(a)
	self:_cancel('transition')
	self.activity=a; self.activityId=a.id
	self.activityStartedAt=self.clock
	self.activityEndsAt=self.clock+StateMachine.durationFor(self.rng,a,self.cfg)
	self.token=Token.issue(self,a.id)
	local token=self.token
	Rig.clearProp(self.rig)
	-- Start A3 on a neutral authored pose; A3 exclusively owns its joints while active.
	Rig.setPose(self.rig,'idle',0,0)
	local seconds=self.adapter:begin(a,self.rig,self.bounds,function()
		return not self.removed and self.session.active == true
			and self.session.id == self.sessionIdAtCreation
			and self.session.userId == self.userIdAtCreation
			and Token.isCurrent(token)
	end)
	if seconds then self.activityEndsAt=self.clock+seconds end
	if not self.adapter.current then Rig.setProp(self.rig,a.prop) end
	self:_label(a.label); self:_publish()
end
function Controller:_resume()
	self:_beginActivity(Activities.forItem(self.activeItemId) or self.resumeActivity or Activities.get('idle'))
	self.resumeActivity=nil
end
function Controller:_finishActivity()
	if self.cfg.statGrowthEnabled then
		for key,delta in self.activity.stats or {} do
			local accepted=nil
			if delta>0 and self.cfg.persistGrowth and self.callbacks.onGrowth then accepted=self.callbacks.onGrowth(self,key,delta) end
			if not self.ledger:setBase(key,accepted) then self.ledger:addRuntime(key,delta) end
		end
	end
	self:_beginActivity(StateMachine.choose(self.rng,self:getStats(),self.activeItemId,self.cfg))
end
function Controller:equip(id)
	local a=type(id)=='string' and Activities.forItem(id)
	if self.removed or not a then return false end
	self.activeItemId=id
	-- Idempotent within the current activity. During either reaction, last equip wins.
	if not self.disruption and not self.benefit and self.activity~=a then self:_beginActivity(a) end
	return true
end

-- Replacement, shield, timeout, backfire and destruction all clear the same slot.
function Controller:_endEffect(resume)
	local existed=self.disruption or self.benefit
	self.disruption=nil; self.disruptionId=nil; self.disruptedUntil=0; self.publicDeadline=nil
	self.benefit=nil; self.benefitTier=nil; self.ledger.modifier=nil
	if existed then Rig.tint(self.rig,WHITE,0) end
	if resume and existed and not self.removed then self:_resume() end
	return existed~=nil
end
function Controller:_interrupt()
	if not self.disruption and not self.benefit then self.resumeActivity=self.activity end
	self:_cancel('interrupted'); self:_endEffect(false); Rig.clearProp(self.rig)
end
function Controller:applyDisruption(id,duration)
	if self.removed or not Reactions.hasDisruption(id) or not Config.isFiniteNumber(duration) or duration<=0 then return false end
	duration=math.min(duration,self.cfg.maxDisruption,8)
	if duration<=0 then return false end
	self:_interrupt()
	local effect=Reactions.disruption(id)
	self.disruption=effect; self.disruptionId=id; self.disruptedUntil=self.clock+duration
	self.publicDeadline=workspace:GetServerTimeNow()+duration
	self.effectStart=self.clock; self.ledger.modifier=effect
	self:_label(effect.label); Rig.setPose(self.rig,effect.pose,0,0); Rig.tint(self.rig,effect.color,0.3); self:_publish()
	return true
end
function Controller:clearDisruption()
	if self.removed or not self.disruption then return false end
	return self:_endEffect(true)
end
function Controller:applyBenefit(id,key,value)
	if self.removed or type(id)~='string' or not Reactions.isValidStatKey(key) or not Config.isFiniteNumber(value) then return false end
	local source,tier=string.match(id,'^([%w_]+):(minor)$')
	if not source then source,tier=string.match(id,'^([%w_]+):(major)$') end
	source=source or id
	if not Reactions.isValidBenefitId(source) then return false end
	-- Legacy config sends the same raw ID for both tiers. Only an unambiguous
	-- major-sized gain is inferred. Clipped gains require the tagged ID above.
	tier=tier or (if value-self.ledger.base[key]>=self.cfg.majorBenefitDelta then 'major' else 'minor')
	self:_interrupt(); self.ledger:setBase(key,value)
	local effect=Reactions.benefit(source,tier)
	self.benefit=effect; self.benefitTier=tier; self.effectStart=self.clock
	self.benefitUntil=self.clock+self.cfg.benefitHold
	self.activityId=effect.unlockActivityId or self.activity.id
	self:_label(effect.label); Rig.setPose(self.rig,effect.pose,0,0); Rig.tint(self.rig,effect.color,0.35); self:_publish()
	return true
end

function Controller:_clampToBounds(p)
	local flat=Vector3.new(p.X,self.spawnPosition.Y,p.Z)
	if self.bounds and self.bounds.Parent then return Bounds.clamp(self.bounds,flat,self.cfg.wanderPadding) end
	local off=flat-self.spawnPosition
	return if off.Magnitude>self.cfg.defaultWanderRadius then self.spawnPosition+off.Unit*self.cfg.defaultWanderRadius else flat
end
function Controller:isInsideBounds(p)
	return if self.bounds and self.bounds.Parent then Bounds.contains(self.bounds,p,0) else (self:_clampToBounds(p)-p).Magnitude<0.01
end
function Controller:_recoverPosition()
	local root=self.rig.root
	local safe=self:_clampToBounds(root.Position)
	if (safe-root.Position).Magnitude>0.01 then
		root.CFrame=root.CFrame+(safe-root.Position); self.wanderTarget=nil
	end
end
function Controller:_pickWaypoint()
	local pos=self.rig.root.Position
	-- Prefer a waypoint with a clear swept route. Keep one bounded local alternative
	-- if a concave layout has no direct path among these samples.
	for _=1,4 do
		local sample
		if self.bounds and self.bounds.Parent then sample=Bounds.sample(self.bounds,pos,self.cfg.wanderPadding,self.rng)
		else sample=self:_clampToBounds(self.spawnPosition+Vector3.new(self.rng:NextNumber(-4,4),0,self.rng:NextNumber(-4,4))) end
		if self.walk:_clear(pos,sample) then return sample end
	end
	-- Global samples can all land behind walls or outside a narrow clear route.
	-- Try bounded local steps before falling back to the already recovered position.
	local distance=math.min(self.walk.maxStep,0.5)
	for index=0,7 do
		local angle=index*math.pi/4
		local sample=self:_clampToBounds(pos+Vector3.new(math.cos(angle)*distance,0,math.sin(angle)*distance))
		if (sample-pos).Magnitude>1e-4 and self.walk:_clear(pos,sample) then return sample end
	end
	return pos
end
function Controller:_updateMotion(dt)
	local root=self.rig.root
	if not self.wanderTarget then
		local target=self:_pickWaypoint()
		if not target or (target-root.Position).Magnitude<=1e-4 then
			self.speed=0
			self.noPathElapsed=(self.noPathElapsed or 0)+dt
			if self.noPathElapsed>=self.walk.stallTimeout then
				self.noPathElapsed=0; self.stallCount+=1; self:_beginActivity(Activities.get('idle'))
			end
			return
		end
		self.noPathElapsed=0; self.wanderTarget=target; self.walk:reset(root.Position,self.wanderTarget)
	end
	local moved=self.walk:step(dt,root.Position,self.wanderTarget)
	self.speed=0
	if moved.stalled then
		self.stallCount+=1; self:_beginActivity(Activities.get('idle')); return
	elseif moved.reason=='arrived' then self.wanderTarget=nil
	elseif moved.moved then root.CFrame=CFrame.lookAt(moved.position,moved.position+moved.facing); self.speed=1 end
end
function Controller:update(dt)
	if self.removed or not Config.isFiniteNumber(dt) or dt<=0 then return end
	self.clock+=dt; self:_recoverPosition()
	local e=self.disruption or self.benefit
	if e then
		local expired=if self.disruption then (self.clock>=self.disruptedUntil or workspace:GetServerTimeNow()>=self.publicDeadline) else self.clock>=self.benefitUntil
		if expired then self:_endEffect(true) else
			local elapsed=self.clock-self.effectStart
			Rig.setPose(self.rig,e.pose,elapsed,0)
			if self.cfg.reactionFlash then Rig.tint(self.rig,e.color,0.30+0.16*math.sin(elapsed*8)) end
		end
	else
		if self.clock>=self.activityEndsAt then self:_finishActivity() end
		if self.removed then return end
		if not self.activity.stay then self:_updateMotion(dt) end
		if self.adapter.current then
			if not self.adapter:step(dt) then Rig.setProp(self.rig,self.activity.prop) end
		end
		if not self.adapter.current then Rig.setPose(self.rig,self.activity.pose,self.clock-self.activityStartedAt,self.speed) end
	end
	if not self.removed then
		self.ledger:addRuntime('happiness',-self.cfg.happinessDecay*dt)
		self.ledger:addRuntime('chaos',-self.cfg.chaosDecay*dt)
	end
end
function Controller:destroy()
	if self.removed then return end
	self.removed=true; self:_cancel('removed'); self:_endEffect(false)
	Rig.destroy(self.rig); self.rig=nil
end
return Controller
