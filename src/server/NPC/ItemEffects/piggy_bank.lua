--!strict

local DURATION = 4
local DROP_DURATION = 0.4
local DROP_TIMES = { 0.82, 1.64, 2.46 }
local COIN_RADIUS = 0.17 -- Covers the full size-box diagonal at any rotation.
local BANK_RADIUS = 1.15 -- Covers the core and every welded detail about its centre.

local function smoothstep(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end

local function placeCoin(ctx: any, coin: any, target: any, radius: number): boolean
	local safe = ctx:bounded(target, radius)
	if safe then
		ctx:place(coin, safe)
		return true
	end
	return false
end

return {
	itemId = "piggy_bank",
	activityId = "bank",
	duration = DURATION,
	create = function(ctx: any)
		local hand = ctx:body("RightHand") or ctx:body("Right Arm") or ctx.root
		local bankColour = Color3.fromRGB(245, 143, 154)
		local snoutColour = Color3.fromRGB(255, 177, 180)
		local darkColour = Color3.fromRGB(91, 45, 50)
		local goldColour = Color3.fromRGB(255, 202, 72)

		-- The bank is one welded core. All fixed details are welded to that core.
		local bank = ctx:part("PiggyBank", Vector3.new(1.35, 1.12, 1.35), bankColour, Enum.PartType.Ball)
		bank.Material = Enum.Material.SmoothPlastic
		ctx:grip(bank, hand, CFrame.new(0, -0.12, -0.72))

		local snout = ctx:part("Snout", Vector3.new(0.58, 0.36, 0.32), snoutColour, Enum.PartType.Ball)
		snout.Material = Enum.Material.SmoothPlastic
		ctx:grip(snout, bank, CFrame.new(0, -0.12, -0.69))

		local leftNostril = ctx:part("LeftNostril", Vector3.new(0.1, 0.08, 0.05), darkColour, Enum.PartType.Ball)
		local rightNostril = ctx:part("RightNostril", Vector3.new(0.1, 0.08, 0.05), darkColour, Enum.PartType.Ball)
		ctx:grip(leftNostril, snout, CFrame.new(-0.14, 0.03, -0.16))
		ctx:grip(rightNostril, snout, CFrame.new(0.14, 0.03, -0.16))

		local slot = ctx:part("CoinSlot", Vector3.new(0.5, 0.08, 0.18), darkColour)
		slot.Material = Enum.Material.Metal
		ctx:grip(slot, bank, CFrame.new(0, 0.59, 0.03))

		local leftEar = ctx:part("LeftEar", Vector3.new(0.34, 0.28, 0.28), bankColour, Enum.PartType.Ball)
		local rightEar = ctx:part("RightEar", Vector3.new(0.34, 0.28, 0.28), bankColour, Enum.PartType.Ball)
		ctx:grip(leftEar, bank, CFrame.new(-0.45, 0.46, 0.02))
		ctx:grip(rightEar, bank, CFrame.new(0.45, 0.46, 0.02))

		local bankParts = { bank, snout, leftNostril, rightNostril, slot, leftEar, rightEar }

		-- Coins are created once and reused for the three drops.
		local coins = {
			ctx:part("CoinA", Vector3.new(0.08, 0.22, 0.22), goldColour, Enum.PartType.Cylinder),
			ctx:part("CoinB", Vector3.new(0.08, 0.22, 0.22), goldColour, Enum.PartType.Cylinder),
			ctx:part("CoinC", Vector3.new(0.08, 0.22, 0.22), goldColour, Enum.PartType.Cylinder),
		}
		for _, coin in coins do
			coin.Material = Enum.Material.Metal
			coin.Transparency = 1
			placeCoin(ctx, coin, ctx.root.CFrame * CFrame.new(0, 1, 0), COIN_RADIUS)
		end

		return function(t)
			local elapsed = math.clamp(tonumber(t) or 0, 0, DURATION)
			local raise = smoothstep(elapsed / 0.65)
			local count = smoothstep((elapsed - 0.48) / 2.45)
			local finish = smoothstep((elapsed - 3.1) / 0.9)
			local rhythm = math.sin(math.max(elapsed - 0.55, 0) * 7.2)
			local rightX = 0.18 + raise * 1.12 + count * rhythm * 0.12 - finish * 1.12
			local leftX = raise * 0.42 - finish * 0.42
			local headTilt = -0.04 + count * rhythm * 0.035

			-- Positive X raises the arms toward the character's -Z-facing front.
			ctx:pose("RightShoulder", CFrame.Angles(rightX, 0, -0.08))
			ctx:pose("RightElbow", CFrame.Angles(0.08 + count * 0.08, 0, 0))
			ctx:pose("RightWrist", CFrame.Angles(0, 0, rhythm * 0.08))
			ctx:pose("LeftShoulder", CFrame.Angles(leftX, 0, 0.12))
			ctx:pose("LeftElbow", CFrame.Angles(0.1, 0, 0))
			ctx:pose("Neck", CFrame.Angles(headTilt, rhythm * 0.04, 0))

			local bankFrame = bank.CFrame
			-- Never clamp a hand weld or move the rig: hide the assembly at plot edges.
			local safeBank = ctx:bounded(bankFrame, BANK_RADIUS)
			local bankVisible = safeBank ~= nil and (safeBank.Position - bankFrame.Position).Magnitude < 0.00001
			for _, part in bankParts do
				part.Transparency = if bankVisible then 0 else 1
			end
			for index, coin in coins do
				local phase = elapsed - DROP_TIMES[index]
				if bankVisible and phase >= 0 and phase < DROP_DURATION then
					local progress = smoothstep(phase / DROP_DURATION)
					local x = math.sin(progress * math.pi) * 0.13
					local y = 1.12 - progress * 0.58
					local z = 0.02 + math.sin(progress * math.pi * 2) * 0.04
					local placed = placeCoin(
						ctx,
						coin,
						bankFrame * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90)),
						COIN_RADIUS
					)
					coin.Transparency = if placed then 0 else 1
				else
					coin.Transparency = 1
				end
			end
		end
	end,
}
