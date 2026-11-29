--!strict
-- Bottom action bar. Large touch targets for phones and tablets, with
-- optional keyboard shortcuts on desktop.

local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Util)
local Theme = require(script.Parent.Theme)
local Config = require(script.Parent.Config)

local Controls = {}
Controls.__index = Controls

function Controls.new(parent: Instance, shop: any, targeting: any): any
	local self = setmetatable({}, Controls)
	self.shop = shop
	self.targeting = targeting

	self.bar = Util.create("Frame", {
		Name = "ActionBar",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -26),
		Size = UDim2.fromOffset(0, 88),
		AutomaticSize = Enum.AutomaticSize.X,
		ZIndex = 5,
		Parent = parent,
	})
	Util.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 18),
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = self.bar,
	})

	self.shopButton = Util.button({
		Text = "SHOP  ·  BUY FIRST",
		Size = UDim2.fromOffset(260, 88),
		LayoutOrder = 1,
		Font = Theme.Fonts.title,
		TextSize = 26,
		BackgroundColor3 = Theme.Colors.accent,
		TextColor3 = Theme.Colors.bg,
		Parent = self.bar,
	})
	self.targetButton = Util.button({
		Text = "SABOTAGE  ·  FREE START",
		Size = UDim2.fromOffset(300, 88),
		LayoutOrder = 2,
		Font = Theme.Fonts.title,
		TextSize = 26,
		BackgroundColor3 = Theme.Colors.menace,
		TextColor3 = Theme.Colors.bg,
		Parent = self.bar,
	})

	self.shopButton.Activated:Connect(function()
		self:toggleShop()
	end)
	self.targetButton.Activated:Connect(function()
		self:toggleTargeting()
	end)

	if not UserInputService.TouchEnabled then
		local hint = Util.label({
			Text = "E  Shop    F  Sabotage    Q  Close",
			Font = Theme.Fonts.body,
			TextSize = Theme.Text.small,
			TextColor3 = Theme.Colors.faint,
			TextXAlignment = Enum.TextXAlignment.Center,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -126),
			Size = UDim2.fromOffset(600, 22),
			Parent = parent,
		})
		hint.Name = "KeyHint"
	end

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Config.Keybinds.shop then
			self:toggleShop()
		elseif input.KeyCode == Config.Keybinds.sabotage then
			self:toggleTargeting()
		elseif input.KeyCode == Config.Keybinds.close then
			shop:close()
			targeting:close()
		end
	end)
	return self
end

function Controls:setPortrait(portrait: boolean)
	local layout = self.bar:FindFirstChildOfClass("UIListLayout")
	if portrait then
		self.bar.Position = UDim2.new(0.5, 0, 1, -18)
		self.shopButton.Size = UDim2.fromOffset(420, 150)
		self.targetButton.Size = UDim2.fromOffset(500, 150)
		if layout then
			layout.Padding = UDim.new(0, 12)
		end
	else
		self.bar.Position = UDim2.new(0.5, 0, 1, -26)
		self.shopButton.Size = UDim2.fromOffset(260, 88)
		self.targetButton.Size = UDim2.fromOffset(300, 88)
		if layout then
			layout.Padding = UDim.new(0, 18)
		end
	end
end

function Controls:setBarVisible(visible: boolean)
	self.bar.Visible = visible
	local hint = self.bar.Parent and self.bar.Parent:FindFirstChild("KeyHint")
	if hint and hint:IsA("GuiObject") then
		hint.Visible = visible
	end
end

function Controls:toggleShop()
	self.shop:toggle()
	if self.shop.isOpen then
		self.targeting:close()
	end
end

function Controls:toggleTargeting()
	self.targeting:toggle()
	if self.targeting.isOpen then
		self.shop:close()
	end
end

return Controls
