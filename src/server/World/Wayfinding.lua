--!strict

-- B1 wayfinding is intentionally self-contained.  It consumes the map plan at
-- build time so signs follow the current crescent instead of baking coordinates.
local Wayfinding = {}

type Context = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

type SignSpec = {
	name: string,
	title: string,
	subtitle: string,
	position: Vector3,
	face: Vector3,
	colour: Color3,
	maxDistance: number,
}

local DAYLIGHT_ATMOSPHERE = "B1DayAtmosphere"
local DEFAULT_ACCENT = Color3.fromRGB(43, 111, 157)
local INK = Color3.fromRGB(22, 38, 55)
local PAPER = Color3.fromRGB(255, 248, 225)
local POST = Color3.fromRGB(83, 67, 54)

local function horizontal(vector: Vector3): Vector3
	return Vector3.new(vector.X, 0, vector.Z)
end

local function normalizedOrFallback(vector: Vector3, fallback: Vector3): Vector3
	local flat = horizontal(vector)
	if flat.Magnitude < 0.01 then
		return fallback
	end
	return flat.Unit
end

local function plotColour(plotData: any): Color3
	if typeof(plotData.colour) == "Color3" then
		return plotData.colour
	end
	return DEFAULT_ACCENT
end

local function motifKey(motif: string): string
	local lower = string.lower(motif)
	if string.find(lower, "leaf") or string.find(lower, "tree") or string.find(lower, "garden") then
		return "LEAF"
	elseif string.find(lower, "star") or string.find(lower, "space") or string.find(lower, "sky") then
		return "STAR"
	elseif string.find(lower, "wave") or string.find(lower, "water") or string.find(lower, "ocean") then
		return "WAVE"
	elseif string.find(lower, "gear") or string.find(lower, "tech") or string.find(lower, "computer") then
		return "GEAR"
	elseif string.find(lower, "music") or string.find(lower, "sound") or string.find(lower, "note") then
		return "NOTE"
	elseif string.find(lower, "sun") or string.find(lower, "bright") then
		return "SUN"
	end
	return string.upper(string.sub(motif, 1, 8))
end

local function tuneLabel(gui: BillboardGui, maxDistance: number, offset: Vector3, size: Vector2)
	gui.Size = UDim2.fromOffset(size.X, size.Y)
	gui.StudsOffset = offset
	gui.MaxDistance = maxDistance
	gui.AlwaysOnTop = true
	local label = gui:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.TextScaled = true
		label.TextWrapped = true
		label.Font = Enum.Font.GothamBlack
		label.TextStrokeColor3 = INK
		label.TextStrokeTransparency = 0.12
	end
end

local function boardLabel(common: any, board: BasePart, text: string, colour: Color3, maxDistance: number, size: Vector2, offset: Vector3): BillboardGui
	local gui = common.label(board, text, colour, maxDistance)
	tuneLabel(gui, maxDistance, offset, size)
	return gui
end

local function addPart(common: any, parent: Instance, name: string, size: Vector3, frame: CFrame, colour: Color3, material: Enum.Material?): Part
	return common.part(parent, name, size, frame, colour, material, nil, false)
end

