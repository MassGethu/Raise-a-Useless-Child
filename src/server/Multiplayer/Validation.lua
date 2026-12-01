--!strict

-- Pure validation helpers for MultiplayerService. This module does not mutate
-- sessions, instances, NPC state, charges, cooldowns, or protection state.

local Validation = {}

local function isFiniteNumber(value: any): boolean
	return typeof(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function isReadySession(session: any): boolean
	return typeof(session) == "table" and session.active == true and session.ready == true
		and type(session.id) == "string" and #session.id > 0
end

local function hasConsistentPlayerIdentity(session: any): boolean
	if typeof(session) ~= "table" then
		return false
	end

	local player = session.player
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return false
	end

	return player.Parent ~= nil and isFiniteNumber(session.userId) and session.userId > 0
		and session.userId % 1 == 0 and session.userId == player.UserId
end

local function isRecognizedEffect(effects: any, sabotageId: any): boolean
	if typeof(effects) ~= "table" or typeof(sabotageId) ~= "string" then
		return false
	end

	-- The normal shape is an ID-keyed effect map. A list of IDs or catalog
	-- records is accepted as well so the caller can inject its existing catalog
	-- representation without changing this pure helper's contract.
	if rawget(effects, sabotageId) ~= nil then
		return true
	end

	for _, entry in ipairs(effects) do
		if entry == sabotageId then
			return true
		end
		if typeof(entry) == "table" and entry.id == sabotageId then
			return true
		end
	end

	return false
end

local function getChildModel(target: any, npc: any): Model?
	if typeof(npc) ~= "table" or typeof(npc.getChild) ~= "function" then
		return nil
	end

	local child = npc.getChild(target)
	if typeof(child) ~= "Instance" or not child:IsA("Model") or child.Parent == nil then
		return nil
	end

	local primaryPart = child.PrimaryPart
	if typeof(primaryPart) ~= "Instance" or not primaryPart:IsA("BasePart") or primaryPart.Parent == nil then
		return nil
	end

	return child
end

local function getAttackerRoot(attacker: any): BasePart?
	if typeof(attacker) ~= "table" then
		return nil
	end

	local player = attacker.player
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return nil
	end

	local character = player.Character
	if typeof(character) ~= "Instance" or not character:IsA("Model") or character.Parent == nil then
		return nil
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if typeof(root) ~= "Instance" or not root:IsA("BasePart") or root.Parent == nil then
		return nil
	end

	return root
end

local function validateSessionPair(attacker: any, target: any): (boolean, string?)
	if not isReadySession(attacker) then
		return false, "NOT_READY"
	end
	if not isReadySession(target) then
		return false, "INVALID_TARGET"
	end

	if not hasConsistentPlayerIdentity(attacker) or not hasConsistentPlayerIdentity(target) then
		return false, "INVALID_TARGET"
	end

	if attacker.player == target.player or attacker.userId == target.userId then
		return false, "INVALID_TARGET"
	end

	return true, nil
end

local function hasValidSpatialObjects(attacker: any, target: any, npc: any): boolean
	return getAttackerRoot(attacker) ~= nil and getChildModel(target, npc) ~= nil
end

function Validation.inRange(attacker: any, target: any, npc: any, maxRange: any): (boolean, string?)
	local sessionsOk, sessionCode = validateSessionPair(attacker, target)
	if not sessionsOk then
		return false, sessionCode
	end

	if not isFiniteNumber(maxRange) or maxRange < 0 then
		return false, "OUT_OF_RANGE"
	end

	local attackerRoot = getAttackerRoot(attacker)
	local child = getChildModel(target, npc)
	if attackerRoot == nil or child == nil then
		return false, "INVALID_TARGET"
	end

	local primaryPart = child.PrimaryPart
	if primaryPart == nil then
		return false, "INVALID_TARGET"
	end

	local distance = (attackerRoot.Position - primaryPart.Position).Magnitude
	if not isFiniteNumber(distance) or distance > maxRange then
		return false, "OUT_OF_RANGE"
	end

	return true, nil
end

function Validation.validate(
	attacker: any,
	target: any,
	sabotageId: any,
	requestId: any,
	effects: any,
	npc: any
): (boolean, string?)
	local sessionsOk, sessionCode = validateSessionPair(attacker, target)
	if not sessionsOk then
		return false, sessionCode
	end

	if typeof(requestId) ~= "string" or #requestId == 0 or #requestId > 64 then
		return false, "INVALID_REQUEST"
	end

	if not isRecognizedEffect(effects, sabotageId) then
		return false, "UNKNOWN_ITEM"
	end

	if not hasValidSpatialObjects(attacker, target, npc) then
		return false, "INVALID_TARGET"
	end

	return true, nil
end

return Validation
