--!nonstrict
-- NPC/ItemEffects/microphone.lua
-- A small handheld microphone for the podcast activity.
-- The right hand keeps the mic close to the mouth while the left hand
-- alternates between an open presenting gesture and a small audience sweep.

local MICROPHONE_COLOR = Color3.fromRGB(38, 40, 46)
local GRILLE_COLOR = Color3.fromRGB(112, 118, 128)
local ACCENT_COLOR = Color3.fromRGB(236, 96, 112)

local function clampTime(t)
	return math.clamp(tonumber(t) or 0, 0, 4)
end

return {
	itemId = "microphone",
	activityId = "podcast",
	duration = 4,

	create = function(ctx)
		local hand = ctx:body("RightHand") or ctx:body("Hand") or ctx:body("RightLowerArm")
		if not hand then
			return function(_t)
				-- The lead can still run the activity if a non-standard rig omits a hand.
			end
		end

		-- The handle is lifted from the palm toward the face. The arm pose below
		-- puts this local offset beside the mouth without detaching the prop.
		local gripCF = CFrame.new(0, 0.48, -0.16)
		local microphone = ctx:part(
			"MicrophoneBody",
			Vector3.new(0.18, 0.78, 0.18),
			MICROPHONE_COLOR
		)
		local microphoneWorld = hand.CFrame * gripCF
		ctx:place(microphone, microphoneWorld)
		local held = ctx:grip(microphone, hand, gripCF)

		-- A rounded grille and a thin status band make the prop readable from a
		-- distance while keeping the part count low.
		local grille = ctx:part(
			"MicrophoneGrille",
			Vector3.new(0.38, 0.38, 0.38),
			GRILLE_COLOR,
			Enum.PartType.Ball
		)
		local grilleCF = CFrame.new(0, 0.57, 0)
		ctx:place(grille, microphoneWorld * grilleCF)
		ctx:grip(grille, microphone, grilleCF)

		local statusBand = ctx:part(
			"MicrophoneBand",
			Vector3.new(0.08, 0.23, 0.23),
			ACCENT_COLOR,
			Enum.PartType.Cylinder
		)
		local statusBandCF = CFrame.new(0, 0.16, 0) * CFrame.Angles(0, 0, math.rad(90))
		ctx:place(statusBand, microphoneWorld * statusBandCF)
		ctx:grip(statusBand, microphone, statusBandCF)

		return function(t)
			local elapsed = clampTime(t)
			local speech = math.sin(elapsed * math.pi * 2.2)
			local nod = math.sin(elapsed * math.pi * 2.6)
			local audienceSweep = math.sin(elapsed * math.pi * 1.35)
			local emphasis = math.max(0, math.sin(elapsed * math.pi * 2.2))

			-- Positive X rotation lifts the right arm forward toward the face.
			-- The small pulse reads as speaking while keeping the microphone steady.
			ctx:pose(
				"RightShoulder",
				CFrame.Angles(math.rad(65) + emphasis * 0.05, speech * 0.03, math.rad(-40))
			)
			ctx:pose("RightElbow", CFrame.Angles(math.rad(35) + speech * 0.04, 0, 0))
			ctx:pose("RightWrist", CFrame.Angles(0, speech * 0.04, 0))

			-- The free hand presents the show to the audience: it rises, opens
			-- outward, then sweeps back in time with the speech cadence.
			ctx:pose(
				"LeftShoulder",
				CFrame.Angles(
					1.02 + math.abs(audienceSweep) * 0.34,
					-0.2 + audienceSweep * 0.42,
					0.22 + audienceSweep * 0.18
				)
			)
			ctx:pose("LeftElbow", CFrame.Angles(-0.32 + audienceSweep * 0.18, 0, 0))
			ctx:pose("LeftWrist", CFrame.Angles(0, audienceSweep * 0.3, speech * 0.16))

			-- A light forward nod and side-to-side glance sell the presenter beat.
			ctx:pose("Neck", CFrame.Angles(0.11 + nod * 0.12, audienceSweep * 0.12, 0))
			ctx:pose("Waist", CFrame.Angles(0, audienceSweep * 0.035, speech * 0.025))
			local head = ctx:body("Head")
			local target = (head.CFrame*CFrame.new(0.18,-0.42,-head.Size.Z/2-0.18)).Position
			local palm = hand.Position
			if (target-palm).Magnitude > 0.05 then
				-- The base stays in the palm; the long axis points from grip to mouth.
				local aim = CFrame.lookAt(palm,target) * CFrame.Angles(-math.pi/2,0,0)
				held.C0 = hand.CFrame:ToObjectSpace(aim * CFrame.new(0,0.18,0))
			end
		end
	end,
}