local function addMotifSilhouette(common: any, parent: Instance, frame: CFrame, x: number, key: string, colour: Color3)
	local function part(name: string, size: Vector3, offset: Vector3, rotation: CFrame?)
		local localFrame = frame * CFrame.new(offset)
		if rotation then
			localFrame = localFrame * rotation
		end
		return addPart(common, parent, name, size, localFrame, colour, Enum.Material.Neon)
	end

	-- These compact icons sit above the motif board.  They are deliberately
	-- primitive silhouettes: the icon remains legible without relying on colour.
	if key == "LEAF" then
		part("Stem", Vector3.new(0.32, 1.5, 0.32), Vector3.new(x, 4.7, -20.55))
		local leaf = part("Leaf", Vector3.new(1.9, 1.35, 0.34), Vector3.new(x + 0.45, 5.45, -20.55), CFrame.Angles(0, 0, math.rad(-25)))
		leaf.Shape = Enum.PartType.Ball
	elseif key == "STAR" then
		local centre = part("StarCentre", Vector3.new(1.15, 1.15, 0.34), Vector3.new(x, 5.25, -20.55))
		centre.Shape = Enum.PartType.Ball
		part("StarVertical", Vector3.new(0.3, 2.7, 0.3), Vector3.new(x, 5.25, -20.55))
		part("StarHorizontal", Vector3.new(2.7, 0.3, 0.3), Vector3.new(x, 5.25, -20.55))
	elseif key == "WAVE" then
		part("WaveOne", Vector3.new(2.1, 0.28, 0.3), Vector3.new(x, 4.8, -20.55), CFrame.Angles(0, 0, math.rad(16)))
		part("WaveTwo", Vector3.new(2.1, 0.28, 0.3), Vector3.new(x, 5.3, -20.55), CFrame.Angles(0, 0, math.rad(-16)))
		part("WaveThree", Vector3.new(2.1, 0.28, 0.3), Vector3.new(x, 5.8, -20.55), CFrame.Angles(0, 0, math.rad(16)))
	elseif key == "GEAR" then
		local gear = part("Gear", Vector3.new(1.8, 0.42, 1.8), Vector3.new(x, 5.25, -20.55), CFrame.Angles(math.rad(90), 0, 0))
		gear.Shape = Enum.PartType.Cylinder
		local hub = part("GearHub", Vector3.new(0.62, 0.62, 0.4), Vector3.new(x, 5.25, -20.85))
		hub.Shape = Enum.PartType.Ball
	elseif key == "NOTE" then
		part("NoteStem", Vector3.new(0.3, 2.2, 0.3), Vector3.new(x + 0.45, 5.55, -20.55))
		local head = part("NoteHead", Vector3.new(1.1, 0.72, 0.34), Vector3.new(x - 0.05, 4.75, -20.55), CFrame.Angles(0, 0, math.rad(-12)))
		head.Shape = Enum.PartType.Ball
		part("NoteCrossbar", Vector3.new(1.1, 0.3, 0.3), Vector3.new(x + 0.45, 6.48, -20.55))
	elseif key == "SUN" then
		local sun = part("Sun", Vector3.new(1.45, 1.45, 0.4), Vector3.new(x, 5.25, -20.55))
		sun.Shape = Enum.PartType.Ball
		part("SunRayVertical", Vector3.new(0.24, 2.7, 0.3), Vector3.new(x, 5.25, -20.55))
		part("SunRayHorizontal", Vector3.new(2.7, 0.24, 0.3), Vector3.new(x, 5.25, -20.55))
	else
		-- Unknown motifs still get a stable house-like silhouette plus the text
		-- label, so a new layout motif cannot silently become colour-only.
		part("MotifBody", Vector3.new(2.2, 1.35, 0.34), Vector3.new(x, 4.8, -20.55))
		part("MotifRoofLeft", Vector3.new(1.35, 0.3, 0.34), Vector3.new(x - 0.55, 5.72, -20.55), CFrame.Angles(0, 0, math.rad(35)))
		part("MotifRoofRight", Vector3.new(1.35, 0.3, 0.34), Vector3.new(x + 0.55, 5.72, -20.55), CFrame.Angles(0, 0, math.rad(-35)))
	end
end

