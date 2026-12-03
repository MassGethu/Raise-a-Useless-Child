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
-- item is affordable at join. Describe activities, not unimplemented payout bonuses.
local ITEM_ENTRIES: { Entry } = {
	entry(
		"textbook",
		"item",
		"Textbook",
		"Your child eats the textbook instead of reading it.",
		50, -- frozen
		0,
		"Unlocks the book-eating activity."
	),
	entry(
		"art_kit",
		"item",
		"Art Kit",
		"Your child paints the wall. The canvas stays clean.",
		60,
		0,
		"Unlocks wall painting."
	),
	entry(
		"piggy_bank",
		"item",
		"Piggy Bank",
		"Your child audits the piggy bank, one coin at a time.",
		70,
		0,
		"Unlocks the piggy-bank audit."
	),
	entry(
		"toy_car",
		"item",
		"Toy Car",
		"Your child starts a tiny taxi service. The car fits in one hand.",
		80,
		0,
		"Unlocks the tiny taxi activity."
	),
	entry(
		"cooking_equipment",
		"item",
		"Cooking Equipment",
		"Your child blends a mystery smoothie. The recipe stays a mystery.",
		90,
		0,
		"Unlocks the smoothie activity."
	),
	entry(
		"dumbbells",
		"item",
		"Dumbbells",
		"Your child flexes for views between reps.",
		140,
		0,
		"Unlocks the fitness activity."
	),
	entry(
		"microphone",
		"item",
		"Microphone",
		"Your child hosts a podcast for an audience of one.",
		180,
		0,
		"Unlocks the podcast activity."
	),
	entry(
		"smartphone",
		"item",
		"Smartphone",
		"Your child films a haul video with whatever is nearby.",
		240,
		0,
		"Unlocks the haul video activity."
	),
	entry(
		"telescope",
		"item",
		"Telescope",
		"Your child points the telescope at the sky and calls the aliens.",
		320,
		0,
		"Unlocks the alien call activity."
	),
	entry(
		"computer",
		"item",
		"Computer",
		"Your child plays video games and calls it research.",
		450,
		0,
		"Unlocks the gaming activity."
	),
}

-- Sabotage: consumable charges. Every paid charge is bought with Menace so
-- successful sabotage funds the next prank. suspicious_candy is free and is
-- subject to the same server checks as paid attempts (docs/CONTRACTS.md).
local SABOTAGE_ENTRIES: { Entry } = {
	entry(
		"suspicious_candy",
		"sabotage",
		"Suspicious Candy",
		"Starter option with a suspicious wrapper. No purchase needed.",
		0, -- frozen
		0, -- frozen
		"Starter sabotage option. No purchase needed."
	),
	entry(
		"toy_monkey",
		"sabotage",
		"Toy Monkey",
		"A wind-up toy monkey with cymbals.",
		0,
		5,
		"Toy prop for a sabotage attempt."
	),
	entry(
		"gaming_console",
		"sabotage",
		"Gaming Console",
		"A game console with an inviting start button.",
		0,
		10,
		"Game prop for a sabotage attempt."
	),
	entry(
		"fake_homework",
		"sabotage",
		"Fake Homework",
		"Homework that looks official at first glance.",
		0,
		10,
		"School-themed prop for a sabotage attempt."
	),
	entry(
		"drum_kit",
		"sabotage",
		"Drum Kit",
		"A drum kit ready for a noisy performance.",
		0,
		15,
		"Music prop for a sabotage attempt."
	),
}

-- Defences: bought with Cash, active for a limited time in the current
-- session only. Durations live in Config.defence.
local DEFENCE_ENTRIES: { Entry } = {
	entry(
		"door_lock",
		"defence",
		"Door Lock",
		"Locks out sabotage while the lock is active.",
		60,
		0,
		"Blocks eligible attempts until protection ends."
	),
	entry(
		"guard_dog",
		"defence",
		"Guard Dog",
		"The dog guards your child against sabotage while on duty.",
		90,
		0,
		"Blocks eligible attempts until protection ends."
	),
	entry(
		"shield",
		"defence",
		"Shield",
		"Clears the current disruption and blocks sabotage while active.",
		120,
		0,
		"Blocks sabotage and lets your child resume the activity."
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
		if item.id == FREE_SABOTAGE_ID then
			assert(
				item.kind == "sabotage" and item.costCash == 0 and item.costMenace == 0,
				"suspicious_candy must remain a free sabotage"
			)
		end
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
	return id == FREE_SABOTAGE_ID
		and found ~= nil and found.kind == "sabotage" and found.costCash == 0 and found.costMenace == 0
end

return table.freeze(Catalog)
