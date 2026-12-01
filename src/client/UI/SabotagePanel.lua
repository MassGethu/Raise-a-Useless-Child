--!strict
local SabotagePanel = {}
SabotagePanel.__index = SabotagePanel
function SabotagePanel.new(parent: Instance, ctx: any): any
	local self: any = setmetatable({ctx = ctx, snapshot = {}, pending = {}, entries = {}, rows = {}, targetButtons = {}, selectedId = nil, selectedTarget = nil}, SabotagePanel)
	local t = ctx.theme
	self.root = t.create("Frame", {Name = "SabotagePanel", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, parent)
	self.scroll = t.create("ScrollingFrame", {Name = "Selection", Size = UDim2.new(1, 0, 1, -62), BackgroundTransparency = 1, Active = true,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ClipsDescendants = true}, self.root)
	t.padding(self.scroll, 4); t.list(self.scroll, 8)
	self.targetHost = t.create("Frame", {Name = "Targets", Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = -1}, self.scroll)
	t.list(self.targetHost, 6)
	self.empty = t.label(self.targetHost, "Approach a neighbour's child to choose a target.", {Name = "TargetHint", Size = UDim2.new(1, 0, 0, 44), TextSize = 16, TextWrapped = true, LayoutOrder = -1})
	for index, entry in ipairs(ctx.catalog) do
		if entry.kind ~= "sabotage" then continue end
		local card = t.create("Frame", {Name = entry.id, LayoutOrder = index, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = t.palette.surface}, self.scroll)
		t.corner(card, 8); t.padding(card, 10); t.list(card, 6)
		t.label(card, entry.label, {Name = "Title", Size = UDim2.new(1, 0, 0, 26), TextSize = 20, LayoutOrder = 1})
		t.label(card, entry.description, {Name = "Benefit", Size = UDim2.new(1, 0, 0, 44), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 16,
			TextWrapped = true, LayoutOrder = 2})
		local count = t.label(card, "", {Name = "Charges", Size = UDim2.new(1, 0, 0, 24), TextSize = 16, LayoutOrder = 3})
		local select = t.button(card, "Select", function() if self.snapshot.ready then self.selectedId = entry.id; self:render() end end,
			{Name = "Select", Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 4})
		local buy
		if entry.id ~= "suspicious_candy" then
			buy = t.button(card, "Buy charge • " .. t.cost(entry), function()
				if self.snapshot.ready and not self.pending["BuyCharge:" .. entry.id] then ctx.request("BuyCharge", entry.id) end
			end, {Name = "BuyCharge", Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 5})
		else self.selectedId = entry.id end
		self.entries[entry.id] = {entry = entry, count = count, select = select, buy = buy}
	end
	self.attack = t.button(self.root, "Select a neighbour above", function()
		if self.snapshot.ready and self.selectedId and self.selectedTarget and not self.pending["Sabotage:" .. self.selectedId] then
			ctx.request("Sabotage", self.selectedId, self.selectedTarget)
		end
	end, {Name = "Attack", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 56), TextSize = 16})
	self:render()
	return self
end
function SabotagePanel:setTargets(rows: any)
	self.rows = {}; local existing = {}
	for index, row in ipairs(rows or {}) do
		self.rows[row.userId] = row; existing[row.userId] = true
		local button = self.targetButtons[row.userId]
		if not button then
			button = self.ctx.theme.button(self.targetHost, row.label, function()
				if self.snapshot.ready and self.rows[row.userId] then self.selectedTarget = row.userId; self:render() end
			end, {Name = "Target_" .. row.userId, Size = UDim2.new(1, 0, 0, 56), TextSize = 16})
			self.targetButtons[row.userId] = button
		end
		button.Text = row.label .. " • " .. math.floor(row.distance + 0.5) .. " studs"; button.LayoutOrder = index
	end
	for id, button in pairs(self.targetButtons) do
		if not existing[id] then button:Destroy(); self.targetButtons[id] = nil end
	end
	if self.selectedTarget and not self.rows[self.selectedTarget] then self.selectedTarget = nil end
	self.empty.Visible = next(self.rows) == nil
	self:render()
end
function SabotagePanel:update(snapshot: any, pending: any) self.snapshot = snapshot; self.pending = pending; self:render() end
function SabotagePanel:render()
	local ready = self.snapshot.ready == true
	local t = self.ctx.theme
	for id, item in pairs(self.entries) do
		item.count.Text = if id == "suspicious_candy" then "Free starter • No charge needed" else "Charges: " .. tostring((self.snapshot.sabotageCharges or {})[id] or 0) .. " • " .. t.cost(item.entry)
		item.select.Text = if id == self.selectedId then "Selected" else "Select prank"
		item.select.Active = ready; item.select.Selectable = ready
		item.select.BackgroundColor3 = if id == self.selectedId then t.palette.success else t.palette.accent
		if item.buy then
			local enabled = ready and not self.pending["BuyCharge:" .. id]
			item.buy.Active = enabled; item.buy.Selectable = enabled; item.buy.AutoButtonColor = enabled
			item.buy.Text = if self.pending["BuyCharge:" .. id] then "Buying..." else "Buy charge • " .. t.cost(item.entry)
		end
	end
	for id, button in pairs(self.targetButtons) do
		button.Active = ready; button.Selectable = ready
		button.BackgroundColor3 = if id == self.selectedTarget then t.palette.success else t.palette.accent
	end
	local target = self.selectedTarget and self.rows[self.selectedTarget]
	local selected = self.selectedId and self.entries[self.selectedId]
	local pending = self.selectedId and self.pending["Sabotage:" .. self.selectedId]
	local enabled = ready and target ~= nil and selected ~= nil and not pending
	self.attack.Active = enabled; self.attack.Selectable = enabled; self.attack.AutoButtonColor = enabled
	self.attack.BackgroundColor3 = if enabled then t.palette.accent else t.palette.muted
	self.attack.Text = if not ready then "Loading..." elseif pending then "Sending..." elseif not target then "Select a neighbour above"
		elseif not selected then "Select a prank above" else "Send " .. selected.entry.label .. "\nto @" .. target.username
end
function SabotagePanel:destroy() self.root:Destroy(); table.clear(self.targetButtons) end
return SabotagePanel
