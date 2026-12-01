local ResultsPanel = {}

local TYPE_LABELS = {
	maths_exam = "Maths Exam",
	gaming_tournament = "Gaming Tournament",
}

local MAX_DISMISSED_EVENTS = 32

local function nonEmptyString(value)
	if type(value) == "string" and value ~= "" then
		return value
	end
	return nil
end

local function validUserId(value)
	if type(value) ~= "number" then
		return nil
	end
	if value ~= value or value == math.huge or value == -math.huge or value == 0 or value % 1 ~= 0 then
		return nil
	end
	return math.floor(value)
end

local function eventKey(value)
	if type(value) == "string" and value ~= "" then
		return "s:" .. value
	end
	if type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge then
		return "n:" .. tostring(value)
	end
	return nil
end

local function competitionLabel(typeId)
	local normalized = nonEmptyString(typeId)
	if normalized and TYPE_LABELS[normalized] then
		return TYPE_LABELS[normalized]
	end
	return "Competition"
end

local function safeResolveName(resolveName, userId, fallbackName)
	if not userId then
		return nonEmptyString(fallbackName)
	end

	local fallback = nonEmptyString(fallbackName)
	if type(resolveName) == "function" then
		local ok, resolved = pcall(resolveName, userId, fallback)
		if ok then
			local name = nonEmptyString(resolved)
			if name then
				return name
			end
		end
	end

	return fallback or ("User " .. tostring(userId))
end

local function setText(label, value)
	if label then
		label.Text = value
	end
end

