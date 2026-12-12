--!strict
-- Item, sabotage-charge and defence shop. The client only requests a purchase;
-- prices and balances are rendered from Catalog and the server snapshot.

local Util = require(script.Parent.Util)
local Theme = require(script.Parent.Theme)
local Format = require(script.Parent.Format)

local Config = require(script.Parent.Config)
local Shop = {}
Shop.__index = Shop

local TABS = {
	{ kind = "item", label = "Items" },
	{ kind = "sabotage", label = "Sabotage" },
	{ kind = "defence", label = "Defence" },
}

local ACTION_FOR_KIND = {
	item = "BuyItem",
	sabotage = "BuyCharge",
	defence = "BuyDefence",
}

function Shop.new(parent: Instance, store: any, net: any, onResult: (string, string) -> (), audio: any?): any
	local self = setmetatable({}, Shop)
	self.store = store
	self.net = net
	self.onResult = onResult
	self.audio = audio
	self.catalog = nil
	self.tab = "item"
	self.cards = {}
	self.tabButtons = {}
	self.isOpen = false

	self.root = Util.create("Frame", {
		Name = "ShopLayer",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = parent,
	})
	self.scrim = Util.create("TextButton", {
		Name = "Scrim",
		BackgroundColor3 = Theme.Colors.bg,
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Size = UDim2.fromScale(1, 1),
		Parent = self.root,
	})
	self.scrim.Activated:Connect(function()
		self:close()
	end)

	self.panel = Util.panel({
		Name = "Panel",
		Active = true,
		Size = UDim2.fromOffset(960, 620),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = Theme.Colors.panel,
		Parent = self.root,
	})
	self.panelScale = Util.create("UIScale", { Scale = 1, Parent = self.panel })

	Util.label({
		Text = "SHOP",
		Font = Theme.Fonts.title,
		TextSize = Theme.Text.title,
		Position = UDim2.fromOffset(28, 18),
		Size = UDim2.fromOffset(300, 38),
		Parent = self.panel,
	})
	Util.label({
		Text = "Spend Cash on your child. Spend Menace on your neighbours.",
		Font = Theme.Fonts.plain,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.fromOffset(28, 54),
		Size = UDim2.fromOffset(520, 20),
		Parent = self.panel,
	})

	self.cashLabel = Util.label({
		Text = "0 Cash",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextColor3 = Theme.Colors.cash,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(600, 20),
		Size = UDim2.fromOffset(240, 30),
		Parent = self.panel,
	})
	self.menaceLabel = Util.label({
		Text = "0 Menace",
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.header,
		TextColor3 = Theme.Colors.menace,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.fromOffset(600, 52),
		Size = UDim2.fromOffset(240, 24),
		Parent = self.panel,
	})

	local close = Util.button({
		Text = "X",
		Size = UDim2.fromOffset(64, 64),
		Position = UDim2.new(1, -88, 0, 18),
		Font = Theme.Fonts.title,
		TextSize = Theme.Text.header,
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.panel,
	})
	close.Activated:Connect(function()
		self:close()
	end)

	local tabsFrame = Util.create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(28, 88),
		Size = UDim2.fromOffset(600, 60),
		Parent = self.panel,
	})
	Util.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tabsFrame,
	})
	for index, tab in TABS do
		local button = Util.button({
			Text = tab.label,
			Size = UDim2.fromOffset(160, 60),
			LayoutOrder = index,
			TextSize = Theme.Text.body,
			BackgroundColor3 = Theme.Colors.raised,
			Parent = tabsFrame,
		})
		button.Activated:Connect(function()
			self:setTab(tab.kind)
		end)
		self.tabButtons[tab.kind] = button
	end

	self.scroll = Util.create("ScrollingFrame", {
		Name = "Grid",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(28, 164),
		Size = UDim2.new(1, -56, 1, -236),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = Theme.Colors.stroke,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = self.panel,
	})
	Util.create("UIGridLayout", {
		CellSize = UDim2.fromOffset(288, 190),
		CellPadding = UDim2.fromOffset(12, 12),
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.scroll,
	})

	self.footer = Util.label({
		Text = "",
		Font = Theme.Fonts.body,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.dim,
		Position = UDim2.new(0, 28, 1, -60),
		Size = UDim2.new(1, -56, 0, 24),
		Parent = self.panel,
	})
	self.sourceNote = Util.label({
		Text = "",
		Font = Theme.Fonts.plain,
		TextSize = Theme.Text.small,
		TextColor3 = Theme.Colors.faint,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(0, 28, 1, -34),
		Size = UDim2.new(1, -56, 0, 20),
		Parent = self.panel,
	})
	self.muteButton = Util.button({
		Name = "MuteToggle",
		Text = "Mute",
		Size = UDim2.fromOffset(132, 42),
		Position = UDim2.new(1, -168, 1, -52),
		TextSize = Theme.Text.small,
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.panel,
	})
	self.muteButton.Activated:Connect(function()
		if self.audio then
			self.audio:setMuted(not self.audio:isMuted())
			self.muteButton.Text = self.audio:isMuted() and "Unmute" or "Mute"
		end
	end)

	self.volumeButton = Util.button({
		Name = "Volume",
		Text = "Vol 50%",
		Size = UDim2.fromOffset(78, 46),
		TextSize = 13,
		BackgroundColor3 = Theme.Colors.raised,
		Parent = self.panel,
	})
	self.volumeButton.Activated:Connect(function()
		if self.audio then
			self.volumeButton.Text = "Vol " .. self.audio:cycleVolume() .. "%"
			self.audio.player.play("purchase")
		end
	end)

	self.storeSubscription = store:subscribe(function()
		self:refresh()
	end)
	self:renderPlaceholder("Waiting for the catalog from the server...")
	return self
