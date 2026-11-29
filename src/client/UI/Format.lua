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
	COOLDOWN = "That child is still recovering. Try again after the cooldown.",
	TARGET_LIMIT = "That child has had enough trouble for now. Try again later.",
	UNAVAILABLE = "That action is unavailable right now.",
}

local SUCCESS_MESSAGES: { [string]: string } = {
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

-- Competitions are named by their type (maths_exam, gaming_tournament). The
-- server eventId is an opaque "<server>:competition:<n>" key, so it is only
-- used as a last resort and never shown raw.
local COMPETITION_LABELS = {
	maths_exam = "Maths Exam",
	gaming_tournament = "Gaming Tournament",
}

function Format.competitionLabel(typeId: string?, eventId: string?): string
	if type(typeId) == "string" and typeId ~= "" then
		return COMPETITION_LABELS[typeId] or Format.title(typeId)
	end
	if type(eventId) == "string" and COMPETITION_LABELS[eventId] then
		return COMPETITION_LABELS[eventId]
	end
	return "Competition"
end

function Format.competitionStat(typeId: string?): string
	if typeId == "maths_exam" then
		return "Highest Intelligence wins"
	elseif typeId == "gaming_tournament" then
		return "Highest Gaming wins"
	end
	return "Highest score wins"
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
		local attacker = type(notice.actorName) == "string" and notice.actorName ~= "" and notice.actorName or resolveName(notice.attackerUserId)
		local victim = resolveName(notice.targetUserId)
			local item = labelFor(notice.itemId)
			local iAmAttacker = notice.attackerUserId == myUserId
			local iAmVictim = notice.targetUserId == myUserId
			local outcome = notice.outcome
			if outcome == "disruption" then
				if iAmAttacker then
					return "You disrupted " .. victim .. "'s child with the " .. item .. ". +5 Menace; the effect will wear off.", "good"
				end
				if iAmVictim then
					return attacker .. " disrupted your child with the " .. item .. ". Recovery is temporary—keep playing.", "bad"
				end
				return attacker .. " disrupted " .. victim .. "'s child with the " .. item .. ".", "info"
			elseif outcome == "minor_benefit" then
				if iAmAttacker then
					return "Backfire! Your " .. item .. " gave " .. victim .. "'s child a small bonus. No Menace awarded.", "warn"
				end
				if iAmVictim then
					return attacker .. "'s " .. item .. " backfired. Your child gained a small bonus!", "good"
				end
				return attacker .. "'s " .. item .. " backfired on " .. victim .. "'s child. Small bonus awarded.", "info"
			elseif outcome == "major_benefit" then
				if iAmAttacker then
					return "Major backfire! Your " .. item .. " gave " .. victim .. "'s child a big bonus. No Menace awarded.", "warn"
				end
				if iAmVictim then
					return attacker .. "'s " .. item .. " backfired. Your child gained a big bonus!", "good"
				end
				return attacker .. "'s " .. item .. " backfired on " .. victim .. "'s child. Major bonus awarded.", "info"
			elseif outcome == "blocked" then
				if iAmAttacker then
					return victim .. "'s defence blocked the " .. item .. ". No effect, no reward, no charge used.", "bad"
				end
				if iAmVictim then
					return attacker .. " tried the " .. item .. ". Your defence blocked it—your child is safe.", "good"
				end
				return attacker .. "'s " .. item .. " was blocked by " .. victim .. "'s defence.", "info"
			end
			return "Sabotage between " .. attacker .. " and " .. victim .. " had no recorded result.", "info"
		elseif kind == "Defence" then
			local item = labelFor(notice.itemId)
			local attacker = type(notice.actorName) == "string" and notice.actorName ~= "" and notice.actorName or resolveName(notice.attackerUserId)
		if notice.outcome == "blocked" then
			if notice.targetUserId == myUserId then
					return "Your " .. item .. " blocked " .. attacker .. "'s attack. Your child is safe.", "good"
			end
			return attacker .. "'s " .. item .. " blocked an attack.", "info"
		end
		return "Your " .. item .. " is active.", "good"
	elseif kind == "Competition" then
		local event = Format.competitionLabel(notice.itemId, notice.eventId)
		if notice.outcome == "announced" then
				return event .. " starts soon. Train your child now; the winner earns the event reward.", "info"
			elseif notice.outcome == "resolved" then
				local winner = notice.winnerName
				if not winner or winner == "" then
					if notice.winnerUserId then
						winner = resolveName(notice.winnerUserId)
					else
						return event .. " ended without a recorded winner. No reward was issued.", "warn"
					end
				end
				if notice.winnerUserId == myUserId then
					return "You won the " .. event .. "! Your event reward was delivered once.", "good"
				end
				return winner .. " won the " .. event .. ". Their event reward was delivered once.", "info"
			end
			return event .. " is idle. The next competition will be announced soon.", "info"
	end
	return "Something happened in the neighbourhood.", "info"
end

return Format
