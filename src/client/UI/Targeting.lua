--!strict
-- Sabotage panel: pick a neighbour's child in range, pick a trick, confirm.
-- The client never decides the outcome; Multiplayer validates and resolves.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Util = require(script.Parent.Util)
local Theme = require(script.Parent.Theme)
local Format = require(script.Parent.Format)
local Config = require(script.Parent.Config)
local Targets = require(script.Parent.Targets)

local Targeting = {}
Targeting.__index = Targeting

function Targeting.new(parent: Instance, store: any, net: any, onResult: (string, string) -> ()): any
	local self = setmetatable({}, Targeting)
	self.store = store
	self.net = net
	self.onResult = onResult
	self.catalog = nil
	self.isOpen = false
	self.selectedUserId = nil
	self.selectedItemId = nil
	self.rows = {}
	self.chips = {}
	self.labels = {}
	self.cooldownUntil = 0
	self.targets = {}

	self.root = Util.create("Frame", {
		Name = "SabotageLayer",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = parent,
	})
	self.panel = Util.panel({
		Size = UDim2.fromOffset(480, 600),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -24, 0.5, 0),
		BackgroundColor3 = Theme.Colors.panel,
		Parent = self.root,
	})
	self.panelScale = Util.create("UIScale", { Scale = 1, Parent = self.panel })

	Util.label({
		Text = "SABOTAGE",
		Font = Theme.Fonts.title,
		TextSize = Theme.Text.title,
		TextColor3 = Theme.Colors.menace,
		Position = UDim2.fromOffset(20, 14),
		Size = UDim2.fromOffset(300, 38),
		Parent = self.panel,
	})
	local close = Util.button({
		Text = "X",
		Size = UDim2.fromOffset(56, 56),
		Position = UDim2.new(1, -72, 0, 12),
		Font = Theme.Fonts.title,
		TextSize = Theme.Text.body,
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.panel,
	})
	close.Activated:Connect(function()
		self:close()
	end)
	Util.label({
		Text = "Pick a neighbour's child in range, then pick a trick.",
		Font = Theme.Fonts.plain,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(20, 56),
		Size = UDim2.fromOffset(440, 20),
		Parent = self.panel,
	})

	self.targetScroll = Util.create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(20, 84),
		Size = UDim2.fromOffset(440, 228),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Theme.Colors.stroke,
		Parent = self.panel,
	})
	Util.create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.targetScroll,
	})

	Util.label({
		Text = "TRICK",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(20, 318),
		Size = UDim2.fromOffset(200, 20),
		Parent = self.panel,
	})
	self.itemScroll = Util.create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(20, 342),
		Size = UDim2.fromOffset(440, 136),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = Theme.Colors.stroke,
		Parent = self.panel,
	})
	Util.create("UIGridLayout", {
		CellSize = UDim2.fromOffset(141, 64),
		CellPadding = UDim2.fromOffset(8, 8),
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.itemScroll,
	})

	self.status = Util.label({
		Text = "Move near a neighbour's child.",
		Font = Theme.Fonts.body,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(20, 484),
		Size = UDim2.fromOffset(440, 24),
		Parent = self.panel,
	})

	self.confirm = Util.button({
		Text = "Pick a target",
		Size = UDim2.fromOffset(440, 72),
		Position = UDim2.fromOffset(20, 512),
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.panel,
	})
	self.confirm.Activated:Connect(function()
		self:send()
	end)

	store:subscribe(function()
		self:refreshChips()
		self:refreshConfirm()
	end)
	self:startLoop()
	self:bindWorldClicks()
	return self
end

function Targeting:setPortrait(portrait: boolean)
	if portrait then
		self.panel.Size = UDim2.fromOffset(620, 660)
		self.panel.Position = UDim2.new(1, -18, 0.5, 0)
		self.targetScroll.Size = UDim2.fromOffset(580, 228)
		self.itemScroll.Size = UDim2.fromOffset(580, 136)
		self.confirm.Size = UDim2.fromOffset(580, 72)
	else
		self.panel.Size = UDim2.fromOffset(480, 600)
		self.panel.Position = UDim2.new(1, -24, 0.5, 0)
		self.targetScroll.Size = UDim2.fromOffset(440, 228)
		self.itemScroll.Size = UDim2.fromOffset(440, 136)
		self.confirm.Size = UDim2.fromOffset(440, 72)
	end
end

function Targeting:setCatalog(catalog: any)
	self.catalog = catalog
	self:buildChips()
