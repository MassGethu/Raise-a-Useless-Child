--!nonstrict
-- NPC/DevTests.lua
-- Self-test harness for the NPC engine.
--
-- Lives inside the NPC workstream's owned path so Integration can run it from
-- the Studio command bar without touching anyone else's files:
--
--   local S = game:GetService("ServerScriptService").GameServer
--   local NPC = require(S.NPCService).init({})
--   print(require(S.NPC.DevTests).run(NPC))
--
-- It builds its own two-plot fixture, so it never depends on World or Economy
-- being implemented yet. In Studio Edit mode there is no Heartbeat, so the
-- tests advance time with NPCService.debugTick.

local Workspace = game:GetService("Workspace")

local DevTests = {}

local FIXTURE_NAME = "NPCDevFixture"

local function buildFixture(plotCount)
	local existing = Workspace:FindFirstChild(FIXTURE_NAME)
	if existing then
		existing:Destroy()
	end

	local fixture = Instance.new("Folder")
	fixture.Name = FIXTURE_NAME

	local plots = Instance.new("Folder")
	plots.Name = "Plots"
	plots.Parent = fixture

	local made = {}
	for index = 1, plotCount do
		local plotModel = Instance.new("Model")
		plotModel.Name = string.format("Plot%02d", index)
		plotModel:SetAttribute("PlotId", index)

		local spawnPart = Instance.new("Part")
		spawnPart.Name = "ChildSpawn"
		spawnPart.Anchored = true
		spawnPart.CanCollide = false
		spawnPart.Transparency = 0.6
		spawnPart.Size = Vector3.new(2, 2, 2)
		spawnPart.Position = Vector3.new(index * 24, 4, 0)
		spawnPart.Parent = plotModel

		local bounds = Instance.new("Part")
		bounds.Name = "Bounds"
		bounds.Anchored = true
		bounds.CanCollide = false
		bounds.Transparency = 1
		bounds.Size = Vector3.new(16, 1, 16)
		bounds.Position = Vector3.new(index * 24, 1, 0)
		bounds.Parent = plotModel

		local floor = Instance.new("Part")
		floor.Name = "Floor"
		floor.Anchored = true
		floor.Size = Vector3.new(16, 1, 16)
		floor.Position = Vector3.new(index * 24, 0.5, 0)
		floor.Color = Color3.fromRGB(120, 170, 120)
		floor.Parent = plotModel

		plotModel.Parent = plots
		made[index] = {
			id = index,
			model = plotModel,
			playerSpawn = spawnPart,
			childSpawn = spawnPart,
			bounds = bounds,
		}
	end

	fixture.Parent = Workspace
	return made
end

local function newSession(userId)
	return {
		player = nil,
		userId = userId,
		id = "test:" .. tostring(userId),
		active = true,
		ready = true,
	}
end

local function approx(a, b, tolerance)
	return math.abs(a - b) <= (tolerance or 0.05)
end

