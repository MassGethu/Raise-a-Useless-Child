--!strict
-- Pranks-only furnishings. All extra shelf items are presentation, not purchases.
local P = require(script.Parent.Parent.Primitives)
local Stock = require(script.Parent.Stock)
local Staff = require(script.Parent.Staff)
local Interior = {}
local PURPLE = Color3.fromRGB(137, 88, 180)
local PLUM = Color3.fromRGB(85, 43, 100)
local CREAM = Color3.fromRGB(255, 240, 207)
local GOLD = Color3.fromRGB(242, 187, 66)
local MINT = Color3.fromRGB(108, 199, 165)
local INK = Color3.fromRGB(42, 33, 53)

local function box(parent: Instance, name: string, size: Vector3, cf: CFrame, colour: Color3, solid: boolean?): Part
	local p = P.part(parent, name, size, cf, colour, Enum.Material.SmoothPlastic, nil, solid == true)
	p.CanTouch = false
	p.CanQuery = solid == true
	return p
end
local function label(p: BasePart, text: string, face: Enum.NormalId?, colour: Color3?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PranksLettering"
	gui.Face = face or Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 42
	gui.LightInfluence = 0
	gui.Parent = p
	local textLabel = Instance.new("TextLabel")
	textLabel.BackgroundTransparency = 1
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextScaled = true
	textLabel.TextWrapped = true
	textLabel.TextColor3 = colour or CREAM
	textLabel.Text = text
	textLabel.Parent = gui
end
local function sign(parent: Instance, cf: CFrame, width: number, height: number, text: string, colour: Color3): Part
	local p = box(parent, "ProductSign", Vector3.new(width, height, .12), cf, colour)
	label(p, text)
	return p
end

local function station(parent: Instance, frame: CFrame, x: number, advice: boolean): Attachment?
	local role = if advice then "PrankAdvice" else "Checkout"
	local m = P.model(parent, role)
	local f = frame * CFrame.new(x, 0, 10.5)
	local colour = if advice then PURPLE else PLUM
	box(m, "CounterBase", Vector3.new(8, 2.7, 2.2), f * CFrame.new(0, 1.35, 0), colour, true)
	box(m, "CounterTop", Vector3.new(8.4, .25, 2.5), f * CFrame.new(0, 2.85, 0), CREAM)
	sign(m, f * CFrame.new(0, 1.55, 1.16), 7.2, 1.1, if advice then "PRANK ADVICE" else "CHECKOUT / SABOTAGE", colour)
	sign(m, frame * CFrame.new(x, 7.25, 10.1), 7.5, 1.1, if advice then "ASK OUR BAD IDEAS EXPERT" else "CHARGES & CHECKOUT", colour)
	Staff.build(m, frame * CFrame.new(x, 0, 7.7) * CFrame.Angles(0, math.pi, 0), if advice then "PrankAdvisor" else "PranksCashier", colour)
	if advice then
		box(m, "MonitorStand", Vector3.new(.32, .9, .32), f * CFrame.new(-1, 3.4, 0), INK)
		box(m, "DesktopMonitor", Vector3.new(2.25, 1.5, .22), f * CFrame.new(-1, 4.2, 0), INK)
		local screen = box(m, "DesktopScreen", Vector3.new(2, 1.25, .03), f * CFrame.new(-1, 4.2, -.14), MINT)
		label(screen, "BAD IDEAS\nGOOD SERVICE", Enum.NormalId.Front, INK)
		box(m, "ComputerTower", Vector3.new(.65, 1.45, 1), f * CFrame.new(1, 3.7, 0), PLUM)
		box(m, "Keyboard", Vector3.new(2, .12, .6), f * CFrame.new(-1, 3.04, -.8), INK)
		for row = 0, 2 do
			for key = 0, 6 do
				box(m, "Key", Vector3.new(.19, .03, .12), f * CFrame.new(-1.72 + key * .24, 3.12, -1 + row * .18), CREAM)
			end
		end
		box(m, "Mouse", Vector3.new(.3, .14, .42), f * CFrame.new(.5, 3.08, -.85), CREAM)
		for sheet = 0, 1 do
			local card = box(m, "StickerSheet", Vector3.new(.7, .025, .85), f * CFrame.new(2.7, 3, -.6 + sheet * .85), CREAM)
			label(card, if sheet == 0 then "OOPS!\nWOW!" else "NOT ME\nHEE HEE", Enum.NormalId.Top, PLUM)
		end
		Stock.build(m, f * CFrame.new(-2.9, 2.99, 0) * CFrame.Angles(0, math.pi, 0), "cushion", .65)
		Stock.build(m, f * CFrame.new(2.7, 2.99, .65) * CFrame.Angles(0, math.pi, 0), "confetti", .6)
		return nil
	end
	box(m, "CashDrawer", Vector3.new(2.15, .45, 1.5), f * CFrame.new(-1.4, 3.2, 0), INK)
	box(m, "CashRegister", Vector3.new(1.7, .65, 1), f * CFrame.new(-1.4, 3.72, -.1), PURPLE)
	sign(m, f * CFrame.new(-1.4, 4.3, .2), 1.65, .75, "PRANKS\nSHOP", INK)
	box(m, "RegisterKeys", Vector3.new(1.2, .12, .6), f * CFrame.new(-1.4, 3.97, -.65), CREAM)
	box(m, "Scanner", Vector3.new(.5, .3, .75), f * CFrame.new(.25, 3.12, .1), INK)
	box(m, "BaggingMat", Vector3.new(2.5, .04, 1.75), f * CFrame.new(2.2, 3, 0), MINT)
	local bag = box(m, "PranksPaperBag", Vector3.new(.9, 1.2, .6), f * CFrame.new(2.6, 3.6, -.4), GOLD)
	label(bag, "OOPS!", Enum.NormalId.Back, PLUM)
	for _, dx in {-.25, .25} do box(m, "BagHandle", Vector3.new(.07, .55, .08), f * CFrame.new(2.6 + dx, 4.35, -.4), PLUM) end
	box(m, "BagHandleTop", Vector3.new(.57, .07, .08), f * CFrame.new(2.6, 4.6, -.4), PLUM)
	local queue = box(m, "QueueMark", Vector3.new(4.4, .02, 3), frame * CFrame.new(x, .02, 14), PURPLE:Lerp(CREAM, .45))
	label(queue, "QUEUE HERE", Enum.NormalId.Top, PLUM)
	local host = box(m, "CheckoutPromptHost", Vector3.new(.2, .2, .2), frame * CFrame.new(x, 4.4, 12.7), CREAM)
	host.Transparency = 1
	local anchor = Instance.new("Attachment")
	anchor.Name = "TownPromptAnchor"
	anchor.Parent = host
	return anchor
end

local function aisle(parent: Instance, frame: CFrame, x: number, left: boolean)
	local m = P.model(parent, if left then "SillySurprisesAisle" else "DisguiseAndConfettiAisle")
	local f = frame * CFrame.new(x, 0, -4)
	box(m, "GondolaBase", Vector3.new(2.6, .55, 10), f * CFrame.new(0, .275, 0), CREAM)
	local collider = box(m, "GondolaCollisionProxy", Vector3.new(2.6, 5.4, 10), f * CFrame.new(0, 2.7, 0), CREAM, true)
	collider.Transparency = 1
	box(m, "GondolaBack", Vector3.new(.16, 5.6, 10), f * CFrame.new(0, 3, 0), if left then PURPLE else PLUM)
	local kinds = if left then {"cushion", "chicken", "snake"} else {"eyes", "glasses", "confetti"}
	for row = 0, 2 do
		local y = .75 + row * 1.65
		box(m, "StockShelf", Vector3.new(2.8, .16, 10), f * CFrame.new(0, y, 0), CREAM)
		for _, side in {-1, 1} do
			for n = 0, 3 do
				Stock.build(m, f * CFrame.new(side * .75, y + .09, -3.7 + n * 2.45) * CFrame.Angles(0, if side > 0 then -math.pi / 2 else math.pi / 2, 0), kinds[row + 1], if kinds[row + 1] == "chicken" then .65 elseif kinds[row + 1] == "confetti" then .72 elseif kinds[row + 1] == "snake" then .78 else .9, ({PURPLE, GOLD, MINT, CREAM})[n + 1])
			end
		end
	end
	sign(m, f * CFrame.new(0, 6.2, 5.1), 3.8, .85, if left then "SILLY SURPRISES" else "DISGUISE & POP", if left then PURPLE else PLUM)
end

local function wallShelf(parent: Instance, frame: CFrame, side: number)
	local m = P.model(parent, if side < 0 then "MonkeyAndMoustacheWall" else "ConfettiAndSpringWall")
	local f = frame * CFrame.new(side * 13.3, 0, -4.5) * CFrame.Angles(0, if side < 0 then -math.pi / 2 else math.pi / 2, 0)
	box(m, "Slatwall", Vector3.new(19.5, 6.5, .12), f * CFrame.new(0, 3.5, .6), CREAM:Lerp(GOLD, .12))
	for n = 0, 12 do box(m, "SlatGroove", Vector3.new(19.5, .025, .03), f * CFrame.new(0, .7 + n * .45, .51), GOLD) end
	for row = 0, 2 do
		local y = .8 + row * 1.7
		box(m, "WallShelf", Vector3.new(19.5, .16, 1.4), f * CFrame.new(0, y, 0), CREAM)
		for n = 0, 4 do
			local kind = if side < 0 then ({"monkey", "moustache", "eyes"})[row + 1] else ({"snake", "confetti", "glasses"})[row + 1]
			Stock.build(m, f * CFrame.new(-7.8 + n * 3.9, y + .09, -.1), kind, .8, ({PURPLE, MINT, GOLD, CREAM, PLUM})[n + 1])
		end
	end
	local header = box(m, "WallStockHeader", Vector3.new(18, .7, .1), f * CFrame.new(0, 6.6, .4), PLUM)
	label(header, if side < 0 then "TOY MONKEY / BOXED MISCHIEF" else "SPRINGS, SPECTACLES & CELEBRATIONS", Enum.NormalId.Front)
end

local function hero(parent: Instance, frame: CFrame, name: string, x: number, z: number, kind: string, text: string, width: number, scale: number)
	local m = P.model(parent, name)
	m:SetAttribute("DisplayOnly", true)
	local f = frame * CFrame.new(x, 0, z)
	box(m, "DisplayBase", Vector3.new(width, 1.25, 2.8), f * CFrame.new(0, .625, 0), PLUM, true)
	box(m, "DisplayTop", Vector3.new(width + .2, .18, 3), f * CFrame.new(0, 1.34, 0), CREAM)
	Stock.build(m, f * CFrame.new(0, 1.44, 0) * CFrame.Angles(0, math.pi, 0), kind, scale)
	sign(m, f * CFrame.new(0, .7, 1.46), width - .2, .75, text, PURPLE)
	return m
end

function Interior.build(parent: Instance, frame: CFrame): Attachment
	local root = P.model(parent, "PranksInterior")
	station(root, frame, -8, true)
	local anchor = station(root, frame, 8, false)
	assert(anchor)
	aisle(root, frame, -7, true)
	aisle(root, frame, 7, false)
	wallShelf(root, frame, -1)
	wallShelf(root, frame, 1)
	-- Front endcaps carry the two most immediately legible sabotage displays.
	hero(root, frame, "SuspiciousCandyDisplay", -7, 2.7, "candy", "SUSPICIOUS CANDY / FREE STARTER", 3.6, 1.25)
	hero(root, frame, "GamingConsoleDemo", 7, 2.7, "console", "GAMING CONSOLE / DEMO", 3.6, 1)
	hero(root, frame, "FakeHomeworkRack", -8, -14, "homework", "FAKE HOMEWORK / PERFECTLY WRONG", 4.8, 1.25)
	hero(root, frame, "DrumKitStage", 8, -14, "drums", "DRUM KIT / LOUD IDEAS", 4.8, 1.3)
	local monkey = hero(root, frame, "ToyMonkeyFeature", 0, -14, "monkey", "TOY MONKEY / BOXED CHAOS", 3.8, 1.4)
	monkey:SetAttribute("CatalogItemId", "toy_monkey")
	local island = P.model(root, "JackInTheBoxIsland")
	box(island, "IslandBase", Vector3.new(4.3, .8, 4.3), frame * CFrame.new(0, .4, 1), MINT, true)
	box(island, "IslandTop", Vector3.new(4.5, .18, 4.5), frame * CFrame.new(0, .89, 1), CREAM)
	Stock.build(island, frame * CFrame.new(0, .99, 1) * CFrame.Angles(0, math.pi, 0), "jack", 1.35)
	sign(island, frame * CFrame.new(0, .45, 3.18), 4, .6, "BIG SURPRISE / SMALL DECISIONS", PLUM)
	-- Original fictional backfires; this board is scenery, not a promise of odds.
	local board = box(root, "BackfireHallOfFame", Vector3.new(20.5, 3.6, .14), frame * CFrame.new(0, 7.9, -17.25), GOLD)
	label(board, "BACKFIRE HALL OF FAME\nFake homework? Accidentally learned fractions.\nLoud drums? Discovered perfect rhythm.\nSuspicious candy? Best science project ever.", nil, PLUM)
	for _, x in {-9, 9} do
		local window = P.model(root, "WindowMischief")
		box(window, "WindowDisplayPlinth", Vector3.new(8.5, .5, 1.35), frame * CFrame.new(x, .85, 16.65), GOLD)
		for n = 0, 2 do
			Stock.build(window, frame * CFrame.new(x - 2.6 + n * 2.6, 1.11, 16.6) * CFrame.Angles(0, math.pi, 0), if x < 0 then ({"candy", "chicken", "snake"})[n + 1] else ({"monkey", "confetti", "glasses"})[n + 1], 1.05)
		end
	end
	for _, x in {-7.5, 7.5} do
		for _, z in {-10, 4} do
			local lamp = box(root, "CeilingLight", Vector3.new(4, .12, 1.2), frame * CFrame.new(x, 10.6, z), CREAM)
			lamp.Material = Enum.Material.Neon
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 236, 206)
			light.Range = 22
			light.Brightness = .22
			light.Shadows = false
			light.Parent = lamp
		end
	end
	return anchor
end
return Interior
