--!nocheck
-- Decorative, local-only badge. Complete meaning remains in the persistent card.
local FeedbackEffects = {}
local colors = {
 positive = Color3.fromRGB(52, 179, 122), negative = Color3.fromRGB(202, 70, 84),
 blocked = Color3.fromRGB(167, 107, 25), neutral = Color3.fromRGB(83, 104, 151),
}
function FeedbackEffects.new(parent)
 local current, tween = nil, nil
 local reduced, destroyed, generation = false, false, 0
 local effects = {}
 local function clear()
  if tween then tween:Cancel(); tween = nil end
  if current then current:Destroy(); current = nil end
 end
 function effects.show(presentation)
  if destroyed or type(presentation) ~= "table" or not colors[presentation.tone] then return false end
  generation += 1
  local token = generation
  clear()
  local root = Instance.new("Frame")
  root.Name = "OutcomeEffect"
  root.AnchorPoint = Vector2.new(1, 0)
  root.Position = UDim2.new(1, -64, 0, 10)
  root.Size = UDim2.fromOffset(44, 44)
  root.BackgroundColor3 = colors[presentation.tone]
  root.BorderSizePixel = 0
  root.Active = false
  root.Selectable = false
  root.ZIndex = 3
  local major = presentation.marker == "★" or presentation.marker == "MAJOR"
  local blocked = presentation.tone == "blocked"
  local negative = presentation.tone == "negative"
  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(if blocked then 0.12 else 0.5, 0)
  corner.Parent = root
  local marker = Instance.new("TextLabel")
  marker.Name = "ShapeMarker"
  marker.Size = UDim2.fromScale(1, 1)
  marker.BackgroundTransparency = 1
  marker.Text = if blocked then "STOP" else if major then "★" else if negative then "!" else "+"
  marker.TextSize = if blocked then 16 else 26
  marker.TextColor3 = Color3.fromRGB(255, 255, 255)
  marker.Font = Enum.Font.GothamBold
  marker.RichText = false
  marker.ZIndex = 4
  marker.Parent = root
  root.Parent = parent
  current = root
  if not reduced then
   tween = game:GetService("TweenService"):Create(root,
    TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    {Position = UDim2.new(1, -64, 0, 6)})
   tween:Play()
  end
  task.delay(0.45, function()
   if not destroyed and token == generation then clear() end
  end)
  return true
 end
 function effects.setReducedMotion(value)
  if destroyed then return end
  reduced = value == true
  if reduced and tween then tween:Cancel(); tween = nil end
 end
 function effects.destroy()
  if destroyed then return end
  destroyed = true
  generation += 1
  clear()
 end
 return effects
end
return FeedbackEffects
