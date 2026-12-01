--!nonstrict
-- Smartphone influencer activity: extend the phone, frame a selfie, then swap poses.

local DURATION = 4
local UP = Vector3.new(0, 1, 0)
local REST_GRIP = CFrame.new(0, 0.22, 0)
local PHONE_RADIUS = 0.68

local PHONE_COLOR = Color3.fromRGB(25, 30, 42)
local SCREEN_COLOR = Color3.fromRGB(108, 222, 232)
local RING_COLOR = Color3.fromRGB(190, 205, 215)
local LENS_COLOR = Color3.fromRGB(23, 34, 60)
local SPEAKER_COLOR = Color3.fromRGB(42, 48, 60)
local CAPTURE_COLOR = Color3.fromRGB(255, 112, 112)

local SCREEN_OFFSET = CFrame.new(0, 0, 0.071)
local CAMERA_RING_OFFSET = CFrame.new(0, 0.32, 0.088) * CFrame.Angles(0, math.pi / 2, 0)
local CAMERA_LENS_OFFSET = CFrame.new(0, 0.32, 0.106) * CFrame.Angles(0, math.pi / 2, 0)
local SPEAKER_OFFSET = CFrame.new(0, 0.405, 0.086)
local CAPTURE_OFFSET = CFrame.new(0.18, -0.34, 0.086) * CFrame.Angles(0, math.pi / 2, 0)

local function smooth01(value)
	return math.clamp(value, 0, 1) * math.clamp(value, 0, 1) * (3 - 2 * math.clamp(value, 0, 1))
end

local function attach(ctx, part, parent, offset)
	ctx:place(part, parent.CFrame * offset)
	return ctx:grip(part, parent, offset)
end

return {
	itemId = "smartphone",
	activityId = "influencer",
	duration = DURATION,
	create = function(ctx)
		local hand = ctx:body("RightHand")
		local head = ctx:body("Head")
		if not hand or not head or not ctx:bounded(hand.CFrame * REST_GRIP, PHONE_RADIUS) then
			return function(_t)
				-- Missing rig parts or an undersized plot: keep the scope empty.
			end
		end

		local phone = ctx:part("SelfiePhone", Vector3.new(0.58, 0.95, 0.12), PHONE_COLOR)
		local screen = ctx:part("SelfieScreen", Vector3.new(0.46, 0.72, 0.025), SCREEN_COLOR)
		local cameraRing = ctx:part("FrontCameraRing", Vector3.new(0.025, 0.17, 0.17), RING_COLOR, Enum.PartType.Cylinder)
		local cameraLens = ctx:part("FrontCameraLens", Vector3.new(0.032, 0.105, 0.105), LENS_COLOR, Enum.PartType.Cylinder)
		local speaker = ctx:part("FrontSpeaker", Vector3.new(0.16, 0.025, 0.025), SPEAKER_COLOR)
		local capture = ctx:part("CaptureButton", Vector3.new(0.026, 0.085, 0.085), CAPTURE_COLOR, Enum.PartType.Cylinder)

		ctx:place(phone, hand.CFrame * REST_GRIP)
		local phoneWeld = ctx:grip(phone, hand, REST_GRIP)
		attach(ctx, screen, phone, SCREEN_OFFSET)
		attach(ctx, cameraRing, phone, CAMERA_RING_OFFSET)
		attach(ctx, cameraLens, phone, CAMERA_LENS_OFFSET)
		attach(ctx, speaker, phone, SPEAKER_OFFSET)
		attach(ctx, capture, phone, CAPTURE_OFFSET)

		return function(t)
			if not phone.Parent then return end
			local time = math.clamp(t or 0, 0, DURATION)
			local rise = smooth01(time / 0.8)
			local lower = smooth01((time - 3.3) / 0.7)
			local selfie = rise * (1 - lower)
			local swap = smooth01((time - 1.95) / 0.35)

			-- Positive X raises the right arm toward the child's -Z-facing front.
			local rightX = 0.22 + selfie * (1.08 + swap * 0.12)
			local rightZ = selfie * (-0.86 + swap * 0.16)
			ctx:pose("RightShoulder", CFrame.Angles(rightX, 0, rightZ))
			ctx:pose("RightElbow", CFrame.Angles(-0.08 * selfie, 0, 0.04 * selfie))
			ctx:pose("RightWrist", CFrame.Angles(0, 0, -0.08 * selfie))

			local leftX = selfie * (0.32 + swap * 0.55)
			local leftZ = selfie * (0.28 - swap * 0.82)
			ctx:pose("LeftShoulder", CFrame.Angles(leftX, 0, leftZ))
			ctx:pose("LeftElbow", CFrame.Angles(-0.12 * selfie, 0, 0.16 * selfie))
			ctx:pose("LeftWrist", CFrame.Angles(0, 0, -0.18 * selfie))
			ctx:pose("Neck", CFrame.Angles(0.10 * selfie, 0.16 * selfie - 0.30 * swap * selfie, -0.10 * selfie + 0.20 * swap * selfie))
			ctx:pose("Waist", CFrame.Angles(0, -0.08 * swap * selfie, 0))

			-- The screen's +Z face points back at the child. The phone eases from the
			-- hand to a front-camera position, then returns to the hand at the end.
			local selfieOffsetX = 0.42 - 0.14 * swap
			local selfieOffsetY = -0.10 + 0.08 * swap
			local selfieOffsetZ = -0.92 - 0.06 * swap
			local restCF = hand.CFrame * REST_GRIP
			local selfieCF = head.CFrame * CFrame.new(selfieOffsetX, selfieOffsetY, selfieOffsetZ)
			local target = restCF:Lerp(selfieCF, selfie)
			local bounded = ctx:bounded(target, PHONE_RADIUS)
			if not bounded then
				-- Bounds can shrink mid-routine; retire props rather than escape.
				ctx.folder:ClearAllChildren()
				return
			end
			target = bounded

			local awayFromChild = target.Position - head.Position
			if awayFromChild.Magnitude < 0.01 then
				awayFromChild = -head.CFrame.LookVector
			end
			local phoneCF = CFrame.lookAt(target.Position, target.Position + awayFromChild, UP)
			phoneWeld.C0 = hand.CFrame:ToObjectSpace(phoneCF)
		end
	end,
}
