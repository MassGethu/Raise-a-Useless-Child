--!strict
local Hud = {}
Hud.__index = Hud
local activities = {idle = "Taking a break", fixture_idle = "Taking a break", textbook = "Eating books", smartphone = "Influencer chaos", computer = "Gaming for Cash", toy_car = "Toy-car taxi", cooking_equipment = "Tiny restaurant", microphone = "Absurd podcast", piggy_bank = "Questionable bank", art_kit = "Bizarre artwork", dumbbells = "Fitness influencer", telescope = "Alien business"}
local protections = {starter = "Starter", starter_protection = "Starter", door_lock = "Door lock", guard_dog = "Guard dog", shield = "Shield"}
local events = {maths_exam = "Maths exam", gaming_tournament = "Gaming tournament"}
local function amount(n: number): string
	if n >= 1e9 then return string.format("%.1fB", n / 1e9) elseif n >= 1e6 then return string.format("%.1fM", n / 1e6)
		elseif n >= 1e4 then return string.format("%.1fK", n / 1e3) end
	return tostring(math.floor(n))
end
function Hud.new(parent: Instance, ctx: any): any
	local self: any = setmetatable({ctx = ctx, snapshot = {}}, Hud)
	local t = ctx.theme
	self.root = t.create("Frame", {Name = "Hud", Size = UDim2.new(1, -24, 0, 100), Position = UDim2.fromOffset(12, 8), BackgroundTransparency = 1}, parent)
	self.cash = t.label(self.root, "Cash • --", {Name = "Cash", Size = UDim2.fromOffset(96, 44), BackgroundTransparency = 0,
		BackgroundColor3 = t.palette.surface, Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center})
	self.menace = t.label(self.root, "Menace • --", {Name = "Menace", Size = UDim2.fromOffset(96, 44), Position = UDim2.fromOffset(102, 0),
		BackgroundTransparency = 0, BackgroundColor3 = t.palette.surface, Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center})
	t.corner(self.cash, 8); t.corner(self.menace, 8)
	self.activity = t.label(self.root, "Loading child...", {Name = "Activity", Position = UDim2.fromOffset(0, 48), Size = UDim2.new(0.55, -4, 0, 22), TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd})
	self.protection = t.label(self.root, "", {Name = "Protection", Position = UDim2.new(0.55, 0, 0, 48), Size = UDim2.new(0.45, 0, 0, 22), TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
	self.competition = t.label(self.root, "School • Loading...", {Name = "Competition", Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 0, 22), TextSize = 16})
	return self
end
function Hud:update(snapshot: any, _pending: any)
	self.snapshot = snapshot
	self.cash.Text = if snapshot.ready then "Cash\n$" .. amount(snapshot.cash) else "Cash\n--"
	self.menace.Text = if snapshot.ready then "Menace\n" .. amount(snapshot.menace) else "Menace\n--"
	self.activity.Text = if snapshot.ready then (activities[snapshot.activityId] or "Child: " .. tostring(snapshot.activityId or "Idle"):gsub("_", " ")) else "Loading child..."
	self:tick(self.ctx.now())
end
function Hud:tick(now: number)
	local s = self.snapshot
	local p = s.protection
	self.protection.Text = if p and p.endsAt > now then (protections[p.kind] or "Protected") .. " " .. math.ceil(p.endsAt - now) .. "s" else "Unprotected"
	local c = s.competition or {phase = "idle"}
	local label = events[c.typeId] or "School competition"
	self.competition.Text = if not s.ready then "School • Loading..." elseif c.phase == "resolved" then label .. " • Results announced"
		elseif c.endsAt then label .. (if c.phase == "announced" then " begins in " else " • Next event in ") .. math.max(0, math.ceil(c.endsAt - now)) .. "s"
		else "School • Waiting for the next event"
end
function Hud:responsive(viewport: Vector2)
	local narrow = viewport.X < 340
	local width = if narrow then 80 else 96
	self.cash.Size = UDim2.fromOffset(width, 44)
	self.menace.Size = UDim2.fromOffset(width, 44)
	self.menace.Position = UDim2.fromOffset(width + 6, 0)
end
function Hud:destroy() self.root:Destroy() end
return Hud
