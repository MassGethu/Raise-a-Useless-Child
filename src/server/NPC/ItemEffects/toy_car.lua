--!strict

type EffectScope = {
	root: BasePart,
	pose: (EffectScope, string, CFrame) -> (),
	bounded: (EffectScope, CFrame, number) -> CFrame?,
	part: (EffectScope, string, Vector3, Color3, Enum.PartType?) -> BasePart,
	place: (EffectScope, BasePart, CFrame) -> (),
	grip: (EffectScope, BasePart, BasePart, CFrame) -> Weld,
}
type PropOffset = { part: BasePart, cf: CFrame }

local ENVELOPE_RADIUS = 1.55
local DISPATCH_END = 0.9

local BODY_COLOR = Color3.fromRGB(238, 190, 42)
local LOWER_BODY_COLOR = Color3.fromRGB(214, 54, 42)
local DARK_COLOR = Color3.fromRGB(34, 42, 52)
local WINDOW_COLOR = Color3.fromRGB(68, 132, 168)
local LIGHT_COLOR = Color3.fromRGB(255, 239, 98)
local TIRE_COLOR = Color3.fromRGB(24, 24, 28)
local HUB_COLOR = Color3.fromRGB(190, 196, 202)
local WHEEL_ROTATION = CFrame.new()

local function animate(ctx: EffectScope, core: BasePart?, t: number)
	local steer = math.sin(t * 3.2) * 0.16
	local bob = math.sin(t * 7) * 0.035

	if t < DISPATCH_END then
		local wave = math.sin(t * 10) * 0.32
		ctx:pose("LeftShoulder", CFrame.Angles(1.18 + wave, 0, 0.42))
		ctx:pose("RightShoulder", CFrame.Angles(0.82, 0, -0.14))
		ctx:pose("Neck", CFrame.Angles(0.08, math.sin(t * 3) * 0.16, 0))
	else
		ctx:pose("LeftShoulder", CFrame.Angles(0.96, steer * 0.5, 0.2))
		ctx:pose("RightShoulder", CFrame.Angles(0.96, steer, -0.16))
		ctx:pose("Neck", CFrame.Angles(0.04, steer * 0.8, 0))
	end

	if not core then return end
	local progress = math.clamp((t-DISPATCH_END)/(4-DISPATCH_END), 0, 1)
	local angle = math.pi * progress
	-- A floor-level semicircle, always clamped after rotation in plot space.
	local route = ctx.root.CFrame * CFrame.new(-1.65*math.cos(angle), -2.50+bob, -1.8-1.2*math.sin(angle)) * CFrame.Angles(0,-angle,0)
	local safe = ctx:bounded(route, ENVELOPE_RADIUS)
	if safe then ctx:place(core, safe) end
end