end

function Shop:setPortrait(portrait: boolean)
	if portrait then
		-- Keep the modal inside the scaled canvas and leave a usable touch margin.
		self.panel.Size = UDim2.fromOffset(1160, 660)
		self.panel.Position = UDim2.new(0.5, 0, 0.5, 0)
		self.scroll.Position = UDim2.fromOffset(28, 164)
		self.scroll.Size = UDim2.new(1, -56, 1, -236)
	else
		self.panel.Size = UDim2.fromOffset(960, 620)
		self.panel.Position = UDim2.new(0.5, 0, 0.5, 0)
		self.scroll.Position = UDim2.fromOffset(28, 164)
		self.scroll.Size = UDim2.new(1, -56, 1, -236)
	end
end

function Shop:setCatalog(catalog: any)
	self.catalog = catalog
	self:setTab(self.tab)
	if catalog.source == "integration" then
		self.sourceNote.Text = "Live catalog"
	else
		self.sourceNote.Text = "Catalog not published yet. Prices are unavailable."
	end
	self:refresh()
end

function Shop:setTab(kind: string)
	self.tab = kind
	self.scroll.CanvasPosition = Vector2.zero
	for tabKind, button in self.tabButtons do
		button.BackgroundColor3 = tabKind == kind and Theme.Colors.accent or Theme.Colors.raised
		button.TextColor3 = tabKind == kind and Theme.Colors.bg or Theme.Colors.text
	end
	self:rebuild()
end

function Shop:openDestination(destination: string): boolean
	local tabByDestination = {
		items = "item",
		defence = "defence",
		sabotage = "sabotage",
	}
	local tab = tabByDestination[destination]
	if not tab then
		self:open()
		self.footer.Text = "Use the town sign or tabs to choose a shop category."
		return false
	end
	self:setTab(tab)
	self:open()
	return true
end

function Shop:renderPlaceholder(text: string)
	Util.clear(self.scroll)
	Util.label({
		Text = text,
		Font = Theme.Fonts.body,
		TextSize = Theme.Text.body,
		TextColor3 = Theme.Colors.dim,
		TextWrapped = true,
		Size = UDim2.fromOffset(600, 60),
		Parent = self.scroll,
	})
end

