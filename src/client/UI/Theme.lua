--!strict
-- Visual tokens for the interface. Colourful, readable, slightly mischievous.

local Theme = {}

Theme.Colors = table.freeze({
	bg = Color3.fromRGB(14, 19, 31),
	panel = Color3.fromRGB(24, 32, 50),
	raised = Color3.fromRGB(33, 44, 68),
	raisedHot = Color3.fromRGB(44, 58, 88),
	stroke = Color3.fromRGB(58, 74, 108),
	text = Color3.fromRGB(242, 246, 255),
	dim = Color3.fromRGB(158, 172, 200),
	faint = Color3.fromRGB(110, 124, 152),
	cash = Color3.fromRGB(92, 228, 138),
	menace = Color3.fromRGB(255, 104, 148),
	accent = Color3.fromRGB(90, 190, 255),
	warn = Color3.fromRGB(255, 208, 92),
	danger = Color3.fromRGB(255, 92, 92),
	good = Color3.fromRGB(92, 228, 138),
	shadow = Color3.fromRGB(4, 6, 12),
})

Theme.Fonts = table.freeze({
	title = Enum.Font.GothamBlack,
	header = Enum.Font.GothamBold,
	body = Enum.Font.GothamMedium,
	plain = Enum.Font.Gotham,
})

Theme.Radius = 14
Theme.RadiusSmall = 10
Theme.Stroke = 2
Theme.Padding = 14

Theme.Text = table.freeze({
	title = 30,
	header = 22,
	body = 17,
	small = 14,
	number = 34,
})

return table.freeze(Theme)
