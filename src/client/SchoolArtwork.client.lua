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
	local open: {[string]:Frame}={}
	for y=0,h-1 do
		local nextRow: {[string]:Frame}={};local x=0
		while x<w do
			local c=buffer.readu8(indices,y*w+x);local e=x+1
			while e<w and buffer.readu8(indices,y*w+e)==c do e+=1 end
			local key=x..":"..e..":"..c;local cell=open[key]
			if cell then cell.Size=UDim2.fromOffset((e-x)*4,cell.Size.Y.Offset+4)
			else
				cell=Instance.new("Frame");cell.BorderSizePixel=0;cell.BackgroundColor3=colors[c]
				cell.Position=UDim2.fromOffset(x*4,y*4);cell.Size=UDim2.fromOffset((e-x)*4,4);cell.Parent=surface
			end
			nextRow[key]=cell;x=e
		end
		open=nextRow
		if y%20==19 then task.wait() end
	end
	surface:SetAttribute("Renderer","EmbeddedMosaic")
end
local tags=game:GetService("CollectionService")
local function attach(part: Instance)
	if part:IsDescendantOf(workspace) then task.defer(addPrint,part) end
end
tags:GetInstanceAddedSignal("PencilbrookMuseumPrint"):Connect(attach)
for _,part in tags:GetTagged("PencilbrookMuseumPrint") do attach(part) end
