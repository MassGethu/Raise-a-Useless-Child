local Theme = {}

local MIN_TOUCH_HEIGHT = 44
local DEFAULT_CORNER_RADIUS = 8
local DEFAULT_PADDING = 12
local MAX_MODAL_WIDTH = 720

Theme.palette = table.freeze({
	background = Color3.fromRGB(249, 244, 234),
	surface = Color3.fromRGB(255, 251, 242),
	text = Color3.fromRGB(24, 39, 64),
	muted = Color3.fromRGB(102, 110, 121),
	accent = Color3.fromRGB(31, 146, 143),
	success = Color3.fromRGB(42, 155, 83),
	danger = Color3.fromRGB(190, 70, 67),
	warning = Color3.fromRGB(221, 151, 49),
})

local function copyProperties(props)
	local result = {}
	if props then
		for key, value in pairs(props) do
			result[key] = value
		end
	end
	return result
end

local function applyProperties(instance, props)
	for key, value in pairs(props) do
		instance[key] = value
	end
end

local function baseProperties(className)
	if className == "Frame" then
		return {
			BackgroundColor3 = Theme.palette.surface,
			BorderSizePixel = 0,
		}
	elseif className == "ScrollingFrame" then
		return {
			BackgroundColor3 = Theme.palette.surface,
			BorderSizePixel = 0,
			ScrollBarImageColor3 = Theme.palette.accent,
			ScrollBarThickness = 6,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}
	elseif className == "TextLabel" or className == "TextBox" then
		return {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = Enum.Font.Gotham,
			TextColor3 = Theme.palette.text,
			TextSize = 16,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
		}
	elseif className == "TextButton" then
		return {
			AutoButtonColor = true,
			BackgroundColor3 = Theme.palette.accent,
			BorderSizePixel = 0,
			Font = Enum.Font.GothamBold,
			Selectable = true,
			TextColor3 = Theme.palette.surface,
			TextSize = 16,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		}
	end
	return {}
end

function Theme.create(className, props, parent)
	local instance = Instance.new(className)
	local defaults = baseProperties(className)
	applyProperties(instance, defaults)
	applyProperties(instance, props or {})
	if parent then
		instance.Parent = parent
	end
	return instance
end

function Theme.label(parent, text, props)
	local labelProps = copyProperties(props)
	labelProps.Text = text
	return Theme.create("TextLabel", labelProps, parent)
end

local function clampTouchHeight(size)
	if not size then
		return UDim2.new(1, 0, 0, MIN_TOUCH_HEIGHT)
	end
	if size.Y.Scale == 0 and size.Y.Offset < MIN_TOUCH_HEIGHT then
		return UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale, MIN_TOUCH_HEIGHT)
	end
	return size
end

function Theme.button(parent, text, callback, props)
	local buttonProps = copyProperties(props)
	buttonProps.Text = text
	buttonProps.Size = clampTouchHeight(buttonProps.Size)

	local button = Theme.create("TextButton", buttonProps, parent)
	local minimumSize = Instance.new("UISizeConstraint")
	minimumSize.MinSize = Vector2.new(0, MIN_TOUCH_HEIGHT)
	minimumSize.Parent = button

	local focusStroke = Instance.new("UIStroke")
	focusStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	focusStroke.Color = Theme.palette.accent
	focusStroke.Thickness = 2
	focusStroke.Transparency = 1
	focusStroke.Parent = button

	local connections = {}
	local function disconnectAll()
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		table.clear(connections)
	end

	table.insert(connections, button.SelectionGained:Connect(function()
		focusStroke.Transparency = 0
	end))
	table.insert(connections, button.SelectionLost:Connect(function()
		focusStroke.Transparency = 1
	end))
	if typeof(callback) == "function" then
		table.insert(connections, button.Activated:Connect(callback))
	end
	table.insert(connections, button.Destroying:Connect(disconnectAll))

	return button
end

function Theme.corner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, math.max(0, radius or DEFAULT_CORNER_RADIUS))
	corner.Parent = instance
	return corner
end

function Theme.padding(instance, amount)
	local inset = math.max(0, amount or DEFAULT_PADDING)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, inset)
	padding.PaddingBottom = UDim.new(0, inset)
	padding.PaddingLeft = UDim.new(0, inset)
	padding.PaddingRight = UDim.new(0, inset)
	padding.Parent = instance
	return padding
end

function Theme.list(instance, gap)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, math.max(0, gap or DEFAULT_PADDING))
	layout.Parent = instance
	return layout
end

local function formatAmount(amount)
	if amount % 1 == 0 then
		return tostring(math.floor(amount))
	end
	return tostring(amount)
end

function Theme.cost(entry)
	local cash = tonumber(entry and entry.costCash) or 0
	local menace = tonumber(entry and entry.costMenace) or 0
	local parts = {}
	if cash > 0 then
		table.insert(parts, "$" .. formatAmount(cash))
	end
	if menace > 0 then
		table.insert(parts, formatAmount(menace) .. " MP")
	end
	if #parts == 0 then
		return "Free"
	end
	return table.concat(parts, " + ")
end

function Theme.modalSizing(viewport)
	local viewportWidth = math.max(0, viewport and viewport.X or 0)
	local viewportHeight = math.max(0, viewport and viewport.Y or 0)
	-- Landscape keeps 150px at each side for thumbstick/jump. Portrait
	-- reserves the bottom 128px. Use the safe-root size, not physical pixels.
	local landscape = viewportWidth >= 640 and viewportWidth >= viewportHeight * 1.3
	local width = math.max(0, math.min(MAX_MODAL_WIDTH, viewportWidth - (landscape and 300 or 24)))
	local height = math.max(0, viewportHeight - (landscape and 24 or 128))
	return UDim2.fromOffset(width, height)
end

return Theme
