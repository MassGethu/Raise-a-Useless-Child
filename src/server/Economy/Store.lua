--!strict
-- Persistence adapter. Durable writes use UpdateAsync with a session lease;
-- volatile mode is the default in Studio unless Integration explicitly opts in.

local Store = {}
Store.__index = Store

export type Options = {
	mode: string,
	storeName: string,
	retryCount: number,
	retryDelay: number,
	leaseSeconds: number,
	leaseWaitSeconds: number?,
	serverId: string?,
	now: (() -> number)?,
	dataStore: any?,
	defaultProfile: () -> any,
	sanitize: (any) -> (any?, string?),
	serialize: (any) -> any,
}

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, child in pairs(value) do
		result[deepCopy(key)] = deepCopy(child)
	end
	return result
end

local function activeLease(lease: any, now: number): boolean
	return type(lease) == "table"
		and type(lease.sessionId) == "string"
		and type(lease.untilTime) == "number"
		and lease.untilTime > now
end

function Store.new(options: Options): any
	local self = setmetatable({}, Store)
	self.mode = options.mode
	self.storeName = options.storeName
	self.retryCount = math.max(0, math.floor(options.retryCount))
	self.retryDelay = math.max(0, options.retryDelay)
	self.leaseSeconds = math.max(1, options.leaseSeconds)
	self.leaseWaitSeconds = math.max(0, options.leaseWaitSeconds or 0)
	-- Identifies this server in the lease, so a rejoin on the same server can
	-- take over a lease that an earlier, already closed session left behind.
	self.serverId = options.serverId
	if type(self.serverId) ~= "string" or self.serverId == "" then
		local jobId = game.JobId
		if type(jobId) == "string" and jobId ~= "" then
			self.serverId = jobId
		else
			self.serverId = game:GetService("HttpService"):GenerateGUID(false)
		end
	end
	self.now = options.now or os.time
	self.defaultProfile = options.defaultProfile
	self.sanitize = options.sanitize
	self.serialize = options.serialize
	self.volatileData = {}
	self.initError = nil :: string?

	if self.mode == "durable" then
		if options.dataStore ~= nil then
			self.dataStore = options.dataStore
		else
			local ok, result = pcall(function()
				return game:GetService("DataStoreService"):GetDataStore(self.storeName)
			end)
			if ok then
				self.dataStore = result
			else
				self.dataStore = nil
				self.initError = tostring(result)
			end
		end
	end

	return self
end

function Store:_get(key: string): (any?, string?)
	if self.dataStore == nil then
		return nil, self.initError or "DataStore unavailable"
	end
	local lastError: any = nil
	for attempt = 0, self.retryCount do
		local ok, result = pcall(function()
			return self.dataStore:GetAsync(key)
		end)
		if ok then
			return result, nil
		end
		lastError = result
		if attempt < self.retryCount and self.retryDelay > 0 then
			task.wait(self.retryDelay)
		end
	end
	return nil, tostring(lastError)
end

function Store:_update(key: string, transform: (any) -> any?): (any?, string?)
	if self.dataStore == nil then
		return nil, self.initError or "DataStore unavailable"
	end
	local lastError: any = nil
	for attempt = 0, self.retryCount do
		local ok, result = pcall(function()
			return self.dataStore:UpdateAsync(key, transform)
		end)
		if ok then
			return result, nil
		end
		lastError = result
		if attempt < self.retryCount and self.retryDelay > 0 then
			task.wait(self.retryDelay)
		end
	end
	return nil, tostring(lastError)
end

