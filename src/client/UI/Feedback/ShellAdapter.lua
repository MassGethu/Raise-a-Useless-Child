--!nocheck
-- B5 owns the ScreenGui, requests, HUD and shop. This bridge owns outcomes only.
local Sabotage = require(script.Parent.Templates.Sabotage)
local Backfire = require(script.Parent.Templates.Backfire)
local Blocked = require(script.Parent.Templates.Blocked)
local Results = require(script.Parent.ResultsPanel)
local AudioRouter = require(script.Parent.AudioRouter)
local SoundPlayer = require(script.Parent.SoundPlayer)
local Effects = require(script.Parent.FeedbackEffects)
local ShellAdapter = {}
local labels = { maths_exam = "Maths exam", gaming_tournament = "Gaming tournament" }
local errors = {
 INVALID_REQUEST = "That action could not be understood. Try again.",
 NOT_READY = "Your neighbourhood is still loading. Please wait.",
 RATE_LIMITED = "Too many actions at once. Wait a moment.",
 UNKNOWN_ITEM = "That item is not available.", ALREADY_OWNED = "You already own that item.",
 INSUFFICIENT_FUNDS = "Not enough Cash or Menace for this purchase.",
 NO_CHARGE = "You need another charge for that sabotage.",
 INVALID_TARGET = "Choose another player's connected child.",
 OUT_OF_RANGE = "Move closer to the other child, then try again.",
 PROTECTED = "BLOCKED: that child is protected. No charge was used.",
 COOLDOWN = "That action needs a little recovery time. Try again shortly.",
 TARGET_LIMIT = "This neighbour has had enough mischief for now. Choose another.",
 UNAVAILABLE = "That action is temporarily unavailable. Try again later.",
}
function ShellAdapter.new(options)
 local alive, reduced, shopOpen, showingResults = true, false, false, false
 local revision, competition = -1, {phase = "idle"}
 local resultEvent, resultPhase, lastWinner = nil, nil, nil
 local requests, order = {}, {}
 local clock = options.clock or os.clock
 local serverNow = options.serverNow or function() return workspace:GetServerTimeNow() end
 local function resolveName(id, fallback)
  if options.resolveName then return options.resolveName(id, fallback) end
  if type(fallback) == "string" and fallback ~= "" then return fallback end
  return if id == options.localUserId then "You" else "Player " .. tostring(id)
 end
 local function labelFor(id)
  if options.labelFor then return options.labelFor(id) end
  return labels[id] or (if type(id) == "string" then id:gsub("_", " ") else "Mischief")
 end
 local context = {localUserId = options.localUserId, resolveName = resolveName, labelFor = labelFor}
 local sounds = SoundPlayer.new({ids = options.ids or {}, volume = 0.24})
 local router = AudioRouter.new(sounds.play, clock)
 local effects = Effects.new(options.effectParent)
 local slot = Instance.new("Frame")
 slot.Name = "ResultsSlot"
 slot.AnchorPoint = Vector2.new(0.5, 0)
 slot.BackgroundTransparency = 1
 slot.Size = UDim2.new(1, -24, 0, 136)
 slot.Position = UDim2.new(0.5, 0, 0, 108)
 slot.Visible = false
 slot.Parent = options.parent
 local results = Results.new(slot, resolveName, {fullWidth = true})
 local api = {}
 local function visibility()
  slot.Visible = showingResults and not shopOpen
  if options.onResultsVisibility then options.onResultsVisibility(slot.Visible) end
 end
 local function present(p, decorative)
  if not alive then return end
  showingResults = false
  visibility()
  if options.onPresentation then options.onPresentation(p) end
  if decorative ~= false and not shopOpen then effects.show(p) end
 end
 local function winnerSummary()
  local n = lastWinner or competition
  local name = if n.winnerUserId ~= nil then resolveName(n.winnerUserId, n.winnerName) else n.winnerName
  if type(name) ~= "string" or name == "" then name = "unavailable" end
  local typeId = if n.eventId == competition.eventId then competition.typeId else nil
  return {title = (labels[typeId] or "Competition") .. " results", body = "Winner: " .. name .. ". Rewards come from the server.", tone = "positive"}
 end
 local function headerResult()
  -- Hidden results stay live: this does not dismiss or replay an event.
  if shopOpen and showingResults and options.onPresentation then options.onPresentation(winnerSummary()) end
 end
 function api.trackRequest(request)
  if not alive or type(request) ~= "table" or type(request.requestId) ~= "string" or requests[request.requestId] then return end
  router.trackRequest(request)
  requests[request.requestId] = {action = request.action, itemId = request.itemId, time = clock()}
  table.insert(order, request.requestId)
  if #order > 128 then requests[table.remove(order, 1)] = nil end
 end
 function api.onResult(result)
  if not alive or type(result) ~= "table" then return end
  local request = requests[result.requestId]
  if not request or request.resolved or type(result.ok) ~= "boolean" or type(result.code) ~= "string" or result.ok ~= (result.code == "OK") then return end
  request.resolved = true
  router.onResult(result)
  if clock() - request.time > 60 or request.action == "Sync" or result.code == "DUPLICATE" then return end
  if not result.ok then
   present({title = "Action not applied", body = errors[result.code] or "That action could not complete. Try again.", tone = "blocked", marker = "NOT APPLIED"}, false)
  elseif request.action == "BuyItem" or request.action == "BuyCharge" or request.action == "BuyDefence" then
   local shield = request.action == "BuyDefence" and request.itemId == "shield"
   present({title = if shield then "Shield activated" else "Purchase confirmed",
    body = if shield then "Your child is protected. Any disruption is cleared." else labelFor(request.itemId) .. " is ready. Your server balance is shown in the HUD.",
    tone = "positive", marker = if shield then "SHIELD" else "READY"})
  end
 end
 function api.onState(snapshot)
  -- The B5 StateStore already validates full snapshots; retain a local replay guard.
  if not alive or type(snapshot) ~= "table" or type(snapshot.revision) ~= "number" or snapshot.revision ~= snapshot.revision
   or snapshot.revision == math.huge or snapshot.revision % 1 ~= 0 or snapshot.revision <= revision then return end
  revision = snapshot.revision
  competition = snapshot.competition or {phase = "idle"}
  results.setState(competition)
  if competition.eventId ~= resultEvent or competition.phase ~= resultPhase then
   lastWinner = nil
   showingResults = competition.phase == "resolved"
   resultEvent, resultPhase = competition.eventId, competition.phase
  end
  visibility()
  headerResult()
 end
 function api.onNotice(notice)
  if not alive or type(notice) ~= "table" then return false end
  local presentation = Sabotage.format(notice, context) or Backfire.format(notice, context) or Blocked.format(notice, context)
  if not presentation and notice.kind == "Sabotage" and (notice.outcome == "minor_benefit" or notice.outcome == "major_benefit")
   and (notice.attackerUserId == options.localUserId or notice.targetUserId == options.localUserId) then
   local attacker = resolveName(notice.attackerUserId, notice.actorName or "A neighbour")
   local target = resolveName(notice.targetUserId, "the neighbour")
   local level = if notice.outcome == "major_benefit" then "major benefit" else "minor benefit"
   local recipient = notice.targetUserId == options.localUserId
   presentation = {title = if notice.outcome == "major_benefit" then "Major backfire benefit" else "Minor backfire benefit",
    body = if recipient then attacker .. "'s sabotage backfired! Your child (" .. target .. ") gained a " .. level .. ". " .. attacker .. " earned 0 Menace."
     else "Your sabotage backfired! " .. target .. "'s child gained a " .. level .. ". You (" .. attacker .. ") earned 0 Menace.",
    tone = "positive", marker = if notice.outcome == "major_benefit" then "★" else "+"}
  end
  if notice.kind ~= "Competition" and not presentation then return false end
  if not router.onNotice(notice) then return false end
  if notice.kind == "Competition" then
   local typeId = if notice.eventId == competition.eventId then competition.typeId else nil
   if notice.outcome == "resolved" then
    results.showNotice(notice, typeId)
    lastWinner = notice
    showingResults = true
    visibility()
    headerResult()
   elseif notice.outcome == "announced" then
    present({title = labels[typeId] or "Competition announced", body = "Prepare your child; the server countdown shows the deadline.", tone = "neutral", marker = "PREPARE"})
   end
  else
   present(presentation)
  end
  return true
 end
 function api.update()
  if not alive or competition.phase ~= "announced" or type(competition.endsAt) ~= "number" then return end
  local ok, now = pcall(serverNow)
  if not ok or type(now) ~= "number" or now ~= now then return end
  router.countdown(competition.eventId, math.max(0, math.ceil(competition.endsAt - now)))
 end
 function api.shopChanged(value)
  if not alive then return end
  value = value == true
  if value ~= shopOpen then
   shopOpen = value
   sounds.play(if value then "shop_open" else "shop_close")
  end
  visibility()
  headerResult()
 end
 function api.tap() if alive then sounds.play("ui_click") end end
 function api.setMuted(value) if alive then sounds.setMuted(value == true) end end
 function api.isMuted() return sounds.isMuted() end
 function api.setReducedMotion(value)
  if not alive then return end
  reduced = value == true
  effects.setReducedMotion(reduced)
 end
 function api.isReducedMotion() return reduced end
 function api.responsive(viewport)
  if not alive or not viewport or viewport.X <= 0 or viewport.Y <= 0 then return end
  local landscape = viewport.X >= 640 and viewport.X >= viewport.Y * 1.3
  local width = math.max(0, math.min(560, viewport.X - (landscape and 300 or 24)))
  slot.Size = UDim2.fromOffset(width, 136)
  slot.Position = UDim2.new(0.5, 0, 0, math.min(108, math.max(0, viewport.Y - 136)))
 end
 function api.destroy()
  if not alive then return end
  alive = false
  results.destroy(); effects.destroy(); router.destroy(); sounds.destroy()
  table.clear(requests); table.clear(order)
  slot:Destroy()
 end
 return api
end
return ShellAdapter