function Shop:rebuild()
	self.cards = {}
	if not self.catalog then
		self:renderPlaceholder("Waiting for the catalog from the server...")
		return
	end
	Util.clear(self.scroll)
	local entries = self.catalog.groups[self.tab] or {}
	for index, entry in entries do
		local card = Util.panel({
			Size = UDim2.fromOffset(288, 190),
			LayoutOrder = index,
			BackgroundColor3 = Theme.Colors.raised,
			Parent = self.scroll,
		})
		local title = Util.label({
			Text = entry.label,
			Font = Theme.Fonts.header,
			TextSize = Theme.Text.header,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.fromOffset(260, 28),
			Parent = card,
		})
		local description = Util.label({
			Text = entry.description ~= "" and entry.description or "Effect set by the server.",
			Font = Theme.Fonts.plain,
			TextSize = Theme.Text.small,
			TextColor3 = Theme.Colors.dim,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.fromOffset(14, 40),
			Size = UDim2.fromOffset(260, 52),
			Parent = card,
		})
		local status = Util.label({
			Text = "",
			Font = Theme.Fonts.body,
			TextSize = Theme.Text.small,
			TextColor3 = Theme.Colors.dim,
			Position = UDim2.fromOffset(14, 94),
			Size = UDim2.fromOffset(260, 20),
			Parent = card,
		})
		local firstBadge = Util.label({
			Text = entry.id == "textbook" and "FIRST PURCHASE" or "",
			Font = Theme.Fonts.header,
			TextSize = 11,
			TextColor3 = Theme.Colors.cash,
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.fromOffset(140, 10),
			Size = UDim2.fromOffset(134, 18),
			Parent = card,
		})
			local button = Util.button({
			Text = "Buy",
			Size = UDim2.fromOffset(260, 56),
			Position = UDim2.fromOffset(14, 120),
			TextSize = Theme.Text.body,
			BackgroundColor3 = Theme.Colors.accent,
			TextColor3 = Theme.Colors.bg,
			Parent = card,
		})
		local record = {
			entry = entry,
			button = button,
			status = status,
			firstBadge = firstBadge,
			title = title,
			description = description,
		}
		button.Activated:Connect(function()
			self:buy(record)
		end)
		self.cards[entry.id] = record
	end
	self:refresh()
end

function Shop:isAffordable(entry: any, state: any): (boolean, string)
	local cash = state.cash or 0
	local menace = state.menace or 0
	local costCash = tonumber(entry.costCash)
	local costMenace = tonumber(entry.costMenace)
	if costCash == nil and costMenace == nil then
		return false, "Price pending"
	end
	if costCash and cash < costCash then
		return false, Format.number(costCash - cash) .. " Cash short"
	end
	if costMenace and menace < costMenace then
		return false, Format.number(costMenace - menace) .. " Menace short"
	end
	return true, ""
end

