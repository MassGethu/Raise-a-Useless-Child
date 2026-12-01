-- Private visual adapter for the NPC controller; this adds no v1 service calls.
-- A2 advances one handle per child from its existing server tick. No timers here.
local Scope = require(script.Scope)
local catalog = {}
for _, def in {
	require(script.textbook), require(script.smartphone), require(script.computer),
	require(script.toy_car), require(script.cooking_equipment), require(script.microphone),
	require(script.piggy_bank), require(script.art_kit), require(script.dumbbells), require(script.telescope),
} do
	assert(not catalog[def.itemId], "Duplicate item effect")
	catalog[def.itemId] = table.freeze(def)
end

local Pack = {catalog = table.freeze(catalog)}
local active = setmetatable({}, {__mode="k"})

-- start returns a handle or nil, reason. Pass plot.bounds, not the plot table.
function Pack.start(model, bounds, itemId, donor)
	local def = catalog[itemId]
	if not def then return nil, "UNKNOWN_ITEM" end
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not model.Parent or not model.PrimaryPart then
		return nil, "NO_RIG"
	end
	if typeof(bounds) ~= "Instance" or not bounds:IsA("BasePart") or not bounds.Parent then return nil, "NO_BOUNDS" end
	local head = model:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then return nil, "NO_HEAD" end
	if active[model] then active[model]:stop() end
	local scope = Scope.new(model, bounds, itemId, donor)
	local handle = {itemId=itemId, activityId=def.activityId, duration=def.duration}
	local elapsed, running, frame, destroying = 0, true, nil, nil
	function handle:stop()
		if not running then return end
		running = false
		if destroying then destroying:Disconnect(); destroying = nil end
		if active[model] == self then active[model] = nil end
		scope:close()
		frame = nil
	end
	local function draw(t)
		local ok, why = pcall(frame, t)
		if not ok then
			handle:stop()
			warn("ItemEffects/" .. itemId .. ": " .. tostring(why))
		end
		return ok
	end
	-- step accepts delta seconds. False signals completion, cancellation or loss of the rig.
	function handle:step(dt)
		if not running then return false end
		if not model.Parent or model.PrimaryPart ~= scope.root or not bounds.Parent or scope.folder.Parent ~= model then
			self:stop(); return false
		end
		if type(dt) ~= "number" or dt ~= dt or dt < 0 or dt == math.huge then return true end
		elapsed = math.min(def.duration, elapsed + dt)
		if not draw(elapsed) then return false end
		if elapsed >= def.duration then self:stop(); return false end
		return true
	end
	active[model] = handle
	destroying = model.Destroying:Connect(function() handle:stop() end)
	local ok, result = pcall(def.create, scope)
	if not ok or type(result) ~= "function" then
		handle:stop(); warn("ItemEffects/" .. itemId .. " initialization: " .. tostring(result))
		return nil, "EFFECT_INIT"
	end
	frame = result
	if not draw(0) then return nil, "EFFECT_FRAME" end
	return handle
end

return table.freeze(Pack)
