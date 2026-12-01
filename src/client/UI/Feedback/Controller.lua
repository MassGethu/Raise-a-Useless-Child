--!nocheck
-- Client presentation only. B5 binds these methods to its existing v1 handlers.
local Sabotage = require(script.Parent.Templates.Sabotage)
local Backfire = require(script.Parent.Templates.Backfire)
local Blocked = require(script.Parent.Templates.Blocked)
local Banner = require(script.Parent.CompetitionBanner)
local Results = require(script.Parent.ResultsPanel)
local AudioRouter = require(script.Parent.AudioRouter)
local SoundPlayer = require(script.Parent.SoundPlayer)
local Effects = require(script.Parent.FeedbackEffects)

local labels = {
 suspicious_candy = "Suspicious candy", gaming_console = "Gaming console",
 drum_kit = "Drum kit", fake_homework = "Fake homework", toy_monkey = "Toy monkey",
 door_lock = "Door lock", guard_dog = "Guard dog", shield = "Shield",
 maths_exam = "Maths exam", gaming_tournament = "Gaming tournament",
}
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
local Controller = {}
function Controller.new(options)
 options = options or {}
 local gui = Instance.new("ScreenGui")
 gui.Name = "B6Feedback"
 gui.ResetOnSpawn = false
 gui.IgnoreGuiInset = false
 gui.DisplayOrder = 20
 gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
 gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
 gui.ClipToDeviceSafeArea = true
 gui.Parent = options.playerGui
 local alive, revision, reduced = true, -1, false
 local currentCompetition = { phase = "idle" }
 local resultEvent, resultPhase = nil, nil
 local requests, requestOrder = {}, {}
 local connections = {}
 local sounds = SoundPlayer.new({ ids = options.ids or {}, volume = 0.24 })
 local router = AudioRouter.new(sounds.play)
 local function resolveName(id, fallback)
  if options.resolveName then return options.resolveName(id, fallback) end
  if type(fallback) == "string" and fallback ~= "" then return fallback end
  if id == options.localUserId then return "You" end
  return if type(id) == "number" then "Player " .. tostring(id) else "A neighbour"
 end
 local function labelFor(id)
  if options.labelFor then return options.labelFor(id) end
  if type(id) ~= "string" then return "Mischief" end
  return labels[id] or id:gsub("_", " ")
 end
 local context = { localUserId = options.localUserId, resolveName = resolveName, labelFor = labelFor }
 local function slot(name, y, height)
  local frame = Instance.new("Frame")
  frame.Name = name
  frame.BackgroundTransparency = 1
  frame.Size = UDim2.new(1, 0, 0, height)
  frame.Position = UDim2.fromOffset(0, y)
  frame.Parent = gui
  return frame
 end
 local preferences = slot("Preferences", 0, 44)
 local bannerSlot = slot("BannerSlot", 36, 80)
 local resultSlot = slot("ResultsSlot", 120, 164)
 local noticeSlot = slot("NoticeSlot", 120, 164)
 resultSlot.Visible = false
 local banner = Banner.new(bannerSlot, options.serverNow or function() return workspace:GetServerTimeNow() end,
  function(eventId, remaining) router.countdown(eventId, remaining) end)
 local results = Results.new(resultSlot, resolveName)
 local card = Instance.new("Frame")
 card.Name = "OutcomeCard"
 card.AnchorPoint = Vector2.new(0.5, 0)
 card.Position = UDim2.new(0.5, 0, 0, 0)
 card.Size = UDim2.new(0.92, 0, 0, 152)
 card.BackgroundColor3 = Color3.fromRGB(22, 30, 44)
 card.Visible = false
 card.Parent = noticeSlot
 local constraint = Instance.new("UISizeConstraint")
 constraint.MaxSize = Vector2.new(580, 152)
 constraint.Parent = card
 local corner = Instance.new("UICorner")
 corner.CornerRadius = UDim.new(0, 10)
 corner.Parent = card
 local effects = Effects.new(card)
 local function text(name, y, height, size)
  local t = Instance.new("TextLabel")
  t.Name = name
  t.BackgroundTransparency = 1
  t.Position = UDim2.fromOffset(12, y)
  t.Size = UDim2.new(1, -70, 0, height)
  t.TextColor3 = Color3.fromRGB(248, 250, 255)
  t.Font = Enum.Font.GothamMedium
  t.TextSize = size
  t.TextWrapped = true
  t.TextXAlignment = Enum.TextXAlignment.Left
  t.TextYAlignment = Enum.TextYAlignment.Top
  t.RichText = false
  t.Parent = card
  return t
 end
 local title = text("OutcomeTitle", 10, 42, 18)
 title.Size = UDim2.new(1, -124, 0, 42)
 local body = text("OutcomeBody", 54, 88, 16)
 local bodyScroll = Instance.new("ScrollingFrame")
 bodyScroll.Name = "OutcomeBodyScroll"
 bodyScroll.Position = UDim2.fromOffset(12, 54)
 bodyScroll.Size = UDim2.new(1, -24, 0, 88)
 bodyScroll.BackgroundTransparency = 1
 bodyScroll.BorderSizePixel = 0
 bodyScroll.ScrollBarThickness = 4
 bodyScroll.ScrollingDirection = Enum.ScrollingDirection.Y
 bodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
 bodyScroll.CanvasSize = UDim2.new()
 bodyScroll.Parent = card
 body.Position = UDim2.fromOffset(0, 0)
 body.Size = UDim2.new(1, -8, 0, 0)
 body.AutomaticSize = Enum.AutomaticSize.Y
 body.Parent = bodyScroll
 local function button(parent, name, value, x, width)
  local b = Instance.new("TextButton")
  b.Name, b.Text = name, value
  b.Position = UDim2.fromOffset(x, 0)
  b.Size = UDim2.fromOffset(width, 44)
  b.BackgroundColor3 = Color3.fromRGB(28, 40, 58)
  b.TextColor3 = Color3.fromRGB(250, 250, 255)
  b.TextSize = 16
  b.Font = Enum.Font.GothamMedium
  b.RichText = false
  b.Selectable = true
  b.Parent = parent
  return b
 end
 local muteButton = button(preferences, "MuteToggle", "Sound: on", 8, 114)
 local motionButton = button(preferences, "MotionToggle", "Motion: low", 130, 142)
 local close = button(card, "DismissNotice", "Close", 0, 52)
 close.AnchorPoint = Vector2.new(1, 0)
 close.Position = UDim2.new(1, -6, 0, 6)
 local api = {}
 function api.setMuted(value)
  if not alive then return end
  sounds.setMuted(value == true)
  muteButton.Text = if sounds.isMuted() then "Sound: muted" else "Sound: on"
 end
 function api.setReducedMotion(value)
  if not alive then return end
  reduced = value == true
  effects.setReducedMotion(reduced)
  motionButton.Text = if reduced then "Motion: off" else "Motion: low"
 end
 connections[#connections + 1] = muteButton.Activated:Connect(function() api.setMuted(not sounds.isMuted()) end)
 connections[#connections + 1] = motionButton.Activated:Connect(function() api.setReducedMotion(not reduced) end)
 connections[#connections + 1] = close.Activated:Connect(function() card.Visible = false end)
 local function show(p)
  if not alive or type(p) ~= "table" then return end
  resultSlot.Visible, noticeSlot.Visible = false, true
  title.Text = (p.marker or "NOTICE") .. " · " .. (p.title or "Neighbourhood update")
  body.Text = p.body or ""
  bodyScroll.CanvasPosition = Vector2.new(0, 0)
  card.Visible = true
  effects.show(p)
 end
 function api.trackRequest(request)
  if not alive or type(request) ~= "table" or type(request.requestId) ~= "string" then return end
  if requests[request.requestId] then return end
  router.trackRequest(request)
  requests[request.requestId] = { action = request.action, itemId = request.itemId, time = os.clock() }
  table.insert(requestOrder, request.requestId)
  if #requestOrder > 128 then requests[table.remove(requestOrder, 1)] = nil end
 end
 function api.onResult(result)
  if not alive or type(result) ~= "table" or type(result.requestId) ~= "string" then return end
  local request = requests[result.requestId]
  if not request or request.resolved then return end
  if type(result.code) ~= "string" or (result.ok ~= true and result.ok ~= false) then return end
  if (result.ok and result.code ~= "OK") or (not result.ok and result.code == "OK") then return end
  request.resolved = true
  router.onResult(result)
  if os.clock() - request.time > 60 or request.action == "Sync" or result.code == "DUPLICATE" then return end
  if result.ok == false then
   show({ title = "Action not applied", body = errors[result.code] or "That action could not complete. Try again.",
    tone = "blocked", marker = "NOT APPLIED" })
  elseif result.ok == true and (request.action == "BuyItem" or request.action == "BuyCharge" or request.action == "BuyDefence") then
   local shield = request.action == "BuyDefence" and request.itemId == "shield"
   show({ title = if shield then "Shield activated" else "Purchase confirmed",
    body = if shield then "Your child is protected. Any disruption is cleared." else labelFor(request.itemId) .. " is ready. Your server balance is shown in the HUD.",
    tone = "positive", marker = if shield then "SHIELD" else "READY" })
  end
 end
 function api.onState(snapshot)
  if not alive or type(snapshot) ~= "table" or type(snapshot.revision) ~= "number"
   or snapshot.revision ~= snapshot.revision or snapshot.revision == math.huge
   or snapshot.revision % 1 ~= 0 or snapshot.revision <= revision then return end
  revision = snapshot.revision
  local state = snapshot.competition
  if type(state) ~= "table" then state = { phase = "idle" } end
  currentCompetition = state
  banner.setState(state)
  results.setState(state)
  if state.eventId ~= resultEvent or state.phase ~= resultPhase then
   resultSlot.Visible = state.phase == "resolved"
   noticeSlot.Visible = not resultSlot.Visible
   resultEvent, resultPhase = state.eventId, state.phase
  end
 end
 function api.onNotice(notice)
  if not alive or type(notice) ~= "table" then return end
  if not router.onNotice(notice) then return end
  if notice.kind == "Competition" then
   local typeId = if currentCompetition.eventId == notice.eventId then currentCompetition.typeId else nil
   if notice.outcome == "resolved" then
    results.showNotice(notice, typeId)
    resultSlot.Visible, noticeSlot.Visible = true, false
   elseif notice.outcome == "announced" then
    show({ title = labels[typeId] or "Competition announced", body = "Prepare your child; the server countdown shows the deadline.", tone = "neutral", marker = "PREPARE" })
   end
   return
  end
  local presentation = Sabotage.format(notice, context) or Backfire.format(notice, context) or Blocked.format(notice, context)
  if presentation then show(presentation) end
 end
 local shopOpen = false
 function api.shopChanged(value)
  if not alive then return end
  value = value == true
  if value == shopOpen then return end
  shopOpen = value
  sounds.play(if value then "shop_open" else "shop_close")
 end
 function api.tap() if alive then sounds.play("ui_click") end end
 function api.destroy()
  if not alive then return end
  alive = false
  for _, connection in ipairs(connections) do connection:Disconnect() end
  banner.destroy(); results.destroy(); effects.destroy(); router.destroy(); sounds.destroy()
  table.clear(requests); table.clear(requestOrder)
  gui:Destroy()
 end
 task.spawn(function()
  while alive do
   banner.update()
   task.wait(0.2)
  end
 end)
 return api
end
return Controller
