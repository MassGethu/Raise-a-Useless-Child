--!strict

-- Corner shop slice for the B1 park-crescent layout.
--
-- Geometry is deliberately frame-relative: the reducer supplies the shop
-- frame from Layout.lua, so this module does not duplicate world coordinates.
-- The displayed props are source-derived Suburban Study pieces and are always
-- requested with primitive=true to keep this slice mesh-independent.

export type BuildContext = {
	root: Model,
	plots: Folder,
	layout: any,
	common: any,
	props: any,
}

local Shop = {}

local WALL = Color3.fromRGB(235, 226, 204)
local TRIM = Color3.fromRGB(54, 66, 78)
local CORAL = Color3.fromRGB(224, 91, 103)
local CREAM = Color3.fromRGB(255, 242, 203)
local TEAL = Color3.fromRGB(53, 157, 155)
local GLASS = Color3.fromRGB(137, 221, 232)
local WOOD = Color3.fromRGB(130, 82, 54)
local FLOOR = Color3.fromRGB(213, 205, 184)

local function placeFrame(shopFrame: CFrame, x: number, y: number, z: number): CFrame
	return shopFrame * CFrame.new(x, y, z)
end

local function part(
	common: any,
	parent: Instance,
	name: string,
	size: Vector3,
	shopFrame: CFrame,
	x: number,
	y: number,
	z: number,
	colour: Color3,
	material: Enum.Material?,
	transparency: number?,
	collide: boolean?
): Part
	return common.part(parent, name, size, placeFrame(shopFrame, x, y, z), colour, material, transparency, collide)
end

local function addFrontWindow(common: any, parent: Instance, shopFrame: CFrame, side: string, x: number)
	part(common, parent, "DisplayWindow" .. side, Vector3.new(8.2, 4.6, 0.18), shopFrame, x, 4.5, -3.36, GLASS, Enum.Material.Glass, 0.2, false)
	part(common, parent, "DisplayWindowTrim" .. side .. "Top", Vector3.new(8.6, 0.28, 0.42), shopFrame, x, 6.92, -3.52, TRIM, Enum.Material.Metal)
	part(common, parent, "DisplayWindowTrim" .. side .. "Bottom", Vector3.new(8.6, 0.28, 0.42), shopFrame, x, 2.08, -3.52, TRIM, Enum.Material.Metal)
	part(common, parent, "DisplayWindowTrim" .. side .. "Left", Vector3.new(0.28, 4.6, 0.42), shopFrame, x - 4.15, 4.5, -3.52, TRIM, Enum.Material.Metal)
	part(common, parent, "DisplayWindowTrim" .. side .. "Right", Vector3.new(0.28, 4.6, 0.42), shopFrame, x + 4.15, 4.5, -3.52, TRIM, Enum.Material.Metal)
end

