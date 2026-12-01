--!strict
-- Read-only view of the Integration-owned shared Catalog. Economy never
-- trusts a client-supplied cost or kind; only entries in this view are usable.

local Catalog = {}

export type Entry = {
	id: string,
	label: string,
	description: string,
	kind: string,
	costCash: number,
	costMenace: number,
}

export type View = {
	byId: { [string]: Entry },
	idsByKind: { [string]: { [string]: boolean } },
	count: number,
}

local VALID_KINDS = {
	item = true,
	sabotage = true,
	defence = true,
}

-- Schema-v1 identities survive a missing catalog or a disabled price. This is not a price list.
local V1_KINDS: { [string]: string } = {
	textbook="item", smartphone="item", computer="item", toy_car="item", cooking_equipment="item",
	microphone="item", piggy_bank="item", art_kit="item", dumbbells="item", telescope="item",
	suspicious_candy="sabotage", gaming_console="sabotage", drum_kit="sabotage",
	fake_homework="sabotage", toy_monkey="sabotage", door_lock="defence", guard_dog="defence", shield="defence",
}

function Catalog.savedKind(view: View, id: string): string?
	local entry = view.byId[id]
	return V1_KINDS[id] or (if entry ~= nil then entry.kind else nil)
end

local function validCost(value: any): boolean
	return type(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
		and value >= 0
		and math.floor(value) == value
end

function Catalog.isValidCost(costCash: any, costMenace: any): boolean
	-- A price is a pair. Reject the complete entry when either currency is
	-- malformed instead of silently turning one side into a free purchase.
	return validCost(costCash) and validCost(costMenace)
end

local function addEntry(view: View, source: any, fallbackId: string?, seen: { [string]: boolean })
	if type(source) ~= "table" then
		return
	end
	local id = source.id or fallbackId
	if type(id) ~= "string" or not string.match(id, "^[a-z][a-z0-9_]*$") then
		return
	end
	local kind = source.kind
	if type(kind) ~= "string" or not VALID_KINDS[kind] then
		return
	end
	if V1_KINDS[id] ~= nil and V1_KINDS[id] ~= kind then
		return
	end
	if id == "suspicious_candy" and (source.costCash ~= 0 or source.costMenace ~= 0) then
		return
	end
	if not Catalog.isValidCost(source.costCash, source.costMenace) then
		return
	end
	-- Fail closed on ambiguous duplicate definitions and keep count consistent.
	if seen[id] then
		local previous = view.byId[id]
		if previous ~= nil then
			view.byId[id] = nil
			view.idsByKind[previous.kind][id] = nil
			view.count -= 1
		end
		return
	end
	seen[id] = true
	local entry: Entry = {
		id = id,
		label = if type(source.label) == "string" then source.label else id,
		description = if type(source.description) == "string" then source.description else "",
		kind = kind,
		costCash = source.costCash,
		costMenace = source.costMenace,
	}
	view.byId[id] = entry
	view.idsByKind[kind][id] = true
	view.count += 1
end

function Catalog.build(source: any): View
	local view: View = {
		byId = {},
		idsByKind = {
			item = {},
			sabotage = {},
			defence = {},
		},
		count = 0,
	}
	if type(source) ~= "table" then
		return view
	end

	local entries = source
	if type(source.entries) == "table" then
		entries = source.entries
	elseif type(source.Entries) == "table" then
		entries = source.Entries
	end

	local seen: { [string]: boolean } = {}
	if #entries > 0 then
		for _, entry in ipairs(entries) do
			addEntry(view, entry, nil, seen)
		end
	else
		for key, entry in pairs(entries) do
			if key ~= "entries" and key ~= "Entries" then
				addEntry(view, entry, if type(key) == "string" then key else nil, seen)
			end
		end
	end

	return view
end

function Catalog.lookup(view: View?, id: string): Entry?
	if view == nil or type(id) ~= "string" then
		return nil
	end
	return view.byId[id]
end

function Catalog.isFreeSabotage(entry: Entry?): boolean
	return entry ~= nil
		and entry.kind == "sabotage"
		and entry.id == "suspicious_candy"
		and entry.costCash == 0
		and entry.costMenace == 0
end

return Catalog