function ResultsPanel.new(parent, resolveName)
	local destroyed = false
	local panel = nil
	local titleLabel = nil
	local competitionLabelText = nil
	local winnerLabel = nil
	local dismissButton = nil
	local activatedConnection = nil

	local currentEventKey = nil
	local currentTypeId = nil
	local currentWinnerUserId = nil
	local currentWinnerFallbackName = nil
	local dismissedEvents = {}
	local dismissedOrder = {}

	local controller = {}

	local function rememberDismissed(key)
		if not key or dismissedEvents[key] then
			return
		end
		dismissedEvents[key] = true
		table.insert(dismissedOrder, key)
		if #dismissedOrder > MAX_DISMISSED_EVENTS then
			local oldest = table.remove(dismissedOrder, 1)
			if oldest then
				dismissedEvents[oldest] = nil
			end
		end
	end

	local function isDismissed(key)
		return key ~= nil and dismissedEvents[key] == true
	end

	local function winnerText()
		local userId = currentWinnerUserId
		local fallbackName = currentWinnerFallbackName
		local name = safeResolveName(resolveName, userId, fallbackName)
		if name then
			return "Winner: " .. name
		end
		return "Winner: unavailable"
	end

	local function render()
		if destroyed or not panel then
			return
		end
		setText(competitionLabelText, competitionLabel(currentTypeId))
		setText(winnerLabel, winnerText())
		panel.Visible = true
	end

	local function clearCurrentResult()
		currentEventKey = nil
		currentTypeId = nil
		currentWinnerUserId = nil
		currentWinnerFallbackName = nil
		if panel then
			panel.Visible = false
		end
	end

	local function applyWinner(userId, fallbackName)
		local normalizedUserId = validUserId(userId)
		local normalizedFallback = nonEmptyString(fallbackName)
		if normalizedUserId then
			currentWinnerUserId = normalizedUserId
		end
		if normalizedFallback then
			currentWinnerFallbackName = normalizedFallback
		end
	end

	local function dismissCurrent()
		if currentEventKey then
			rememberDismissed(currentEventKey)
		end
		if panel then
			panel.Visible = false
		end
	end

	if parent and typeof(parent) == "Instance" then
		panel = Instance.new("Frame")
		panel.Name = "ResultsPanel"
		panel.AnchorPoint = Vector2.new(0.5, 0)
		panel.Position = UDim2.new(0.5, 0, 0, 24)
		panel.Size = UDim2.new(0.86, 0, 0, 136)
		panel.BackgroundColor3 = Color3.fromRGB(24, 29, 43)
		panel.BackgroundTransparency = 0.04
		panel.BorderSizePixel = 0
		panel.ClipsDescendants = true
		panel.Visible = false
		panel.Active = false
		panel.ZIndex = 20
		panel.Parent = parent

		local sizeConstraint = Instance.new("UISizeConstraint")
		sizeConstraint.MinSize = Vector2.new(280, 120)
		sizeConstraint.MaxSize = Vector2.new(460, 160)
		sizeConstraint.Parent = panel

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = panel

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(112, 127, 168)
		stroke.Thickness = 1
		stroke.Transparency = 0.2
		stroke.Parent = panel

		titleLabel = Instance.new("TextLabel")
		titleLabel.Name = "Title"
		titleLabel.Position = UDim2.new(0, 16, 0, 10)
		titleLabel.Size = UDim2.new(1, -78, 0, 28)
		titleLabel.BackgroundTransparency = 1
		titleLabel.Font = Enum.Font.GothamBold
		titleLabel.Text = "Competition Results"
		titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		titleLabel.TextSize = 18
		titleLabel.TextXAlignment = Enum.TextXAlignment.Left
		titleLabel.TextYAlignment = Enum.TextYAlignment.Center
		titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
		titleLabel.RichText = false
		titleLabel.ZIndex = 21
		titleLabel.Parent = panel

		competitionLabelText = Instance.new("TextLabel")
		competitionLabelText.Name = "Competition"
		competitionLabelText.Position = UDim2.new(0, 16, 0, 42)
		competitionLabelText.Size = UDim2.new(1, -32, 0, 24)
		competitionLabelText.BackgroundTransparency = 1
		competitionLabelText.Font = Enum.Font.GothamMedium
		competitionLabelText.Text = "Competition"
		competitionLabelText.TextColor3 = Color3.fromRGB(180, 194, 226)
		competitionLabelText.TextSize = 16
		competitionLabelText.TextXAlignment = Enum.TextXAlignment.Left
		competitionLabelText.TextYAlignment = Enum.TextYAlignment.Center
		competitionLabelText.TextTruncate = Enum.TextTruncate.AtEnd
		competitionLabelText.RichText = false
		competitionLabelText.ZIndex = 21
		competitionLabelText.Parent = panel

		winnerLabel = Instance.new("TextLabel")
		winnerLabel.Name = "Winner"
		winnerLabel.Position = UDim2.new(0, 16, 0, 72)
		winnerLabel.Size = UDim2.new(1, -32, 0, 52)
		winnerLabel.BackgroundTransparency = 1
		winnerLabel.Font = Enum.Font.GothamBold
		winnerLabel.Text = "Winner: unavailable"
		winnerLabel.TextColor3 = Color3.fromRGB(255, 220, 128)
		winnerLabel.TextSize = 18
		winnerLabel.TextWrapped = true
		winnerLabel.TextXAlignment = Enum.TextXAlignment.Left
		winnerLabel.TextYAlignment = Enum.TextYAlignment.Center
		winnerLabel.RichText = false
		winnerLabel.ZIndex = 21
		winnerLabel.Parent = panel

		dismissButton = Instance.new("TextButton")
		dismissButton.Name = "Dismiss"
		dismissButton.Position = UDim2.new(1, -56, 0, 10)
		dismissButton.Size = UDim2.new(0, 44, 0, 44)
		dismissButton.BackgroundColor3 = Color3.fromRGB(53, 62, 86)
		dismissButton.BackgroundTransparency = 0.05
		dismissButton.BorderSizePixel = 0
		dismissButton.Font = Enum.Font.GothamBold
		dismissButton.Text = "Close"
		dismissButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		dismissButton.TextSize = 16
		dismissButton.TextWrapped = true
		dismissButton.RichText = false
		dismissButton.AutoButtonColor = true
		dismissButton.Selectable = true
		dismissButton.Modal = false
		dismissButton.ZIndex = 22
		dismissButton.Parent = panel

		local dismissCorner = Instance.new("UICorner")
		dismissCorner.CornerRadius = UDim.new(0, 8)
		dismissCorner.Parent = dismissButton

		activatedConnection = dismissButton.Activated:Connect(function()
			if not destroyed then
				dismissCurrent()
			end
		end)
	end

	function controller.setState(state)
		if destroyed or type(state) ~= "table" then
			return
		end

		local competition = state
		local phase = competition.phase
		if phase ~= "resolved" then
			clearCurrentResult()
			return
		end

		local nextEventKey = eventKey(competition.eventId)
		if nextEventKey ~= currentEventKey then
			currentEventKey = nextEventKey
			currentTypeId = nonEmptyString(competition.typeId)
			currentWinnerUserId = nil
			currentWinnerFallbackName = nil
		end

		if nonEmptyString(competition.typeId) then
			currentTypeId = competition.typeId
		end
		applyWinner(competition.winnerUserId, nil)

		if not isDismissed(currentEventKey) then
			render()
		end
	end

	function controller.showNotice(notice, typeId)
		if destroyed or type(notice) ~= "table" then
			return
		end
		if notice.kind ~= "Competition" or notice.outcome ~= "resolved" then
			return
		end

		local noticeWinnerId = validUserId(notice.winnerUserId)
		local noticeWinnerName = nonEmptyString(notice.winnerName)
		if not noticeWinnerId and not noticeWinnerName then
			return
		end

		local noticeEventKey = eventKey(notice.eventId)
		if noticeEventKey and noticeEventKey ~= currentEventKey then
			currentEventKey = noticeEventKey
			currentWinnerUserId = nil
			currentWinnerFallbackName = nil
		end
		if not currentEventKey then
			currentEventKey = noticeEventKey
		end

		local requestedTypeId = nonEmptyString(typeId) or nonEmptyString(notice.typeId)
		if requestedTypeId then
			currentTypeId = requestedTypeId
		end
		applyWinner(noticeWinnerId, noticeWinnerName)

		if not isDismissed(currentEventKey) then
			render()
		end
	end

	function controller.hide()
		if destroyed then
			return
		end
		dismissCurrent()
	end

	function controller.destroy()
		if destroyed then
			return
		end
		destroyed = true
		if activatedConnection then
			activatedConnection:Disconnect()
			activatedConnection = nil
		end
		if panel then
			panel:Destroy()
			panel = nil
		end
		titleLabel = nil
		competitionLabelText = nil
		winnerLabel = nil
		dismissButton = nil
		dismissedEvents = {}
		dismissedOrder = {}
	end

	return controller
end

return ResultsPanel
