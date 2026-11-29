--!strict
-- Catalog.lua
-- Client-safe display catalog for Raise a Useless Child.
--
-- This module is replicated to ReplicatedStorage.Shared and is read by the
-- shop, the sabotage picker and the notices on the client. It carries display
-- text and the agreed prices only. It never carries gameplay timings, rewards
-- or outcome weights; those live in the server-only
-- src/server/Integration/Config.lua.
--
-- Shape (frozen by docs/CONTRACTS.md "Shared data"):
--   entry = {id, label, description, kind, costCash, costMenace}
-- This module adds two display-only fields: `order` (shop sort order) and
-- `effect` (short one-line effect text for shop tooltips).
--
-- Exports:
--   Catalog.entries          ordered array of all 18 entries
--   Catalog.items            ordered array of the 10 item entries
--   Catalog.sabotages        ordered array of the 5 sabotage entries
--   Catalog.defences         ordered array of the 3 defence entries
--   Catalog.byId             id -> entry map
--   Catalog.kindOrder        {"item", "sabotage", "defence"}
--   Catalog.freeSabotageId   "suspicious_candy"
--   Catalog.get(id)          entry or nil
--   Catalog.byKind(kind)     ordered array or nil for an unknown kind
--   Catalog.isFreeSabotage(id) boolean
--
-- Frozen values that must not change (docs/CONTRACTS.md):
--   - every ID and kind below
--   - textbook costs 50 Cash (affordable first purchase from 100 starter Cash)
--   - suspicious_candy costs 0 Cash and 0 Menace (free starter sabotage)
-- All other prices are provisional tuning and may be changed with Integration.

export type Kind = "item" | "sabotage" | "defence"

export type Entry = {
	id: string,
	label: string,
	description: string,
	kind: Kind,
	costCash: number,
	costMenace: number,
	order: number,
	effect: string,
}

local Catalog = {}

local KIND_ORDER: { Kind } = { "item", "sabotage", "defence" }
local FREE_SABOTAGE_ID = "suspicious_candy"

local nextOrder = 0
local function entry(
	id: string,
	kind: Kind,
	label: string,
	description: string,
	costCash: number,
	costMenace: number,
	effect: string
): Entry
	nextOrder += 1
	local built: Entry = {
		id = id,
		label = label,
		description = description,
		kind = kind,
		costCash = costCash,
		costMenace = costMenace,
		order = nextOrder,
		effect = effect,
	}
	return (table.freeze(built) :: any) :: Entry
end

-- Items: permanent unlocks bought with Cash. Prices ascend so the cheapest
-- item is always the next sensible goal. Income per payout lives in
-- Config.itemIncome and is only mirrored in `effect` for display.
local ITEM_ENTRIES: { Entry } = {
	entry(
		"textbook",
		"item",
		"Textbook",
		"Chews textbooks instead of reading them. Starts a book-eating show.",
		50, -- frozen
		0,
		"Book-eating show. Raises intelligence income."
	),
	entry(
		"art_kit",
		"item",
		"Art Kit",
		"Paints something nobody asked for. Art critics are confused.",
		60,
		0,
		"Bizarre artwork. Raises happiness income."
	),
	entry(
		"piggy_bank",
		"item",
		"Piggy Bank",
		"Opens a very questionable bank. Interest is a suggestion.",
		70,
		0,
		"Questionable bank. Raises Cash income."
	),
	entry(
		"toy_car",
		"item",
		"Toy Car",
		"Starts a miniature taxi business. Fares are paid in crumbs.",
		80,
		0,
		"Miniature taxi business. Raises Cash income."
	),
	entry(
		"cooking_equipment",
		"item",
		"Cooking Equipment",
		"Runs the worst restaurant in town. Customers keep coming back.",
		90,
		0,
		"Terrible restaurant. Raises fitness income."
	),
	entry(
		"dumbbells",
		"item",
		"Dumbbells",
		"Becomes a fitness influencer. Every rep is filmed.",
		140,
		0,
		"Fitness influencer. Raises fitness income."
	),
	entry(
		"microphone",
		"item",
		"Microphone",
		"Hosts an absurd podcast. Nobody knows who listens.",
		180,
		0,
		"Absurd podcast. Raises happiness income."
	),
	entry(
		"smartphone",
		"item",
		"Smartphone",
		"Becomes a ridiculous influencer. The algorithm loves it.",
		240,
		0,
		"Influencer career. Raises Cash income."
	),
	entry(
		"telescope",
		"item",
		"Telescope",
		"Discovers an alien business opportunity. They pay in rocks.",
		320,
		0,
		"Alien business. Raises intelligence income."
	),
	entry(
		"computer",
		"item",
		"Computer",
		"Starts gaming for money. The child calls it research.",
		450,
		0,
		"Gaming career. Raises gaming income."
	),
}