return {
	itemId = "toy_car",
	activityId = "taxi",
	duration = 4,
	create = function(ctx: EffectScope)
		local carWorldCF = ctx:bounded(ctx.root.CFrame * CFrame.new(-1.65,-2.5,-1.8), ENVELOPE_RADIUS)
		if not carWorldCF then return function(t: number) animate(ctx, nil, t) end end

		local core = ctx:part("TaxiBody", Vector3.new(1.55, 0.46, 2.25), LOWER_BODY_COLOR)
		local hood = ctx:part("TaxiHood", Vector3.new(1.36, 0.22, 0.58), BODY_COLOR)
		local cabin = ctx:part("TaxiCabin", Vector3.new(1.16, 0.5, 1.08), BODY_COLOR)
		local windshield = ctx:part("TaxiWindshield", Vector3.new(1.02, 0.28, 0.08), WINDOW_COLOR)
		local roof = ctx:part("TaxiRoof", Vector3.new(0.9, 0.12, 0.78), BODY_COLOR)
		local roofLight = ctx:part("TaxiRoofLight", Vector3.new(0.32, 0.18, 0.28), LIGHT_COLOR)
		local frontBumper = ctx:part("TaxiFrontBumper", Vector3.new(1.25, 0.12, 0.12), DARK_COLOR)
		local rearBumper = ctx:part("TaxiRearBumper", Vector3.new(1.25, 0.12, 0.12), DARK_COLOR)

		local wheelFrontLeft = ctx:part("TaxiWheelFrontLeft", Vector3.new(0.18, 0.42, 0.42), TIRE_COLOR, Enum.PartType.Cylinder)
		local wheelFrontRight = ctx:part("TaxiWheelFrontRight", Vector3.new(0.18, 0.42, 0.42), TIRE_COLOR, Enum.PartType.Cylinder)
		local wheelRearLeft = ctx:part("TaxiWheelRearLeft", Vector3.new(0.18, 0.42, 0.42), TIRE_COLOR, Enum.PartType.Cylinder)
		local wheelRearRight = ctx:part("TaxiWheelRearRight", Vector3.new(0.18, 0.42, 0.42), TIRE_COLOR, Enum.PartType.Cylinder)
		local hubFrontLeft = ctx:part("TaxiHubFrontLeft", Vector3.new(0.2, 0.16, 0.16), HUB_COLOR, Enum.PartType.Cylinder)
		local hubFrontRight = ctx:part("TaxiHubFrontRight", Vector3.new(0.2, 0.16, 0.16), HUB_COLOR, Enum.PartType.Cylinder)
		local hubRearLeft = ctx:part("TaxiHubRearLeft", Vector3.new(0.2, 0.16, 0.16), HUB_COLOR, Enum.PartType.Cylinder)
		local hubRearRight = ctx:part("TaxiHubRearRight", Vector3.new(0.2, 0.16, 0.16), HUB_COLOR, Enum.PartType.Cylinder)

		ctx:place(core, carWorldCF)
		ctx:place(hood, carWorldCF * CFrame.new(0, 0.32, -0.72))
		ctx:place(cabin, carWorldCF * CFrame.new(0, 0.44, 0.12))
		ctx:place(windshield, carWorldCF * CFrame.new(0, 0.55, -0.43))
		ctx:place(roof, carWorldCF * CFrame.new(0, 0.72, 0.12))
		ctx:place(roofLight, carWorldCF * CFrame.new(0, 0.88, 0.12))
		ctx:place(frontBumper, carWorldCF * CFrame.new(0, -0.12, -1.16))
		ctx:place(rearBumper, carWorldCF * CFrame.new(0, -0.12, 1.16))

		local wheelOffsets: {PropOffset} = {
			{ part = wheelFrontLeft, cf = CFrame.new(-0.84, -0.28, -0.7) * WHEEL_ROTATION },
			{ part = wheelFrontRight, cf = CFrame.new(0.84, -0.28, -0.7) * WHEEL_ROTATION },
			{ part = wheelRearLeft, cf = CFrame.new(-0.84, -0.28, 0.7) * WHEEL_ROTATION },
			{ part = wheelRearRight, cf = CFrame.new(0.84, -0.28, 0.7) * WHEEL_ROTATION },
		}
		for _, entry in wheelOffsets do
			ctx:place(entry.part, carWorldCF * entry.cf)
		end

		local hubOffsets: {PropOffset} = {
			{ part = hubFrontLeft, cf = CFrame.new(-0.94, -0.28, -0.7) * WHEEL_ROTATION },
			{ part = hubFrontRight, cf = CFrame.new(0.94, -0.28, -0.7) * WHEEL_ROTATION },
			{ part = hubRearLeft, cf = CFrame.new(-0.94, -0.28, 0.7) * WHEEL_ROTATION },
			{ part = hubRearRight, cf = CFrame.new(0.94, -0.28, 0.7) * WHEEL_ROTATION },
		}
		for _, entry in hubOffsets do
			ctx:place(entry.part, carWorldCF * entry.cf)
		end

		ctx:grip(hood, core, CFrame.new(0, 0.32, -0.72))
		ctx:grip(cabin, core, CFrame.new(0, 0.44, 0.12))
		ctx:grip(windshield, core, CFrame.new(0, 0.55, -0.43))
		ctx:grip(roof, core, CFrame.new(0, 0.72, 0.12))
		ctx:grip(roofLight, core, CFrame.new(0, 0.88, 0.12))
		ctx:grip(frontBumper, core, CFrame.new(0, -0.12, -1.16))
		ctx:grip(rearBumper, core, CFrame.new(0, -0.12, 1.16))

		for _, entry in wheelOffsets do
			ctx:grip(entry.part, core, entry.cf)
		end
		for _, entry in hubOffsets do
			ctx:grip(entry.part, core, entry.cf)
		end

		return function(t: number)
			animate(ctx, core, t)
		end
	end,
}
