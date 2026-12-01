--!strict
local CatalogCards = require(script.Parent.CatalogCards)
local DefencePanel = {}
DefencePanel.__index = DefencePanel
local labels = {starter = "Starter protection", starter_protection = "Starter protection", door_lock = "Door lock", guard_dog = "Guard dog", shield = "Shield"}
function DefencePanel.new(parent: Instance, ctx: any): any
	local self: any = setmetatable({ctx = ctx, snapshot = {}, pending = {}}, DefencePanel)
	self.root = ctx.theme.create("Frame", {Name = "DefencePanel", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, parent)
	self.cards = CatalogCards.new(self.root, ctx, "defence", "BuyDefence")
	self.status = ctx.theme.label(self.cards.root, "No protection active", {Name = "ProtectionStatus", Size = UDim2.new(1, -10, 0, 48),
		TextSize = 16, TextWrapped = true, LayoutOrder = -1, AutomaticSize = Enum.AutomaticSize.Y})
	return self
end
function DefencePanel:update(snapshot: any, pending: any)
	self.snapshot = snapshot; self.pending = pending; self.cards:update(snapshot, pending); self:tick(self.ctx.now())
end
function DefencePanel:tick(now: number)
	local protection = self.snapshot.protection
	if protection and protection.endsAt > now then
		self.status.Text = (labels[protection.kind] or "Protection") .. " • " .. math.ceil(protection.endsAt - now) .. "s remaining"
	else self.status.Text = "No protection active. Shield also clears disruption." end
	self.cards:update(self.snapshot, self.pending)
end
function DefencePanel:destroy() self.cards:destroy(); self.root:Destroy() end
return DefencePanel
