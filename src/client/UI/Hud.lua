--!strict
-- Top bar: Cash, Menace, current child activity, protection and the
-- competition banner. All values come from the server snapshot.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Util = require(script.Parent.Util)
local Theme = require(script.Parent.Theme)
local Format = require(script.Parent.Format)
local Config = require(script.Parent.Config)

local Hud = {}
Hud.__index = Hud

local function makePill(parent: Instance, x: number, color: Color3, caption: string, width: number)
	local frame = Util.panel({
		Size = UDim2.fromOffset(width, 80),
		Position = UDim2.fromOffset(x, 0),
		Parent = parent,
	})
	local accent = Util.create("Frame", {
		Size = UDim2.fromOffset(6, 44),
		Position = UDim2.fromOffset(14, 18),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Parent = frame,
	})
	local accentCorner = Util.corner(3)
	accentCorner.Parent = accent
	local captionLabel = Util.label({
		Text = caption,
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(32, 8),
		Size = UDim2.fromOffset(width - 44, 20),
		Parent = frame,
	})
	local value = Util.label({
		Text = "0",
		Font = Theme.Fonts.title,
		TextSize = Theme.Text.number,
		TextColor3 = Theme.Colors.text,
		Position = UDim2.fromOffset(32, 26),
		Size = UDim2.fromOffset(width - 44, 46),
		Parent = frame,
	})
	local scale = Util.create("UIScale", { Scale = 1, Parent = value })
	return value, scale, captionLabel
end

function Hud.new(parent: Instance, store: any): any
	local self = setmetatable({}, Hud)
	self.store = store
	self.root = Util.create("Frame", {
		Name = "Hud",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		Parent = parent,
	})
	self.cashValue, self.cashScale, self.cashCaption = makePill(self.root, 24, Theme.Colors.cash, "CASH", 232)
	self.menaceValue, self.menaceScale = makePill(self.root, 268, Theme.Colors.menace, "MENACE", 232)

	local activity = Util.panel({
		Size = UDim2.fromOffset(340, 80),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Parent = self.root,
	})
	Util.label({
		Text = "YOUR CHILD",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.fromOffset(308, 20),
		Parent = activity,
	})
	self.activityValue = Util.label({
		Text = "Connecting",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		Position = UDim2.fromOffset(16, 28),
		Size = UDim2.fromOffset(308, 28),
		Parent = activity,
	})
	self.itemValue = Util.label({
		Text = "No item yet",
		Font = Theme.Fonts.plain,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(16, 54),
		Size = UDim2.fromOffset(308, 18),
		Parent = activity,
	})

	self.firstMinute = Util.panel({
		Name = "FirstMinuteGuide",
		Size = UDim2.fromOffset(460, 96),
		Position = UDim2.fromOffset(24, 92),
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.root,
	})
	self.guideTitle = Util.label({
		Text = "START HERE",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.accent,
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.fromOffset(428, 20),
		Parent = self.firstMinute,
	})
	self.guideText = Util.label({
		Text = "Open SHOP: buy the affordable Textbook.",
		Font = Theme.Fonts.body,
		TextSize = Theme.Text.body,
		TextWrapped = true,
		Position = UDim2.fromOffset(16, 32),
		Size = UDim2.fromOffset(428, 52),
		Parent = self.firstMinute,
	})

	self.protection = Util.panel({
		Size = UDim2.fromOffset(280, 80),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -24, 0, 0),
		Visible = false,
		Parent = self.root,
	})
	Util.label({
		Text = "DEFENCE",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.fromOffset(248, 20),
		Parent = self.protection,
	})
	self.protectionValue = Util.label({
		Text = "Active",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextColor3 = Theme.Colors.accent,
		Position = UDim2.fromOffset(16, 32),
		Size = UDim2.fromOffset(248, 30),
		Parent = self.protection,
	})

	self.banner = Util.panel({
		Size = UDim2.fromOffset(500, 64),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 92),
		BackgroundColor3 = Theme.Colors.raised,
		Visible = false,
		Parent = self.root,
	})
	self.bannerText = Util.label({
		Text = "",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = Theme.Colors.warn,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.fromOffset(468, 64),
		Parent = self.banner,
	})
	self.destination = Util.panel({
		Name = "TownDestination",
		Size = UDim2.fromOffset(500, 58),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 164),
		BackgroundColor3 = Theme.Colors.raisedHot,
		Visible = false,
		Parent = self.root,
	})
	self.destinationText = Util.label({
		Text = "",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.body,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.fromOffset(476, 58),
		Parent = self.destination,
	})
	self.destinationToken = 0

	self.lastCash = -1
	self.lastMenace = -1
	store:subscribe(function(state)
		self:render(state)
	end)
	self:render(store:get())
	self:startClock()
	return self
end