end

function Targeting:buildChips()
	Util.clear(self.itemScroll)
	self.chips = {}
	if not self.catalog then
		return
	end
	local entries = self.catalog.groups.sabotage or {}
	for index, entry in entries do
		local chip = Util.button({
			Text = "",
			Size = UDim2.fromOffset(141, 64),
			LayoutOrder = index,
			BackgroundColor3 = Theme.Colors.raised,
			Parent = self.itemScroll,
		})
		local name = Util.label({
			Text = entry.label,
			Font = Theme.Fonts.body,
			TextSize = Theme.Text.small,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(8, 6),
			Size = UDim2.fromOffset(125, 20),
			Parent = chip,
		})
		local count = Util.label({
			Text = "Free",
			Font = Theme.Fonts.plain,
			TextSize = Theme.Text.small,
			TextColor3 = Theme.Colors.dim,
			Position = UDim2.fromOffset(8, 28),
			Size = UDim2.fromOffset(125, 18),
			Parent = chip,
		})
		chip.Activated:Connect(function()
			self:selectItem(entry.id)
		end)
		self.chips[entry.id] = { button = chip, name = name, count = count, entry = entry }
	end
	self:refreshChips()
end

function Targeting:refreshChips()
	for id, chip in self.chips do
		local charges = self.store:charges(id)
		local free = id == "suspicious_candy"
		local available = free or charges > 0
		chip.count.Text = free and "Starter · free" or ("Charges: " .. tostring(charges))
		chip.count.TextColor3 = available and Theme.Colors.dim or Theme.Colors.warn
		local selected = self.selectedItemId == id
		chip.button.BackgroundColor3 = selected and Theme.Colors.menace or Theme.Colors.raised
		chip.button.BackgroundTransparency = available and 0 or 0.45
		chip.name.TextColor3 = if selected then Theme.Colors.bg elseif available then Theme.Colors.text else Theme.Colors.dim
		if selected then chip.count.TextColor3 = Theme.Colors.bg end
	end
end

function Targeting:selectItem(id: string)
	if self.selectedItemId == id then
		self.selectedItemId = nil
	else
		local chip = self.chips[id]
		local charges = self.store:charges(id)
		if chip and (id == "suspicious_candy" or charges > 0) then
			self.selectedItemId = id
		elseif chip then
			self:setStatus("No charges for the " .. chip.entry.label .. ". Buy one in the shop.", "warn")
			return
		end
	end
	self:refreshChips()
	self:refreshConfirm()
end

function Targeting:selectTarget(userId: number)
	local target
	for _, candidate in self.targets do
		if candidate.userId == userId then
			target = candidate
			break
		end
	end
	if not target then
		return
	end
	if not target.inRange then
		self:setStatus("Move closer to " .. target.name .. "'s child.", "warn")
		return
	end
	self.selectedUserId = userId
	self:setStatus(target.name .. "'s child selected.", "info")
	self:refreshRows()
	self:refreshConfirm()
end

function Targeting:setStatus(text: string, tone: string?)
	self.status.Text = text
	if tone == "good" then
		self.status.TextColor3 = Theme.Colors.good
	elseif tone == "bad" then
		self.status.TextColor3 = Theme.Colors.danger
	elseif tone == "warn" then
		self.status.TextColor3 = Theme.Colors.warn
	else
		self.status.TextColor3 = Theme.Colors.dim
	end
end

function Targeting:selectedItemLabel(): string
	if not self.selectedItemId then
		return "a trick"
	end
	local chip = self.chips[self.selectedItemId]
	return chip and chip.entry.label or Format.title(self.selectedItemId)
end

function Targeting:selectedTargetName(): string?
	for _, target in self.targets do
		if target.userId == self.selectedUserId then
			return target.name
		end
	end
	return nil
end

