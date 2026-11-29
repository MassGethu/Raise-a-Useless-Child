--!nonstrict
-- NPC/Reactions.lua
-- Temporary effects the child can visibly suffer or enjoy.
--
-- Multiplayer decides who is hit, for how long, and whether an attempt
-- backfires; this module only decides what the child looks like while it
-- happens. effectId values are the frozen sabotage IDs, with a generic
-- fallback so an unexpected ID still produces a readable reaction instead of
-- a silent no-op.

local Reactions = {}

-- pose, colour flash, label, and the short stat nudge applied on arrival.
Reactions.DISRUPTIONS = {
	suspicious_candy = {
		label = "SUGAR RUSH",
		pose = "flail",
		color = Color3.fromRGB(255, 120, 190),
		chaos = 8,
		stats = { happiness = -2 },
	},
	gaming_console = {
		label = "Ooh, new game",
		pose = "shake",
		color = Color3.fromRGB(120, 170, 255),
		chaos = 4,
		stats = { happiness = 2 },
	},
	drum_kit = {
		label = "BANG BANG BANG",
		pose = "drum",
		color = Color3.fromRGB(255, 190, 90),
		chaos = 6,
		stats = { happiness = -1 },
	},
	fake_homework = {
		label = "Homework?!",
		pose = "scribble",
		color = Color3.fromRGB(180, 220, 140),
		chaos = 2,
		stats = { intelligence = -1 },
	},
	toy_monkey = {
		label = "SCREECH",
		pose = "spin",
		color = Color3.fromRGB(200, 150, 110),
		chaos = 5,
		stats = { happiness = -1 },
	},
}

Reactions.GENERIC = {
	label = "Confused!",
	pose = "shake",
	color = Color3.fromRGB(230, 230, 120),
	chaos = 3,
	stats = {},
}

-- Backfire outcomes: the attack lands, but the victim gets better.
-- benefitId is the sabotage ID that backfired.
Reactions.BENEFITS = {
	gaming_console = {
		label = "Actually got good",
		pose = "cheer",
		color = Color3.fromRGB(130, 255, 170),
		unlockActivityId = "gaming",
	},
	suspicious_candy = {
		label = "Energy for homework",
		pose = "flex",
		color = Color3.fromRGB(130, 255, 170),
		unlockActivityId = "book_eating",
	},
	drum_kit = {
		label = "New music career",
		pose = "dance",
		color = Color3.fromRGB(130, 255, 170),
		unlockActivityId = "podcast",
	},
	fake_homework = {
		label = "Studied the wrong page",
		pose = "cheer",
		color = Color3.fromRGB(130, 255, 170),
		unlockActivityId = "book_eating",
	},
	toy_monkey = {
		label = "Monkey sidekick",
		pose = "dance",
		color = Color3.fromRGB(130, 255, 170),
		unlockActivityId = "aliens",
	},
}

Reactions.GENERIC_BENEFIT = {
	label = "Lucky break!",
	pose = "cheer",
	color = Color3.fromRGB(130, 255, 170),
	unlockActivityId = nil,
}

function Reactions.disruption(effectId)
	if type(effectId) == "string" and Reactions.DISRUPTIONS[effectId] then
		return Reactions.DISRUPTIONS[effectId]
	end
	return Reactions.GENERIC
end

function Reactions.benefit(benefitId)
	if type(benefitId) == "string" and Reactions.BENEFITS[benefitId] then
		return Reactions.BENEFITS[benefitId]
	end
	return Reactions.GENERIC_BENEFIT
end

function Reactions.hasDisruption(effectId)
	return type(effectId) == "string" and Reactions.DISRUPTIONS[effectId] ~= nil
end

return Reactions
