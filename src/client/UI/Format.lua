--!strict
-- Pure text helpers. This module must not touch Roblox services so it can be
-- checked and unit-tested outside Studio.

local Format = {}

local CODE_MESSAGES: { [string]: string } = {
	INVALID_REQUEST = "That request was not understood.",
	NOT_READY = "Still setting up your house. One moment.",
	RATE_LIMITED = "Slow down a little.",
	DUPLICATE = "That action is already in progress.",
	UNKNOWN_ITEM = "That item is not available.",
	ALREADY_OWNED = "You already own that.",
	INSUFFICIENT_FUNDS = "Not enough Cash or Menace.",
	NO_CHARGE = "No charges left. Buy one in the shop.",
	INVALID_TARGET = "That child cannot be targeted.",
	OUT_OF_RANGE = "Get closer to the child.",
	PROTECTED = "That child is protected right now.",
	COOLDOWN = "That child was hit recently. Try again soon.",
	TARGET_LIMIT = "You have hit this child too often. Try again later.",
	UNAVAILABLE = "That is not available right now.",
}

local SUCCESS_MESSAGES: { [string]: string } = {
	BuyItem = "Purchased. Your child is trying it now.",
	BuyCharge = "Charge added to your bag.",
	BuyDefence = "Defence is active.",
	Sabotage = "Sabotage sent.",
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
		local attacker = resolveName(notice.attackerUserId)
		local victim = resolveName(notice.targetUserId)
		local item = labelFor(notice.itemId)
		local iAmAttacker = notice.attackerUserId == myUserId
		local outcome = notice.outcome
		if outcome == "disruption" then
			if iAmAttacker then
				return "You hit " .. victim .. "'s child with the " .. item .. ". Disruption!", "good"
			end
			return attacker .. " hit your child with the " .. item .. ". Your child is recovering.", "bad"
		elseif outcome == "minor_benefit" then
			if iAmAttacker then
				return "The " .. item .. " backfired. " .. victim .. "'s child gained a small bonus.", "warn"
			end
			return attacker .. "'s " .. item .. " backfired. Your child gained a small bonus!", "good"
		elseif outcome == "major_benefit" then
			if iAmAttacker then
				return "The " .. item .. " backfired badly. " .. victim .. "'s child gained a big bonus.", "warn"
			end
			return attacker .. "'s " .. item .. " backfired. Your child gained a big bonus!", "good"
		elseif outcome == "blocked" then
			if iAmAttacker then
				return victim .. "'s child was defended. The " .. item .. " did nothing.", "bad"
			end
			return attacker .. " tried the " .. item .. " on your child. Your defence blocked it.", "good"
		end
		return attacker .. " and " .. victim .. " had a sabotage moment.", "info"
	elseif kind == "Defence" then
		local item = labelFor(notice.itemId)
		local attacker = resolveName(notice.attackerUserId)
		if notice.outcome == "blocked" then
			if notice.targetUserId == myUserId then
				return "Your " .. item .. " blocked " .. attacker .. ".", "good"
			end
			return attacker .. "'s " .. item .. " blocked an attack.", "info"
		end
		return "Your " .. item .. " is active.", "good"
	elseif kind == "Competition" then
		local event = labelFor(notice.eventId)
		if notice.outcome == "announced" then
			return event .. " is starting soon. Get your child ready!", "info"
		elseif notice.outcome == "resolved" then
			local winner = notice.winnerName
			if not winner or winner == "" then
				winner = resolveName(notice.winnerUserId)
			end
			return winner .. " won the " .. event .. "!", "good"
		end
		return event .. " update.", "info"
	end
	return "Something happened in the neighbourhood.", "info"
end

return Format