local function addHomeWayfinding(ctx: Context, wayfinding: Model, plotData: any, plotModel: Model)
	local common = ctx.common
	local frame = plotData.frame :: CFrame
	local id = plotData.id :: number
	local colour = plotColour(plotData)
	local motif = tostring(plotData.motif or "home")
	local key = motifKey(motif)

	-- The two signs intentionally do not use PlotSign/WorldLabel. WorldService
	-- may replace PlotSign's owner text, but the number and motif remain intact.
	local numberSign = common.model(plotModel, "HomeNumberSign")
	numberSign:SetAttribute("HomeNumber", id)
	numberSign:SetAttribute("SignRole", "wayfinding-number")
	local numberBoard = common.part(
		numberSign,
		"NumberBoard",
		Vector3.new(8.2, 2.5, 0.38),
		frame * CFrame.new(-15.5, 3.0, -20.5),
		PAPER,
		Enum.Material.SmoothPlastic,
		nil,
		false
	)
	common.part(
		numberSign,
		"NumberPost",
		Vector3.new(0.38, 2.2, 0.38),
		frame * CFrame.new(-15.5, 1.25, -20.5),
		POST,
		Enum.Material.Wood,
		nil,
		false
	)
	boardLabel(common, numberBoard, string.format("HOME %02d", id), INK, 105, Vector2.new(190, 54), Vector3.new(0, 0.1, 0))

	local motifSign = common.model(plotModel, "HomeMotifSign")
	motifSign:SetAttribute("Motif", motif)
	motifSign:SetAttribute("MotifKey", key)
	motifSign:SetAttribute("SignRole", "wayfinding-motif")
	local motifBoard = common.part(
		motifSign,
		"MotifBoard",
		Vector3.new(8.2, 2.5, 0.38),
		frame * CFrame.new(15.5, 3.0, -20.5),
		colour,
		Enum.Material.SmoothPlastic,
		nil,
		false
	)
	common.part(
		motifSign,
		"MotifPost",
		Vector3.new(0.38, 2.2, 0.38),
		frame * CFrame.new(15.5, 1.25, -20.5),
		POST,
		Enum.Material.Wood,
		nil,
		false
	)
	boardLabel(common, motifBoard, key, Color3.fromRGB(255, 255, 255), 90, Vector2.new(190, 48), Vector3.new(0, 0.1, 0))
	addMotifSilhouette(common, motifSign, frame, 15.5, key, colour:Lerp(Color3.new(1, 1, 1), 0.15))
end

local function findSightline(layout: any, key: string, fallback: Vector3): Vector3
	local sightlines = layout.sightlines
	if typeof(sightlines) ~= "table" then
		return fallback
	end
	local wanted = string.lower(key)
	for _, sightline in sightlines do
		local label = string.lower(tostring(sightline.label or ""))
		if string.find(label, wanted) then
			if typeof(sightline.from) == "Vector3" then
				return sightline.from
			end
		end
	end
	return fallback
end

local function addDestinationSign(ctx: Context, parent: Model, spec: SignSpec)
	local common = ctx.common
	local sign = common.model(parent, spec.name)
	sign:SetAttribute("SignRole", "destination")
	local facing = normalizedOrFallback(spec.face - spec.position, Vector3.new(0, 0, -1))
	local signPosition = Vector3.new(spec.position.X, 0, spec.position.Z)
	local boardFrame = CFrame.lookAt(signPosition + Vector3.new(0, 3.1, 0), signPosition + Vector3.new(facing.X, 3.1, facing.Z))
	local board = common.part(
		sign,
		"Board",
		Vector3.new(10.5, 3.2, 0.42),
		boardFrame,
		PAPER,
		Enum.Material.SmoothPlastic,
		nil,
		false
	)
	common.part(
		sign,
		"Post",
		Vector3.new(0.42, 2.6, 0.42),
		CFrame.new(signPosition + Vector3.new(0, 1.3, 0)),
		POST,
		Enum.Material.Wood,
		nil,
		false
	)
	boardLabel(common, board, spec.title .. "\n" .. spec.subtitle, INK, spec.maxDistance, Vector2.new(235, 76), Vector3.new(0, 0.15, 0))

	-- A separate arrow marker sits below the board; it is not a beam or path
	-- segment and remains outside the entrance approach by construction.
	local arrowBase = boardFrame * CFrame.new(0, -1.55, -0.3)
	addPart(common, sign, "ArrowStem", Vector3.new(0.24, 0.9, 0.24), arrowBase * CFrame.new(0, -0.15, 0), spec.colour, Enum.Material.Neon)
	addPart(common, sign, "ArrowHead", Vector3.new(1.4, 0.24, 0.24), arrowBase * CFrame.new(0, -0.58, 0), spec.colour, Enum.Material.Neon)
end

