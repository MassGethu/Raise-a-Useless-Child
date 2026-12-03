--!strict
-- Native, reconstructible south-side walk-in Toys store.
-- The caller invokes Toys.rebuild after Civic.buildShop and Polish.apply.

local P = require(script.Parent.Primitives)
local Interior = require(script.Parent.ToysAssets.Interior)

local Toys = {}

local CENTRE = Vector3.new(22, 0, 57)
-- Owner-approved south-side relocation: local +Z faces north toward the road.
-- All existing roads, crossings, sidewalks and neighbouring models are untouched.
local SITE = CFrame.new(22, 0.44, 91.5) * CFrame.Angles(0, math.pi, 0)

local PINK = Color3.fromRGB(234, 93, 121)
local PINK_DARK = Color3.fromRGB(190, 58, 87)
local GOLD = Color3.fromRGB(244, 178, 53)
local GOLD_DARK = Color3.fromRGB(205, 126, 30)
local CREAM = Color3.fromRGB(255, 239, 191)
local WHITE = Color3.fromRGB(255, 250, 232)
local WINDOW = Color3.fromRGB(113, 190, 211)
local TEDDY = Color3.fromRGB(189, 133, 77)
local TEDDY_LIGHT = Color3.fromRGB(219, 164, 101)
local INK = Color3.fromRGB(48, 42, 55)

local function part(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	colour: Color3,
	material: Enum.Material,
	transparency: number?,
	canCollide: boolean?
): Part
	return P.part(parent, name, size, CFrame.new(position), colour, material, transparency, canCollide)
end

local function panel(
	parent: Instance,
	name: string,
	size: Vector3,
	position: Vector3,
	colour: Color3,
	material: Enum.Material,
	transparency: number?
): Part
	return part(parent, name, size, position, colour, material, transparency, false)
end