function Targeting:refreshConfirm()
	local now = os.clock()
	local remaining = math.max(0, self.cooldownUntil - now)
	local targetName = self:selectedTargetName()
	local itemLabel = self:selectedItemLabel()
	local paidCharges = 0
	for id, count in self.store:get().sabotageCharges do
		if id ~= Config.StarterSabotageId then
			paidCharges += count
		end
	end
	local enabled = false
	if remaining > 0 then
		self.confirm.Text = "Ready in " .. Format.time(remaining)
	elseif not self.store:isReady() then
		self.confirm.Text = "Connecting..."
	elseif not targetName then
		self.confirm.Text = "Pick a target"
	elseif not self.selectedItemId then
		self.confirm.Text = "Pick a trick"
	elseif self.selectedItemId ~= Config.StarterSabotageId and self.store:charges(self.selectedItemId) <= 0 then
		self.confirm.Text = "No charges left. Buy one in the shop."
	else
		self.confirm.Text = "Use " .. itemLabel .. " on " .. targetName .. "'s child"
		enabled = true
	end
	if remaining <= 0 and self.store:isReady() then
		if not targetName then
			if #self.targets == 0 then
				self:setStatus("Visit an occupied home to find a child.", "info")
			elseif not self.targets[1].inRange then
				self:setStatus("Get within " .. Config.AttackRange .. " studs of a child.", "warn")
			else
				self:setStatus("Pick a child, then choose a trick.", "info")
			end
		elseif not self.selectedItemId then
			self:setStatus(targetName .. " selected. Paid charges: " .. tostring(paidCharges) .. ".", "info")
		elseif self.selectedItemId == Config.StarterSabotageId then
			self:setStatus(targetName .. " selected. Free starter trick ready.", "good")
		else
			self:setStatus("Uses 1 charge  ·  You have " .. self.store:charges(self.selectedItemId), "info")
		end
	end
	if self.net:isPending("Sabotage", { itemId = self.selectedItemId, targetUserId = self.selectedUserId }) then
		self.confirm.Text = "Sending..."
		enabled = false
	end
	self.confirm.Active = enabled
	self.confirm.BackgroundColor3 = enabled and Theme.Colors.menace or Theme.Colors.raised
	self.confirm.TextColor3 = enabled and Theme.Colors.bg or Theme.Colors.dim
end

function Targeting:makeRow(target: any, order: number)
	local row = Util.button({
		Text = "",
		Size = UDim2.fromOffset(440, 72),
		LayoutOrder = order,
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.targetScroll,
	})
	local name = Util.label({
		Text = target.name .. "'s child",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.body,
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.fromOffset(300, 24),
		Parent = row,
	})
	local detail = Util.label({
		Text = "",
		Font = Theme.Fonts.plain,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(14, 36),
		Size = UDim2.fromOffset(300, 20),
		Parent = row,
	})
	local state = Util.label({
		Text = "",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.small,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -150, 0, 0),
		Size = UDim2.fromOffset(136, 72),
		Parent = row,
	})
	row.Activated:Connect(function()
		self:selectTarget(target.userId)
	end)
	return { button = row, name = name, detail = detail, state = state, target = target }
end

function Targeting:refreshRows()
	local list = Targets.scan(Players.LocalPlayer, Config.AttackRange)
	self.targets = list
	local seen: { [number]: boolean } = {}
	for index, target in list do
		local row = self.rows[target.userId]
		if not row then
			row = self:makeRow(target, index)
			self.rows[target.userId] = row
		end
		seen[target.userId] = true
		row.target = target
		row.button.LayoutOrder = index
		row.name.Text = target.name .. "'s child"
		row.detail.Text = string.format("%.0f studs away", target.distance)
		if target.inRange then
			row.state.Text = self.selectedUserId == target.userId and "SELECTED" or "IN RANGE"
			row.state.TextColor3 = self.selectedUserId == target.userId and Theme.Colors.menace or Theme.Colors.cash
		else
			row.state.Text = "MOVE CLOSER"
			row.state.TextColor3 = Theme.Colors.dim
		end
		local stroke = row.button:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = self.selectedUserId == target.userId and Theme.Colors.menace or Theme.Colors.stroke
			stroke.Thickness = self.selectedUserId == target.userId and 3 or Theme.Stroke
			end
			self:updateLabel(target)
			if self.selectedUserId == target.userId and not target.inRange then
				self.selectedUserId = nil
				self:setStatus(target.name .. " moved out of range. Pick a current neighbour.", "warn")
			end
	end
	for userId, row in self.rows do
		if not seen[userId] then
			row.button:Destroy()
			self.rows[userId] = nil
			local label = self.labels[userId]
			if label then
				label:Destroy()
				self.labels[userId] = nil
			end
				if self.selectedUserId == userId then
					self.selectedUserId = nil
					self:setStatus("That neighbour left. Pick an active child.", "warn")
				end
		end
	end
	if #list == 0 then
		self:setStatus("No neighbour children nearby yet.", "warn")
	elseif not self.selectedUserId then
		self:setStatus("Pick a child in range.", "info")
	end
