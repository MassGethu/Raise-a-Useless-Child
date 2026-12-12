--!strict
-- Action feedback: a toast for request results, a feed for neighbourhood
-- notices, and a large alert when the local player's child is hit.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Util)
local Theme = require(script.Parent.Theme)
local Format = require(script.Parent.Format)
local Config = require(script.Parent.Config)

local Notices = {}
Notices.__index = Notices

local TONE_COLORS = {
	good = Theme.Colors.good,
	bad = Theme.Colors.danger,
	warn = Theme.Colors.warn,
	info = Theme.Colors.accent,
}

function Notices.new(parent: Instance, net: any, userId: number, audio: any?): any
	local self = setmetatable({}, Notices)
	self.net = net
	self.userId = userId
	self.audio = audio
	self.catalog = nil
	self.cards = {}
	self.recentNoticeKeys = {}

	self.feedFrame = Util.create("Frame", {
		Name = "NoticeFeed",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 96),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	})
	Util.create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.feedFrame,
	})

	self.alertFrame = Util.panel({
		Name = "VictimAlert",
		Size = UDim2.fromOffset(640, 96),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 172),
		BackgroundColor3 = Theme.Colors.panel,
		Visible = false,
		Parent = parent,
	})
	local alertStroke = self.alertFrame:FindFirstChildOfClass("UIStroke")
	if alertStroke then
		alertStroke.Color = Theme.Colors.danger
		self.alertStroke = alertStroke
		alertStroke.Thickness = 3
	end
	self.alertText = Util.label({
		Text = "",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(24, 0),
		Size = UDim2.fromOffset(592, 96),
		Parent = self.alertFrame,
	})

	self.toastFrame = Util.panel({
		Name = "Toast",
		Size = UDim2.fromOffset(620, 58),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0.5, 32),
		BackgroundColor3 = Theme.Colors.raised,
		Visible = false,
		Parent = parent,
	})
	self.toastText = Util.label({
		Text = "",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.body,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.fromOffset(588, 58),
		Parent = self.toastFrame,
	})
	self.toastToken = 0

	net:onNotice(function(notice)
		self:handleNotice(notice)
	end)
	return self
end

function Notices:setPortrait(portrait: boolean)
	if portrait then
		self.feedFrame.Position = UDim2.new(1, -14, 0, 112)
		self.feedFrame.Size = UDim2.fromOffset(420, 0)
		self.alertFrame.Size = UDim2.fromOffset(980, 116)
		self.alertText.Size = UDim2.fromOffset(932, 116)
		self.toastFrame.Size = UDim2.fromOffset(980, 72)
		self.toastText.Size = UDim2.fromOffset(948, 72)
	else
		self.feedFrame.Position = UDim2.new(1, -24, 0, 96)
		self.feedFrame.Size = UDim2.fromOffset(360, 0)
		self.alertFrame.Size = UDim2.fromOffset(640, 96)
		self.alertText.Size = UDim2.fromOffset(592, 96)
		self.toastFrame.Size = UDim2.fromOffset(620, 58)
		self.toastText.Size = UDim2.fromOffset(588, 58)
	end
end

function Notices:setCatalog(catalog: any)
	self.catalog = catalog
end

function Notices:resolveName(userId: number?): string
	if type(userId) ~= "number" then
		return "A neighbour"
	end
	local player = Players:GetPlayerByUserId(userId)
	if player then
		return player.DisplayName
	end
	return "A neighbour"
end

function Notices:labelFor(id: string?): string
	if type(id) ~= "string" then
		return "item"
	end
	if self.catalog and self.catalog.byId[id] then
		return self.catalog.byId[id].label
	end
	return Format.title(id)
end

function Notices:noticeKey(notice: any): string?
	if type(notice) ~= "table" or type(notice.kind) ~= "string" then
		return nil
	end
	-- Server retries can deliver an identical Notice more than once. Include all
	-- contracted identity fields, while allowing distinct outcomes in one event.
	return table.concat({
		notice.kind,
		tostring(notice.eventId or ""),
		tostring(notice.attackerUserId or ""),
		tostring(notice.targetUserId or ""),
		tostring(notice.itemId or ""),
		tostring(notice.outcome or ""),
		tostring(notice.winnerUserId or ""),
	}, "|")
