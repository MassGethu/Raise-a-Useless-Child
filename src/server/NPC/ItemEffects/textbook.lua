--!strict

local DURATION = 4

local COVER_COLOR = Color3.fromRGB(80, 108, 168)
local PAGE_COLOR = Color3.fromRGB(244, 232, 196)
local EDGE_COLOR = Color3.fromRGB(214, 178, 102)

local function smoothStep(value: number): number
	local x = math.clamp(value, 0, 1)
	return x * x * (3 - 2 * x)
end

return {
	itemId = "textbook",
	activityId = "book_eating",
	duration = DURATION,
	create = function(ctx: any)
		local hand = ctx:body("RightHand") or ctx:body("Hand")
		local head = ctx:body("Head")
		if not hand or not head then
			return function(_t: number)
				-- The lead can still finish the activity if a rig variant has no hand.
			end
		end

		local gripLocal = CFrame.new(0, -0.08, -0.43)
		local safeWorld = hand.CFrame * gripLocal
		-- A staged donor book is the next course. The animated meal never needs a mesh.
		if ctx.donor and typeof(ctx.donor) == "Instance" then
			local source = ctx.donor:FindFirstChild("Book")
			local mesh = source and source:FindFirstChildOfClass("SpecialMesh")
			if source and source:IsA("BasePart") and mesh and tostring(mesh.MeshId):match("%d+$") == "1136139" then
				local spot = ctx:bounded(ctx.root.CFrame * CFrame.new(-1.6,-2.66,-0.9), 1.05)
				if spot then
					local prop = ctx:part("NextCourse_DonorBook", Vector3.new(1.2,0.6,1.6), source.Color)
					ctx:place(prop, spot)
					local skin = Instance.new("SpecialMesh")
					skin.MeshType = Enum.MeshType.FileMesh
					skin.MeshId = "rbxassetid://1136139"
					if tostring(mesh.TextureId):match("%d+$") == "4639675" then skin.TextureId = "rbxassetid://4639675" end
					skin.Scale = Vector3.new(0.6, 0.6, 0.6)
					skin.Parent = prop
				end
			end
		end

			-- Four low-count native parts make the layered textbook: back cover,
			-- shrinking page block, front cover, and a small bookmark.
			local backCover = ctx:part("TextbookBackCover", Vector3.new(1.18, 1.48, 0.10), COVER_COLOR, Enum.PartType.Block)
			ctx:place(backCover, safeWorld)

			local pageOffset = CFrame.new(0, 0, -0.11)
		local pages = ctx:part("TextbookPages", Vector3.new(1.04, 1.34, 0.14), PAGE_COLOR, Enum.PartType.Block)
		ctx:place(pages, safeWorld * pageOffset)
		local pageWeld = ctx:grip(pages, backCover, pageOffset)

		local frontOffset = CFrame.new(0, 0, -0.23)
		local frontCover = ctx:part("TextbookFrontCover", Vector3.new(1.18, 1.48, 0.10), COVER_COLOR, Enum.PartType.Block)
		ctx:place(frontCover, safeWorld * frontOffset)
		ctx:grip(frontCover, backCover, frontOffset)

		local bookmarkOffset = CFrame.new(0.35, -0.72, -0.25)
		local bookmark = ctx:part("TextbookBookmark", Vector3.new(0.12, 0.34, 0.04), EDGE_COLOR, Enum.PartType.Block)
		ctx:place(bookmark, safeWorld * bookmarkOffset)
		local ribbonWeld = ctx:grip(bookmark, backCover, bookmarkOffset)

		return function(t: number)
			t = math.clamp(tonumber(t) or 0, 0, DURATION)

			local lift: number
			if t < 1.25 then
				lift = smoothStep(t / 1.25)
			elseif t < 3.35 then
				lift = 1
			else
				lift = 1 - smoothStep((t - 3.35) / 0.65)
			end

			local chew = 0
			local eaten = 0
			if t >= 1.55 then
				eaten = math.clamp((t - 1.55) / 1.80, 0, 1)
				if t <= 3.35 then
					chew = math.abs(math.sin((t - 1.55) * math.pi * 3.2))
				end
			end

			-- Positive X raises the arm toward the character's -Z-facing mouth.
			ctx:pose("RightShoulder", CFrame.Angles(0.18 + 1.25 * lift + 0.08 * chew, 0, -0.10 * lift))
			ctx:pose("RightElbow", CFrame.Angles(0.15 + 0.80 * lift + 0.12 * chew, 0, 0))
			ctx:pose("RightWrist", CFrame.Angles(-0.04 + 0.12 * chew, 0, 0))
			ctx:pose("Neck", CFrame.Angles(0.04 + 0.16 * lift + 0.11 * chew, 0, 0))

			-- The page block visibly contracts with each chomp while its weld
			-- nudges the remaining pages toward the book's bound edge.
			local pageScale = math.max(0.26, 1 - eaten * 0.62 - chew * 0.10)
			pages.Size = Vector3.new(1.04 * pageScale, 1.34 * pageScale, 0.14)
			backCover.Size = Vector3.new(1.18 * pageScale, 1.48 * pageScale, 0.10)
			frontCover.Size = backCover.Size
			pageWeld.C0 = pageOffset
			ribbonWeld.C0 = CFrame.new(0.35 * pageScale, -0.72 * pageScale, -0.25)
				-- The cover's top edge, not its centre, touches the visible mouth.
				local mouth = head.CFrame * CFrame.new(0, -head.Size.Y * 0.2, -head.Size.Z * 0.5 - 0.10)
				local atMouth = mouth * CFrame.new(0, -backCover.Size.Y * 0.5 + 0.06 * chew, 0)
				local desired = hand.CFrame * gripLocal:Lerp(hand.CFrame:ToObjectSpace(atMouth), lift)
				local safe = ctx:bounded(desired, 1.05)
				if safe then ctx:place(backCover, safe) end
			end
	end,
}
