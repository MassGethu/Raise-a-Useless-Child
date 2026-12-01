--!strict
local CatalogCards = require(script.Parent.CatalogCards)
local ParentingPanel = {}
ParentingPanel.__index = ParentingPanel
function ParentingPanel.new(parent: Instance, ctx: any): any
	local self: any = setmetatable({ctx = ctx, snapshot = {}, pending = {}}, ParentingPanel)
	local t = ctx.theme
	self.root = t.create("Frame", {Name = "ParentingPanel", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, parent)
	local textbook
	for _, entry in ipairs(ctx.catalog) do if entry.id == "textbook" and entry.kind == "item" then textbook = entry end end
	if textbook then
		-- The first purchase is discoverable even in a short landscape viewport.
		self.quick = t.button(self.root, "Buy Textbook • " .. t.cost(textbook) .. "\nStart a book-eating show", function()
			if self.snapshot.ready and not self.snapshot.ownedItems.textbook and not self.pending["BuyItem:textbook"] then
				ctx.request("BuyItem", "textbook")
			end
		end, {Name = "FirstTextbook", Size = UDim2.new(1, 0, 0, 56), TextSize = 16})
		t.corner(self.quick, 8)
	end
	local host = t.create("Frame", {Name = "Catalog", BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, if textbook then 62 else 0),
		Size = UDim2.new(1, 0, 1, if textbook then -62 else 0)}, self.root)
	self.cards = CatalogCards.new(host, ctx, "item", "BuyItem")
	return self
end
function ParentingPanel:update(snapshot: any, pending: any)
	self.snapshot = snapshot; self.pending = pending
	self.cards:update(snapshot, pending)
	if self.quick then
		local owned = snapshot.ownedItems.textbook == true
		local enabled = snapshot.ready and not owned and not pending["BuyItem:textbook"]
		self.quick.Active = enabled; self.quick.Selectable = enabled; self.quick.AutoButtonColor = enabled
		self.quick.Text = if owned then "Textbook owned • " .. (if snapshot.activeItemId == "textbook" then "Active" else "Unlocked")
			elseif not snapshot.ready then "Textbook • Loading..." elseif pending["BuyItem:textbook"] then "Textbook • Buying..."
			else "Buy Textbook • " .. self.ctx.theme.cost(self.cards.cards.textbook.entry) .. "\nStart a book-eating show"
		self.quick.BackgroundColor3 = if enabled then self.ctx.theme.palette.accent else self.ctx.theme.palette.muted
	end
end
function ParentingPanel:destroy() self.cards:destroy(); self.root:Destroy() end
return ParentingPanel
