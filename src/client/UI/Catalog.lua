--!strict
-- Reads the Integration-owned display catalog from ReplicatedStorage.Shared.
-- The fallback below keeps the interface usable before Integration publishes
-- Catalog.lua. It carries labels only and never invents prices.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Format = require(script.Parent.Format)

local Catalog = {}

local KINDS: { [string]: boolean } = { item = true, sabotage = true, defence = true }
local KIND_ORDER = { "item", "sabotage", "defence" }

-- Contract IDs, in the frozen contract order.
local CONTRACT_IDS = {
	{ id = "textbook", kind = "item" },
	{ id = "smartphone", kind = "item" },
	{ id = "computer", kind = "item" },
	{ id = "toy_car", kind = "item" },
	{ id = "cooking_equipment", kind = "item" },
	{ id = "microphone", kind = "item" },
	{ id = "piggy_bank", kind = "item" },
	{ id = "art_kit", kind = "item" },
	{ id = "dumbbells", kind = "item" },
	{ id = "telescope", kind = "item" },
	{ id = "suspicious_candy", kind = "sabotage" },
	{ id = "gaming_console", kind = "sabotage" },
	{ id = "drum_kit", kind = "sabotage" },
	{ id = "fake_homework", kind = "sabotage" },
	{ id = "toy_monkey", kind = "sabotage" },
	{ id = "door_lock", kind = "defence" },
	{ id = "guard_dog", kind = "defence" },
	{ id = "shield", kind = "defence" },
}

-- Fixture-only prices so the shop can be exercised without a server.
local FIXTURE_PRICES = {
	textbook = 50,
	smartphone = 120,
	computer = 200,
	toy_car = 80,
	cooking_equipment = 90,
	microphone = 110,
	piggy_bank = 70,
	art_kit = 60,
	dumbbells = 100,
	telescope = 150,
	gaming_console = 40,
	drum_kit = 45,
	fake_homework = 35,
	toy_monkey = 30,
	door_lock = 60,
	guard_dog = 90,
	shield = 120,
}

local FIXTURE_TEXT = {
	textbook = { "Eats books. Starts a book-eating show.", 50 },
	smartphone = { "Becomes a ridiculous influencer.", 120 },
	computer = { "Starts gaming for money.", 200 },
	toy_car = { "Opens a miniature taxi business.", 80 },
	cooking_equipment = { "Runs a terrible restaurant.", 90 },
	microphone = { "Hosts an absurd podcast.", 110 },
	piggy_bank = { "Starts a questionable bank.", 70 },
	art_kit = { "Paints something very strange.", 60 },
	dumbbells = { "Becomes a fitness influencer.", 100 },
	telescope = { "Finds an alien business.", 150 },
	suspicious_candy = { "Free starter trick. Causes wild energy.", 0 },
	gaming_console = { "Distracts the child with games.", 40 },
	drum_kit = { "Noisy chaos for the whole street.", 45 },
	fake_homework = { "Academic trouble, briefly.", 35 },
	toy_monkey = { "Household chaos, comedic edition.", 30 },
	door_lock = { "Blocks one sabotage attempt.", 60 },
	guard_dog = { "A very good, very loud dog.", 90 },
	shield = { "Clears and blocks disruption.", 120 },
}

local function build(rawList: any, source: string): any
	local groups: any = { item = {}, sabotage = {}, defence = {} }
	local byId: any = {}
	if type(rawList) == "table" then
		for _, raw in rawList do
			if type(raw) == "table" and type(raw.id) == "string" and KINDS[raw.kind] then
				local entry = {
					id = raw.id,
					kind = raw.kind,
					label = type(raw.label) == "string" and raw.label or Format.title(raw.id),
					description = type(raw.description) == "string" and raw.description or "",
					costCash = tonumber(raw.costCash),
					costMenace = tonumber(raw.costMenace),
				}
				if byId[entry.id] == nil then
					byId[entry.id] = entry
					table.insert(groups[entry.kind], entry)
				end
			end
		end
	end
	for _, spec in CONTRACT_IDS do
		if byId[spec.id] == nil then
			local entry = {
				id = spec.id,
				kind = spec.kind,
				label = Format.title(spec.id),
				description = "",
				costCash = nil,
				costMenace = nil,
			}
			byId[spec.id] = entry
			table.insert(groups[spec.kind], entry)
		end
	end
	local entries = {}
	for _, kind in KIND_ORDER do
		for _, entry in groups[kind] do
			table.insert(entries, entry)
		end
	end
	local priced = 0
	for _, entry in entries do
		if entry.costCash ~= nil or entry.costMenace ~= nil then
			priced += 1
		end
	end
	return {
		entries = entries,
		byId = byId,
		groups = groups,
		source = source,
		pricedCount = priced,
	}
end

function Catalog.empty(source: string?): any
	return build(nil, source or "fallback")
end

function Catalog.fixture(): any
	local list = {}
	for _, spec in CONTRACT_IDS do
		local text = FIXTURE_TEXT[spec.id]
		table.insert(list, {
			id = spec.id,
			kind = spec.kind,
			label = Format.title(spec.id),
			description = text and text[1] or "",
			costCash = text and text[2] or FIXTURE_PRICES[spec.id],
			costMenace = 0,
		})
	end
	return build(list, "fixture")
end

-- Waits briefly for the shared module, then returns a catalog. Never yields
-- forever: a missing catalog produces the price-less fallback.
function Catalog.load(timeout: number?): any
	local waitFor = timeout or 15
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	if not shared then
		shared = ReplicatedStorage:WaitForChild("Shared", waitFor)
	end
	if not shared then
		return Catalog.empty("fallback")
	end
	local module = shared:FindFirstChild("Catalog")
	if not module then
		module = shared:WaitForChild("Catalog", waitFor)
	end
	if not module or not module:IsA("ModuleScript") then
		return Catalog.empty("fallback")
	end
	local ok, data = pcall(require, module)
	if not ok then
		warn("[UI] Catalog require failed: " .. tostring(data))
		return Catalog.empty("fallback")
	end
	local list = data
	if type(data) == "table" and type(data.entries) == "table" then
		list = data.entries
	end
	return build(list, "integration")
end

return Catalog
