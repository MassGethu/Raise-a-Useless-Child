--!strict
local P = require(script.Parent.Parent.Primitives)

local Details = {}

function Details.part(parent: Instance, origin: CFrame, name: string, size: Vector3, offset: Vector3, color: Color3, material: Enum.Material, solid: boolean, transparency: number?): Part
	local part = P.part(parent, name, size, origin * CFrame.new(offset), color, material, transparency, solid)
	part.CanTouch = false
	part.CanQuery = solid
	return part
end

function Details.sign(part: BasePart, caption: string, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 48
	gui.LightInfluence = 0.2
	gui.MaxDistance = 110
	gui.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.92, 0.86)
	label.Position = UDim2.fromScale(0.04, 0.07)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = caption
	label.TextColor3 = color
	label.TextScaled = true
	label.Parent = gui
end

function Details.seat(parent: Instance, frame: CFrame, size: Vector3, color: Color3, material: Enum.Material, caption: string)
	local seat = Instance.new("Seat")
	seat.Name = "SocialSeat"
	seat.Anchored = true
	seat.CanTouch = false
	seat.CanCollide = true
	seat.Size = size
	seat.CFrame = frame
	seat.Color = color
	seat.Material = material
	seat.TopSurface = Enum.SurfaceType.Smooth
	seat.BottomSurface = Enum.SurfaceType.Smooth
	seat.Parent = parent

	local anchor = Instance.new("Attachment")
	anchor.Position = Vector3.new(0, 0.55, 0)
	anchor.Parent = seat

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SocialSitPrompt"
	prompt.KeyboardKeyCode = Enum.KeyCode.G
	prompt.ActionText = "Sit"
	prompt.ObjectText = caption
	prompt.MaxActivationDistance = 4.5
	prompt.Parent = anchor
	prompt.Triggered:Connect(function(player: Player)
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if not prompt.Enabled or seat.Occupant or not humanoid or humanoid.Health <= 0 or humanoid.Sit then
			return
		end
		if root and root:IsA("BasePart") and (root.Position - anchor.WorldPosition).Magnitude <= prompt.MaxActivationDistance then
			seat:Sit(humanoid)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		prompt.Enabled = seat.Occupant == nil
	end)
	return seat
end

return Details
