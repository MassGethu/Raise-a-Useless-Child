--!strict
-- Competition panel and results card.
--
-- Opened from the CompetitionArea ProximityPrompt. Everything shown comes
-- from the server snapshot's CompetitionState ({eventId?, typeId?, phase,
-- endsAt?, winnerUserId?}); countdowns use Workspace:GetServerTimeNow so all
-- clients agree. When a competition resolves, a results card adapted from
-- the School UI donor's RoundResultsGui (dim backdrop, large white title,
-- grey winner line) appears briefly. Meaning is carried by text, not sound.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Format = require(script.Parent.Format)

local CompetitionPanel = {}
CompetitionPanel.__index = CompetitionPanel

local RESULTS_SECONDS = 6

function CompetitionPanel.new(parent: Instance, store: any, userId: number): any
	local self = setmetatable({}, CompetitionPanel)
	self.store = store
	self.userId = userId
	self.isOpen = false
	self.lastResolvedEventId = nil
	self.onOpen = nil
	self.onClose = nil

	self.root = Util.create("Frame", {
		Name = "CompetitionPanel",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 30,
		Parent = parent,
	})
	local backdrop = Util.create("TextButton", {
		Name = "Backdrop",
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 30,
		Parent = self.root,
	}) :: TextButton
	backdrop.Activated:Connect(function()
		self:close()
	end)

	self.card = Util.panel({
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(520, 300),
		ZIndex = 31,
		Parent = self.root,
	})
	Util.padding(Theme.Padding * 1.5).Parent = self.card
	self.cardScale = Util.create("UIScale", { Scale = 1, Parent = self.card }) :: UIScale

	self.title = Util.label({
		Name = "Title",
		Font = Theme.Fonts.title,
		TextSize = Theme.Text.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 40),
		Position = UDim2.fromOffset(0, 0),
		ZIndex = 32,
		Parent = self.card,
	})
	self.status = Util.label({
		Name = "Status",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextColor3 = Theme.Colors.warn,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 56),
		Position = UDim2.fromOffset(0, 52),
		ZIndex = 32,
		Parent = self.card,
	})
	self.detail = Util.label({
		Name = "Detail",
		TextColor3 = Theme.Colors.dim,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		Size = UDim2.new(1, 0, 0, 60),
		Position = UDim2.fromOffset(0, 116),
		ZIndex = 32,
		Parent = self.card,
	})
	self.closeButton = Util.button({
		Name = "Close",
		Text = "Close",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(200, 56),
		ZIndex = 32,
		Parent = self.card,
	})
	self.closeButton.Activated:Connect(function()
		self:close()
	end)

	-- Results card (RoundResultsGui pattern), independent of the panel.
	self.results = Util.create("Frame", {
		Name = "RoundResults",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 120),
		Size = UDim2.fromOffset(560, 130),
		Visible = false,
		ZIndex = 40,
		Parent = parent,
	})
	Util.corner(Theme.Radius).Parent = self.results
	self.resultsTitle = Util.label({
		Name = "VictoryDefeatLabel",
		Font = Theme.Fonts.title,
		TextSize = 40,
		TextColor3 = Color3.new(1, 1, 1),
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(1, 0, 0, 64),
		Position = UDim2.fromOffset(0, 8),
		ZIndex = 41,
		Parent = self.results,
	})
	self.resultsWinner = Util.label({
		Name = "WinnerLabel",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextColor3 = Color3.fromRGB(174, 174, 174),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
		Size = UDim2.new(1, -24, 0, 48),
		Position = UDim2.fromOffset(12, 72),
		ZIndex = 41,
		Parent = self.results,
	})

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not self.isOpen then
			return
		end
		if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape then
			self:close()
		end
	end)

	store:subscribe(function(state)
		self:onState(state)
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			if self.isOpen then
				self:render(self.store:get())
			end
		end
	end)
	return self
end

function CompetitionPanel:setPortrait(portrait: boolean)
	self.card.Size = if portrait then UDim2.fromOffset(440, 330) else UDim2.fromOffset(520, 300)
	self.results.Size = if portrait then UDim2.fromOffset(440, 150) else UDim2.fromOffset(560, 130)
end

local function winnerName(userId: number?): string
	if userId == nil then
		return "Nobody"
	end
	local winner = Players:GetPlayerByUserId(userId)
	return winner and winner.DisplayName or "Another player"
end

function CompetitionPanel:render(state: any)
	local competition = state and state.competition or { phase = "idle" }
	local label = Format.competitionLabel(competition.typeId, competition.eventId)
	if competition.phase == "announced" then
		local left = competition.endsAt and math.max(0, competition.endsAt - Workspace:GetServerTimeNow()) or 0
		self.title.Text = label
		self.status.TextColor3 = Theme.Colors.warn
		self.status.Text = "Starts in " .. Format.time(left)
		self.detail.Text = Format.competitionStat(competition.typeId)
			.. ". Every ready player is entered automatically; the winner earns the event reward."
	elseif competition.phase == "resolved" then
		self.title.Text = label .. " results"
		self.status.TextColor3 = Theme.Colors.cash
		if competition.winnerUserId == self.userId then
			self.status.Text = "You won!"
		elseif competition.winnerUserId then
			self.status.Text = winnerName(competition.winnerUserId) .. " won"
		else
			self.status.Text = "No winner this round"
		end
		self.detail.Text = Format.competitionStat(competition.typeId) .. ". The next competition is announced soon."
	else
		self.title.Text = "School Showdown"
		self.status.TextColor3 = Theme.Colors.dim
		self.status.Text = "No competition right now"
		self.detail.Text = "Maths Exams and Gaming Tournaments are announced here with a countdown. Train your child to win."
	end
end

function CompetitionPanel:onState(state: any)
	local competition = state and state.competition
	if competition and competition.phase == "resolved" and competition.eventId ~= nil
		and competition.eventId ~= self.lastResolvedEventId then
		self.lastResolvedEventId = competition.eventId
		self:showResults(competition)
	end
	if self.isOpen then
		self:render(state)
	end
end

function CompetitionPanel:showResults(competition: any)
	local label = Format.competitionLabel(competition.typeId, competition.eventId)
	if competition.winnerUserId == self.userId then
		self.resultsTitle.Text = "Victory!"
		self.resultsWinner.Text = "You won the " .. label
	elseif competition.winnerUserId then
		self.resultsTitle.Text = label
		self.resultsWinner.Text = winnerName(competition.winnerUserId) .. " wins"
	else
		self.resultsTitle.Text = label
		self.resultsWinner.Text = "No winner this round, so no reward was given"
	end
	self.results.Visible = true
	local shownFor = competition.eventId
	task.delay(RESULTS_SECONDS, function()
		if self.lastResolvedEventId == shownFor then
			self.results.Visible = false
		end
	end)
end

function CompetitionPanel:open()
	if self.isOpen then
		return
	end
	self.isOpen = true
	self:render(self.store:get())
	self.root.Visible = true
	self.cardScale.Scale = 0.94
	Util.tween(self.cardScale, 0.18, { Scale = 1 })
	if self.onOpen then
		self.onOpen()
	end
end

function CompetitionPanel:close()
	if not self.isOpen then
		return
	end
	self.isOpen = false
	self.root.Visible = false
	if self.onClose then
		self.onClose()
	end
end

return CompetitionPanel
