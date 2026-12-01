--!strict
-- Display-only adapter. Integration owns the actual Catalog and all prices.
local CatalogView = {}
local groups = {
	item = { "textbook", "smartphone", "computer", "toy_car", "cooking_equipment", "microphone", "piggy_bank", "art_kit", "dumbbells", "telescope" },
	sabotage = { "suspicious_candy", "gaming_console", "drum_kit", "fake_homework", "toy_monkey" },
	defence = { "door_lock", "guard_dog", "shield" },
}
local expected: { [string]: string } = {}
local rank: { [string]: number } = {}
for kind, ids in pairs(groups) do
	for i, id in ipairs(ids) do
		expected[id] = kind
		rank[id] = i
	end
end
local function finiteCost(value: any): boolean
	return type(value) == "number" and value == value and value >= 0 and value < math.huge
end
function CatalogView.normalize(raw: any): ({ any }, { string })
	local entries: { any } = {}
	local seen: { [string]: boolean } = {}
	local function visit(value: any, depth: number)
		if type(value) ~= "table" or depth > 3 then return end
		if type(value.id) == "string" then
			local id = value.id
			if expected[id] == value.kind and not seen[id]
				and type(value.label) == "string" and type(value.description) == "string"
				and finiteCost(value.costCash) and finiteCost(value.costMenace) then
				seen[id] = true
				table.insert(entries, { id = id, label = string.sub(value.label, 1, 100),
					description = string.sub(value.description, 1, 400), kind = value.kind,
					costCash = value.costCash, costMenace = value.costMenace })
			end
			return
		end
		for _, nested in pairs(value) do visit(nested, depth + 1) end
	end
	visit(raw, 0)
	table.sort(entries, function(a, b)
		if a.kind == b.kind then return rank[a.id] < rank[b.id] end
		return a.kind < b.kind
	end)
	local missing: { string } = {}
	for id in pairs(expected) do if not seen[id] then table.insert(missing, id) end end
	table.sort(missing)
	return entries, missing
end
return CatalogView
