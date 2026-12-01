--!nocheck
local Blocked = {}
local defenceIds = {door_lock = true, guard_dog = true, shield = true}
local function nameFor(context, id, fallback)
 if type(context.resolveName) == "function" then
  local ok, value = pcall(context.resolveName, id, fallback)
  if ok and type(value) == "string" and value ~= "" then return value end
 end
 return fallback or (if type(id) == "number" then "Player " .. tostring(id) else "A neighbour")
end
function Blocked.format(notice, context)
 if type(notice) ~= "table" or type(context) ~= "table" then return nil end
 if (notice.kind ~= "Sabotage" and notice.kind ~= "Defence") or notice.outcome ~= "blocked" then return nil end
 local attackerView = context.localUserId ~= nil and context.localUserId == notice.attackerUserId
 local targetView = context.localUserId ~= nil and context.localUserId == notice.targetUserId
 if not attackerView and not targetView then return nil end
 local attacker = nameFor(context, notice.attackerUserId, notice.actorName)
 local target = nameFor(context, notice.targetUserId, nil)
 local defence = "protection"
 if defenceIds[notice.itemId] and type(context.labelFor) == "function" then
  local ok, label = pcall(context.labelFor, notice.itemId)
  if ok and type(label) == "string" then defence = label end
 end
 local body = if attackerView then "Your attempt (" .. attacker .. ") was blocked by " .. target .. "'s " .. defence .. ". No disruption landed and no charge was used." else attacker .. " tried to sabotage your child (" .. target .. "). Your " .. defence .. " blocked it. No disruption landed."
 return {title = "Sabotage blocked", body = body, cue = "blocked", tone = "blocked", marker = "BLOCK"}
end
return Blocked
