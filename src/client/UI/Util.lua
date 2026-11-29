--!strict
-- Small construction helpers. Every element is created here so the modules
-- below stay readable.

local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Theme)

local Util = {}

export type Props = { [string]: any }

function Util.create(className: string, props: Props?, children: { Instance }?): Instance
	local instance = Instance.new(className)
	if props then
		for key, value in props do
			if key ~= "Parent" then
				(instance :: any)[key] = value
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = instance
		end
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

function Util.tween(
	instance: Instance,
	seconds: number,
	goal: Props,
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?
): Tween
	local info = TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
	local tween = TweenService:Create(instance, info, goal)
	tween:Play()
	return tween
end

function Util.corner(radius: number?): UICorner
	return Util.create("UICorner", { CornerRadius = UDim.new(0, radius or Theme.Radius) }) :: UICorner
end

function Util.stroke(color: Color3?, thickness: number?, transparency: number?): UIStroke
	return Util.create("UIStroke", {
		Color = color or Theme.Colors.stroke,
		Thickness = thickness or Theme.Stroke,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}) :: UIStroke
end

function Util.padding(all: number): UIPadding
	return Util.create("UIPadding", {
		PaddingTop = UDim.new(0, all),
		PaddingBottom = UDim.new(0, all),
		PaddingLeft = UDim.new(0, all),
		PaddingRight = UDim.new(0, all),
	}) :: UIPadding
end

function Util.panel(props: Props?, children: { Instance }?): Frame
	local frame = Util.create("Frame", {
		BackgroundColor3 = Theme.Colors.panel,
		BorderSizePixel = 0,
	}) :: Frame
	local propsTable: Props = props or {}
	for key, value in propsTable do
		if key ~= "Parent" and key ~= "BackgroundColor3" then
			(frame :: any)[key] = value
		end
	end
	Util.corner().Parent = frame
	Util.stroke().Parent = frame
	if children then
		for _, child in children do
			child.Parent = frame
		end
	end
	if propsTable.Parent then
		frame.Parent = propsTable.Parent
	end
	return frame
end

function Util.label(props: Props?, children: { Instance }?): TextLabel
	local label = Util.create("TextLabel", {
		BackgroundTransparency = 1,
		Font = Theme.Fonts.body,
		TextColor3 = Theme.Colors.text,
		TextSize = Theme.Text.body,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
	}) :: TextLabel
	local propsTable: Props = props or {}
	for key, value in propsTable do
		if key ~= "Parent" then
			(label :: any)[key] = value
		end
	end
	if children then
		for _, child in children do
			child.Parent = label
		end
	end
	if propsTable.Parent then
		label.Parent = propsTable.Parent
	end
	return label
end

-- A button with a rounded body, a press animation and a caption.
function Util.button(props: Props): TextButton
	local propsTable: Props = props
	local button = Util.create("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Theme.Colors.raised,
		BorderSizePixel = 0,
		Font = Theme.Fonts.header,
		TextSize = Theme.Text.body,
		TextColor3 = Theme.Colors.text,
		Text = "",
	}) :: TextButton
	for key, value in propsTable do
		if key ~= "Parent" then
			(button :: any)[key] = value
		end
	end
	local corner = Util.corner(Theme.RadiusSmall)
	corner.Parent = button
	local stroke = Util.stroke()
	stroke.Parent = button
	local scale = Util.create("UIScale", { Scale = 1 }) :: UIScale
	scale.Parent = button

	button.MouseButton1Down:Connect(function()
		Util.tween(scale, 0.08, { Scale = 0.96 })
	end)
	local function release()
		Util.tween(scale, 0.12, { Scale = 1 })
	end
	button.MouseButton1Up:Connect(release)
	button.MouseLeave:Connect(release)
	button.MouseButton1Click:Connect(function()
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
		sound.Volume = 0.25
		sound.Parent = button
		sound.PlayOnRemove = true
		sound:Destroy()
	end)
	if propsTable.Parent then
		button.Parent = propsTable.Parent
	end
	return button
end

-- Remove all children except layout helpers, so a list can be rebuilt cheaply.
function Util.clear(frame: Instance)
	for _, child in frame:GetChildren() do
		if not child:IsA("UIListLayout")
			and not child:IsA("UIPadding")
			and not child:IsA("UIGridLayout")
			and not child:IsA("UICorner")
			and not child:IsA("UIStroke")
		then
			child:Destroy()
		end
	end
end

function Util.setVisible(instance: Instance, visible: boolean)
	if instance:IsA("GuiObject") then
		instance.Visible = visible
	elseif instance:IsA("LayerCollector") then
		(instance :: ScreenGui).Enabled = visible
	end
end

return Util
