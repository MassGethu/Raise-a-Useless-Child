--!nocheck
local Backfire = {}
local function nameFor(context, id, fallback)
 if type(context.resolveName) == "function" then
  local ok, value = pcall(context.resolveName, id, fallback)
  if ok and type(value) == "string" and value ~= "" then return value end
 end
 return fallback or (if type(id) == "number" then "Player " .. tostring(id) else "A neighbour")
end
function Backfire.format(notice, context)
 if type(notice) ~= "table" or type(context) ~= "table" or notice.kind ~= "Sabotage" then return nil end
 local major = notice.outcome == "major_benefit"
 if not major and notice.outcome ~= "minor_benefit" then return nil end
 if context.localUserId ~= notice.attackerUserId and context.localUserId ~= notice.targetUserId then return nil end
 local attacker = nameFor(context, notice.attackerUserId, notice.actorName)
 local target = nameFor(context, notice.targetUserId, nil)
 local level = if major then "major benefit" else "minor benefit"
 local recipient = context.localUserId == notice.targetUserId
 local body = if recipient then attacker .. "'s sabotage backfired! Your child (" .. target .. ") gained a " .. level .. ". " .. attacker .. " earned 0 Menace." else "Your sabotage backfired! " .. target .. "'s child gained a " .. level .. ". You (" .. attacker .. ") earned 0 Menace."
 return {title = if major then "Major backfire benefit" else "Minor backfire benefit", body = body, cue = "backfire", tone = "positive", marker = if major then "★" else "+"}
end
return Backfire