local function applyDaylight()
	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 13.5
	lighting.Brightness = 2.2
	lighting.ExposureCompensation = 0.15
	lighting.Ambient = Color3.fromRGB(148, 164, 184)
	lighting.OutdoorAmbient = Color3.fromRGB(188, 198, 211)
	lighting.ColorShift_Top = Color3.fromRGB(8, 12, 18)
	lighting.ColorShift_Bottom = Color3.fromRGB(16, 12, 6)
	lighting.GlobalShadows = true
	lighting.FogColor = Color3.fromRGB(202, 220, 235)
	lighting.FogStart = 220
	lighting.FogEnd = 520

	local atmosphere = lighting:FindFirstChild(DAYLIGHT_ATMOSPHERE)
	if atmosphere == nil then
		atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = DAYLIGHT_ATMOSPHERE
		atmosphere.Parent = lighting
	end
	if atmosphere:IsA("Atmosphere") then
		atmosphere.Density = 0.16
		atmosphere.Offset = 0.15
		atmosphere.Color = Color3.fromRGB(204, 224, 255)
		atmosphere.Decay = Color3.fromRGB(125, 153, 190)
		atmosphere.Glare = 0.08
		atmosphere.Haze = 0.12
	end
end

function Wayfinding.build(ctx: Context)
	applyDaylight()

	local root = ctx.root
	local existing = root:FindFirstChild("Wayfinding")
	local wayfinding: Model
	if existing and existing:IsA("Model") then
		wayfinding = existing
	else
		wayfinding = ctx.common.model(root, "Wayfinding")
	end
	wayfinding:SetAttribute("Design", "bright-daylight-wayfinding")
	wayfinding:SetAttribute("PhoneReadability", "short-all-caps-labels")

	local layout = ctx.layout
	local plots = layout.plots
	if typeof(plots) == "table" then
		for _, plotData in plots do
			local id = plotData.id
			local plotModel = ctx.plots:FindFirstChild(string.format("Plot%02d", id))
			if plotModel and plotModel:IsA("Model") and typeof(plotData.frame) == "CFrame" then
				addHomeWayfinding(ctx, wayfinding, plotData, plotModel)
			end
		end
	end

	local destinations = layout.destinations or {}
	local shopDestination = destinations.shop
	local schoolDestination = destinations.school
	if typeof(shopDestination) == "Vector3" then
		local source = findSightline(layout, "shop", shopDestination + Vector3.new(0, 0, -1))
		local direction = normalizedOrFallback(shopDestination - source, Vector3.new(1, 0, 0))
		local side = Vector3.new(-direction.Z, 0, direction.X)
		addDestinationSign(ctx, wayfinding, {
			name = "ShopWayfindingSign",
			title = "SHOP",
			subtitle = "ITEMS + UPGRADES",
			position = shopDestination + side * 7,
			face = source,
			colour = Color3.fromRGB(239, 166, 45),
			maxDistance = 170,
		})
	end
	if typeof(schoolDestination) == "Vector3" then
		local source = findSightline(layout, "school", schoolDestination + Vector3.new(0, 0, 1))
		local direction = normalizedOrFallback(schoolDestination - source, Vector3.new(-1, 0, 0))
		local side = Vector3.new(-direction.Z, 0, direction.X)
		addDestinationSign(ctx, wayfinding, {
			name = "SchoolWayfindingSign",
			title = "SCHOOL",
			subtitle = "COMPETITIONS",
			position = schoolDestination + side * 7,
			face = source,
			colour = Color3.fromRGB(55, 153, 207),
			maxDistance = 170,
		})
	end

	local park = layout.park
	if park and typeof(park.frame) == "CFrame" then
		local parkPosition = (park.frame * CFrame.new(-32, 0, -3)).Position
		local parkFacing = (park.frame * CFrame.new(0, 0, -28)).Position
		addDestinationSign(ctx, wayfinding, {
			name = "ParkWayfindingSign",
			title = "PARK",
			subtitle = "PLAYGROUND",
			position = parkPosition,
			face = parkFacing,
			colour = Color3.fromRGB(51, 157, 93),
			maxDistance = 170,
		})
	end
end

return Wayfinding
