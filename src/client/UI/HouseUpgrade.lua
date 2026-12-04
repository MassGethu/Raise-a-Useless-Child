--!strict
-- Presentation only. No client balance mutation, price or level in requests.
local HouseUpgrade = {}
local function create(className: string, props: any): any
	local object = Instance.new(className)
	for key, value in props do object[key] = value end
	return object
end
function HouseUpgrade.new(screen: ScreenGui, store: any, net: any, toast: (string, string) -> ()): any
	local self: any = {plotId = nil, pending = false}
	local root = create("Frame", {Name="HouseUpgradeConfirmation", Parent=screen, Visible=false,
		AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5), Size=UDim2.fromScale(.88,.85),
		BackgroundColor3=Color3.fromRGB(31,48,57), ZIndex=50})
	self.root = root
	create("UISizeConstraint", {Parent=root, MaxSize=Vector2.new(420,240)})
	create("UICorner", {Parent=root, CornerRadius=UDim.new(0,14)})
	local title = create("TextLabel", {Parent=root, Name="Title", BackgroundTransparency=1, Position=UDim2.fromOffset(16,12),
		Size=UDim2.new(1,-80,0,30), Text="Your Level 2 home", TextSize=24, Font=Enum.Font.GothamBold, TextColor3=Color3.fromRGB(249,246,232), ZIndex=51})
	local detail = create("TextLabel", {Parent=root, Name="Details", BackgroundTransparency=1, Position=UDim2.fromOffset(16,50),
		Size=UDim2.new(1,-32,1,-118), TextWrapped=true, TextSize=18, Font=Enum.Font.Gotham, TextColor3=Color3.fromRGB(224,233,229), ZIndex=51})
	local buy = create("TextButton", {Parent=root, Name="ConfirmHouseUpgrade", Position=UDim2.new(0,16,1,-60), Size=UDim2.new(1,-32,0,44),
		Text="Buy Level 2", TextSize=19, Font=Enum.Font.GothamBold, BackgroundColor3=Color3.fromRGB(111,177,135), TextColor3=Color3.fromRGB(20,40,34), ZIndex=51})
	create("UICorner", {Parent=buy, CornerRadius=UDim.new(0,8)})
	local close = create("TextButton", {Parent=root, Name="CloseHouseUpgrade", Position=UDim2.new(1,-52,0,8), Size=UDim2.fromOffset(44,44),
		Text="X", TextSize=20, BackgroundTransparency=1, TextColor3=Color3.fromRGB(249,246,232), ZIndex=52})
	local function render()
		local state = store:get()
		local price = state.houseUpgradeCostCash
		local canBuy = state.ready and state.plotId == self.plotId and state.houseLevel == 1 and type(price)=="number" and state.cash >= price and not self.pending
		buy.Active = canBuy
		buy.AutoButtonColor = canBuy
		buy.BackgroundColor3 = if canBuy then Color3.fromRGB(111,177,135) else Color3.fromRGB(123,136,135)
		buy.Text = if self.pending then "Purchasing…" elseif state.houseLevel == 2 then "Level 2 owned" elseif type(price)~="number" then "Waiting for server…" elseif state.cash < price then "Need " .. tostring(price-state.cash) .. " more Cash" else "Buy for " .. tostring(price) .. " Cash"
		detail.Text = if state.houseLevel == 2 then "Your new home is ready. It follows your profile when you rejoin." else "Two bedrooms, living/kitchen and a study room.\n" .. (if type(price)=="number" then tostring(price) .. " Cash • You have " .. tostring(state.cash) else "Waiting for the server price") .. "\nHouse only; your child stays unchanged."
	end
	function self.close() root.Visible=false end
	function self.openPrompt(prompt: ProximityPrompt)
		local state = store:get()
		local plotId = prompt:GetAttribute("PlotId")
		if not state.ready or state.plotId ~= plotId then toast("This upgrade belongs to another plot.", "warning"); return end
		self.plotId = plotId
		render()
		root.Visible=true
	end
	close.Activated:Connect(self.close)
	buy.Activated:Connect(function()
		local state = store:get()
		if self.pending or not state.ready or state.plotId ~= self.plotId or state.houseLevel ~= 1 or type(state.houseUpgradeCostCash)~="number" or state.cash < state.houseUpgradeCostCash then return end
		self.pending=true
		render()
		net:request("UpgradeHouse", {plotId=self.plotId}, function(ok: boolean, code: string?)
			self.pending=false
			render()
			if ok then self.close(); toast("Level 2 purchased. Welcome to your new home!", "success")
			elseif code=="INSUFFICIENT_FUNDS" then toast("Not enough Cash. Your house is unchanged.", "warning")
			elseif code=="ALREADY_OWNED" then toast("You already own Level 2.", "info")
			else toast("Upgrade not confirmed (" .. tostring(code) .. "). Syncing your house state.", "warning"); net:sync() end
		end)
	end)
	self.disconnect = store:subscribe(function() if root.Visible then render() end end)
	return self
end
return HouseUpgrade
