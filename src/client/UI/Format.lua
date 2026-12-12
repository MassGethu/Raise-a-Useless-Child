--!strict
-- Pure text helpers. This module must not touch Roblox services so it can be
-- checked and unit-tested outside Studio.

local Format = {}

local CODE_MESSAGES: { [string]: string } = {
	INVALID_REQUEST = "That request was not understood.",
	NOT_READY = "Still setting up your house. One moment.",
	RATE_LIMITED = "Too many requests. Pause for a moment, then try again.",
	DUPLICATE = "That action is already processing. No extra reward was given.",
	UNKNOWN_ITEM = "That item is not available.",
	ALREADY_OWNED = "You already own that.",
	INSUFFICIENT_FUNDS = "Not enough Cash or Menace for that.",
	NO_CHARGE = "No charges left. Buy one in the shop first.",
	INVALID_TARGET = "Choose an active neighbour's child, not your own.",
	OUT_OF_RANGE = "Get closer to that child before trying again.",
	PROTECTED = "That child is protected. Find another opening.",
	COOLDOWN = "Still on cooldown. Wait a moment and try again.",
	TARGET_LIMIT = "That child has had enough trouble for now. Try again later.",
	UNAVAILABLE = "That action is unavailable right now.",
}

local SUCCESS_MESSAGES: { [string]: string } = {
	EquipItem = "Item equipped.",
	BuyItem = "Purchased. Your child is trying it now.",
	BuyCharge = "Charge added to your bag.",
	BuyDefence = "Defence is active. Your child can recover safely.",
	Sabotage = "Attempt sent. Watch for the result.",
}

function Format.number(value: number?): string
	local n = math.floor((tonumber(value) or 0) + 0.5)
	local sign = ""
	if n < 0 then
		sign = "-"
		n = -n
	end
	local text = tostring(n)
	local parts: { string } = {}
	local count = 0
	for i = #text, 1, -1 do
		table.insert(parts, 1, text:sub(i, i))
		count += 1
		if count % 3 == 0 and i > 1 then
			table.insert(parts, 1, ",")
		end
	end
	return sign .. table.concat(parts)
end

function Format.time(seconds: number?): string
	local total = math.max(0, math.ceil(tonumber(seconds) or 0))
	return string.format("%d:%02d", math.floor(total / 60), total % 60)
end

function Format.countdown(endsAt: number?, now: number?): string
	if type(endsAt) ~= "number" then
		return "soon"
	end
	return Format.time(math.max(0, endsAt - (tonumber(now) or 0)))
end

function Format.title(id: string?): string
	if type(id) ~= "string" or id == "" then
		return "Unknown"
	end
	local words: { string } = {}
	for word in string.gmatch(id, "[^_]+") do
		table.insert(words, word:sub(1, 1):upper() .. word:sub(2))
	end
	return #words > 0 and table.concat(words, " ") or "Unknown"
end

export type CatalogEntry = {
	id: string,
	label: string?,
	kind: string?,
	costCash: number?,
	costMenace: number?,
}

function Format.cost(entry: CatalogEntry?): string
	if not entry or (entry.costCash == nil and entry.costMenace == nil) then
		return "Price pending"
	end
	local cash = tonumber(entry.costCash) or 0
	local menace = tonumber(entry.costMenace) or 0
	if cash <= 0 and menace <= 0 then
		return "Free"
	end
	if menace <= 0 then
		return Format.number(cash) .. " Cash"
	end
	if cash <= 0 then
		return Format.number(menace) .. " Menace"
	end
	return Format.number(cash) .. " Cash + " .. Format.number(menace) .. " Menace"
end

-- Returns message, tone. Tone is used for colour: good, bad or info.
function Format.codeMessage(code: string?, action: string?): (string, string)
	if code == "OK" then
		return SUCCESS_MESSAGES[action or ""] or "Done.", "good"
	end
	if code == nil then
		return "No answer from the server. Try again.", "bad"
	end
	return CODE_MESSAGES[code] or "Something went wrong.", "bad"
end

