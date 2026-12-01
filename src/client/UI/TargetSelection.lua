--!strict

local TargetSelection = {}
TargetSelection.__index = TargetSelection

local PRESENTATION_RADIUS = 12
local MAX_TARGETS = 6

type Dependencies = {
	workspace: Instance,
	players: Players,
	localUserId: number,
	getOrigin: () -> Vector3?,
}

type TargetRow = {
	userId: number,
	displayName: string,
	username: string,
	plotId: number,
	distance: number,
	label: string,
}

type TargetSelectionObject = {
	_workspace: Instance?,
	_players: Players?,
	_localUserId: number,
	_getOrigin: (() -> Vector3?)?,
	_destroyed: boolean,
	scan: (self: TargetSelectionObject) -> { TargetRow },
	destroy: (self: TargetSelectionObject) -> (),
}

local function isPositiveInteger(value: unknown): boolean
	return typeof(value) == "number" and value > 0 and value == math.floor(value)
end

local function isUserId(value: unknown): boolean
	return typeof(value) == "number" and value == value and value ~= 0
		and value ~= math.huge and value ~= -math.huge and value == math.floor(value)
end

local function isCloser(candidate: TargetRow, current: TargetRow): boolean
	if candidate.distance ~= current.distance then
		return candidate.distance < current.distance
	end

	return candidate.plotId < current.plotId
end

local function makeLabel(displayName: string, username: string, plotId: number): string
	return string.format("%s @%s · Plot %d", displayName, username, plotId)
end

function TargetSelection.new(deps: Dependencies): TargetSelectionObject
	assert(deps.workspace ~= nil, "TargetSelection requires workspace")
	assert(deps.players ~= nil, "TargetSelection requires players")
	assert(type(deps.localUserId) == "number", "TargetSelection requires localUserId")
	assert(type(deps.getOrigin) == "function", "TargetSelection requires getOrigin")

	local self = setmetatable({
		_workspace = deps.workspace,
		_players = deps.players,
		_localUserId = deps.localUserId,
		_getOrigin = deps.getOrigin,
		_destroyed = false,
	}, TargetSelection)

	return self
end

function TargetSelection:scan(): { TargetRow }
	if self._destroyed then
		return {}
	end

	local workspace = self._workspace
	local players = self._players
	local getOrigin = self._getOrigin
	if workspace == nil or players == nil or getOrigin == nil then
		return {}
	end

	local origin = getOrigin()
	if origin == nil then
		return {}
	end

	local neighbourhood = workspace:FindFirstChild("Neighbourhood")
	local plots = neighbourhood and neighbourhood:FindFirstChild("Plots")

	local nearestByOwner: { [number]: TargetRow } = {}
	-- v1 specifies owner attributes but does not freeze the NPC parent path.
	-- The controller invokes this once per second, never once per frame.
	for _, descendant in ipairs(workspace:GetDescendants()) do
		if descendant:IsA("Model") and descendant.Parent ~= plots then
			local ownerUserId = descendant:GetAttribute("OwnerUserId")
			local plotId = descendant:GetAttribute("PlotId")
			local primaryPart = descendant.PrimaryPart

				if isUserId(ownerUserId)
					and isPositiveInteger(plotId)
					and plotId <= 6
					and ownerUserId ~= self._localUserId
					and primaryPart ~= nil
				then
				local player = players:GetPlayerByUserId(ownerUserId)
				if player ~= nil then
					local distance = (primaryPart.Position - origin).Magnitude
					if distance <= PRESENTATION_RADIUS then
						local displayName = player.DisplayName
						local username = player.Name
						local row: TargetRow = {
							userId = ownerUserId,
							displayName = displayName,
							username = username,
							plotId = plotId,
							distance = distance,
							label = makeLabel(displayName, username, plotId),
						}

						local current = nearestByOwner[ownerUserId]
						if current == nil or isCloser(row, current) then
							nearestByOwner[ownerUserId] = row
						end
					end
				end
			end
		end
	end

	local rows = {}
	for _, row in pairs(nearestByOwner) do
		table.insert(rows, row)
	end

	table.sort(rows, function(left: TargetRow, right: TargetRow): boolean
		if left.distance ~= right.distance then
			return left.distance < right.distance
		end

		return left.userId < right.userId
	end)

	if #rows > MAX_TARGETS then
		for index = #rows, MAX_TARGETS + 1, -1 do
			table.remove(rows, index)
		end
	end

	return rows
end

function TargetSelection:destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true
	self._workspace = nil
	self._players = nil
	self._getOrigin = nil
end

return TargetSelection
