--!strict
-- Remote adapter. The client sends intent only; the server owns every value.
-- If GameRemotes is missing the adapter switches to a local fixture server so
-- the interface can still be demonstrated and checked.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)

local Net = {}
Net.__index = Net

function Net.new(store: any): any
	local self = setmetatable({}, Net)
	self.store = store
	self.player = Players.LocalPlayer
	self.userId = self.player.UserId
	self.pending = {}
	self.pendingKeys = {}
	self.noticeListeners = {}
	self.counter = 0
	self.fixture = false
	self.connected = false
	self.started = false
	self.audio = nil
	return self
end

function Net:nextRequestId(): string
	self.counter += 1
	local id = string.format("ui%d-%d-%d", self.userId, self.counter, math.floor(os.clock() * 1000))
	return id:sub(1, 64)
end

local function pendingKey(action: string, fields: { [string]: any }): string
	return string.format("%s|%s|%s|%s", action, tostring(fields.itemId), tostring(fields.targetUserId), tostring(fields.plotId))
end

function Net:isPending(action: string, fields: { [string]: any }?): boolean
	if not fields then
		return false
	end
	return self.pendingKeys[pendingKey(action, fields)] == true
end

-- Sends an action. callback(ok, code) runs once, on success, rejection or timeout.
function Net:request(
	action: string,
	fields: { [string]: any }?,
	callback: ((boolean, string?) -> ())?
): string?
	local payloadFields = fields or {}
	local key = pendingKey(action, payloadFields)
	if self.pendingKeys[key] then
		if callback then
			callback(false, "DUPLICATE")
		end
		return nil
	end
	local requestId = self:nextRequestId()
	local payload: { [string]: any } = { requestId = requestId, action = action }
	for name, value in payloadFields do
		payload[name] = value
	end
	self.pending[requestId] = {
		action = action,
		key = key,
		callback = callback,
		startedAt = os.clock(),
	}
	self.pendingKeys[key] = true
	if self.audio then
		self.audio:trackRequest(payload)
	end
	if self.fixture then
		self.fixtureSim:handle(action, payloadFields, requestId)
	else
		self.actionRequest:FireServer(payload)
	end
	return requestId
end

function Net:resolve(requestId: string, ok: boolean, code: string?)
	local entry = self.pending[requestId]
	if not entry then
		return
	end
	self.pending[requestId] = nil
	self.pendingKeys[entry.key] = nil
	if self.audio then
		self.audio:onResult({ requestId = requestId, ok = ok == true, code = code or "UNAVAILABLE" })
	end
	if entry.callback then
		local success, err = pcall(entry.callback, ok == true, code)
		if not success then
			warn("[UI] request callback failed: " .. tostring(err))
		end
	end
end

function Net:dispatchNotice(notice: any)
	if type(notice) ~= "table" then
		return
	end
	for _, listener in table.clone(self.noticeListeners) do
		local ok, err = pcall(listener, notice)
		if not ok then
			warn("[UI] notice listener failed: " .. tostring(err))
		end
	end
end

function Net:onNotice(listener: (any) -> ()): () -> ()
	table.insert(self.noticeListeners, listener)
	return function()
		local index = table.find(self.noticeListeners, listener)
		if index then
			table.remove(self.noticeListeners, index)
		end
	end
end

function Net:sync()
	self:request("Sync", {}, nil)
end

function Net:watchTimeouts()
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.clock()
			local expired: { string } = {}
			for requestId, entry in self.pending do
				if now - entry.startedAt > Config.RequestTimeout then
					table.insert(expired, requestId)
				end
			end
			for _, requestId in expired do
				self:resolve(requestId, false, nil)
			end
		end
	end)
end

function Net:start()
	if self.started then
		return
	end
	self.started = true
	self:watchTimeouts()
	local remotes = ReplicatedStorage:WaitForChild("GameRemotes", 15)
	if not remotes then
		self.fixture = true
		local Fixtures = require(script.Parent.Fixtures)
		self.fixtureSim = Fixtures.new(self)
		self.fixtureSim:start()
		return
	end
	local names = { "ActionRequest", "ActionResult", "StateUpdate", "Notice" }
	local found: { [string]: Instance } = {}
	for _, name in names do
		local remote = remotes:WaitForChild(name, 10)
		if not remote then
			warn("[UI] GameRemotes is missing " .. name .. "; interface stays read-only")
			return
		end
		found[name] = remote
	end
	self.actionRequest = found.ActionRequest
	found.ActionResult.OnClientEvent:Connect(function(result: any)
		if type(result) == "table" and type(result.requestId) == "string" then
			self:resolve(result.requestId, result.ok == true, type(result.code) == "string" and result.code or nil)
		end
	end)
	found.StateUpdate.OnClientEvent:Connect(function(snapshot: any)
		self.store:apply(snapshot)
	end)
	found.Notice.OnClientEvent:Connect(function(notice: any)
		self:dispatchNotice(notice)
	end)
	self.connected = true
	self:sync()
end

return Net
