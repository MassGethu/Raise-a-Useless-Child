--!strict
-- Fixture server used only when ReplicatedStorage.GameRemotes is absent.
-- It lets the owner and Integration check the interface without a running
-- server. It is not gameplay authority and never ships in a real session.

local Catalog = require(script.Parent.Catalog)

local Fixtures = {}
Fixtures.__index = Fixtures

local DISRUPTIVE_GRANT = 5

function Fixtures.new(net: any): any
	local self = setmetatable({}, Fixtures)
	self.net = net
	self.store = net.store
	self.catalog = Catalog.fixture()
	self.cash = 100
	self.menace = 2
	self.ready = false
	self.revision = 0
	self.owned = {}
	self.charges = { gaming_console = 2, drum_kit = 1 }
	self.activeItem = nil
	self.activity = "idle"
	self.protection = nil
	self.competition = { phase = "idle" }
	return self
end

function Fixtures:publish()
	self.revision += 1
	self.store:apply({
		revision = self.revision,
		ready = self.ready,
		plotId = self.ready and 1 or nil,
		cash = self.ready and self.cash or 0,
		menace = self.ready and self.menace or 0,
		ownedItems = self.ready and self.owned or {},
		sabotageCharges = self.ready and self.charges or {},
		activityId = self.ready and self.activity or nil,
		activeItemId = self.ready and self.activeItem or nil,
		protection = self.ready and self.protection or nil,
		competition = self.ready and self.competition or { phase = "idle" },
	})
end

function Fixtures:costOf(itemId: string?): number
	local entry = itemId and self.catalog.byId[itemId]
	if not entry then
		return math.huge
	end
	return tonumber(entry.costCash) or 0
end

function Fixtures:handle(action: string, fields: { [string]: any }, requestId: string)
	local itemId = fields.itemId
	task.delay(0.2, function()
		if not self.ready and action ~= "Sync" then
			self.net:resolve(requestId, false, "NOT_READY")
			return
		end
		if action == "Sync" then
			self:publish()
			self.net:resolve(requestId, true, "OK")
		elseif action == "BuyItem" then
			if type(itemId) ~= "string" or not self.catalog.byId[itemId] then
				self.net:resolve(requestId, false, "UNKNOWN_ITEM")
			elseif self.owned[itemId] then
				self.net:resolve(requestId, false, "ALREADY_OWNED")
			elseif self.cash < self:costOf(itemId) then
				self.net:resolve(requestId, false, "INSUFFICIENT_FUNDS")
			else
				self.cash -= self:costOf(itemId)
				self.owned[itemId] = true
				self.activeItem = itemId
				self.activity = itemId
				self:publish()
				self.net:resolve(requestId, true, "OK")
			end
		elseif action == "BuyCharge" then
			if itemId == "suspicious_candy" then
				self.net:resolve(requestId, false, "UNAVAILABLE")
			elseif type(itemId) ~= "string" or not self.catalog.byId[itemId] then
				self.net:resolve(requestId, false, "UNKNOWN_ITEM")
			elseif self.cash < self:costOf(itemId) then
				self.net:resolve(requestId, false, "INSUFFICIENT_FUNDS")
			else
				self.cash -= self:costOf(itemId)
				self.charges[itemId] = (self.charges[itemId] or 0) + 1
				self:publish()
				self.net:resolve(requestId, true, "OK")
			end
		elseif action == "BuyDefence" then
			if type(itemId) ~= "string" or not self.catalog.byId[itemId] then
				self.net:resolve(requestId, false, "UNKNOWN_ITEM")
			elseif self.cash < self:costOf(itemId) then
				self.net:resolve(requestId, false, "INSUFFICIENT_FUNDS")
			else
				self.cash -= self:costOf(itemId)
				self.protection = { kind = itemId, endsAt = workspace:GetServerTimeNow() + 30 }
				self:publish()
				self.net:resolve(requestId, true, "OK")
			end
		elseif action == "Sabotage" then
			if type(fields.targetUserId) ~= "number" then
				self.net:resolve(requestId, false, "INVALID_TARGET")
				return
			end
			if itemId ~= "suspicious_candy" then
				local count = type(itemId) == "string" and self.charges[itemId] or 0
				if not count or count <= 0 then
					self.net:resolve(requestId, false, "NO_CHARGE")
					return
				end
				self.charges[itemId] = count - 1
			end
			local roll = math.random(1, 100)
			local outcome = "disruption"
			if roll > 95 then
				outcome = "major_benefit"
			elseif roll > 70 then
				outcome = "minor_benefit"
			end
			if outcome == "disruption" then
				self.menace += DISRUPTIVE_GRANT
			end
			self:publish()
			self.net:dispatchNotice({
				kind = "Sabotage",
				attackerUserId = self.net.userId,
				targetUserId = fields.targetUserId,
				itemId = itemId,
				outcome = outcome,
			})
			self.net:resolve(requestId, true, "OK")
		else
			self.net:resolve(requestId, false, "INVALID_REQUEST")
		end
	end)
end

function Fixtures:simulateIncoming()
	self.net:dispatchNotice({
		kind = "Sabotage",
		attackerUserId = 2001,
		targetUserId = self.net.userId,
		itemId = "drum_kit",
		outcome = "disruption",
	})
end

function Fixtures:simulateOutcome(outcome: string)
	if outcome ~= "disruption" and outcome ~= "minor_benefit" and outcome ~= "major_benefit" then
		return
	end
	self.net:dispatchNotice({
		kind = "Sabotage",
		attackerUserId = 2001,
		targetUserId = self.net.userId,
		itemId = "gaming_console",
		outcome = outcome,
	})
end

function Fixtures:simulateCompetition(phase: string)
	if phase == "announced" then
		self.competition = { phase = "announced", eventId = "maths_exam", endsAt = workspace:GetServerTimeNow() + 10 }
	elseif phase == "resolved" then
		self.competition = { phase = "resolved", eventId = "maths_exam", winnerUserId = 1001 }
	else
		self.competition = { phase = "idle" }
	end
	self:publish()
end

function Fixtures:start()
	task.delay(0.6, function()
		self:publish()
	end)
	task.delay(1.4, function()
		self.ready = true
		self:publish()
	end)
	task.spawn(function()
		while true do
			task.wait(14)
			self.competition = { phase = "announced", eventId = "gaming_tournament", endsAt = workspace:GetServerTimeNow() + 10 }
			self:publish()
			task.wait(10)
			self.competition = { phase = "resolved", eventId = "gaming_tournament", winnerUserId = 1001 }
			self:publish()
			task.wait(6)
			self.competition = { phase = "idle" }
			self:publish()
		end
	end)
end

return Fixtures