function Shop.build(ctx: BuildContext): Model
	local common = ctx.common
	local shopSpec = ctx.layout.shop
	assert(shopSpec ~= nil, "Layout.shop is required to build Shop")
	local shopFrame: CFrame = shopSpec.frame
	local shop = common.model(ctx.root, "Shop") :: Model
	shop:SetAttribute("WorldSlice", "B1-corner-shop")
	shop:SetAttribute("PropSource", "SuburbanStudy_Donor:108421953981709")
	shop:SetAttribute("TownAndSuburbStaging", "absent")
	shop:SetAttribute("Footprint", "local x +/-17, z +/-15")

	-- A full-width slab establishes the exact 34 x 30 local footprint. The
	-- front strip is intentionally open forecourt from z=-15 through z=-4.
	-- Top Y=0.8 leaves only a 0.11-stud step from the 0.69 approach surface.
	part(common, shop, "Platform", Vector3.new(34, 0.5, 30), shopFrame, 0, 0.55, 0, FLOOR, Enum.Material.Concrete)
	part(common, shop, "Forecourt", Vector3.new(33.6, 0.04, 11), shopFrame, 0, 0.82, -9.5, CREAM, Enum.Material.SmoothPlastic, nil, false)

	-- Side and rear shell. The front facade stops at z=-3, leaving the full
	-- center approach open before the entrance.
	part(common, shop, "LeftWall", Vector3.new(0.6, 8.2, 18), shopFrame, -16.1, 4.6, 6, WALL, Enum.Material.Brick)
	part(common, shop, "RightWall", Vector3.new(0.6, 8.2, 18), shopFrame, 16.1, 4.6, 6, WALL, Enum.Material.Brick)
	part(common, shop, "RearWall", Vector3.new(32, 8.2, 0.6), shopFrame, 0, 4.6, 14.1, WALL, Enum.Material.Brick)
	part(common, shop, "LeftFrontPier", Vector3.new(10.4, 8.2, 0.6), shopFrame, -10.8, 4.6, -3, WALL, Enum.Material.Brick)
	part(common, shop, "RightFrontPier", Vector3.new(10.4, 8.2, 0.6), shopFrame, 10.8, 4.6, -3, WALL, Enum.Material.Brick)
	part(common, shop, "EntranceHeader", Vector3.new(10.4, 1.0, 0.6), shopFrame, 0, 8.9, -3, TRIM, Enum.Material.Metal)
	part(common, shop, "EntrancePostLeft", Vector3.new(0.45, 8.2, 0.7), shopFrame, -5.0, 4.6, -3.08, TRIM, Enum.Material.Metal)
	part(common, shop, "EntrancePostRight", Vector3.new(0.45, 8.2, 0.7), shopFrame, 5.0, 4.6, -3.08, TRIM, Enum.Material.Metal)

	addFrontWindow(common, shop, shopFrame, "Left", -10.8)
	addFrontWindow(common, shop, shopFrame, "Right", 10.8)

	-- Invisible audit volume documenting the clear, non-colliding 8-stud
	-- doorway. It is not a gameplay trigger.
	common.marker(shop, "EntranceClearance", Vector3.new(8, 8, 4), placeFrame(shopFrame, 0, 4.5, -3.4))

	-- Distinctive alternating canopy stripes and a low valance. All awning
	-- pieces stay inside the +/-17 x, +/-15 z shop footprint.
	for index = 1, 9 do
		local x = -8 + (index - 1) * 2
		local stripeColour = if index % 2 == 0 then CREAM else CORAL
		part(common, shop, string.format("AwningStripe%02d", index), Vector3.new(2.0, 0.45, 4.6), shopFrame, x, 8.35, -4.85, stripeColour, Enum.Material.SmoothPlastic)
		part(common, shop, string.format("AwningValance%02d", index), Vector3.new(2.0, 0.7, 0.28), shopFrame, x, 7.85, -7.05, stripeColour, Enum.Material.SmoothPlastic, nil, false)
	end
	part(common, shop, "AwningBackBeam", Vector3.new(18.4, 0.55, 0.55), shopFrame, 0, 8.65, -3.05, TRIM, Enum.Material.Metal)
	part(common, shop, "AwningPostLeft", Vector3.new(0.6, 7.3, 0.6), shopFrame, -9.5, 4.1, -4.9, CREAM, Enum.Material.WoodPlanks)
	part(common, shop, "AwningPostRight", Vector3.new(0.6, 7.3, 0.6), shopFrame, 9.5, 4.1, -4.9, CREAM, Enum.Material.WoodPlanks)

	-- A raised roof cap and readable sign create a silhouette visible from the
	-- junction without lowering the doorway clearance.
	part(common, shop, "RoofCap", Vector3.new(32.4, 0.8, 18.5), shopFrame, 0, 9.25, 5.0, TRIM, Enum.Material.Metal)
	local sign = part(common, shop, "ShopSign", Vector3.new(13, 2.2, 0.45), shopFrame, 0, 11.0, -2.7, TEAL, Enum.Material.SmoothPlastic)
	common.label(sign, "CORNER SHOP", Color3.fromRGB(255, 255, 255), 140)
	part(common, shop, "SignAccent", Vector3.new(8, 0.22, 0.5), shopFrame, 0, 9.7, -2.7, CORAL, Enum.Material.Neon, nil, false)

	-- Counter remains on the right side of the opening, outside the +/-4
	-- center approach. Its prompt is deliberately within 12 studs of the
	-- forecourt approach and uses the shared UI routing API.
	local counter = part(common, shop, "Counter", Vector3.new(3.0, 2.4, 1.3), shopFrame, 5.5, 1.9, -4.35, WOOD, Enum.Material.WoodPlanks)
	common.panelPrompt(counter, "ShopPrompt", "Shop", "Open shop", "Corner Shop")
	part(common, shop, "CounterTop", Vector3.new(3.4, 0.25, 1.55), shopFrame, 5.5, 3.23, -4.35, CREAM, Enum.Material.SmoothPlastic)
	part(common, shop, "CounterStripe", Vector3.new(2.4, 0.3, 0.12), shopFrame, 5.5, 2.05, -5.02, CORAL, Enum.Material.Neon, nil, false)

	-- Prior authorized donor-derived pieces are retained as primitive-safe
	-- displays; no Town & Suburb staging folder or new mesh is required.
	local props = common.folder(shop, "Props")
	ctx.props.place("Book", props, placeFrame(shopFrame, 4.8, 3.36, -4.35) * CFrame.Angles(0, math.rad(18), 0), { primitive = true })
	ctx.props.place("Blender", props, placeFrame(shopFrame, 6.1, 3.36, -4.35), { primitive = true })
	ctx.props.place("Bench", props, placeFrame(shopFrame, -11.2, 0.8, -10.4) * CFrame.Angles(0, math.rad(90), 0), { primitive = true })
	ctx.props.place("Bench", props, placeFrame(shopFrame, 11.2, 0.8, -10.4) * CFrame.Angles(0, math.rad(-90), 0), { primitive = true })

	return shop
end

return Shop
