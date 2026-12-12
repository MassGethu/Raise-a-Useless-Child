--!strict
-- Non-yielding, geometry-only staged swap. Never owns a profile or child.
local Upgrades = require(script.Parent.HouseUpgrades)
local Detail = require(script.Parent.HouseDetail)
local Primitives = require(script.Parent.Primitives)
local Geometry = {}

function Geometry.new(plot: any): any
	local model = plot.model
	local lot = model:FindFirstChild("Lot")
	assert(lot and lot:IsA("BasePart"), "Missing lot")
	local frame = CFrame.new(lot.Position.X, 0, lot.Position.Z) * CFrame.Angles(0, if plot.id <= 4 then math.pi else 0, 0)
	local accent = model:FindFirstChild("PlotAccent")
	local colour = if accent and accent:IsA("BasePart") then accent.Color else Color3.fromRGB(137, 174, 197)
	local current = model:FindFirstChild("HouseGeometry")
	if not current then
		-- Upgrade pre-generated schema-2 worlds using exact names produced by
		-- the starter builder, not 'all plot children except markers'.
		local scratch = Instance.new("Model")
		Detail.build(scratch, frame, plot.id, colour, ((plot.id - 1) % 3) + 1)
		local sample = scratch:FindFirstChild("HouseGeometry") :: Model
		local names = {}
		for _, child in sample:GetChildren() do names[child.Name] = true end
		current = Instance.new("Model")
		current.Name = "HouseGeometry"
		for _, child in model:GetChildren() do
			if names[child.Name] then child.Parent = current end
		end
		scratch:Destroy()
		current:SetAttribute("HouseLevel", 1)
		current.Parent = model
	end
	assert(current:IsA("Model") and #current:GetChildren() > 0, "Missing starter house geometry")
	local starter = current:Clone()
	starter.Parent = nil
	local self: any = {level = 1, current = current, busy = false}
	model:SetAttribute("HouseLevel", 1)

	function self.prepare(level: number, isCurrent: () -> boolean): (any?, string)
		if level ~= 1 and level ~= 2 then return nil, "INVALID_REQUEST" end
		if self.busy then return nil, "UNAVAILABLE" end
		if not isCurrent() then return nil, "NOT_READY" end
		if self.level == level then return nil, "ALREADY_OWNED" end
		local staging = Instance.new("Folder")
		local built, candidate = pcall(function()
			return if level == 1 then starter:Clone() else Upgrades.build(staging, frame, 2, colour)
		end)
		if not built then staging:Destroy(); return nil, "UNAVAILABLE" end
		Primitives.optimizeDetails(candidate)
		candidate.Name = "HouseGeometry"
		candidate.Parent = nil
		staging:Destroy()
		local old = self.current
		local oldLevel = self.level
		local applied, done = false, false
		self.busy = true
		local tx = {}
		function tx.rollback()
			if done then return end
			candidate.Parent = nil
			if applied then
				old.Parent = model
				self.current, self.level = old, oldLevel
				model:SetAttribute("HouseLevel", oldLevel)
			end
			candidate:Destroy()
			self.busy = false
			done = true
		end
		function tx.apply(): (boolean, string)
			if done or applied then return false, "UNAVAILABLE" end
			if not isCurrent() or old.Parent ~= model then tx.rollback(); return false, "NOT_READY" end
			applied = true
			local ok = pcall(function()
				old.Parent = nil
				candidate.Parent = model
				self.current, self.level = candidate, level
				model:SetAttribute("HouseLevel", level)
			end)
			if not ok then tx.rollback(); return false, "UNAVAILABLE" end
			applied = true
			return true, "OK"
		end
		function tx.finalize(): boolean
			if done or not applied then return false end
			-- No injected callbacks here: original deletion is the final operation.
			old:Destroy()
			self.busy = false
			done = true
			return true
		end
		return tx, "OK"
	end
	return self
end
return Geometry
