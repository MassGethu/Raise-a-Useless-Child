--!strict

local DURATION = 4
local CYLINDER_ROTATION = CFrame.new()

local HANDLE_COLOR = Color3.fromRGB(35, 38, 45)
local PLATE_COLOR = Color3.fromRGB(242, 174, 58)

local HANDLE_SIZE = Vector3.new(1.25, 0.16, 0.16)
local PLATE_SIZE = Vector3.new(0.2, 0.55, 0.55)
local PLATE_OFFSET = 0.72
local GRIP_OFFSET = CFrame.new(0, -0.08, 0) * CYLINDER_ROTATION
-- Covers every assembly corner at any orientation, including the outer plates.
local PROP_RADIUS = 0.92

local function smoothPulse(progress)
	if progress <= 0 or progress >= 1 then
		return 0
	end
	return math.sin(progress * math.pi)
end

return {
	itemId = "dumbbells",
	activityId = "fitness",
	duration = DURATION,

	create = function(ctx: any)
		local leftHand = ctx:body("LeftHand")
		local rightHand = ctx:body("RightHand")

		if not leftHand or not rightHand then
			return function(_t)
				return
			end
		end

		local leftFit = ctx:bounded(leftHand.CFrame * GRIP_OFFSET, PROP_RADIUS)
		local rightFit = ctx:bounded(rightHand.CFrame * GRIP_OFFSET, PROP_RADIUS)
		if not leftFit or not rightFit then
			return function(_t)
				return
			end
		end

		local leftHandle = ctx:part("DumbbellLeftHandle", HANDLE_SIZE, HANDLE_COLOR, Enum.PartType.Cylinder)
		local leftPlateNear = ctx:part("DumbbellLeftPlateNear", PLATE_SIZE, PLATE_COLOR, Enum.PartType.Cylinder)
		local leftPlateFar = ctx:part("DumbbellLeftPlateFar", PLATE_SIZE, PLATE_COLOR, Enum.PartType.Cylinder)
		local rightHandle = ctx:part("DumbbellRightHandle", HANDLE_SIZE, HANDLE_COLOR, Enum.PartType.Cylinder)
		local rightPlateNear = ctx:part("DumbbellRightPlateNear", PLATE_SIZE, PLATE_COLOR, Enum.PartType.Cylinder)
		local rightPlateFar = ctx:part("DumbbellRightPlateFar", PLATE_SIZE, PLATE_COLOR, Enum.PartType.Cylinder)

		-- Anchored handles follow the sampled hands without letting a live-hand weld
		-- overwrite the clamp or pull the assembly outside the plot between ticks.
		ctx:place(leftHandle, leftFit)
		ctx:place(rightHandle, rightFit)

		local leftNearOffset = CFrame.new(-PLATE_OFFSET, 0, 0) * CYLINDER_ROTATION
		local leftFarOffset = CFrame.new(PLATE_OFFSET, 0, 0) * CYLINDER_ROTATION
		local rightNearOffset = CFrame.new(-PLATE_OFFSET, 0, 0) * CYLINDER_ROTATION
		local rightFarOffset = CFrame.new(PLATE_OFFSET, 0, 0) * CYLINDER_ROTATION

		ctx:place(leftPlateNear, leftHandle.CFrame * leftNearOffset)
		ctx:place(leftPlateFar, leftHandle.CFrame * leftFarOffset)
		ctx:place(rightPlateNear, rightHandle.CFrame * rightNearOffset)
		ctx:place(rightPlateFar, rightHandle.CFrame * rightFarOffset)

		ctx:grip(leftPlateNear, leftHandle, leftNearOffset)
		ctx:grip(leftPlateFar, leftHandle, leftFarOffset)
		ctx:grip(rightPlateNear, rightHandle, rightNearOffset)
		ctx:grip(rightPlateFar, rightHandle, rightFarOffset)

		local disabled = false
		return function(t)
			if disabled then return end
			local nextLeft = ctx:bounded(leftHand.CFrame * GRIP_OFFSET, PROP_RADIUS)
			local nextRight = ctx:bounded(rightHand.CFrame * GRIP_OFFSET, PROP_RADIUS)
			if not nextLeft or not nextRight then
				-- A resized plot that no longer fits must not retain out-of-bounds props.
				disabled = true
				ctx.folder:ClearAllChildren()
				return
			end
			ctx:place(leftHandle, nextLeft)
			ctx:place(rightHandle, nextRight)
			ctx:place(leftPlateNear, nextLeft * leftNearOffset)
			ctx:place(leftPlateFar, nextLeft * leftFarOffset)
			ctx:place(rightPlateNear, nextRight * rightNearOffset)
			ctx:place(rightPlateFar, nextRight * rightFarOffset)

			local elapsed = math.clamp(tonumber(t) or 0, 0, DURATION)
			local activeTime = elapsed - 0.3
			local leftLift = 0
			local rightLift = 0

			if activeTime > 0 and activeTime < 3.2 then
				local beat = math.floor(activeTime / 0.8)
				local beatProgress = (activeTime - beat * 0.8) / 0.8
				local lift = smoothPulse(beatProgress)
				if beat % 2 == 0 then
					rightLift = lift
				else
					leftLift = lift
				end
			end

			local leftShoulder = 0.08 + leftLift * 1.2
			local rightShoulder = 0.08 + rightLift * 1.2
			local leftElbow = leftLift * 1.65
			local rightElbow = rightLift * 1.65

			ctx:pose("LeftShoulder", CFrame.Angles(leftShoulder, 0, 0.16))
			ctx:pose("RightShoulder", CFrame.Angles(rightShoulder, 0, -0.16))
			ctx:pose("LeftElbow", CFrame.Angles(leftElbow, 0, 0))
			ctx:pose("RightElbow", CFrame.Angles(rightElbow, 0, 0))
			ctx:pose("LeftWrist", CFrame.Angles(-leftLift * 0.18, 0, 0))
			ctx:pose("RightWrist", CFrame.Angles(-rightLift * 0.18, 0, 0))
			ctx:pose("Neck", CFrame.Angles(-0.08 - math.max(leftLift, rightLift) * 0.08, 0, 0))
		end
	end,
}
