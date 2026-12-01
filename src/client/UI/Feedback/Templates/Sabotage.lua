--!nocheck
local Sabotage = {}
local function validId(value)
 return type(value) == "number" and value == value and math.abs(value) < math.huge and value % 1 == 0 and value ~= 0
end
local function nameFor(context, id, fallback)
 if type(context.resolveName) == "function" then
  local ok, value = pcall(context.resolveName, id, fallback)
  if ok and type(value) == "string" and value ~= "" then return value end
 end
 return fallback or ("Player " .. tostring(id))
end
function Sabotage.format(notice, context)
 if type(notice) ~= "table" or notice.kind ~= "Sabotage" or notice.outcome ~= "disruption" then return nil end
 if type(context) ~= "table" or not validId(context.localUserId) then return nil end
 if not validId(notice.attackerUserId) or not validId(notice.targetUserId) or notice.attackerUserId == notice.targetUserId then return nil end
 local attacker = nameFor(context, notice.attackerUserId, notice.actorName)
 local target = nameFor(context, notice.targetUserId, nil)
 local item = "Sabotage"
 if type(context.labelFor) == "function" then
  local ok, label = pcall(context.labelFor, notice.itemId)
  if ok and type(label) == "string" then item = label end
 end
 if context.localUserId == notice.attackerUserId then
  return {title = "Sabotage landed", body = attacker .. " used " .. item .. " on " .. target .. "'s child. " .. attacker .. " earned Menace. The disruption is temporary.", cue = "disruption", tone = "positive", marker = "+"}
 elseif context.localUserId == notice.targetUserId then
  return {title = "Your child was disrupted", body = attacker .. " used " .. item .. " on your child. " .. attacker .. " earned Menace. Your child recovers shortly; a shield can clear the disruption.", cue = "disruption", tone = "negative", marker = "!"}
 end
 return nil
end
return Sabotage