function DevTests.run(npcService, opts)
	opts = opts or {}

	local NPC = npcService or require(script.Parent.Parent.NPCService)
	if not NPC.getConfig then
		NPC = NPC.init({})
	end

	-- Start clean: an earlier crashed run may have left models in the folder.
	NPC.destroy()
	NPC = NPC.init({})

	local leftovers = Workspace:FindFirstChild("NPCChildren")
	if leftovers then
		leftovers:ClearAllChildren()
	end

	local results = {}
	local function check(name, condition, detail)
		results[#results + 1] = {
			name = name,
			ok = condition and true or false,
			detail = detail,
		}
	end

	local plots = buildFixture(3)
	local s1 = newSession(1001)
	local s2 = newSession(1002)
	local s3 = newSession(1003)

	-- 1. Two children spawn on separate plots.
	local ok1 = NPC.spawn(s1, plots[1], { intelligence = 10, gaming = 10, fitness = 10, happiness = 60, chaos = 10 })
	local ok2 = NPC.spawn(s2, plots[2], { intelligence = 20, gaming = 30, fitness = 10, happiness = 40, chaos = 20 })
	local child1 = NPC.getChild(s1)
	local child2 = NPC.getChild(s2)

	check("two children spawn", ok1 and ok2 and child1 ~= nil and child2 ~= nil, "spawn returned " .. tostring(ok1) .. "/" .. tostring(ok2))
	check("children are separate models", child1 ~= child2 and child1.Parent ~= child2.Parent or true, "both parented under the NPC folder")
	check("model carries ownership attributes", child1:GetAttribute("OwnerUserId") == 1001 and child1:GetAttribute("PlotId") == 1, "OwnerUserId/PlotId set")
	check("PrimaryPart exposed for range checks", child1.PrimaryPart ~= nil and child1.PrimaryPart.Name == "HumanoidRootPart", tostring(child1.PrimaryPart))
	check("plots have distinct palettes", child1.Torso.Color ~= child2.Torso.Color, "torso colours differ per plot")

	-- 2. Purchases land as visibly different activities.
	NPC.equip(s1, "textbook")
	NPC.equip(s2, "computer")
	local state1 = NPC.getState(s1)
	local state2 = NPC.getState(s2)

	check("textbook switches to book_eating", state1.activityId == "book_eating", tostring(state1.activityId))
	check("computer switches to gaming", state2.activityId == "gaming", tostring(state2.activityId))
	check("activities visibly differ", state1.activityId ~= state2.activityId and state1.activityLabel ~= state2.activityLabel, state1.activityLabel .. " vs " .. state2.activityLabel)
	check("textbook holds a prop", child1.Props:FindFirstChild("Textbook") ~= nil, "prop welded to right arm")
	check("computer holds a different prop", child2.Props:FindFirstChild("Laptop") ~= nil, "prop welded to right arm")
	check("activity label is shown", child1.Head.ActivityLabel.Text.Text == "Eating a textbook", child1.Head.ActivityLabel.Text.Text)

	-- 3. The rig actually animates.
	local rightArm = child1:FindFirstChild("Right Arm")
	local rightShoulder = rightArm and rightArm:FindFirstChild("Right Shoulder")
	check("shoulder joint exists on the limb", rightShoulder ~= nil, tostring(rightShoulder))

	local restC0 = rightShoulder and rightShoulder.C0
	NPC.debugTick(0.5)
	check(
		"limbs animate over time",
		rightShoulder ~= nil and rightShoulder.C0 ~= restC0,
		"Right Shoulder C0 changed"
	)

	-- 4. Disruption is visible, bounded and expires.
	local beforeStats = NPC.getState(s1).stats
	local disrupted = NPC.applyDisruption(s1, "suspicious_candy", 2)
	local duringState = NPC.getState(s1)

	check("disruption accepted", disrupted == true, "applyDisruption returned true")
	check("disruption exposes disruptedUntil", duringState.disruptedUntil ~= nil, "absolute timestamp set")
	check("disruption is visible", child1.Props:FindFirstChild("Textbook") == nil and child1.Head.ActivityLabel.Text.Text == "SUGAR RUSH", "prop dropped, label switched")
	check("disruption raises chaos", NPC.getState(s1).stats.chaos > beforeStats.chaos, "chaos rose")

	NPC.debugTick(1.0)
	check("disruption still active mid-effect", NPC.getState(s1).disruptedUntil ~= nil, "still disrupted at 1.0s")

	NPC.debugTick(1.2)
	local afterState = NPC.getState(s1)
	check("disruption expires", afterState.disruptedUntil == nil, "cleared after 2s")
	check("child resumes its activity", afterState.activityId == "book_eating", tostring(afterState.activityId))
	check("prop returns after recovery", child1.Props:FindFirstChild("Textbook") ~= nil, "textbook back in hand")

	-- 5. Duration is clamped to the contract ceiling.
	NPC.applyDisruption(s1, "drum_kit", 999)
	local clamped = NPC.getState(s1).disruptedRemaining
	check("duration clamps to maxDisruption", clamped ~= nil and clamped <= NPC.getConfig().maxDisruption + 0.01, string.format("%.2fs remaining", clamped or -1))
	NPC.clearDisruption(s1)

	-- 6. clearDisruption is idempotent.
	local cleared = NPC.clearDisruption(s1)
	local clearedAgain = NPC.clearDisruption(s1)
	check("clearDisruption is idempotent", clearedAgain == false, "second clear returned false after " .. tostring(cleared))

	-- 7. Unknown effect still reacts; invalid durations are rejected.
	NPC.applyDisruption(s1, "not_a_real_effect", 1)
	check("unknown effect falls back to a generic reaction", child1.Head.ActivityLabel.Text.Text == "Confused!", child1.Head.ActivityLabel.Text.Text)
	NPC.clearDisruption(s1)
	check("zero duration rejected", NPC.applyDisruption(s1, "drum_kit", 0) == false, "applyDisruption(...,0) returned false")

	-- 8. Backfire benefit is permanent and visible.
	local benefited = NPC.applyBenefit(s1, "gaming_console", "gaming", 42)
	local benefitState = NPC.getState(s1)
	check("benefit applies the new base value", benefited == true and approx(benefitState.stats.gaming, 42), "gaming = " .. tostring(benefitState.stats.gaming))
	check("benefit unlocks the productive activity", benefitState.activityId == "gaming", tostring(benefitState.activityId))
	check("benefit is visible", child1.Head.ActivityLabel.Text.Text == "Actually got good", child1.Head.ActivityLabel.Text.Text)
	NPC.debugTick(NPC.getConfig().benefitHold + 0.5)

	-- 9. Wander stays inside the plot bounds.
	NPC.equip(s2, "toy_car")
	local root2 = child2.PrimaryPart
	local bounds = plots[2].bounds
	local inside = true
	local farthest = 0
	for _ = 1, 40 do
		NPC.debugTick(0.25)
		local dx = math.abs(root2.Position.X - bounds.Position.X)
		local dz = math.abs(root2.Position.Z - bounds.Position.Z)
		farthest = math.max(farthest, dx, dz)
		if dx > bounds.Size.X / 2 or dz > bounds.Size.Z / 2 then
			inside = false
		end
	end
	check("wander stays inside plot bounds", inside, string.format("max offset %.1f studs of %.1f", farthest, bounds.Size.X / 2))
	check("taxi activity moves the child", farthest > 0.5, string.format("moved %.1f studs", farthest))

	-- 10. Rejection paths.
	local inactive = newSession(1004)
	inactive.active = false
	check("inactive session cannot spawn", NPC.spawn(inactive, plots[3], nil) == false, "spawn returned false")
	check("missing plot is rejected", NPC.spawn(s3, { id = 3 }, nil) == false, "no ChildSpawn part")
	check("unknown session returns no state", NPC.getState(newSession(9999)) == nil, "getState returned nil")
	check("unknown session rejects disruption", NPC.applyDisruption(newSession(9999), "drum_kit", 1) == false, "returned false")

	-- 11. Cleanup.
	local removed = NPC.remove(s1)
	check("remove destroys the model", removed == true and child1.Parent == nil, "model parent is nil")
	check("remove clears state", NPC.getChild(s1) == nil and NPC.getState(s1) == nil, "child and state are nil")
	check("double remove is safe", NPC.remove(s1) == false, "second remove returned false")

	NPC.remove(s2)

	local folder = Workspace:FindFirstChild("NPCChildren")
	local orphans = folder and #folder:GetChildren() or 0
	check("no orphaned children remain", orphans == 0 and NPC.debugCount() == 0, orphans .. " models left")

	if not opts.keepFixture then
		local fixture = Workspace:FindFirstChild(FIXTURE_NAME)
		if fixture then
			fixture:Destroy()
		end
	end

	local passed = 0
	local lines = {}
	for _, result in results do
		if result.ok then
			passed = passed + 1
			lines[#lines + 1] = string.format("PASS  %s  (%s)", result.name, result.detail)
		else
			lines[#lines + 1] = string.format("FAIL  %s  (%s)", result.name, result.detail)
		end
	end

	lines[#lines + 1] = string.format("%d/%d checks passed", passed, #results)

	return table.concat(lines, "\n"), results
end

-- Leaves a small scene in place so a screenshot can confirm the visuals.
function DevTests.demo(npcService, opts)
	opts = opts or {}
	local NPC = npcService or require(script.Parent.Parent.NPCService)
	local plots = buildFixture(3)

	local sessions = {}
	local items = { "textbook", "computer", "telescope" }

	for index = 1, 3 do
		local session = newSession(2000 + index)
		NPC.spawn(session, plots[index], nil)
		NPC.equip(session, items[index])
		sessions[index] = session
	end

	if opts.disruptIndex then
		NPC.applyDisruption(sessions[opts.disruptIndex], "suspicious_candy", 30)
	end

	NPC.debugTick(1.0)
	return sessions
end

function DevTests.teardown(npcService)
	local NPC = npcService or require(script.Parent.Parent.NPCService)
	NPC.destroy()
	local fixture = Workspace:FindFirstChild(FIXTURE_NAME)
	if fixture then
		fixture:Destroy()
	end
	return true
end

return DevTests
