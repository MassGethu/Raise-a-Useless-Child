--!strict
-- A single adapter per server. Only UpdateAsync callbacks decide ownership.
local Store = {}
Store.__index = Store

export type Control = (() -> boolean)? -- non-yielding, checked inside replayable transforms
export type Options = {
	mode: string, storeName: string, retryCount: number?, loadRetryCount: number?, saveRetryCount: number?,
	retryDelay: number, leaseSeconds: number, leaseWaitSeconds: number?, serverId: string?, now: (() -> number)?,
	dataStore: any?, defaultProfile: () -> any, sanitize: (any) -> (any?, string?), serialize: (any) -> any,
}
local function bounded(n: any, default: number, low: number, high: number): number
	if type(n) ~= 'number' or n ~= n or math.abs(n) == math.huge then return default end
	return math.clamp(n, low, high)
end
local function keyFor(id: number): string?
	if type(id) ~= 'number' or id ~= math.floor(id) or math.abs(id) > 9007199254740991 then return nil end
	return 'user:' .. string.format('%.0f', id)
end
local function validId(id: any): boolean
	return type(id) == 'string' and id ~= ''
end
local function active(lease: any, now: number): boolean
	return type(lease) == 'table' and validId(lease.sessionId) and type(lease.untilTime) == 'number' and lease.untilTime > now
end
local function permitted(check: Control): boolean
	return check == nil or check()
end

function Store.new(options: Options): any
	assert(options.mode == 'durable' or options.mode == 'volatile', 'invalid persistence mode')
	local self = setmetatable({}, Store)
	self.mode = options.mode
	self.storeName = options.storeName
	local common = bounded(options.retryCount, 3, 0, 10)
	self.loadRetries = math.floor(bounded(options.loadRetryCount, common, 0, 10))
	self.saveRetries = math.floor(bounded(options.saveRetryCount, common, 0, 10))
	self.retryDelay = bounded(options.retryDelay, 0.5, 0, 10)
	self.leaseSeconds = bounded(options.leaseSeconds, 300, 1, 86400)
	self.leaseWaitSeconds = bounded(options.leaseWaitSeconds, 0, 0, 30)
	self.serverId = options.serverId or 'volatile'
	self.now = options.now or os.time
	self.defaultProfile = options.defaultProfile
	self.sanitize = options.sanitize
	self.serialize = options.serialize
	self.volatileData = {}
	if self.mode == 'durable' then
		if not validId(options.serverId) then
			self.serverId = if game.JobId ~= '' then game.JobId else game:GetService('HttpService'):GenerateGUID(false)
		end
		self.dataStore = options.dataStore
		if self.dataStore == nil then
			local ok, ds = pcall(function() return game:GetService('DataStoreService'):GetDataStore(self.storeName) end)
			if ok then self.dataStore = ds end -- never fall back to volatile after a durable-store failure
		end
	end
	return self
end

function Store:_rpc(retries: number, check: Control, call: () -> any): (any?, string?)
	if self.dataStore == nil then return nil, 'UNAVAILABLE' end
	for attempt = 0, retries do
		if not permitted(check) then return nil, 'ABORTED' end
		local ok, value = pcall(call)
		if ok then return value, nil end -- successful nil read != exception
		if attempt < retries and self.retryDelay > 0 then task.wait(self.retryDelay) end
	end
	return nil, 'UNAVAILABLE'
end

-- Each invocation sees the latest value. No callback carries a candidate across replays.
function Store:_change(key: string, retries: number, check: Control, transform: (any) -> (any?, string?)): (any?, string?)
	local code: string? = nil
	local function guarded(old: any): any?
		if not permitted(check) then code = 'ABORTED'; return nil end
		local ok, nextValue, reason = pcall(transform, old)
		if not ok then code = 'INVALID_DATA'; return nil end -- deterministic transform faults are not service outages
		code = reason
		return nextValue
	end
	local result, err = self:_rpc(retries, check, function()
		code = nil
		return self.dataStore:UpdateAsync(key, guarded)
	end)
	if err then return nil, err end
	if code ~= nil or result == nil then return nil, code or 'UNAVAILABLE' end
	return result, nil
end

function Store._lease(self: any, sessionId: string): any
	return {serverId = self.serverId, sessionId = sessionId, untilTime = self.now() + self.leaseSeconds}
