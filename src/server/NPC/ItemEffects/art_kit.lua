--!strict

local DURATION = 4

local function clamp01(value: number): number
	return math.clamp(value, 0, 1)
end

return {
	itemId = "art_kit",
	activityId = "art",
	duration = DURATION,

	create = function(ctx: any)
		local rootCF = ctx.root.CFrame
		local stationCF = ctx:bounded(rootCF * CFrame.new(0, 0, -2.05), 1.45)
		if not stationCF then
			-- No safe footprint on an undersized plot; keep the timed action prop-free.
			return function(_t) end
		end

		-- The panel faces the child. Its local -Z side is the paintable front.
		local canvasCF = stationCF * CFrame.new(0, 0.72, 0) * CFrame.Angles(0, math.pi, 0)
		local canvas = ctx:part("Canvas", Vector3.new(1.95, 1.45, 0.12), Color3.fromRGB(246, 239, 216))
		ctx:place(canvas, canvasCF)

		-- A small ledge, rear spine, and two splayed legs make the canvas read as an easel.
		local ledge = ctx:part("EaselLedge", Vector3.new(2.15, 0.12, 0.22), Color3.fromRGB(126, 79, 45))
		ctx:place(ledge, canvasCF * CFrame.new(0, -0.78, 0.08))

		local spine = ctx:part("EaselSpine", Vector3.new(0.12, 2.25, 0.12), Color3.fromRGB(126, 79, 45))
		ctx:place(spine, canvasCF * CFrame.new(0, -0.34, 0.30))

		local leftLeg = ctx:part("EaselLeftLeg", Vector3.new(0.14, 3.6, 0.14), Color3.fromRGB(145, 88, 48))
		ctx:place(leftLeg, canvasCF * CFrame.new(-0.66, -1.88, 0.38) * CFrame.Angles(0, 0, -0.24))

		local rightLeg = ctx:part("EaselRightLeg", Vector3.new(0.14, 3.6, 0.14), Color3.fromRGB(145, 88, 48))
		ctx:place(rightLeg, canvasCF * CFrame.new(0.66, -1.88, 0.38) * CFrame.Angles(0, 0, 0.24))

		-- Four short strokes are revealed in order as the brush crosses their path.
		local marks: {{part: any, start: number, finish: number, base: any?, size: any?}} = {}
		local markOne = ctx:part("PaintMarkOne", Vector3.new(0.90, 0.12, 0.025), Color3.fromRGB(230, 82, 86))
		ctx:place(markOne, canvasCF * CFrame.new(-0.34, 0.30, -0.075) * CFrame.Angles(0, 0, -0.12))
		markOne.Transparency = 1
		table.insert(marks, { part = markOne, start = 0.10, finish = 0.31 })

		local markTwo = ctx:part("PaintMarkTwo", Vector3.new(1.12, 0.12, 0.025), Color3.fromRGB(62, 145, 218))
		ctx:place(markTwo, canvasCF * CFrame.new(0.10, 0.02, -0.075) * CFrame.Angles(0, 0, 0.08))
		markTwo.Transparency = 1
		table.insert(marks, { part = markTwo, start = 0.35, finish = 0.61 })

		local markThree = ctx:part("PaintMarkThree", Vector3.new(0.92, 0.12, 0.025), Color3.fromRGB(244, 179, 55))
		ctx:place(markThree, canvasCF * CFrame.new(-0.22, -0.31, -0.075) * CFrame.Angles(0, 0, -0.10))
		markThree.Transparency = 1
		table.insert(marks, { part = markThree, start = 0.64, finish = 0.88 })

		local markFour = ctx:part("PaintMarkFour", Vector3.new(0.46, 0.10, 0.025), Color3.fromRGB(78, 190, 118))
		ctx:place(markFour, canvasCF * CFrame.new(0.51, -0.47, -0.075) * CFrame.Angles(0, 0, 0.18))
		markFour.Transparency = 1
		table.insert(marks, { part = markFour, start = 0.88, finish = 1.00 })

		local hand = ctx:body("RightHand")
		local brush
		local brushWeld
		if hand then
			brush = ctx:part("BrushHandle", Vector3.new(0.11, 0.72, 0.11), Color3.fromRGB(163, 98, 48))
			brushWeld = ctx:grip(brush, hand, CFrame.new(0, -0.16, 0) * CFrame.Angles(0, 0, math.rad(-12)))

			local bristles = ctx:part("BrushBristles", Vector3.new(0.17, 0.24, 0.14), Color3.fromRGB(235, 187, 104))
			ctx:grip(bristles, brush, CFrame.new(0, -0.47, 0))
		end

		for _, mark in marks do
			mark.base = mark.part.CFrame
			mark.size = mark.part.Size
		end

		return function(t)
			local elapsed = math.clamp(tonumber(t) or 0, 0, DURATION)
			local progress = elapsed / DURATION
			local sweep = math.sin(progress * math.pi * 4) * 0.16

			-- Positive X rotation raises the right arm toward the canvas (-Z).
			ctx:pose("RightShoulder", CFrame.Angles(1.20, sweep, -0.10))
			ctx:pose("RightElbow", CFrame.Angles(0.10, 0, 0))
			ctx:pose("RightWrist", CFrame.Angles(0, 0, sweep * 0.55))
			ctx:pose("LeftShoulder", CFrame.Angles(0.22, -0.12, 0.18))
			ctx:pose("Neck", CFrame.Angles(0.10, -0.12 + sweep * 0.25, 0))

			local tip = marks[1].base * CFrame.new(-marks[1].size.X/2, 0, -0.02)
			for _, mark in marks do
				local u = clamp01((progress-mark.start)/(mark.finish-mark.start))
				local width = math.max(0.01, mark.size.X * u)
				mark.part.Size = Vector3.new(width, mark.size.Y, mark.size.Z)
				ctx:place(mark.part, mark.base * CFrame.new((width-mark.size.X)/2,0,0))
				mark.part.Transparency = if u == 0 then 1 else 0
				if progress >= mark.start then tip = mark.base * CFrame.new((u-0.5)*mark.size.X,0,-0.02) end
			end
			if brushWeld and hand then
				-- Local -Y points from the brush handle through its bristles to the canvas.
				local rotation = CFrame.Angles(-math.pi/2,0,0)
				local brushCF = tip * rotation * CFrame.new(0,0.59,0)
				brushWeld.C0 = hand.CFrame:ToObjectSpace(brushCF)
			end
		end
	end,
}
