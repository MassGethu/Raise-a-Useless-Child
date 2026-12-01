--!strict
-- Client presentation coordinator. Never defines remotes or mutates a balance.
local Theme = require(script.Parent.Theme)
local StateStore = require(script.Parent.StateStore)
local Requests = require(script.Parent.Requests)
local Hud = require(script.Parent.Hud)
local Shop = require(script.Parent.Shop)
local ParentingPanel = require(script.Parent.ParentingPanel)
local SabotagePanel = require(script.Parent.SabotagePanel)
local DefencePanel = require(script.Parent.DefencePanel)
local TargetSelection = require(script.Parent.TargetSelection)
local CatalogView = require(script.Parent.CatalogView)
local Controller = {}
Controller.__index = Controller

function Controller.new(deps: any): any
	local self: any = setmetatable({}, Controller)
	self.deps = deps
	self.destroyed = false
	self.started = false
	self.connections = {}
	self.store = StateStore.new()
	self.catalog = {}
	self.catalogLoaded = false
	self.remotesBound = false
	self.feedbackUntil = 0
	self.screen = Theme.create("ScreenGui", {
		Name = "RaiseChildUI", ResetOnSpawn = false, DisplayOrder = 20,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ClipToDeviceSafeArea = true, SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
	}, deps.playerGui)
	self.root = Theme.create("Frame", {
		Name = "SafeRoot", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
	}, self.screen)
	self.feedbackLabel = Theme.label(self.root, "Connecting to your neighbourhood...", {
		Name = "Feedback", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 108),
		Size = UDim2.new(1, -24, 0, 64), BackgroundColor3 = Theme.palette.surface,
		BackgroundTransparency = 0.05, TextWrapped = true, TextSize = 16, ZIndex = 60,
	})
	Theme.corner(self.feedbackLabel, 10)
	Theme.padding(self.feedbackLabel, 8)
	self.requests = Requests.new({
		fire = function(payload: any)
			if not self.actionRequest then error("Game remotes are unavailable") end
			self.actionRequest:FireServer(payload)
		end,
		guid = function() return deps.httpService:GenerateGUID(false) end,
		clock = os.clock,
		onChange = function() self:render() end,
		onFeedback = function(text: string, tone: string, result: any?)
			if result and result.ok then
				if result.action == "Sync" or result.action == "Sabotage" or result.action == "BuyDefence" then return end
				text = if result.action == "BuyItem" then "Item purchased! Your child's state comes from the server."
					else "Charge purchased! Your server inventory is updating."
			end
			self:feedback(text, tone)
		end,
	})
	self.context = {
		theme = Theme, catalog = self.catalog,
		panels = { parenting = ParentingPanel, sabotage = SabotagePanel, defence = DefencePanel },
		now = function() return deps.workspace:GetServerTimeNow() end,
		feedback = function(text: string, tone: string) self:feedback(text, tone) end,
		onShopVisibility = function(open: boolean)
			self.hud.root.Visible = not open
			self.feedbackLabel.Visible = not open and os.clock() < self.feedbackUntil
		end,
		request = function(action: string, itemId: string?, targetUserId: number?)
			if action ~= "Sync" and not self.store:get().ready then
				self:feedback("Your neighbourhood is still loading. Please wait.", "warning")
				return nil, "NOT_READY"
			end
			if not self.remotesBound then
				self:feedback("Game connection is not available yet.", "warning")
				return nil, "UNAVAILABLE"
			end
			return self.requests:send(action, itemId, targetUserId)
		end,
	}
	self.hud = Hud.new(self.root, self.context)
	self.shop = Shop.new(self.root, self.context)
	self.targets = TargetSelection.new({
		workspace = deps.workspace, players = deps.players, localUserId = deps.player.UserId,
		getOrigin = function()
			local character = deps.player.Character
			local part = character and character:FindFirstChild("HumanoidRootPart")
			if part and part:IsA("BasePart") then return part.Position end
			return nil
		end,
	})
	self.unsubscribe = self.store:subscribe(function(snapshot: any)
		self:render()
		if snapshot.ready then
			if not self.wasReady then
				self:feedback("Start with a textbook. Open Shop to raise your child!", "success")
			end
			self.wasReady = true
		end
	end)
	self:render()
	return self
end

function Controller:feedback(text: string, tone: string?)
	if self.destroyed then return end
	self.feedbackLabel.Text = text
	self.feedbackLabel.TextColor3 = if tone == "danger" or tone == "error" then Theme.palette.danger
		elseif tone == "success" then Theme.palette.success else Theme.palette.text
	self.feedbackLabel.Visible = not (self.shop and self.shop.isOpen)
	if self.shop then self.shop:setFeedback(text, tone) end
	self.feedbackUntil = os.clock() + 7
end

function Controller:render()
	if self.destroyed or not self.hud or not self.shop then return end
	local snapshot = self.store:get()
	local pending = self.requests:getPending()
	self.hud:update(snapshot, pending)
	self.shop:update(snapshot, pending)
end