export type Notice = {
	kind: string?,
	attackerUserId: number?,
	targetUserId: number?,
	actorName: string?,
	itemId: string?,
	outcome: string?,
	eventId: string?,
	winnerUserId: number?,
	winnerName: string?,
	statKey: string?,
	newBaseValue: number?,
	menaceReward: number?,
	disruptionSeconds: number?,
	cashReward: number?,
	winningScore: number?,
	scoreBonus: number?,
}

-- Builds notice copy. resolveName and labelFor are injected so this stays pure.
function Format.noticeText(
	notice: Notice,
	myUserId: number,
	resolveName: (number?) -> string,
	labelFor: (string?) -> string
): (string, string)
	local kind = notice.kind
	if kind == "Sabotage" then
		local attacker = notice.actorName or resolveName(notice.attackerUserId)
		local victim = resolveName(notice.targetUserId)
		local item = labelFor(notice.itemId)
		local mine = notice.attackerUserId == myUserId
		local target = if notice.targetUserId == myUserId then "your child" else victim .. "'s child"
		local outcome = notice.outcome
		if outcome == "disruption" then
			local duration = if notice.disruptionSeconds then " for " .. notice.disruptionSeconds .. "s" else ""
			if mine then
				local reward = if notice.menaceReward then " +" .. notice.menaceReward .. " Menace." else ""
				return item .. " distracted " .. target .. duration .. "." .. reward, "good"
			end
			return attacker .. " used " .. item .. duration .. ". Your child recovers automatically. Use Shield in Shop to recover now.", "bad"
		elseif outcome == "minor_benefit" or outcome == "major_benefit" then
			local title = if outcome == "major_benefit" then "Major backfire!" else "Backfire!"
			local effect = if notice.statKey and notice.newBaseValue
				then Format.title(notice.statKey) .. " is now " .. Format.number(notice.newBaseValue)
				else "Skill boost applied"
			local source = if mine then "Your " else attacker .. "'s "
			return title .. " " .. source .. item .. " helped " .. target .. ". " .. effect .. ". No Menace.", if mine then "warn" else "good"
		elseif outcome == "blocked" then
			if mine then return victim .. " blocked " .. item .. ". No charge spent.", "warn" end
			return "Your defence blocked " .. attacker .. "'s " .. item .. ".", "good"
		end
	elseif kind == "Defence" then
		if notice.outcome == "blocked" then
			if notice.targetUserId == myUserId then
				return "Your " .. labelFor(notice.itemId) .. " blocked " .. (notice.actorName or resolveName(notice.attackerUserId)) .. ".", "good"
			end
			return resolveName(notice.targetUserId) .. " blocked your prank. No charge spent.", "warn"
		end
		return "Your defence is active.", "good"
	elseif kind == "Competition" then
		local event = labelFor(notice.itemId or notice.eventId)
		if notice.outcome == "announced" then
			local prep = if notice.itemId == "maths_exam" then "Intelligence counts. Practise at school for extra points." else "Gaming counts. Practise at the arcade for extra points."
			return event .. " · Automatic entry. " .. prep, "info"
		elseif notice.outcome == "prepared" then
			return "Next " .. event .. " · +" .. Format.number(notice.scoreBonus) .. " points. Practice bonuses do not stack.", "good"
		elseif notice.outcome == "resolved" then
			if not notice.winnerUserId then return event .. " ended without a winner.", "warn" end
			local mine = notice.winnerUserId == myUserId
			local winner = if mine then "You" else notice.winnerName or resolveName(notice.winnerUserId)
			local text = winner .. " won the " .. event
			if notice.winningScore then text ..= " with " .. Format.number(notice.winningScore) .. " points" end
			if notice.cashReward then text ..= "  ·  +" .. Format.number(notice.cashReward) .. " Cash" end
			if notice.menaceReward and notice.menaceReward > 0 then text ..= "  +" .. Format.number(notice.menaceReward) .. " Menace" end
			return text, if mine then "good" else "info"
		end
	end
	return "Something happened in the neighbourhood.", "info"
end

return Format