function Hud:setPortrait(portrait: boolean)
	local cashPanel = self.cashValue.Parent
	local menacePanel = self.menaceValue.Parent
	local activityPanel = self.activityValue.Parent
		if portrait then
			self.root.Position = UDim2.fromOffset(0, 18)
		cashPanel.Size = UDim2.fromOffset(260, 80)
		menacePanel.Size = UDim2.fromOffset(260, 80)
		menacePanel.Position = UDim2.fromOffset(300, 0)
			activityPanel.Size = UDim2.fromOffset(300, 80)
			self.firstMinute.Size = UDim2.fromOffset(460, 104)
			self.firstMinute.Position = UDim2.fromOffset(18, 92)
			self.guideText.Size = UDim2.fromOffset(428, 60)
				self.protection.Position = UDim2.new(1, -18, 0, 88)
				self.destination.Size = UDim2.fromOffset(540, 64)
				self.destinationText.Size = UDim2.fromOffset(516, 64)
		else
		self.root.Position = UDim2.fromOffset(0, 44)
		cashPanel.Size = UDim2.fromOffset(232, 80)
		menacePanel.Size = UDim2.fromOffset(232, 80)
		menacePanel.Position = UDim2.fromOffset(268, 0)
			activityPanel.Size = UDim2.fromOffset(340, 80)
			self.firstMinute.Size = UDim2.fromOffset(460, 96)
			self.firstMinute.Position = UDim2.fromOffset(24, 92)
			self.guideText.Size = UDim2.fromOffset(428, 52)
				self.protection.Position = UDim2.new(1, -24, 0, 0)
				self.destination.Size = UDim2.fromOffset(500, 58)
				self.destinationText.Size = UDim2.fromOffset(476, 58)
		end
	end

	function Hud:showDestination(destination: string)
		local labels = {
			maths_exam = "SCHOOL · Maths Exam\nPractise for points. Entry is automatic.",
			gaming_tournament = "ARCADE · Gaming Tournament\nPractise for points. Entry is automatic.",
		}
		local text = labels[destination]
		if not text then
			return
		end
		self.destinationToken += 1
		local token = self.destinationToken
		self.destinationText.Text = text
		self.destination.Visible = true
		task.delay(4, function()
			if self.destinationToken == token then
				self.destination.Visible = false
			end
		end)
	end

function Hud:pulse(scale: UIScale)
	scale.Scale = 1.18
	Util.tween(scale, 0.25, { Scale = 1 })
end

function Hud:render(state: any)
	local cash = state.cash or 0
	local menace = state.menace or 0
	self.cashValue.Text = Format.number(cash)
	self.cashCaption.Text = if state.ready then "CASH  +" .. (5 + state.incomeBonus) .. "/5s" else "CASH"
	self.menaceValue.Text = Format.number(menace)
	if self.lastCash >= 0 and cash ~= self.lastCash then
		self:pulse(self.cashScale)
	end
	if self.lastMenace >= 0 and menace ~= self.lastMenace then
		self:pulse(self.menaceScale)
	end
	self.lastCash = cash
	self.lastMenace = menace

	if not state.ready then
		self.activityValue.Text = "Setting up"
		self.activityValue.TextColor3 = Theme.Colors.dim
	else
		self.activityValue.TextColor3 = Theme.Colors.text
		self.activityValue.Text = state.activityId and Format.title(state.activityId) or "Idle"
	end
	self.itemValue.Text = state.activeItemId and ("Using " .. Format.title(state.activeItemId)) or "No item yet"
	local home = "HOME " .. tostring(state.plotId or "…") .. "  ·  "
	if not state.ready then
		self.guideText.Text = "Setting up your home and child…"
	elseif not state.activeItemId then
		self.guideTitle.Text = home .. "MEET YOUR CHILD"
		self.guideText.Text = "Open Shop and buy a Textbook. Watch what your child does with it!"
	elseif menace == 0 and not next(state.sabotageCharges) then
		self.guideTitle.Text = home .. "FIRST PRANK"
		self.guideText.Text = "Stand near a rival child. Open Sabotage and try free Candy to earn Menace."
	elseif state.houseLevel == 1 and state.houseUpgradeCostCash then
		self.guideTitle.Text = home .. "LEVEL 2"
		self.guideText.Text = "Save " .. Format.number(state.houseUpgradeCostCash) .. " Cash. Upgrade at home or practise at school and the arcade."
	else
		self.guideTitle.Text = home .. "TRAIN YOUR CHILD"
		self.guideText.Text = "Equip owned items in Shop for free. Practise at school or the arcade before a competition."
	end
	self:renderClock(state)
end

function Hud:renderClock(state: any)
	local now = Workspace:GetServerTimeNow()
		local protection = state.protection
		local remaining = protection and protection.endsAt and math.max(0, protection.endsAt - now) or 0
		if remaining > 0 then
			self.protection.Visible = true
			self.protectionValue.TextColor3 = Theme.Colors.accent
			local kind = protection.kind and Format.title(protection.kind) or "Protected"
		self.protectionValue.Text = kind .. " · " .. Format.time(remaining)
		else
			self.protection.Visible = true
			self.protectionValue.Text = "No protection"
			self.protectionValue.TextColor3 = Theme.Colors.warn
	end

	local competition = state.competition or { phase = "idle" }
	if competition.phase == "announced" then
		local event = Format.title(competition.typeId or competition.eventId)
		local left = competition.endsAt and math.max(0, competition.endsAt - now) or 0
		self.banner.Visible = true
		self.banner.BackgroundColor3 = Theme.Colors.raised
		self.bannerText.TextColor3 = Theme.Colors.warn
		self.bannerText.Text = event .. " starts in " .. Format.time(left)
	elseif competition.phase == "resolved" then
		local event = Format.title(competition.typeId or competition.eventId)
		local winner = competition.winnerUserId and Players:GetPlayerByUserId(competition.winnerUserId)
		local name = winner and winner.DisplayName
		self.banner.Visible = true
		self.banner.BackgroundColor3 = Theme.Colors.raised
		self.bannerText.TextColor3 = Theme.Colors.cash
		self.bannerText.Text = if name then name .. " won the " .. event else event .. " finished"
	else
		self.banner.Visible = false
	end
end

function Hud:startClock()
	task.spawn(function()
		while true do
			task.wait(0.25)
			self:renderClock(self.store:get())
		end
	end)
end

return Hud
