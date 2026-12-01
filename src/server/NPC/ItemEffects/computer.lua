--!strict

local DURATION = 4

local STOOL_WOOD = Color3.fromRGB(116, 78, 54)
local STOOL_EDGE = Color3.fromRGB(78, 52, 40)
local DESK_WOOD = Color3.fromRGB(54, 61, 78)
local SCREEN_FRAME = Color3.fromRGB(24, 29, 42)
local SCREEN_GLOW = Color3.fromRGB(64, 188, 255)
local KEYBOARD = Color3.fromRGB(35, 40, 52)
local KEY_LIGHT = Color3.fromRGB(176, 224, 255)
local MOUSE = Color3.fromRGB(255, 125, 86)

local function makePart(ctx, name, size, color, shape)
	if shape then
		return ctx:part(name, size, color, shape)
	end
	return ctx:part(name, size, color, shape)
end

local function place(ctx, origin, name, size, color, offset, shape)
	local part = makePart(ctx, name, size, color, shape)
	ctx:place(part, origin * CFrame.new(offset.X, offset.Y, offset.Z))
	return part
end

local function seatedPose(ctx, elapsed)
	local motion = math.sin(elapsed * 12)
	local tap = math.sin(elapsed * 18)
	local kneel = motion * 0.045

	-- Positive X raises the arms toward the -Z-facing desk.
	ctx:pose("LeftHip", CFrame.Angles(1.12 + kneel, 0, 0))
	ctx:pose("RightHip", CFrame.Angles(1.12 - kneel, 0, 0))
	ctx:pose("LeftKnee", CFrame.Angles(-1.14 - kneel, 0, 0))
	ctx:pose("RightKnee", CFrame.Angles(-1.14 + kneel, 0, 0))
	ctx:pose("LeftAnkle", CFrame.Angles(-0.04, 0, 0))
	ctx:pose("RightAnkle", CFrame.Angles(-0.04, 0, 0))

	local mode = math.floor(elapsed) % 2
	if mode == 0 then
		-- Typing: small alternating fingertip and wrist movement over the keys.
		ctx:pose("LeftShoulder", CFrame.Angles(1.03, 0.15 + tap * 0.08, 0))
		ctx:pose("RightShoulder", CFrame.Angles(1.03, -0.15 - tap * 0.08, 0))
		ctx:pose("LeftElbow", CFrame.Angles(-0.23 + tap * 0.1, 0, 0))
		ctx:pose("RightElbow", CFrame.Angles(-0.23 - tap * 0.1, 0, 0))
		ctx:pose("LeftWrist", CFrame.Angles(0.12 - tap * 0.08, 0, 0))
		ctx:pose("RightWrist", CFrame.Angles(0.12 + tap * 0.08, 0, 0))
		ctx:pose("Neck", CFrame.Angles(0.24 + math.abs(tap) * 0.025, 0, 0))
	else
		-- Gaming: wider grip, quick side-to-side controller movement, focused head.
		local flick = math.sin(elapsed * 9)
		ctx:pose("LeftShoulder", CFrame.Angles(0.9 + flick * 0.05, 0.26 + flick * 0.12, 0))
		ctx:pose("RightShoulder", CFrame.Angles(0.9 - flick * 0.05, -0.26 + flick * 0.12, 0))
		ctx:pose("LeftElbow", CFrame.Angles(-0.42 - flick * 0.08, 0, 0))
		ctx:pose("RightElbow", CFrame.Angles(-0.42 + flick * 0.08, 0, 0))
		ctx:pose("LeftWrist", CFrame.Angles(0.2 + flick * 0.12, 0, 0))
		ctx:pose("RightWrist", CFrame.Angles(0.2 - flick * 0.12, 0, 0))
		ctx:pose("Neck", CFrame.Angles(0.16, flick * 0.08, 0))
	end
end

return {
	itemId = "computer",
	activityId = "gaming",
	duration = DURATION,
	create = function(ctx)
		local origin = ctx:bounded(ctx.root.CFrame * CFrame.new(0, -1.08, -0.35), 2.9)
		if not origin then
			return function(_t)
			end
		end

		-- A plain anchored Part stool, never welded to the character.
		place(ctx, origin, "StoolTop", Vector3.new(2.5, 0.24, 2.05), STOOL_WOOD, Vector3.new(0, 0, 0))
		for index, offset in {
			Vector3.new(-0.88, -0.68, -0.65),
			Vector3.new(0.88, -0.68, -0.65),
			Vector3.new(-0.88, -0.68, 0.65),
			Vector3.new(0.88, -0.68, 0.65),
		} do
			place(ctx, origin, "StoolLeg" .. index, Vector3.new(0.24, 1.8, 0.24), STOOL_EDGE, Vector3.new(offset.X,-1.02,offset.Z))
		end

		-- Compact desk with a single pedestal keeps the scene readable and light.
		place(ctx, origin, "DeskTop", Vector3.new(3.25, 0.18, 1.35), DESK_WOOD, Vector3.new(0, 0.9, -1.35))
		place(ctx, origin, "DeskPedestal", Vector3.new(0.42, 2.8, 0.42), DESK_WOOD, Vector3.new(0, -0.55, -1.35))

		-- Monitor housing, luminous screen, and a short stand.
		place(ctx, origin, "MonitorHousing", Vector3.new(2.05, 1.32, 0.22), SCREEN_FRAME, Vector3.new(0, 1.73, -1.82))
		place(ctx, origin, "MonitorScreen", Vector3.new(1.7, 0.98, 0.05), SCREEN_GLOW, Vector3.new(0, 1.73, -1.68))
		place(ctx, origin, "MonitorStem", Vector3.new(0.14, 0.38, 0.14), SCREEN_FRAME, Vector3.new(0, 1.12, -1.8))
		place(ctx, origin, "MonitorFoot", Vector3.new(0.65, 0.1, 0.48), SCREEN_FRAME, Vector3.new(0, 0.96, -1.8))

		-- Two key rows and a mouse suggest interaction without many instances.
		place(ctx, origin, "KeyboardBase", Vector3.new(2.15, 0.12, 0.72), KEYBOARD, Vector3.new(0, 1.02, -0.82))
		place(ctx, origin, "KeyboardRowA", Vector3.new(1.78, 0.06, 0.16), KEY_LIGHT, Vector3.new(-0.05, 1.11, -1.0))
		place(ctx, origin, "KeyboardRowB", Vector3.new(1.58, 0.06, 0.16), KEY_LIGHT, Vector3.new(-0.08, 1.11, -0.74))
		place(ctx, origin, "Mouse", Vector3.new(0.28, 0.12, 0.42), MOUSE, Vector3.new(1.18, 1.03, -0.82))

		return function(t)
			local elapsed = math.clamp(tonumber(t) or 0, 0, DURATION)
			seatedPose(ctx, elapsed)
		end
	end,
}