end

function Targeting:updateLabel(target: any)
	if not target.model or not target.inRange then
		local existing = self.labels[target.userId]
		if existing then
			existing:Destroy()
			self.labels[target.userId] = nil
		end
		return
	end
	local model = target.model :: Model
	local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if not part then
		return
	end
	local label = self.labels[target.userId]
	if not label or not label.Parent then
		label = Util.create("BillboardGui", {
			Name = "SabotageHint",
			Size = UDim2.fromOffset(220, 52),
			StudsOffset = Vector3.new(0, 3.5, 0),
			AlwaysOnTop = true,
			Adornee = part,
			Parent = part,
		})
		Util.label({
			Text = target.name .. "'s child",
			Font = Theme.Fonts.header,
			TextSize = 16,
			TextColor3 = Theme.Colors.text,
			TextStrokeTransparency = 0.4,
			Size = UDim2.fromOffset(220, 24),
			Parent = label,
		})
		Util.label({
			Text = "Tap to target",
			Font = Theme.Fonts.plain,
			TextSize = 13,
			TextColor3 = Theme.Colors.menace,
			TextStrokeTransparency = 0.4,
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.fromOffset(220, 20),
			Parent = label,
		})
		self.labels[target.userId] = label
	end
end

function Targeting:clearLabels()
	for userId, label in self.labels do
		label:Destroy()
		self.labels[userId] = nil
	end
end

function Targeting:send()
	local targetUserId = self.selectedUserId
	local itemId = self.selectedItemId
	if not self.isOpen or not self.confirm.Active or not targetUserId or not itemId then
		return
	end
	if os.clock() < self.cooldownUntil then
		self:setStatus("Wait for the cooldown to finish.", "warn")
		return
	end
	if itemId ~= Config.StarterSabotageId and self.store:charges(itemId) <= 0 then
		self:refreshConfirm()
		return
	end
	self.net:request("Sabotage", { itemId = itemId, targetUserId = targetUserId }, function(ok, code)
		local message, tone = Format.codeMessage(ok and "OK" or code, "Sabotage")
		self:setStatus(message, tone)
		if self.onResult and not ok then
			self.onResult(message, tone)
		end
		if ok then
			self:close()
			self.cooldownUntil = os.clock() + Config.AttackerCooldown
			self:refreshChips()
			self:refreshConfirm()
		end
	end)
	self:refreshConfirm()
end

function Targeting:bindWorldClicks()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not self.isOpen then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local position = Vector2.new(input.Position.X, input.Position.Y)
		local panelPosition = self.panel.AbsolutePosition
		local panelSize = self.panel.AbsoluteSize
		if position.X >= panelPosition.X and position.X <= panelPosition.X + panelSize.X
			and position.Y >= panelPosition.Y and position.Y <= panelPosition.Y + panelSize.Y
		then
			return
		end
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local ray = camera:ScreenPointToRay(position.X, position.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local character = Players.LocalPlayer.Character
		params.FilterDescendantsInstances = character and { character } or {}
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * 500, params)
		if not hit then
			return
		end
		local model = Targets.modelFromPart(hit.Instance, Players.LocalPlayer)
		if not model then
			return
		end
		local owner = model:GetAttribute("OwnerUserId")
		if type(owner) == "number" then
			self:selectTarget(owner)
		end
	end)
end

function Targeting:startLoop()
	task.spawn(function()
		while true do
			task.wait(0.4)
			if self.isOpen then
				self:refreshRows()
				self:refreshConfirm()
			end
		end
	end)
end

function Targeting:open()
	if self.isOpen then
		return
	end
	self.isOpen = true
	-- Each attempt needs an explicit target and trick, even after a paid charge ran out.
	self.selectedUserId = nil
	self.selectedItemId = nil
	self.itemScroll.CanvasPosition = Vector2.zero
	self.targetScroll.CanvasPosition = Vector2.zero
	self.root.Visible = true
	self.panelScale.Scale = 0.96
	Util.tween(self.panelScale, 0.16, { Scale = 1 })
	self:refreshRows()
	self:refreshChips()
	self:refreshConfirm()
end

function Targeting:close()
	if not self.isOpen then
		return
	end
	self.isOpen = false
	self.root.Visible = false
	self:clearLabels()
end

function Targeting:toggle()
	if self.isOpen then
		self:close()
	else
		self:open()
	end
end

return Targeting
