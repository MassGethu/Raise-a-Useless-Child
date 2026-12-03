--!strict

local UPRIGHT = CFrame.Angles(0, 0, math.pi/2) -- Roblox cylinders run along local X.
local CLEAR = Color3.fromRGB(242, 248, 255)
local BODY_BLUE = Color3.fromRGB(52, 89, 125)
local DARK_BLUE = Color3.fromRGB(24, 43, 64)
local GREEN = Color3.fromRGB(88, 214, 130)
local BRIGHT_GREEN = Color3.fromRGB(190, 255, 122)
local ORANGE = Color3.fromRGB(255, 157, 68)
local YELLOW = Color3.fromRGB(255, 221, 92)

return {
	itemId = "cooking_equipment",
	activityId = "restaurant",
	duration = 4,
	create = function(ctx)
		-- The station is in front of the child, with enough clearance for the jar.
		-- Reserve the counter's half-diagonal for any relative plot/child yaw.
		local station = ctx:bounded(ctx.root.CFrame * CFrame.new(0, -0.65, -1.9), 1.1)
		if not station then
			-- An undersized plot cannot contain the station; do not place it outside.
			return function() end
		end

		local base = ctx:part("BlenderBase", Vector3.new(0.24, 1.35, 1.35), BODY_BLUE, Enum.PartType.Cylinder)
		base.Material = Enum.Material.SmoothPlastic

		local motor = ctx:part("BlenderMotor", Vector3.new(0.48, 0.9, 0.9), DARK_BLUE, Enum.PartType.Cylinder)
		motor.Material = Enum.Material.SmoothPlastic

		local jar = ctx:part("BlenderJar", Vector3.new(1.22, 1.08, 1.08), CLEAR, Enum.PartType.Cylinder)
		jar.Material = Enum.Material.Glass
		jar.Transparency = 0.72

		local rim = ctx:part("BlenderRim", Vector3.new(0.1, 1.16, 1.16), CLEAR, Enum.PartType.Cylinder)
		rim.Material = Enum.Material.Glass
		rim.Transparency = 0.34

		local lid = ctx:part("BlenderLid", Vector3.new(0.16, 1.08, 1.08), DARK_BLUE, Enum.PartType.Cylinder)
		lid.Material = Enum.Material.SmoothPlastic

		local handle = ctx:part("BlenderHandle", Vector3.new(0.16, 0.68, 0.2), BODY_BLUE, Enum.PartType.Block)
		handle.Material = Enum.Material.SmoothPlastic

		local liquid = ctx:part("BlenderLiquid", Vector3.new(0.5, 0.72, 0.72), GREEN, Enum.PartType.Cylinder)
		liquid.Material = Enum.Material.Neon
		liquid.Transparency = 0.2

		local ingredientA = ctx:part("IngredientA", Vector3.new(0.18, 0.18, 0.18), ORANGE, Enum.PartType.Ball)
		ingredientA.Material = Enum.Material.SmoothPlastic

		local ingredientB = ctx:part("IngredientB", Vector3.new(0.16, 0.16, 0.16), YELLOW, Enum.PartType.Ball)
		ingredientB.Material = Enum.Material.SmoothPlastic

		local ingredientC = ctx:part("IngredientC", Vector3.new(0.14, 0.14, 0.14), CLEAR, Enum.PartType.Ball)
		ingredientC.Material = Enum.Material.SmoothPlastic

		local bladeA = ctx:part("BlenderBladeA", Vector3.new(0.72, 0.05, 0.09), CLEAR, Enum.PartType.Block)
		bladeA.Material = Enum.Material.Metal
		local bladeB = ctx:part("BlenderBladeB", Vector3.new(0.09, 0.05, 0.72), CLEAR, Enum.PartType.Block)
		bladeB.Material = Enum.Material.Metal

		local button = ctx:part("BlenderButton", Vector3.new(0.22, 0.14, 0.12), GREEN, Enum.PartType.Block)
		button.Material = Enum.Material.Neon

		local stand = ctx:part("BlenderCounter", Vector3.new(1.55, 1.65, 1.55), BODY_BLUE, Enum.PartType.Block)
		ctx:place(stand, station * CFrame.new(0,-1.525,0))

		return function(t)
			-- Keep every frame within the four-second activity window if a caller
			-- supplies a slightly early or late elapsed value.
			local elapsed = math.clamp(t or 0, 0, 4)
			local pulse = 0.5 + 0.5 * math.sin(elapsed * 10)
			local spin = elapsed * 14
			local bob = math.sin(elapsed * 12) * 0.045
			local liquidScale = 0.72 + pulse * 0.08
			local liquidHeight = 0.48 + pulse * 0.1
			local liquidColor = GREEN:Lerp(BRIGHT_GREEN, pulse)

			ctx:pose("RightShoulder", CFrame.Angles(1.12 + pulse * 0.12, math.sin(elapsed * 8) * 0.16, -0.08))
			ctx:pose("LeftShoulder", CFrame.Angles(0.7 + pulse * 0.05, 0, 0.18))
			ctx:pose("Neck", CFrame.Angles(0.12, math.sin(elapsed * 1.8) * 0.1, 0))

			ctx:place(base, station * CFrame.new(0, -0.58, 0) * UPRIGHT)
			ctx:place(motor, station * CFrame.new(0, -0.36, 0) * UPRIGHT)
			ctx:place(jar, station * CFrame.new(0, 0.25, 0) * UPRIGHT)
			ctx:place(rim, station * CFrame.new(0, 0.88, 0) * UPRIGHT)
			ctx:place(lid, station * CFrame.new(0, 0.99, 0) * UPRIGHT)
			ctx:place(handle, station * CFrame.new(0.58, 0.31, 0))

			liquid.Size = Vector3.new(liquidHeight, liquidScale, liquidScale)
			liquid.Transparency = 0.28 - pulse * 0.1
			liquid.Color = liquidColor
			ctx:place(liquid, station * CFrame.new(0, 0.2 + bob, 0) * CFrame.Angles(0, spin, 0) * UPRIGHT)

			ctx:place(ingredientA, station * CFrame.new(math.cos(spin) * 0.24, 0.23 + math.sin(spin * 0.9) * 0.12, math.sin(spin) * 0.24))
			ctx:place(ingredientB, station * CFrame.new(math.cos(spin + 2.1) * 0.2, 0.24 + math.sin(spin * 1.1 + 1) * 0.1, math.sin(spin + 2.1) * 0.2))
			ctx:place(ingredientC, station * CFrame.new(math.cos(spin + 4.2) * 0.17, 0.22 + math.sin(spin * 1.3 + 2) * 0.11, math.sin(spin + 4.2) * 0.17))

			ctx:place(bladeA, station * CFrame.new(0, -0.08, 0) * CFrame.Angles(0, spin, 0))
			ctx:place(bladeB, station * CFrame.new(0, -0.08, 0) * CFrame.Angles(0, -spin * 1.2, 0))

			button.Color = GREEN:Lerp(BRIGHT_GREEN, pulse)
			ctx:place(button, station * CFrame.new(0, -0.35, -0.5) * CFrame.Angles(math.rad(8), 0, 0))
		end
	end,
}
