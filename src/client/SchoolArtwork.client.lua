--!strict
-- The painting stays in the place. No asset ID, third-party HTTP request, or texture upload.
local enc=game:GetService("EncodingService")
local assets=game:GetService("AssetService")
local data=require(script.Parent:WaitForChild("PortraitData"):WaitForChild("MonaLisa"))
local function decode(s: string): buffer return enc:Base64Decode(buffer.fromstring(s)) end
local function addPrint(part: Instance)
	if not part:IsA("BasePart") or part.Name~="MonaLisaPrint" or part:FindFirstChild("MuseumPrint") then return end
	local surface=Instance.new("SurfaceGui")
	surface.Name="MuseumPrint";surface.Face=Enum.NormalId.Front;surface.LightInfluence=0.18
	surface.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;surface.CanvasSize=Vector2.new(data.Width,data.Height)
	surface.MaxDistance=100;surface.AlwaysOnTop=false;surface.Parent=part
	local ok=pcall(function()
		local size=Vector2.new(data.Width,data.Height)
		local image=assets:CreateEditableImage({Size=size});assert(image,"Image quota unavailable")
		local palette,indices=decode(data.Palette),decode(data.Indices)
		local pixels=buffer.create(data.Width*data.Height*4)
		local colors={}
		for i=0,255 do local j=i*3;colors[i]=buffer.readu8(palette,j)+buffer.readu8(palette,j+1)*256+buffer.readu8(palette,j+2)*65536+4278190080 end
		for i=0,data.Width*data.Height-1 do buffer.writeu32(pixels,4*i,colors[buffer.readu8(indices,i)]) end
		image:WritePixelsBuffer(Vector2.zero,size,pixels)
		local label=Instance.new("ImageLabel");label.Name="MonaLisaReproduction";label.BackgroundTransparency=1;label.Size=UDim2.fromScale(1,1)
		label.ImageContent=Content.fromObject(image);label.Parent=surface
		surface.Destroying:Connect(function() image:Destroy() end)
		surface:SetAttribute("Renderer","EmbeddedPrint")
	end)
	if ok then return end
	-- AssetService can be unavailable in some published experiences. In that case,
	-- use a local approximation of the same source pixels, not a text placeholder.
	local w,h=data.PreviewWidth,data.PreviewHeight
	local indices,palette=decode(data.Preview),decode(data.PreviewPalette)
	local colors={};for i=0,63 do local j=i*3;colors[i]=Color3.fromRGB(buffer.readu8(palette,j),buffer.readu8(palette,j+1),buffer.readu8(palette,j+2)) end
	surface.CanvasSize=Vector2.new(w*4,h*4)
	-- 60x89 preview, sampled at half resolution. Five fixed strips of six
	-- stops per row give a 225-frame fallback without uploaded content.
	for y = 0, h - 1, 2 do
		for x = 0, w - 1, 12 do
			local points = {}
			for i = 0, 5 do
				local index = buffer.readu8(indices, y * w + math.min(w - 1, x + i * 2))
				table.insert(points, ColorSequenceKeypoint.new(i / 5, colors[index]))
			end
			local strip = Instance.new("Frame")
			strip.BorderSizePixel = 0
			strip.BackgroundColor3 = Color3.new(1, 1, 1)
			strip.Position = UDim2.fromOffset(x * 4, y * 4)
			strip.Size = UDim2.fromOffset(math.min(12, w - x) * 4, math.min(2, h - y) * 4)
			local gradient = Instance.new("UIGradient")
			gradient.Color = ColorSequence.new(points)
			gradient.Parent = strip
			strip.Parent = surface
		end
	end
	surface:SetAttribute("Renderer", "EmbeddedStrips")
end
local tags=game:GetService("CollectionService")
local function attach(part: Instance)
	if part:IsDescendantOf(workspace) then task.defer(addPrint,part) end
end
tags:GetInstanceAddedSignal("PencilbrookMuseumPrint"):Connect(attach)
for _,part in tags:GetTagged("PencilbrookMuseumPrint") do attach(part) end