local function displayWindow(parent: Instance, side: string, x: number)
		-- Open-backed display windows show the actual stocked interior, not a dark wall.
	part(parent, side .. "DisplayGlass", Vector3.new(7.65, 6.15, 0.12), Vector3.new(x, 5.35, 60.56), WINDOW, Enum.Material.Glass, 0.65, true)

	local frameX = x - 4.25
	local frameX2 = x + 4.25
	panel(parent, side .. "WindowFrameLeft", Vector3.new(0.34, 7.1, 0.25), Vector3.new(frameX, 5.35, 60.54), WHITE, Enum.Material.SmoothPlastic)
	panel(parent, side .. "WindowFrameRight", Vector3.new(0.34, 7.1, 0.25), Vector3.new(frameX2, 5.35, 60.54), WHITE, Enum.Material.SmoothPlastic)
	panel(parent, side .. "WindowFrameTop", Vector3.new(8.8, 0.34, 0.25), Vector3.new(x, 8.9, 60.54), WHITE, Enum.Material.SmoothPlastic)
	panel(parent, side .. "WindowFrameBottom", Vector3.new(8.8, 0.34, 0.25), Vector3.new(x, 1.8, 60.54), WHITE, Enum.Material.SmoothPlastic)
	panel(parent, side .. "DisplayMullion", Vector3.new(0.18, 6.7, 0.18), Vector3.new(x, 5.35, 60.55), WHITE, Enum.Material.SmoothPlastic)
	panel(parent, side .. "DisplayTransom", Vector3.new(8.2, 0.18, 0.18), Vector3.new(x, 7.45, 60.55), WHITE, Enum.Material.SmoothPlastic)

	-- Simple toy displays stay behind the glazing and never block the route.
	panel(parent, side .. "DisplayShelfLow", Vector3.new(6.5, 0.22, 1.2), Vector3.new(x, 2.55, 59.85), GOLD_DARK, Enum.Material.WoodPlanks)
	panel(parent, side .. "DisplayShelfHigh", Vector3.new(5.4, 0.22, 1.0), Vector3.new(x, 4.85, 59.85), GOLD_DARK, Enum.Material.WoodPlanks)
	P.ball(parent, side .. "DisplayToy", 1.15, CFrame.new(x - 1.8, 3.45, 59.55), TEDDY_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	panel(parent, side .. "DisplayBox", Vector3.new(1.5, 1.5, 1.5), Vector3.new(x + 1.25, 5.55, 59.45), Color3.fromRGB(100, 193, 151), Enum.Material.SmoothPlastic)
end

local function preservePrompt(store: Model): (ProximityPrompt?, string?)
	local prompt: ProximityPrompt? = nil
	for _, descendant in store:GetDescendants() do
		if descendant:IsA("ProximityPrompt") and descendant.Name == "TownPrompt" then
			prompt = descendant
			break
		end
	end

	local category = store:GetAttribute("TownDestination")
	if typeof(category) ~= "string" and prompt ~= nil then
		local promptCategory = prompt:GetAttribute("TownDestination")
		if typeof(promptCategory) == "string" then
			category = promptCategory
		end
	end
	return prompt, category :: string?
end

local function buildFacade(staging: Model): Attachment
	-- Lightweight colliding shell: there is deliberately no solid front slab. The
	-- doorway remains open; the windows, back, sides and floor proxy movement.
	part(staging, "StoreFloor", Vector3.new(30.5, 0.3, 36.1), CENTRE + Vector3.new(0, 0.15, 0), Color3.fromRGB(201, 177, 165), Enum.Material.Concrete, nil, true)
	part(staging, "StoreBackProxy", Vector3.new(30.5, 10.8, 0.55), CENTRE + Vector3.new(0, 5.75, -17.775), PINK_DARK, Enum.Material.SmoothPlastic, nil, true)
	part(staging, "StoreSideProxyLeft", Vector3.new(0.75, 10.8, 35.55), CENTRE + Vector3.new(-14.875, 5.75, 0), PINK, Enum.Material.SmoothPlastic, nil, true)
	part(staging, "StoreSideProxyRight", Vector3.new(0.75, 10.8, 35.55), CENTRE + Vector3.new(14.875, 5.75, 0), PINK, Enum.Material.SmoothPlastic, nil, true)

	-- White base and corner pilasters frame two broad windows and leave a
	-- generous five-stud R15 doorway between them.
	part(staging, "WhitePlinthLeft", Vector3.new(11.2, 0.55, 0.8), CENTRE + Vector3.new(-8.9, 0.6, 3.48), WHITE, Enum.Material.SmoothPlastic, nil, false)
	part(staging, "WhitePlinthRight", Vector3.new(11.2, 0.55, 0.8), CENTRE + Vector3.new(8.9, 0.6, 3.48), WHITE, Enum.Material.SmoothPlastic, nil, false)
	for _, x in {-13.45, -5.35, 5.35, 13.45} do
		panel(staging, "WhitePilaster", Vector3.new(0.82, 10.1, 0.72), CENTRE + Vector3.new(x, 5.35, 3.48), WHITE, Enum.Material.SmoothPlastic)
	end

	displayWindow(staging, "Left", 12.0)
	displayWindow(staging, "Right", 32.0)

	-- Door trim is decorative and the door is swung aside; the 5.4-stud
	-- opening is an actual walk-in opening, not a glass collision plane.
	panel(staging, "DoorFrameLeft", Vector3.new(0.45, 8.9, 0.35), CENTRE + Vector3.new(-2.75, 4.65, 3.53), WHITE, Enum.Material.SmoothPlastic)
	panel(staging, "DoorFrameRight", Vector3.new(0.45, 8.9, 0.35), CENTRE + Vector3.new(2.75, 4.65, 3.53), WHITE, Enum.Material.SmoothPlastic)
	panel(staging, "DoorFrameHeader", Vector3.new(5.95, 0.45, 0.35), CENTRE + Vector3.new(0, 9.1, 3.53), WHITE, Enum.Material.SmoothPlastic)
	local openDoor = panel(staging, "OpenDoor", Vector3.new(3.4, 8.0, 0.18), CENTRE + Vector3.new(4.0, 4.25, 3.12), Color3.fromRGB(109, 174, 194), Enum.Material.Glass, 0.3)
	openDoor.CFrame = CFrame.new(CENTRE + Vector3.new(4.0, 4.25, 3.12)) * CFrame.Angles(0, math.rad(-32), 0)
	panel(staging, "DoorHandle", Vector3.new(0.18, 0.55, 0.18), CENTRE + Vector3.new(2.8, 4.45, 2.92), GOLD_DARK, Enum.Material.Metal)

	-- A low fascia, shallow canopy and alternating front bands establish the
	-- golden/cream awning facing +Z without adding a collision obstacle.
	part(staging, "FacadeHeader", Vector3.new(28.1, 1.35, 0.72), CENTRE + Vector3.new(0, 10.35, 3.48), PINK, Enum.Material.SmoothPlastic, nil, false)
	part(staging, "AwningTop", Vector3.new(29.6, 0.32, 3.15), CENTRE + Vector3.new(0, 11.25, 4.35), GOLD, Enum.Material.SmoothPlastic, nil, false)
	for index = -7, 7 do
		local colour = if index % 2 == 0 then CREAM else GOLD_DARK
		panel(staging, "AwningTopStripe", Vector3.new(1.98, 0.08, 3.15), CENTRE + Vector3.new(index * 1.96, 11.44, 4.35), colour, Enum.Material.SmoothPlastic)
		panel(staging, "AwningStripe", Vector3.new(1.65, 1.05, 0.22), CENTRE + Vector3.new(index * 2.0, 10.78, 5.88), colour, Enum.Material.SmoothPlastic)
	end
	part(staging, "StoreCornice", Vector3.new(31.1, 0.62, 36.7), CENTRE + Vector3.new(0, 11.85, 0), WHITE, Enum.Material.SmoothPlastic, nil, false)

	part(staging, "StoreSignFrame", Vector3.new(21.2, 3.2, 0.36), CENTRE + Vector3.new(0, 13.65, 3.02), WHITE, Enum.Material.SmoothPlastic, nil, false)
	local sign = part(staging, "StoreSign", Vector3.new(20.5, 2.65, 0.5), CENTRE + Vector3.new(0, 13.65, 3.15), Color3.fromRGB(62, 122, 172), Enum.Material.SmoothPlastic, nil, false)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "FacadeLettering"
	gui.Face = Enum.NormalId.Back -- outward +Z, matching the high-street approach
	gui.LightInfluence = 0
	gui.AlwaysOnTop = false
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 34
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = WHITE
	label.TextStrokeColor3 = Color3.fromRGB(32, 62, 92)
	label.TextStrokeTransparency = 0.55
	label.Text = "TOYS"
	label.Parent = gui

	-- A small block stack and teddy retain the original landmark language while
	-- keeping the silhouette below a compact storefront scale.
	part(staging, "ToysBlock", Vector3.new(3.0, 2.6, 2.6), CENTRE + Vector3.new(-6.2, 16.1, 1.35), Color3.fromRGB(100, 193, 151), Enum.Material.SmoothPlastic, nil, false)
	part(staging, "ToysBlock", Vector3.new(2.5, 2.5, 2.5), CENTRE + Vector3.new(-3.8, 17.65, 1.45), Color3.fromRGB(255, 116, 105), Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyBody", 3.25, CFrame.new(CENTRE + Vector3.new(4.0, 17.05, 1.35)), TEDDY, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyPaw", 1.15, CFrame.new(CENTRE + Vector3.new(2.75, 15.75, 2.25)), TEDDY_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyPaw", 1.15, CFrame.new(CENTRE + Vector3.new(5.25, 15.75, 2.25)), TEDDY_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyEar", 0.95, CFrame.new(CENTRE + Vector3.new(2.85, 18.45, 1.35)), TEDDY_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyEar", 0.95, CFrame.new(CENTRE + Vector3.new(5.15, 18.45, 1.35)), TEDDY_LIGHT, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyMuzzle", 0.9, CFrame.new(CENTRE + Vector3.new(4.0, 16.95, 2.8)), CREAM, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyEye", 0.22, CFrame.new(CENTRE + Vector3.new(3.55, 17.6, 2.83)), INK, Enum.Material.SmoothPlastic, nil, false)
	P.ball(staging, "TeddyEye", 0.22, CFrame.new(CENTRE + Vector3.new(4.45, 17.6, 2.83)), INK, Enum.Material.SmoothPlastic, nil, false)

	-- Retain the baseline facade composition, translated to the deeper front edge.
	-- The shell and roof stay centred; every facade ornament moves together.
	local shell = {StoreFloor=true, StoreBackProxy=true, StoreSideProxyLeft=true,
		StoreSideProxyRight=true, StoreCornice=true}
	for _, descendant in staging:GetDescendants() do
		if descendant:IsA("BasePart") and not shell[descendant.Name] then
			descendant.CFrame += Vector3.new(0,0,14)
		end
	end
	local anchor = Interior.build(staging,CFrame.new(CENTRE + Vector3.new(0,.3,0)))
	local transform = SITE * CFrame.new(-CENTRE)
	for _, descendant in staging:GetDescendants() do
		if descendant:IsA("BasePart") then descendant.CFrame = transform * descendant.CFrame end
	end
	-- A Toys-owned, level apron joins the unchanged public sidewalk at Z=69.
	-- It ends at the threshold; its flush surface adds no road barrier.
	part(staging,"ToysApproach",Vector3.new(12,.3,5.5),Vector3.new(22,.59,71.75),WHITE,Enum.Material.Concrete,nil,true)
	return anchor
end

function Toys.rebuild(store: Model)
	assert(store:IsA("Model"), "Toys.rebuild expects a store Model")

	local prompt, category = preservePrompt(store)
	local staging = Instance.new("Model")
	staging.Name = "ToysFacadeBuild"
	staging.Parent = store
	local anchor = buildFacade(staging)

	if prompt ~= nil then
		-- Move the original prompt before removing the old StoreSign and its
		-- attachment. Its instance identity and existing attributes survive.
		prompt.Parent = anchor
	else
		-- The normal Civic path always supplies this prompt; this fallback keeps
		-- the rebuild self-healing for a hand-authored store fixture.
		local fallback = Instance.new("ProximityPrompt")
		fallback.Name = "TownPrompt"
		fallback.ObjectText = "TOYS"
		fallback.ActionText = "Open"
		fallback.MaxActivationDistance = 12
		fallback.RequiresLineOfSight = false
		fallback:SetAttribute("TownDestination", category or "items")
		fallback.Parent = anchor
	end

	-- Only children are replaced. Attributes on the store model, including
	-- TownDestination, are deliberately not read-modify-written or cleared.
	for _, child in store:GetChildren() do
		if child ~= staging then
			child:Destroy()
		end
	end

	-- Flatten the staged build so the resulting tree resembles the original
	-- storefront and downstream callers can continue using store descendants.
	for _, child in staging:GetChildren() do
		child.Parent = store
	end
	staging:Destroy()
	store:SetAttribute("InteriorWidth",29)
	store:SetAttribute("InteriorDepth",35)
	store:SetAttribute("InteriorFloorArea",1015)
	store:SetAttribute("FootprintApproval","Owner: south-side; preserve all existing routes")
end

return Toys