end

function Notices:toast(message: string, tone: string?)
	local color = TONE_COLORS[tone or "info"] or Theme.Colors.accent
	self.toastToken += 1
	local token = self.toastToken
	self.toastText.Text = message
	self.toastText.TextColor3 = color
	self.toastFrame.Visible = true
	self.toastFrame.Position = UDim2.new(0.5, 0, 0.5, 20)
	Util.tween(self.toastFrame, 0.2, { Position = UDim2.new(0.5, 0, 0.5, 32) })
	task.delay(Config.ToastSeconds, function()
		if self.toastToken ~= token then
			return
		end
		Util.tween(self.toastFrame, 0.2, { Position = UDim2.new(0.5, 0, 0.5, 20) })
		task.delay(0.22, function()
			if self.toastToken == token then
				self.toastFrame.Visible = false
			end
		end)
	end)
end

function Notices:feed(message: string, tone: string?)
	local color = TONE_COLORS[tone or "info"] or Theme.Colors.accent
	local card = Util.panel({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Colors.panel,
		Parent = self.feedFrame,
	})
	local bar = Util.create("Frame", {
		Size = UDim2.new(0, 6, 1, -16),
		Position = UDim2.fromOffset(10, 8),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = card,
	})
	local barCorner = Util.corner(3)
	barCorner.Parent = bar
	Util.label({
		Text = message,
		Font = Theme.Fonts.body,
		TextSize = Theme.Text.body,
		TextWrapped = true,
		Position = UDim2.fromOffset(28, 12),
		Size = UDim2.new(1, -44, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	})
	local padding = Util.create("UIPadding", {
		PaddingBottom = UDim.new(0, 12),
		Parent = card,
	})
	padding.PaddingBottom = UDim.new(0, 12)

	table.insert(self.cards, card)
	while #self.cards > Config.MaxFeedNotices do
		local oldest = table.remove(self.cards, 1)
		if oldest then
			oldest:Destroy()
		end
	end

	task.delay(Config.NoticeSeconds, function()
		if not card.Parent then
			return
		end
		card.BackgroundTransparency = 0
		local index = table.find(self.cards, card)
		if index then
			table.remove(self.cards, index)
		end
		local tween = TweenService:Create(card, TweenInfo.new(0.25), { BackgroundTransparency = 1 })
		tween:Play()
		task.delay(0.3, function()
			card:Destroy()
		end)
	end)
end

function Notices:alert(message: string, tone: string?)
	local color = TONE_COLORS[tone or "bad"] or Theme.Colors.danger
	if self.alertStroke then self.alertStroke.Color = color end
	self.alertText.Text = message
	self.alertText.TextColor3 = color
	self.alertFrame.Visible = true
	self.alertFrame.Position = UDim2.new(0.5, 0, 0, 152)
	Util.tween(self.alertFrame, 0.25, { Position = UDim2.new(0.5, 0, 0, 172) })
	self.alertToken = (self.alertToken or 0) + 1
	local token = self.alertToken
	task.delay(Config.NoticeWideSeconds, function()
		if self.alertToken ~= token then
			return
		end
		self.alertFrame.Visible = false
	end)
end

function Notices:handleNotice(notice: any)
	local key = self:noticeKey(notice)
	if not key then
		return
	end
	local now = os.clock()
	local previous = self.recentNoticeKeys[key]
	if previous and now - previous < 3 then
		return
	end
	self.recentNoticeKeys[key] = now
		if self.audio then
			self.audio:onNotice(notice)
		end
	-- Keep this bounded even if a noisy server sends many unique notices.
	local recentCount = 0
	for seenKey, seenAt in self.recentNoticeKeys do
		if now - seenAt > 30 then
			self.recentNoticeKeys[seenKey] = nil
		else
			recentCount += 1
		end
	end
	if recentCount > 64 then
		self.recentNoticeKeys[key] = nil
	end
	local text, tone = Format.noticeText(notice, self.userId, function(userId)
		return self:resolveName(userId)
	end, function(id)
		return self:labelFor(id)
	end)
	if notice.kind == "Sabotage" or notice.kind == "Defence" then
		self:alert(text, tone)
		return
	end
	self:feed(text, tone)
end

return Notices