function Shop:refresh()
	local state = self.store:get()
	self.cashLabel.Text = Format.number(state.cash) .. " Cash"
	self.menaceLabel.Text = Format.number(state.menace) .. " Menace"
	for id, record in self.cards do
		local entry = record.entry
		local button = record.button
		local status = record.status
		local pending = self.net:isPending(ACTION_FOR_KIND[entry.kind] or "", { itemId = id })
			or self.net:isPending("EquipItem", { itemId = id })
		local enabled = state.ready == true and not pending
		local buttonText = "Buy"
		local statusText = Format.cost(entry)
		local statusColor = Theme.Colors.dim
		local buttonColor = Theme.Colors.accent
		local buttonTextColor = Theme.Colors.bg
		local cardStroke = button.Parent and button.Parent:FindFirstChildOfClass("UIStroke")

		if not state.ready then
			statusText = "Connecting..."
			enabled = false
		elseif entry.kind == "item" and self.store:owns(id) then
			local active = state.activeItemId == id
			statusText = if active then "Active now" else "Owned"
			statusColor = Theme.Colors.cash
			buttonText = if active then "Equipped" else "Equip free"
			enabled = enabled and not active
			if active then
				buttonColor = Theme.Colors.raised
				buttonTextColor = Theme.Colors.dim
			end
		elseif entry.kind == "sabotage" and entry.id == "suspicious_candy" then
			statusText = "Starter trick. Always free."
			statusColor = Theme.Colors.warn
			buttonText = "No purchase needed"
			enabled = false
			buttonColor = Theme.Colors.raised
			buttonTextColor = Theme.Colors.dim
		else
			local charges = self.store:charges(id)
			if entry.kind == "sabotage" then
				statusText = Format.cost(entry) .. "  ·  Charges: " .. tostring(charges)
			end
			local affordable, shortfall = self:isAffordable(entry, state)
			if not affordable then
				enabled = false
				statusText = if entry.kind == "sabotage" then shortfall .. "  ·  Charges: " .. tostring(charges) else shortfall
				statusColor = Theme.Colors.warn
				buttonText = "Need more"
				buttonColor = Theme.Colors.raised
				buttonTextColor = Theme.Colors.dim
			elseif entry.id == "textbook" then
				statusText = Format.cost(entry) .. "  ·  Best first buy"
				buttonText = "BUY FIRST ITEM"
			end
		end
		if pending then
			buttonText = "Sending..."
			enabled = false
		end
		if entry.kind == "item" and entry.effect and entry.effect ~= "" then
			statusText ..= "  ·  " .. entry.effect
		end
		button.Text = buttonText
		button.Active = enabled
		button.AutoButtonColor = false
		button.BackgroundColor3 = buttonColor
		button.TextColor3 = buttonTextColor
		button.BackgroundTransparency = enabled and 0 or 0.25
		status.Text = statusText
		status.TextColor3 = statusColor
		local firstPurchase = entry.id == "textbook" and not self.store:owns(entry.id)
		if record.firstBadge then
			record.firstBadge.Visible = firstPurchase
		end
		if cardStroke then
			cardStroke.Color = firstPurchase and Theme.Colors.cash or Theme.Colors.stroke
			cardStroke.Thickness = firstPurchase and 3 or Theme.Stroke
		end
	end
end

function Shop:buy(record: any)
	local entry = record.entry
	local action: string? = ACTION_FOR_KIND[entry.kind]
	if not record.button.Active or entry.id == Config.StarterSabotageId then return end
	if entry.kind == "item" and self.store:owns(entry.id) then
		if self.store:get().activeItemId == entry.id then return end
		action = "EquipItem"
	end
	if not action then
		return
	end
	if not self.store:isReady() then
		self:showResult(false, "NOT_READY", action)
		return
	end
	self.net:request(action, { itemId = entry.id }, function(ok, code)
		self:showResult(ok, code, action, entry.label)
		if ok and (action == "BuyItem" or action == "EquipItem") then self:close() end
		self:refresh()
	end)
	self:refresh()
end

function Shop:showResult(ok: boolean, code: string?, action: string, label: string?)
	local message, tone = Format.codeMessage(ok and "OK" or code, action)
	if ok and label then
		if action == "BuyCharge" then message = label .. "  ·  +1 charge. Use it in Sabotage."
		elseif action == "BuyDefence" then message = label .. " active. Check the defence timer."
		else message = label .. " equipped. Watch your child at home!" end
	end
	self.footer.Text = message
	self.footer.TextColor3 = tone == "good" and Theme.Colors.good or Theme.Colors.danger
	if self.onResult then
		self.onResult(message, tone)
	end
end

function Shop:open()
	if self.isOpen then
		return
	end
	self.isOpen = true
	self.root.Visible = true
	self.panelScale.Scale = 0.94
	Util.tween(self.panelScale, 0.18, { Scale = 1 })
	self:refresh()
end

function Shop:close()
	if not self.isOpen then
		return
	end
	self.isOpen = false
	Util.tween(self.panelScale, 0.14, { Scale = 0.94 })
	task.delay(0.15, function()
		if not self.isOpen then
			self.root.Visible = false
		end
	end)
end

function Shop:toggle()
	if self.isOpen then
		self:close()
	else
		self:open()
	end
end

return Shop