end

function Store:load(userId: number, sessionId: string, check: Control): (any?, string?)
	local key = keyFor(userId)
	if not key or not validId(sessionId) then return nil, 'INVALID_REQUEST' end
	if not permitted(check) then return nil, 'ABORTED' end
	if self.mode == 'volatile' then
		local old = self.volatileData[userId]
		local profile, code = self.sanitize(if old then old.profile else self.defaultProfile())
		if not profile then return nil, code or 'INVALID_DATA' end
		self.volatileData[userId] = {sessionId=sessionId, profile=self.serialize(profile)}
		return profile, nil
	end
	local waited = 0
	repeat
		local raw, err = self:_rpc(self.loadRetries, check, function() return self.dataStore:GetAsync(key) end)
		if err then return nil, err end
		if raw ~= nil then
			local valid, code = self.sanitize(raw)
			if not valid then return nil, code or 'INVALID_DATA' end
		end
		local result, code = self:_change(key, self.loadRetries, check, function(stored: any): (any?, string?)
			local profile, reason
			if stored == nil then
				if raw ~= nil then return nil, 'MISSING' end
				profile = self.defaultProfile()
			else
				profile, reason = self.sanitize(stored)
				if not profile then return nil, reason or 'INVALID_DATA' end
				local lease = stored._lease
				-- A local reopen is serialized by EconomyService. A foreign server must wait,
				-- even when its session string happens to match. Legacy leases age out.
				if active(lease, self.now()) and lease.serverId ~= self.serverId then return nil, 'PROFILE_IN_USE' end
			end
			local record = self.serialize(profile)
			record._lease = self:_lease(sessionId)
			return record, nil
		end)
		if result ~= nil then return self.sanitize(result) end
		if code ~= 'PROFILE_IN_USE' or waited >= self.leaseWaitSeconds then return nil, code end
		local step = math.min(1, self.leaseWaitSeconds - waited)
		task.wait(step); waited += step
	until not permitted(check)
	return nil, 'ABORTED'
end

-- nil profile = do not rewrite progression from a cached wallet; final = release in this same commit.
function Store:_write(userId: number, sessionId: string, profile: any?, final: boolean, check: Control): (boolean, string)
	local key = keyFor(userId)
	if not key or not validId(sessionId) then return false, 'INVALID_REQUEST' end
	if not permitted(check) then return false, 'ABORTED' end
	local snapshot = nil
	if profile ~= nil then
		local normalized, code = self.sanitize(profile)
		if not normalized then return false, code or 'INVALID_DATA' end
		snapshot = self.serialize(normalized) -- detached before any yield
	end
	if self.mode == 'volatile' then
		local old = self.volatileData[userId]
		if old == nil then return false, 'MISSING' end
		if old.sessionId ~= sessionId then return false, 'STALE' end
		if snapshot then old.profile = snapshot end
		if final then old.sessionId = nil end
		return true, 'OK'
	end
	local result, code = self:_change(key, self.saveRetries, check, function(stored: any): (any?, string?)
		if stored == nil then return nil, 'MISSING' end
		local current, reason = self.sanitize(stored)
		if not current then return nil, reason or 'INVALID_DATA' end
		local lease = stored._lease
		if not active(lease, self.now()) or lease.serverId ~= self.serverId or lease.sessionId ~= sessionId then
			return nil, 'STALE'
		end
		local record = self.serialize(snapshot or current)
		if not final then record._lease = self:_lease(sessionId) end
		return record, nil
	end)
	return result ~= nil, code or 'OK'
end
function Store:save(userId: number, sessionId: string, profile: any, check: Control): (boolean, string)
	return self:_write(userId, sessionId, profile, false, check)
end
function Store:renew(userId: number, sessionId: string, check: Control): (boolean, string)
	return self:_write(userId, sessionId, nil, false, check)
end
function Store:finish(userId: number, sessionId: string, profile: any?, check: Control): (boolean, string)
	return self:_write(userId, sessionId, profile, true, check)
end
function Store:release(userId: number, sessionId: string, check: Control): (boolean, string)
	return self:finish(userId, sessionId, nil, check)
end
function Store:clearVolatile() self.volatileData = {} end
return Store