function Store:_loadOnce(userId: number, sessionId: string): (any?, string?)
	if self.mode == "volatile" then
		local stored = self.volatileData[userId]
		local profile
		if stored == nil then
			profile = self.defaultProfile()
		else
			local sanitized, code = self.sanitize(stored)
			if sanitized == nil then
				return nil, code or "INVALID_DATA"
			end
			profile = sanitized
		end
		self.volatileData[userId] = deepCopy(profile)
		return deepCopy(profile), nil
	end

	local key = "user:" .. tostring(userId)
	local raw, readError = self:_get(key)
	if readError ~= nil then
		return nil, "UNAVAILABLE"
	end

	local candidate
	if raw == nil then
		candidate = self.defaultProfile()
	else
		local sanitized, code = self.sanitize(raw)
		if sanitized == nil then
			return nil, code or "INVALID_DATA"
		end
		candidate = sanitized
	end

	local semanticCode: string? = nil
	local transform = function(stored: any): any?
		if stored == nil then
			if raw ~= nil then
				semanticCode = "MISSING"
				return nil
			end
		else
			local sanitized, code = self.sanitize(stored)
			if sanitized == nil then
				semanticCode = code or "INVALID_DATA"
				return nil
			end
			candidate = sanitized
			local lease = stored._lease
			if activeLease(lease, self.now()) and lease.sessionId ~= sessionId and lease.serverId ~= self.serverId then
				-- Another server still owns the profile.
				semanticCode = "PROFILE_IN_USE"
				return nil
			end
		end

		local record = self.serialize(candidate)
		record._lease = {
			sessionId = sessionId,
			serverId = self.serverId,
			untilTime = self.now() + self.leaseSeconds,
		}
		return record
	end

	local result, updateError = self:_update(key, transform)
	if updateError ~= nil then
		return nil, "UNAVAILABLE"
	end
	if result == nil then
		return nil, semanticCode or "UNAVAILABLE"
	end

	local profile, code = self.sanitize(result)
	if profile == nil then
		return nil, code or "INVALID_DATA"
	end
	return profile, nil
end

-- Loads with a bounded wait while another server still holds the lease, for
-- example while that server finishes a leave save after a quick server hop.
function Store:load(userId: number, sessionId: string): (any?, string?)
	local profile, code = self:_loadOnce(userId, sessionId)
	if self.mode == "volatile" or code ~= "PROFILE_IN_USE" or self.leaseWaitSeconds <= 0 then
		return profile, code
	end
	local waited = 0
	local step = math.min(1, self.leaseWaitSeconds)
	while code == "PROFILE_IN_USE" and waited < self.leaseWaitSeconds do
		task.wait(step)
		waited += step
		profile, code = self:_loadOnce(userId, sessionId)
	end
	return profile, code
end

function Store:save(userId: number, sessionId: string, profile: any): (boolean, string)
	if self.mode == "volatile" then
		self.volatileData[userId] = deepCopy(self.serialize(profile))
		return true, "OK"
	end

	local key = "user:" .. tostring(userId)
	local semanticCode: string? = nil
	local transform = function(stored: any): any?
		if stored == nil then
			semanticCode = "MISSING"
			return nil
		end
		local sanitized, code = self.sanitize(stored)
		if sanitized == nil then
			semanticCode = code or "INVALID_DATA"
			return nil
		end
		local lease = stored._lease
		if type(lease) ~= "table" or lease.sessionId ~= sessionId then
			semanticCode = "STALE"
			return nil
		end

		local record = self.serialize(profile)
		record._lease = {
			sessionId = sessionId,
			serverId = self.serverId,
			untilTime = self.now() + self.leaseSeconds,
		}
		return record
	end

	local result, updateError = self:_update(key, transform)
	if updateError ~= nil then
		return false, "UNAVAILABLE"
	end
	if result == nil then
		return false, semanticCode or "UNAVAILABLE"
	end
	return true, "OK"
end

function Store:release(userId: number, sessionId: string): (boolean, string)
	if self.mode == "volatile" then
		return true, "OK"
	end

	local key = "user:" .. tostring(userId)
	local semanticCode: string? = nil
	local transform = function(stored: any): any?
		if stored == nil then
			semanticCode = "MISSING"
			return nil
		end
		local sanitized, code = self.sanitize(stored)
		if sanitized == nil then
			semanticCode = code or "INVALID_DATA"
			return nil
		end
		local lease = stored._lease
		if type(lease) ~= "table" or lease.sessionId ~= sessionId then
			semanticCode = "STALE"
			return nil
		end

		local record = self.serialize(sanitized)
		record._lease = nil
		return record
	end

	local result, updateError = self:_update(key, transform)
	if updateError ~= nil then
		return false, "UNAVAILABLE"
	end
	if result == nil then
		return false, semanticCode or "UNAVAILABLE"
	end
	return true, "OK"
end

function Store:clearVolatile()
	self.volatileData = {}
end

return Store
