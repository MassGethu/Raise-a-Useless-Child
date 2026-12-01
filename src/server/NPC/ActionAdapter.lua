--!nonstrict
-- Trusted server visuals only. The controller always owns the canonical activity,
-- root motion, stats, and fallback pose. No require/task.wait on a mutation path.
local Adapter = {}
Adapter.__index = Adapter

local function call(fn, ...)
	local thread = coroutine.create(fn)
	local ok, result = coroutine.resume(thread, ...)
	if not ok then return false, result end
	if coroutine.status(thread) ~= "dead" then
		-- Cancel task.wait wakeups as well as plain coroutine yields.
		pcall(task.cancel, thread)
		pcall(coroutine.close, thread)
		return false, "visual hook yielded"
	end
	return true, result
end

-- Called by NPCService.init, not while spawning/equipping a child.
function Adapter.loadPack(folder, supplied)
	if supplied ~= nil then return supplied end
	local module = folder:FindFirstChild("ItemEffects")
	if not module or not module:IsA("ModuleScript") then return nil end
	local ok, pack = pcall(require, module)
	if ok and type(pack) == "table" and type(pack.start) == "function" then return pack end
	warn("[NPC] Optional ItemEffects did not load; using built-in activities")
	return nil
end

function Adapter.new(pack, hooks)
	return setmetatable({pack=pack, hooks=hooks}, Adapter)
end

function Adapter:stop(reason)
	local current = self.current
	if not current then return end
	self.current = nil -- invalidate before cleanup; never cancel a successor
	if current.stop then call(current.stop, reason, current.ctx) end
	for i = #current.cleanups, 1, -1 do call(current.cleanups[i]) end
	table.clear(current.cleanups)
end

-- Returns the optional visual's duration, or nil to keep built-in timing.
function Adapter:begin(activity, rig, bounds, isCurrent)
	self:stop("replaced")
	local id = activity.itemId
	if not id then return nil end
	local hook = type(self.hooks) == "table" and self.hooks[id]
	local pack = self.pack
	local hasHook = type(hook) == "table" and type(hook.begin) == "function"
	if not hasHook and (type(pack) ~= "table" or type(pack.start) ~= "function") then return nil end
	local record = {cleanups={}}
	self.current = record
	local function live() return self.current == record and isCurrent() end
	local ctx = table.freeze({model=rig.model, bounds=bounds, catalogId=id, activityId=activity.id,
		isCurrent=live, onCleanup=function(fn)
			if not live() or type(fn) ~= "function" then return false end
			table.insert(record.cleanups, fn); return true
		end})
	record.ctx = ctx
	local ok, handle, duration
	if hasHook then
		record.step = if type(hook.step)=="function" then hook.step else nil
		record.stop = if type(hook.stop)=="function" then hook.stop else nil
		ok, handle = call(hook.begin, ctx)
		ok = ok and handle ~= false
		duration = hook.duration
	else
		ok, handle = call(pack.start, rig.model, bounds, id, nil)
		if ok and type(handle)=="table" and type(handle.stop)=="function" then
			record.stop = function() handle:stop() end
			ok = type(handle.step)=="function" and handle.activityId == activity.id
			if ok then record.step = function(dt) return handle:step(dt) end end
			duration = handle.duration
		else ok = false end
	end
	if not ok or not live() then self:stop("start_failed"); return nil end
	if type(duration)=="number" and duration>0 and duration<math.huge then return math.clamp(duration,0.05,30) end
	return nil
end

function Adapter:step(dt)
	local r = self.current
	if not r then return false end
	if not r.step then return true end
	local ok, keep = call(r.step, dt, r.ctx)
	if not ok or keep == false then self:stop(if ok then "finished" else "step_failed"); return false end
	return self.current == r
end

return Adapter