-- Sabotage: consumable charges. Every paid charge is bought with Menace so
-- successful sabotage funds the next prank. suspicious_candy is free and is
-- limited only by the shared server cooldowns (docs/CONTRACTS.md).
local SABOTAGE_ENTRIES: { Entry } = {
	entry(
		"suspicious_candy",
		"sabotage",
		"Suspicious Candy",
		"Free starter trick. The child turns into a hyperactive blur.",
		0, -- frozen
		0, -- frozen
		"Wild energy interrupts the current activity."
	),
	entry(
		"toy_monkey",
		"sabotage",
		"Toy Monkey",
		"Bangs cymbals until the whole house gives up.",
		0,
		5,
		"Household chaos, comedic edition."
	),
	entry(
		"gaming_console",
		"sabotage",
		"Gaming Console",
		"Distracts the child from its current activity. Somehow always online.",
		0,
		10,
		"Distracts the child with games."
	),
	entry(
		"fake_homework",
		"sabotage",
		"Fake Homework",
		"Academic trouble, briefly. The answers are all drawings.",
		0,
		10,
		"Temporarily reduces academic performance."
	),
	entry(
		"drum_kit",
		"sabotage",
		"Drum Kit",
		"Noisy chaos for the whole street. Nobody can practise.",
		0,
		15,
		"Very loud. Very disruptive."
	),
}

-- Defences: bought with Cash, active for a limited time in the current
-- session only. Durations live in Config.defence.
local DEFENCE_ENTRIES: { Entry } = {
	entry(
		"door_lock",
		"defence",
		"Door Lock",
		"Locks the front door. Saboteurs ring the bell in vain.",
		60,
		0,
		"Blocks eligible sabotage attempts while active."
	),
	entry(
		"guard_dog",
		"defence",
		"Guard Dog",
		"A very good, very loud dog. Barks at every suspicious candy.",
		90,
		0,
		"Blocks eligible sabotage attempts while active."
	),
	entry(
		"shield",
		"defence",
		"Shield",
		"Bubbles the child in safety. Also shakes off current trouble.",
		120,
		0,
		"Blocks sabotage and clears current disruption."
	),
}

local entries: { Entry } = {}
local byId: { [string]: Entry } = {}
local grouped: { [string]: { Entry } } = {
	item = {},
	sabotage = {},
	defence = {},
}

local function addGroup(list: { Entry }, kind: Kind)
	for _, item in list do
		assert(item.kind == kind, `catalog entry {item.id} has the wrong kind`)
		assert(byId[item.id] == nil, `duplicate catalog id {item.id}`)
		byId[item.id] = item
		grouped[kind] = grouped[kind] or {}
		table.insert(grouped[kind], item)
		table.insert(entries, item)
	end
end

addGroup(ITEM_ENTRIES, "item")
addGroup(SABOTAGE_ENTRIES, "sabotage")
addGroup(DEFENCE_ENTRIES, "defence")

table.freeze(entries)
table.freeze(byId)
for _, kind in KIND_ORDER do
	table.freeze(grouped[kind])
end
table.freeze(grouped)

Catalog.entries = entries
Catalog.items = grouped.item
Catalog.sabotages = grouped.sabotage
Catalog.defences = grouped.defence
Catalog.byId = byId
Catalog.kindOrder = table.freeze(KIND_ORDER)
Catalog.freeSabotageId = FREE_SABOTAGE_ID

function Catalog.get(id: string): Entry?
	return byId[id]
end

function Catalog.byKind(kind: string): { Entry }?
	return grouped[kind]
end

function Catalog.isFreeSabotage(id: string): boolean
	local found = byId[id]
	return found ~= nil and found.kind == "sabotage" and found.costCash == 0 and found.costMenace == 0
end

return table.freeze(Catalog)
