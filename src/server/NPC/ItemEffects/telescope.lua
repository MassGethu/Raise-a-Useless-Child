--!strict

-- Telescope activity: a child raises a small scope, sweeps the sky, and pauses
-- at two distinct scan points. The scope is made only from server-owned Parts.

local DURATION = 4
local ENVELOPE_RADIUS = 1.2 -- Includes the eyepiece and every fixed segment corner.

local function clamp01(value: number): number
	return math.clamp(value, 0, 1)
end

local function smoothStep(value: number): number
	local x = clamp01(value)
	return x * x * (3 - 2 * x)
end

return {
	itemId = "telescope",
	activityId = "aliens",
	duration = DURATION,

	create = function(ctx)
		local rightHand = ctx:body("RightHand") or ctx:body("Right Arm")
		local leftHand = ctx:body("LeftHand") or ctx:body("Left Arm")
		local restGrip = CFrame.new(0, 0.12, -0.72) * CFrame.Angles(math.rad(-16), 0, 0)
		local initial = if rightHand then rightHand.CFrame * restGrip else ctx.root.CFrame * CFrame.new(0, 1.4, -0.9)
		local safeInitial = ctx:bounded(initial, ENVELOPE_RADIUS)
		if not safeInitial then
			return function(_t: number) end -- A tiny plot cannot contain this prop.
		end

		-- Four low-count pieces: a long blue tube, two gold collars, and a dark lens.
		-- The core is the only piece attached to the character. The other pieces
		-- are fixed children, so no per-frame instances or welds are made.
		local tube = ctx:part(
			"TelescopeTube",
			Vector3.new(0.58, 0.58, 1.65),
			Color3.fromRGB(47, 101, 148)
		)
		local frontCollar = ctx:part(
			"TelescopeFrontCollar",
			Vector3.new(0.72, 0.72, 0.16),
			Color3.fromRGB(242, 183, 63)
		)
		local lens = ctx:part(
			"TelescopeLens",
			Vector3.new(0.62, 0.62, 0.12),
			Color3.fromRGB(106, 222, 226)
		)
		local eyepiece = ctx:part(
			"TelescopeEyepiece",
			Vector3.new(0.34, 0.34, 0.28),
			Color3.fromRGB(34, 43, 58)
		)

		local tubeGrip
		if rightHand then
			-- The negative local Z axis points toward the child's face/front. A
			-- slight negative X tilt tips the scope above the horizon.
			tubeGrip = ctx:grip(
				tube,
				rightHand,
				rightHand.CFrame:ToObjectSpace(safeInitial)
			)
		else
			-- The normal R15 hand is expected, but leave the prop scope-owned if a
			-- reduced rig omits it rather than indexing a missing body part.
			ctx:place(tube, safeInitial)
		end

		-- These fixed segments follow the tube through its single attachment.
		ctx:grip(frontCollar, tube, CFrame.new(0, 0, -0.72))
		ctx:grip(lens, tube, CFrame.new(0, 0, -0.88))
		ctx:grip(eyepiece, tube, CFrame.new(0, 0, 0.92))

		-- Positive X shoulder rotation raises the arm toward the character's -Z
		-- facing direction. The two target pairs are deliberately separated in Y
		-- rotation, making the left and right scan stops easy to read in play.
		local rightLower = CFrame.Angles(math.rad(30), math.rad(-8), math.rad(-8))
		local leftLower = CFrame.Angles(math.rad(24), math.rad(8), math.rad(10))
		local rightScanA = CFrame.Angles(math.rad(112), math.rad(-18), math.rad(-8))
		local leftScanA = CFrame.Angles(math.rad(103), math.rad(-12), math.rad(14))
		local rightScanB = CFrame.Angles(math.rad(112), math.rad(18), math.rad(-8))
		local leftScanB = CFrame.Angles(math.rad(103), math.rad(12), math.rad(14))
		local headScanA = CFrame.Angles(math.rad(13), math.rad(-16), 0)
		local headScanB = CFrame.Angles(math.rad(13), math.rad(16), 0)

		return function(t: number)
			local elapsed = math.clamp(t, 0, DURATION)
			local rightPose
			local leftPose
			local headPose

			if elapsed < 0.8 then
				-- Lift into the sky-scanning pose.
				local alpha = smoothStep(elapsed / 0.8)
				rightPose = rightLower:Lerp(rightScanA, alpha)
				leftPose = leftLower:Lerp(leftScanA, alpha)
				headPose = CFrame.Angles(math.rad(13 * alpha), math.rad(-16 * alpha), 0)
			elseif elapsed < 1.45 then
				-- Scan stop one: hold the upper-left star field.
				rightPose = rightScanA
				leftPose = leftScanA
				headPose = headScanA
			elseif elapsed < 2.2 then
				-- Slow sweep between the two scan points.
				local alpha = smoothStep((elapsed - 1.45) / 0.75)
				rightPose = rightScanA:Lerp(rightScanB, alpha)
				leftPose = leftScanA:Lerp(leftScanB, alpha)
				headPose = headScanA:Lerp(headScanB, alpha)
			else
				-- Scan stop two: hold the upper-right star field through completion.
				rightPose = rightScanB
				leftPose = leftScanB
				headPose = headScanB
			end

			local head = ctx:body("Head")
			if head and tubeGrip and rightHand then
				local lift = smoothStep(elapsed/0.8)
				local sweep = smoothStep((elapsed-1.45)/0.75)
				local headDepth: number = head.Size.Z
				local eye = head.CFrame * CFrame.new(0.32,0.14,-headDepth/2-0.12)
				local aim = ctx.root.CFrame.Rotation * CFrame.Angles(0,math.rad(-26+52*sweep),0) * CFrame.Angles(math.rad(22),0,0)
				local target = CFrame.new(eye.Position)*aim*CFrame.new(0,0,-1.06)
				local world = rightHand.CFrame * CFrame.new(0,0,-0.6):Lerp(rightHand.CFrame:ToObjectSpace(target),lift)
				local safe = ctx:bounded(world, ENVELOPE_RADIUS)
				if safe then tubeGrip.C0 = rightHand.CFrame:ToObjectSpace(safe) end
			end
			ctx:pose("RightShoulder", rightPose)
			ctx:pose("LeftShoulder", leftPose)
			ctx:pose("Neck", headPose)
			-- A slight wrist turn keeps the eyepiece presented to the face while
			-- the shoulders sweep. Missing joints are safely ignored by ctx:pose.
			ctx:pose("RightWrist", CFrame.Angles(0, math.rad(-5), 0))
			if leftHand then
				ctx:pose("LeftWrist", CFrame.Angles(0, math.rad(5), 0))
			end
		end
	end,
}
