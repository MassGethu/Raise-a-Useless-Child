--!strict
-- Finds other players' children near the local character. Results are hints
-- for the interface only; Multiplayer revalidates target, range and ownership.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Targets = {}

export type Target = {
	model: Model?,
	userId: number,
	name: string,
	distance: number,
	inRange: boolean,
}

local function plotNameIsReserved(name: string): boolean
	return name:match("^Plot%d+$") ~= nil
end

local function primaryPartOf(model: Model): BasePart?
	local primary = model.PrimaryPart
	if primary then
		return primary
	end
	return model:FindFirstChildWhichIsA("BasePart", true)
end

function Targets.scan(player: Player, maxDistance: number): { Target }
	local neighbourhood = Workspace:FindFirstChild("Neighbourhood")
	if not neighbourhood then
		return {}
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local origin = root and (root :: BasePart).Position
	local results: { Target } = {}
	local seen: { [number]: boolean } = {}
	for _, descendant in neighbourhood:GetDescendants() do
		if descendant:IsA("Model") and not plotNameIsReserved(descendant.Name) then
			local owner = descendant:GetAttribute("OwnerUserId")
			if type(owner) == "number" and owner ~= player.UserId and not seen[owner] then
				local part = primaryPartOf(descendant)
				if part then
					seen[owner] = true
					local distance = origin and (part.Position - origin).Magnitude or math.huge
					local ownerPlayer = Players:GetPlayerByUserId(owner)
					table.insert(results, {
						model = descendant,
						userId = owner,
						name = ownerPlayer and ownerPlayer.DisplayName or "A neighbour",
						distance = distance,
						inRange = distance <= maxDistance,
					})
				end
			end
		end
	end
	table.sort(results, function(a, b)
		return a.distance < b.distance
	end)
	return results
end

function Targets.fixture(): { Target }
	return {
		{ model = nil, userId = 1001, name = "Mia", distance = 6.2, inRange = true },
		{ model = nil, userId = 1002, name = "Leo", distance = 9.4, inRange = true },
		{ model = nil, userId = 1003, name = "Zoe", distance = 17.8, inRange = false },
	}
end

-- Finds the child model under a world part, for tap-to-target.
function Targets.modelFromPart(part: Instance?, player: Player): Model?
	local current: Instance? = part
	while current and current ~= Workspace do
		if current:IsA("Model") then
			local owner = current:GetAttribute("OwnerUserId")
			if type(owner) == "number" and owner ~= player.UserId and not plotNameIsReserved(current.Name) then
				return current
			end
		end
		current = current.Parent
	end
	return nil
end

return Targets
