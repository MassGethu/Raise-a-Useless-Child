--!strict

-- CompetitionBanner is intentionally presentation-only. The server owns the
-- CompetitionState; this module only renders it and derives a clock from the
-- injected server-time provider.

local CompetitionBanner = {}

local TYPE_LABELS = {
	maths_exam = "Maths Exam",
	gaming_tournament = "Gaming Tournament",
}

local VALID_PHASES = {
	idle = true,
	announced = true,
	resolved = true,
}

local MAX_TICK_KEYS = 64

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function eventKey(value)
	local valueType = type(value)
	if valueType == "string" then
		if value == "" then
			return nil
		end
		return value
	elseif valueType == "number" and isFiniteNumber(value) then
		return tostring(value)
	end
	return nil
end

local function competitionLabel(typeId)
	if type(typeId) == "string" then
		return TYPE_LABELS[typeId] or "Competition"
	end
	return "Competition"
end

local function copyState(state)
	if type(state) ~= "table" then
		return {
			phase = "idle",
		}
	end

	local phase = state.phase
	if not VALID_PHASES[phase] then
		phase = "idle"
	end

	return {
		eventId = state.eventId,
		typeId = state.typeId,
		phase = phase,
		endsAt = state.endsAt,
		winnerUserId = state.winnerUserId,
	}
end

local function defaultServerNow()
	local workspaceService = game:GetService("Workspace")
	local ok, value = pcall(function()
		return workspaceService:GetServerTimeNow()
	end)
	if ok and isFiniteNumber(value) then
		return value
	end
	return os.clock()
end

local function makeLabel(parent, name, position, size, textSize, font)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Position = position
	label.Size = size
	label.Font = font
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = textSize
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.RichText = false
	label.Text = ""
	label.ZIndex = 21
	label.Parent = parent
	return label
end

local function makeView(label, deadlineText, remaining)
	return {
		label = label,
		deadlineText = deadlineText,
		remaining = remaining,
	}
end

function CompetitionBanner.new(parent, serverNow, onTick)
	local timeProvider = serverNow
	local tickCallback = if type(onTick) == "function" then onTick else nil
	local state = {
		phase = "idle",
	}
	local destroyed = false
	local view = makeView("Competition", "", nil)
	local tickKeys = {}
	local tickOrder = {}

	local root = Instance.new("Frame")
	root.Name = "CompetitionBanner"
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.Position = UDim2.new(0.5, 0, 0, 12)
	root.Size = UDim2.new(0.86, 0, 0, 68)
	root.BackgroundColor3 = Color3.fromRGB(29, 39, 64)
	root.BackgroundTransparency = 0.04
	root.BorderSizePixel = 0
	root.Visible = false
	root.ZIndex = 20
	root.Parent = parent

	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(220, 56)
	sizeConstraint.MaxSize = Vector2.new(560, 76)
	sizeConstraint.Parent = root

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = root

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(117, 167, 255)
	stroke.Thickness = 1
	stroke.Transparency = 0.18
	stroke.Parent = root

	local titleLabel = makeLabel(
		root,
		"Title",
		UDim2.new(0, 12, 0, 5),
		UDim2.new(1, -24, 0, 29),
		18,
		Enum.Font.GothamBold
	)
	local deadlineLabel = makeLabel(
		root,
		"Deadline",
		UDim2.new(0, 12, 0, 35),
		UDim2.new(1, -24, 0, 27),
		16,
		Enum.Font.Gotham
	)

	local controller = {}

	local function readNow()
		if type(timeProvider) == "function" then
			local ok, value = pcall(timeProvider)
			if ok and isFiniteNumber(value) then
				return value
			end
		elseif isFiniteNumber(timeProvider) then
			return timeProvider
		end
		return defaultServerNow()
	end

	local function rememberTick(key)
		if tickKeys[key] then
			return false
		end
		tickKeys[key] = true
		table.insert(tickOrder, key)
		if #tickOrder > MAX_TICK_KEYS then
			local oldest = table.remove(tickOrder, 1)
			if oldest then
				tickKeys[oldest] = nil
			end
		end
		return true
	end

	local function emitTick(eventId, endsAt, remaining)
		if not tickCallback or remaining < 1 or remaining > 3 then
			return
		end

		local id = eventKey(eventId)
		if not id or not isFiniteNumber(endsAt) then
			return
		end

		-- Include the absolute end second so a reused event ID or a corrected
		-- Sync timestamp cannot suppress a legitimate new countdown.
		local absoluteEndSecond = math.floor(endsAt)
		local key = id .. "|" .. tostring(absoluteEndSecond) .. "|" .. tostring(remaining)
		if rememberTick(key) then
			pcall(tickCallback, eventId, remaining)
		end
	end

	local function render()
		if destroyed then
			return
		end
		root.Visible = state.phase ~= "idle"
		titleLabel.Text = view.label
		deadlineLabel.Text = view.deadlineText
	end

	function controller.setState(nextState)
		if destroyed then
			return
		end
		state = copyState(nextState)
		controller.update()
	end

	function controller.update()
		if destroyed then
			return nil
		end

		local label = competitionLabel(state.typeId)
		local phase = state.phase
		local remaining = nil
		local deadlineText = ""
		local endsAt = state.endsAt

		if phase == "announced" then
			if isFiniteNumber(endsAt) then
				local now = readNow()
				remaining = math.max(0, math.ceil(endsAt - now))
				if remaining > 0 then
					deadlineText = "Starts in " .. tostring(remaining) .. "s"
					emitTick(state.eventId, endsAt, remaining)
				else
					-- Keep an expired late-join snapshot readable, but never emit a
					-- countdown tick after its deadline has passed.
					deadlineText = "Starting now"
				end
			else
				deadlineText = "Competition announced"
			end
		elseif phase == "resolved" then
			deadlineText = "Results ready"
		end

		view = makeView(label, deadlineText, remaining)
		render()
		return controller.getView()
	end

	function controller.getView()
		return {
			label = view.label,
			deadlineText = view.deadlineText,
			remaining = view.remaining,
		}
	end

	function controller.destroy()
		if destroyed then
			return
		end
		destroyed = true
		tickKeys = {}
		tickOrder = {}
		if root then
			root:Destroy()
		end
	end

	return controller
end

return CompetitionBanner
