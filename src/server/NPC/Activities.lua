--!nonstrict
-- NPC/Activities.lua
-- Catalog of everything a child can visibly do.
--
-- Every activity is a visible bundle: a pose (limb motion driven by Rig), an
-- optional held prop welded to the right arm, an optional walk target, and a
-- short stat effect applied when it finishes. Nothing here changes currency;
-- Economy owns income and reads activityId through the Integration snapshot.

local Activities = {}

local function prop(name, size, color, offset, material)
	return {
		name = name,
		size = size,
		color = color,
		offset = offset,
		material = material or Enum.Material.SmoothPlastic,
	}
end

local function armHold() -- shared prop offset: bottom of the right arm
	return CFrame.new(0, -1.15, -0.15)
end

Activities.LIST = {
	-- Base activities, always available.
	{
		id = "idle",
		kind = "base",
		label = "Staring at nothing",
		pose = "idle",
		stay = true,
		duration = { 3, 6 },
		weight = 3,
		chaosWeight = 0,
		stats = { happiness = 0.2 },
	},
	{
		id = "wander",
		kind = "base",
		label = "Wandering off",
		pose = "walk",
		stay = false,
		duration = { 4, 8 },
		weight = 2,
		chaosWeight = 0.5,
		stats = { fitness = 0.4 },
	},

	-- One activity per purchasable item.
	{
		id = "book_eating",
		kind = "item",
		itemId = "textbook",
		label = "Eating a textbook",
		pose = "chew",
		stay = true,
		duration = { 4, 7 },
		weight = 3,
		chaosWeight = 1,
		stats = { intelligence = 0.6, happiness = 0.3 },
		prop = prop("Textbook", Vector3.new(1.1, 1.4, 0.22), Color3.fromRGB(56, 118, 214), armHold()),
	},
	{
		id = "influencer",
		kind = "item",
		itemId = "smartphone",
		label = "Filming a haul video",
		pose = "phone",
		stay = true,
		duration = { 4, 8 },
		weight = 3,
		chaosWeight = 1.5,
		stats = { happiness = 0.6, chaos = 0.3 },
		prop = prop("Phone", Vector3.new(0.55, 0.95, 0.12), Color3.fromRGB(32, 32, 36), CFrame.new(0, -0.9, -0.35)),
	},
	{
		id = "gaming",
		kind = "item",
		itemId = "computer",
		label = "Gaming for money",
		pose = "gaming",
		stay = true,
		duration = { 6, 10 },
		weight = 3,
		chaosWeight = 0.5,
		stats = { gaming = 1.0, happiness = 0.2 },
		prop = prop("Laptop", Vector3.new(1.4, 0.9, 0.16), Color3.fromRGB(74, 78, 90), CFrame.new(0, -1.0, -0.6)),
	},
	{
		id = "taxi",
		kind = "item",
		itemId = "toy_car",
		label = "Running a tiny taxi",
		pose = "drive",
		stay = false,
		duration = { 5, 9 },
		weight = 3,
		chaosWeight = 1,
		stats = { fitness = 0.3, happiness = 0.4 },
		prop = prop("ToyCar", Vector3.new(1.1, 0.6, 2.0), Color3.fromRGB(232, 84, 74), CFrame.new(0, -0.9, -1.0)),
	},
	{
		id = "restaurant",
		kind = "item",
		itemId = "cooking_equipment",
		label = "Burning dinner",
		pose = "cook",
		stay = true,
		duration = { 4, 7 },
		weight = 3,
		chaosWeight = 2,
		stats = { chaos = 0.5, happiness = 0.2 },
		prop = prop("Pan", Vector3.new(1.0, 0.18, 1.0), Color3.fromRGB(52, 52, 56), CFrame.new(0, -1.2, -0.3), Enum.Material.Metal),
	},
	{
		id = "podcast",
		kind = "item",
		itemId = "microphone",
		label = "Hosting a podcast",
		pose = "mic",
		stay = true,
		duration = { 4, 8 },
		weight = 3,
		chaosWeight = 1,
		stats = { happiness = 0.5, chaos = 0.2 },
		prop = prop("Microphone", Vector3.new(0.4, 0.9, 0.4), Color3.fromRGB(40, 40, 44), CFrame.new(0, -1.0, -0.3), Enum.Material.Metal),
	},
	{
		id = "bank",
		kind = "item",
		itemId = "piggy_bank",
		label = "Auditing the piggy bank",
		pose = "count",
		stay = true,
		duration = { 4, 7 },
		weight = 3,
		chaosWeight = 0.5,
		stats = { intelligence = 0.3, happiness = 0.3 },
		prop = prop("PiggyBank", Vector3.new(0.9, 0.7, 0.7), Color3.fromRGB(244, 160, 190), CFrame.new(0, -1.1, -0.3), Enum.Material.Ceramic),
	},
	{
		id = "art",
		kind = "item",
		itemId = "art_kit",
		label = "Painting the wall",
		pose = "paint",
		stay = true,
		duration = { 4, 8 },
		weight = 3,
		chaosWeight = 1.5,
		stats = { chaos = 0.5, happiness = 0.4 },
		prop = prop("Paintbrush", Vector3.new(0.16, 1.2, 0.16), Color3.fromRGB(196, 132, 74), CFrame.new(0, -1.0, -0.4), Enum.Material.Wood),
	},
	{
		id = "fitness",
		kind = "item",
		itemId = "dumbbells",
		label = "Flexing for views",
		pose = "lift",
		stay = true,
		duration = { 4, 7 },
		weight = 3,
		chaosWeight = 0.5,
		stats = { fitness = 1.0, happiness = 0.3 },
		prop = prop("Dumbbell", Vector3.new(0.4, 0.5, 1.3), Color3.fromRGB(48, 48, 52), CFrame.new(0, -1.0, -0.2), Enum.Material.Metal),
	},
	{
		id = "aliens",
		kind = "item",
		itemId = "telescope",
		label = "Calling the aliens",
		pose = "look",
		stay = true,
		duration = { 5, 9 },
		weight = 3,
		chaosWeight = 2,
		stats = { intelligence = 0.5, chaos = 0.4 },
		prop = prop("Telescope", Vector3.new(0.5, 0.5, 2.0), Color3.fromRGB(90, 150, 220), CFrame.new(0, -1.0, -0.7), Enum.Material.Metal),
	},
}

Activities.byId = {}
Activities.byItem = {}

for _, activity in Activities.LIST do
	Activities.byId[activity.id] = activity
	if activity.itemId then
		Activities.byItem[activity.itemId] = activity
	end
end

Activities.BASE_IDS = { "idle", "wander" }

function Activities.get(id)
	if type(id) ~= "string" then
		return nil
	end
	return Activities.byId[id]
end

-- The activity a purchase should push the child into immediately.
function Activities.forItem(itemId)
	return Activities.byItem[itemId]
end

return Activities