function Controller:notice(notice: any)
	if type(notice) ~= "table" then return end
	local localId = self.deps.player.UserId
	local actor = if type(notice.actorName) == "string" then string.sub(notice.actorName, 1, 100) else "A neighbour"
	local targetPlayer = if type(notice.targetUserId) == "number" then self.deps.players:GetPlayerByUserId(notice.targetUserId) else nil
	local target = if notice.targetUserId == localId then "your" elseif targetPlayer then targetPlayer.DisplayName .. "'s" else "the neighbour's"
	if notice.kind == "Sabotage" or notice.kind == "Defence" then
		if notice.outcome == "blocked" then
			self:feedback(if notice.attackerUserId == localId then "Prank blocked by the neighbour's protection. No charge used." else "Protection blocked " .. actor .. "'s prank!", "warning")
		elseif notice.outcome == "disruption" then
			self:feedback(if notice.attackerUserId == localId then "Prank landed! " .. target .. " child is briefly distracted. Check your Menace." else actor .. " distracted your child. The effect is temporary; a shield can clear it.", "warning")
		elseif notice.outcome == "minor_benefit" or notice.outcome == "major_benefit" then
			self:feedback("Backfire! The prank benefited " .. target .. " child. The attacker earns no Menace.", "success")
		elseif notice.kind == "Defence" then
			self:feedback("Defence updated. Check protection in your HUD.", "success")
		end
	elseif notice.kind == "Competition" then
		local competition = self.store:get().competition
		-- Notice v1 has no typeId. Do not attribute a new event to the previous
		-- event's type when remotes arrive in a different order.
		local typeId = if notice.eventId == competition.eventId then competition.typeId else nil
		local event = if typeId == "maths_exam" then "Maths exam" elseif typeId == "gaming_tournament" then "Gaming tournament" else "School competition"
		if notice.outcome == "announced" then
			self:feedback(event .. " starts soon. Prepare your child!", "warning")
		elseif notice.outcome == "resolved" then
			local winner = if type(notice.winnerName) == "string" then string.sub(notice.winnerName, 1, 100) else "The winner"
			self:feedback(event .. ": " .. winner .. " won! Rewards come from the server.", "success")
		end
	end
end

function Controller:bindRemotes(remotes: Instance): boolean
	local action = remotes:FindFirstChild("ActionRequest")
	local state = remotes:FindFirstChild("StateUpdate")
	local result = remotes:FindFirstChild("ActionResult")
	local notice = remotes:FindFirstChild("Notice")
	if not (action and action:IsA("RemoteEvent") and state and state:IsA("RemoteEvent")
		and result and result:IsA("RemoteEvent") and notice and notice:IsA("RemoteEvent")) then return false end
	self.actionRequest = action
	-- Every listener is installed before the first Sync request.
	table.insert(self.connections, state.OnClientEvent:Connect(function(snapshot) self.store:apply(snapshot) end))
	table.insert(self.connections, result.OnClientEvent:Connect(function(payload) self.requests:handle(payload) end))
	table.insert(self.connections, notice.OnClientEvent:Connect(function(payload) self:notice(payload) end))
	self.remotesBound = true
	self.requests:send("Sync")
	return true
end

function Controller:loadCatalog(module: ModuleScript)
	local ok, raw = pcall(require, module)
	if self.destroyed then return end
	if not ok then self:feedback("The game catalog could not load. Integration needs to check it.", "warning"); return end
	local catalog, missing = CatalogView.normalize(raw)
	self.catalog = catalog
	self.context.catalog = catalog
	self.catalogLoaded = true
	self.shop:destroy()
	self.shop = Shop.new(self.root, self.context)
	self:render()
	if #missing > 0 then self:feedback("Some shop entries are unavailable in this build. No prices have been invented.", "warning") end
end

function Controller:start()
	if self.started or self.destroyed then return end
	self.started = true
	local accumulator = 0
	table.insert(self.connections, self.deps.runService.Heartbeat:Connect(function(dt: number)
		accumulator += dt
		if accumulator < 1 then return end
		accumulator = 0
		self.requests:sweep()
		local now = self.deps.workspace:GetServerTimeNow()
		self.hud:tick(now)
		if self.shop.tick then self.shop:tick(now) end
		if self.store:get().ready then self.shop:setTargets(self.targets:scan()) else self.shop:setTargets({}) end
		local size = self.root.AbsoluteSize
		if size.X > 0 and size.Y > 0 then self.hud:responsive(size); self.shop:responsive(size) end
		if self.feedbackUntil > 0 and os.clock() > self.feedbackUntil then self.feedbackLabel.Visible = false end
	end))
	-- Missing counterpart services remain visibly loading. No production mocks.
	task.spawn(function()
		local warned = false
		local startedAt = os.clock()
		while not self.destroyed and (not self.remotesBound or not self.catalogLoaded) do
			local shared = self.deps.replicatedStorage:FindFirstChild("Shared")
			local catalog = shared and shared:FindFirstChild("Catalog")
			if not self.catalogLoaded and catalog and catalog:IsA("ModuleScript") then self:loadCatalog(catalog) end
			local remotes = self.deps.replicatedStorage:FindFirstChild("GameRemotes")
			if not self.remotesBound and remotes then self:bindRemotes(remotes) end
			if not warned and os.clock() - startedAt > 10 then
				warned = true
				self:feedback("Waiting for server remotes and catalog. This baseline has no gameplay services yet.", "warning")
			end
			task.wait(1)
		end
	end)
end

function Controller:destroy()
	if self.destroyed then return end
	self.destroyed = true
	if self.unsubscribe then self.unsubscribe() end
	for _, connection in ipairs(self.connections) do connection:Disconnect() end
	table.clear(self.connections)
	self.requests:destroy()
	self.targets:destroy()
	self.hud:destroy()
	self.shop:destroy()
	self.store:destroy()
	self.screen:Destroy()
end
return Controller
