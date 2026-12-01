--!strict
-- Original six-plot B2 marker fixture, not B1's final neighbourhood placement.
-- All geometry is native; no donor archive, package, mesh, or audio is loaded.
local HouseKit = require(script.Parent.HouseKit)
local SchoolKit = require(script.Parent.SchoolKit)
local ParkKit = require(script.Parent.ParkKit)
local Fixture = {}
local CENTERS = {
	Vector3.new(-40, 0, -40), Vector3.new(0, 0, -40), Vector3.new(40, 0, -40),
	Vector3.new(-40, 0, 40), Vector3.new(0, 0, 40), Vector3.new(40, 0, 40),
}
local COLORS = {
	Color3.fromRGB(235,157,132), Color3.fromRGB(143,193,154), Color3.fromRGB(144,180,224),
	Color3.fromRGB(241,205,123), Color3.fromRGB(204,157,212), Color3.fromRGB(174,207,226),
}

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, collide: boolean): Part
	local value = Instance.new("Part")
	value.Name = name
	value.Size = size
	value.CFrame = cf
	value.Color = color
	value.Anchored = true
	value.CanCollide = collide
	value.CanTouch = false
	value.CanQuery = collide
	value.TopSurface = Enum.SurfaceType.Smooth
	value.BottomSurface = Enum.SurfaceType.Smooth
	value.Parent = parent
	return value
end

local function marker(parent: Instance, name: string, pivot: CFrame, offset: Vector3): Part
	-- Marker top, rather than center, is the floor reference used by Placement.
	local value = part(parent, name, Vector3.new(2, 0.1, 2), pivot * CFrame.new(offset.X, -0.05, offset.Z), Color3.new(1,1,1), false)
	value.Transparency = 1
	return value
end

local function sign(parent: Instance, text: string, cf: CFrame): Part
	local board = part(parent, "Sign", Vector3.new(10,2,0.2), cf, Color3.fromRGB(45,73,100), false)
	board:SetAttribute("SignText", text)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Label"
	gui.Face = Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(500,100)
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1,1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.new(1,1,1)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
	return board
end

function Fixture.build(parent: Instance): Instance
	local existing = parent:FindFirstChild("Neighbourhood")
	if existing ~= nil then
		return existing -- validation belongs to WorldService; never destroy B1 geometry
	end
	local root = Instance.new("Model")
	root.Name = "Neighbourhood"
	root:SetAttribute("LayoutKind", "B2FallbackFixture")
	root:SetAttribute("UsesExternalAssets", false)
	local ok, err = pcall(function()
		part(root, "WorldFloor", Vector3.new(200,1,200), CFrame.new(0,-0.5,0), Color3.fromRGB(92,155,82), true)
		local plots = Instance.new("Folder")
		plots.Name = "Plots"
		plots.Parent = root
		for id, center in ipairs(CENTERS) do
			local plot = Instance.new("Model")
			plot.Name = string.format("Plot%02d",id)
			plot:SetAttribute("PlotId",id)
			plot.Parent = plots
			local yaw = if center.Z < 0 then math.pi else 0
			local pivot = CFrame.new(center) * CFrame.Angles(0,yaw,0)
			plot.WorldPivot = pivot
			local bounds = part(plot,"Bounds",Vector3.new(30,12,26),pivot*CFrame.new(0,6,0),COLORS[id],false)
			bounds.Transparency = 1
			marker(plot,"PlayerSpawn",pivot,Vector3.new(0,0,-8))
			marker(plot,"ChildSpawn",pivot,Vector3.zero)
			HouseKit.build(plot,pivot,COLORS[id])
			sign(plot, string.format("PLOT %02d",id), pivot*CFrame.new(0,8,-11.2))
		end
		ParkKit.build(root,CFrame.identity)
		local competition = Instance.new("Model")
		competition.Name = "CompetitionArea"
		competition.Parent = root
		-- SchoolKit's local -Z entrance faces the park after the 180-degree turn.
		SchoolKit.build(competition,CFrame.new(0,0,-78)*CFrame.Angles(0,math.pi,0))
		sign(competition,"COMPETITION SCHOOL",CFrame.new(0,12,-65.5)*CFrame.Angles(0,math.pi,0))
		local shop = Instance.new("Model")
		shop.Name = "Shop"
		shop.Parent = root
		local cf = CFrame.new(72,0,0)
		part(shop,"Floor",Vector3.new(18,1,14),cf*CFrame.new(0,-0.5,0),Color3.fromRGB(202,191,168),true)
		part(shop,"BackWall",Vector3.new(1,11,14),cf*CFrame.new(8.5,5.5,0),Color3.fromRGB(219,143,89),true)
		part(shop,"NorthWall",Vector3.new(18,11,1),cf*CFrame.new(0,5.5,-6.5),Color3.fromRGB(219,143,89),true)
		part(shop,"SouthWall",Vector3.new(18,11,1),cf*CFrame.new(0,5.5,6.5),Color3.fromRGB(219,143,89),true)
		part(shop,"Roof",Vector3.new(18,0.5,14),cf*CFrame.new(0,11.25,0),Color3.fromRGB(78,103,143),true)
		local entrance=part(shop,"Entrance",Vector3.new(0.1,10,10),cf*CFrame.new(-9,5,0),Color3.new(1,1,1),false)
		entrance.Transparency=1
		sign(shop,"SHOP",cf*CFrame.new(-9.1,9,0)*CFrame.Angles(0,math.pi/2,0))
	end)
	if not ok then
		root:Destroy()
		error("World fixture build failed: " .. tostring(err))
	end
	root.Parent = parent
	return root
end
return Fixture
