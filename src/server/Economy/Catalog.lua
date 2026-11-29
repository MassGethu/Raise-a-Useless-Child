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

local function finiteNonNegative(value: any): number
	if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
		return 0
	end
	return math.max(0, value)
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
	local entry: Entry = {
		id = id,
		label = if type(source.label) == "string" then source.label else id,
		description = if type(source.description) == "string" then source.description else "",
		kind = kind,
		costCash = math.floor(finiteNonNegative(source.costCash)),
		costMenace = math.floor(finiteNonNegative(source.costMenace)),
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
	return entry ~= nil and entry.kind == "sabotage" and entry.id == "suspicious_candy"
end

return Catalog
