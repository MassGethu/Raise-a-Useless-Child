--!strict
local CatalogCards = {}
CatalogCards.__index = CatalogCards
function CatalogCards.new(parent: Instance, ctx: any, kind: string, action: string): any
	local t = ctx.theme
	local self: any = setmetatable({ctx = ctx, kind = kind, action = action, cards = {}, snapshot = {}, pending = {}}, CatalogCards)
	self.root = t.create("ScrollingFrame", {Name = kind .. "Cards", Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1, Active = true, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ClipsDescendants = true}, parent)
	t.padding(self.root, 4)
	t.list(self.root, 10)
	for index, entry in ipairs(ctx.catalog) do
		if entry.kind ~= kind then continue end
		local card = t.create("Frame", {Name = entry.id, Size = UDim2.new(1, -10, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = index, BackgroundColor3 = t.palette.surface}, self.root)
		t.corner(card, 10); t.padding(card, 10); t.list(card, 6)
		t.label(card, entry.label, {Name = "Title", Size = UDim2.new(1, 0, 0, 26), TextSize = 20,
			Font = Enum.Font.GothamBold, LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.Y})
		t.label(card, entry.description, {Name = "Benefit", Size = UDim2.new(1, 0, 0, 44), TextSize = 16,
			TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
		t.label(card, "Cost: " .. t.cost(entry), {Name = "Cost", Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 3})
		local status = t.label(card, "", {Name = "Status", Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 4})
		local button = t.button(card, "Buy", function()
			local owned = self.kind == "item" and self.snapshot.ownedItems and self.snapshot.ownedItems[entry.id]
			if self.snapshot.ready == true and not owned and not self.pending[action .. ":" .. entry.id] then
				ctx.request(action, entry.id)
			end
		end, {Name = "Action", Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 5})
		self.cards[entry.id] = {root = card, status = status, button = button, entry = entry}
	end
	return self
end
function CatalogCards:update(snapshot: any, pending: any)
	self.snapshot = snapshot or {}; self.pending = pending or {}
	local now = self.ctx.now()
	for id, card in pairs(self.cards) do
		local owned = self.kind == "item" and self.snapshot.ownedItems and self.snapshot.ownedItems[id] == true
		local active = if self.kind == "item" then self.snapshot.activeItemId == id and owned
			else self.snapshot.protection and self.snapshot.protection.kind == id and self.snapshot.protection.endsAt > now
		local waiting = self.pending[self.action .. ":" .. id] == true
		local enabled = self.snapshot.ready == true and not owned and not waiting
		card.button.Active = enabled; card.button.Selectable = enabled; card.button.AutoButtonColor = enabled
		card.button.BackgroundColor3 = if enabled then self.ctx.theme.palette.accent else self.ctx.theme.palette.muted
		card.button.Text = if not self.snapshot.ready then "Loading..." elseif waiting then "Sending..."
			elseif owned then (if active then "Active item" else "Owned") elseif self.kind == "defence" then "Activate" else "Buy item"
		card.status.Text = if self.kind == "item" then (if active then "Owned • Active" elseif owned then "Owned • Not active" else "Not owned")
			else (if active then "Protection active" else "Temporary protection")
		card.status.TextColor3 = if active then self.ctx.theme.palette.success else self.ctx.theme.palette.muted
	end
end
function CatalogCards:destroy()
	self.root:Destroy(); table.clear(self.cards)
end
return CatalogCards
