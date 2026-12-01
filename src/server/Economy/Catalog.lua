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

local function addEntry(view: View, source: any, fallbackId: string?)
	if type(source) ~= "table" then
		return
	end
	local id = source.id or fallbackId
	if type(id) ~= "string" or id == "" then
		return
	end
	local kind = source.kind
	if type(kind) ~= "string" or not VALID_KINDS[kind] then
		return
	end
	if not Catalog.isValidCost(source.costCash, source.costMenace) then
		return
	end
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

	if #entries > 0 then
		for _, entry in ipairs(entries) do
			addEntry(view, entry, nil)
		end
	else
		for key, entry in pairs(entries) do
			if key ~= "entries" and key ~= "Entries" then
				addEntry(view, entry, if type(key) == "string" then key else nil)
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
