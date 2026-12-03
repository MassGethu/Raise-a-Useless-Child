--!strict
local Shop = {}
Shop.__index = Shop
local tabs = {{id = "parenting", label = "Parenting"}, {id = "sabotage", label = "Mischief"}, {id = "defence", label = "Defence"}}
local actionName = "RaiseAUselessChild.Shop"
local function visibleButton(button: Instance?, root: Instance): boolean
	if not button or not button:IsA("GuiButton") or not button.Active or not button.Selectable or not button:IsDescendantOf(root) then return false end
	local parent: Instance? = button
	while parent and parent ~= root do
		if parent:IsA("GuiObject") and not parent.Visible then return false end
		parent = parent.Parent
	end
	return true
end
function Shop.new(parent: Instance, ctx: any): any
	local self: any = setmetatable({ctx = ctx, panels = {}, buttons = {}, hosts = {}, tab = "parenting", isOpen = false}, Shop)
	self.cas = game:GetService("ContextActionService"); self.gui = game:GetService("GuiService")
	self.input = game:GetService("UserInputService")
	local t = ctx.theme
	self.root = t.create("Frame", {Name = "Shop", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20}, parent)
	self.openButton = t.button(self.root, "Shop [B]", function() self:open() end, {Name = "OpenShop", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8), Size = UDim2.fromOffset(100, 44), ZIndex = 20})
	t.corner(self.openButton, 8)
	self.modal = t.create("Frame", {Name = "Modal", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Visible = false, ClipsDescendants = true, BackgroundColor3 = t.palette.background, ZIndex = 30}, self.root)
	t.corner(self.modal, 12)
	self.title = t.label(self.modal, "Raise. Meddle. Defend.", {Name = "Status", Position = UDim2.fromOffset(12, 8),
		Size = UDim2.new(1, -80, 0, 52), TextSize = 16, TextWrapped = true, ZIndex = 31})
	self.closeButton = t.button(self.modal, "Close", function() self:close() end, {Name = "Close", AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12), Size = UDim2.fromOffset(56, 44), ZIndex = 31})
	for index, tab in ipairs(tabs) do
		self.buttons[tab.id] = t.button(self.modal, tab.label, function() self:open(tab.id) end, {
			Name = tab.id .. "Tab", Position = UDim2.new((index - 1) / 3, 12, 0, 68), Size = UDim2.new(1 / 3, -16, 0, 44), ZIndex = 31})
	end
	self.content = t.create("Frame", {Name = "Content", Position = UDim2.fromOffset(12, 120), Size = UDim2.new(1, -24, 1, -132),
		BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 31}, self.modal)
	for _, tab in ipairs(tabs) do
		local host = t.create("Frame", {Name = tab.id, Size = UDim2.fromScale(1, 1), Visible = tab.id == self.tab, BackgroundTransparency = 1, ZIndex = 32}, self.content)
		self.hosts[tab.id] = host
		self.panels[tab.id] = ctx.panels[tab.id].new(host, ctx)
	end
	self.cas:BindAction(actionName, function(_, state, input)
		if state ~= Enum.UserInputState.Begin or self.input:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
		if input.KeyCode == Enum.KeyCode.B or input.KeyCode == Enum.KeyCode.ButtonY then self:toggle()
		elseif self.isOpen then self:close() end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.B, Enum.KeyCode.ButtonY, Enum.KeyCode.Escape, Enum.KeyCode.ButtonB)
	self.lastViewport = nil
	self:responsive(parent.AbsoluteSize)
	return self
end
function Shop:focusFirst()
	if not self.isOpen then return end
	-- Focusing a card's lower button makes Roblox scroll its title/cost out of
	-- view on short phone screens. Start at the tab; navigation can enter cards.
	self.gui.SelectedObject = self.buttons[self.tab]
end
function Shop:update(snapshot: any, pending: any)
	for _, panel in pairs(self.panels) do panel:update(snapshot, pending) end
	-- Preserve navigation rather than snapping to the first item on every income tick.
	if self.isOpen and not visibleButton(self.gui.SelectedObject, self.modal) then self:focusFirst() end
end
function Shop:setTargets(rows: any) self.panels.sabotage:setTargets(rows) end
function Shop:tick(now: number) self.panels.defence:tick(now) end
function Shop:responsive(viewport: Vector2)
	local changed = not self.lastViewport or self.lastViewport.X ~= viewport.X or self.lastViewport.Y ~= viewport.Y
	if changed then
		-- Device/orientation changes can preserve a stale canvas offset and hide the
		-- first card beneath the tab row. Reset only on viewport changes so normal
		-- user scrolling remains intact.
		for _, host in pairs(self.hosts) do
			local scroll = host:FindFirstChildWhichIsA("ScrollingFrame", true)
			if scroll then scroll.CanvasPosition = Vector2.zero end
		end
		if self.isOpen then self:focusFirst() end
		self.lastViewport = viewport
	end
	self.modal.Size = self.ctx.theme.modalSizing(viewport)
end
function Shop:setFeedback(text: string, tone: string?)
	self.title.Text = text
	self.title.TextColor3 = if tone == "error" or tone == "danger" then self.ctx.theme.palette.danger else self.ctx.theme.palette.text
end
function Shop:open(tab: string?)
	if tab and self.hosts[tab] then self.tab = tab end
	if not self.isOpen then self.previousSelection = self.gui.SelectedObject end
	self.isOpen = true; self.modal.Visible = true; self.openButton.Visible = false
	for id, host in pairs(self.hosts) do
		host.Visible = id == self.tab
		self.buttons[id].BackgroundColor3 = if id == self.tab then self.ctx.theme.palette.accent else self.ctx.theme.palette.muted
	end
	if self.ctx.onShopVisibility then self.ctx.onShopVisibility(true) end
	self:focusFirst()
end
function Shop:close()
	if not self.isOpen then return end
	self.isOpen = false; self.modal.Visible = false; self.openButton.Visible = true
	local previous = self.previousSelection
	self.gui.SelectedObject = if previous and previous:IsDescendantOf(game) then previous else nil
	self.previousSelection = nil
	if self.ctx.onShopVisibility then self.ctx.onShopVisibility(false) end
end
function Shop:toggle() if self.isOpen then self:close() else self:open() end end
function Shop:destroy()
	self:close(); self.cas:UnbindAction(actionName)
	for _, panel in pairs(self.panels) do panel:destroy() end
	self.root:Destroy()
end
return Shop
