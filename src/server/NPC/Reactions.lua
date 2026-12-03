--!nonstrict
-- Candidate for src/server/NPC/Reactions.lua
--
-- This module owns presentation data only. Multiplayer owns outcome selection;
-- Economy owns persistent stat updates. `benefitId` remains the raw sabotage ID
-- used by B: suspicious_candy, gaming_console, drum_kit, fake_homework,
-- or toy_monkey.

local Reactions = {}

-- These are the only child stat keys accepted by Controller.applyBenefit.
-- Keep this list aligned with the frozen contract and B's Config.STAT_KEYS.
Reactions.STAT_KEYS = {
	intelligence = true,
	gaming = true,
	fitness = true,
	happiness = true,
	chaos = true,
}

Reactions.SABOTAGE_IDS = {
	"suspicious_candy",
	"gaming_console",
	"drum_kit",
	"fake_homework",
	"toy_monkey",
}

-- Pose, colour flash, label, and the short stat nudge applied on arrival.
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

local BENEFIT_COLOR = Color3.fromRGB(130, 255, 170)

local function benefit(label, pose, unlockActivityId)
	return {
		label = label,
		pose = pose,
		color = BENEFIT_COLOR,
		unlockActivityId = unlockActivityId,
	}
end

-- B currently sends the raw sabotage ID for both minor_benefit and
-- major_benefit. The `minor` entries intentionally preserve the existing
-- raw-ID presentation and DevTests. `major` entries are available through
-- Reactions.benefit(id, "major") when the integration layer has a tier signal.
Reactions.BENEFIT_TIERS = {
	gaming_console = {
		minor = benefit("Actually got good", "cheer", "gaming"),
		major = benefit("Ranked champion", "cheer", "gaming"),
	},
	suspicious_candy = {
		minor = benefit("Energy for homework", "flex", "book_eating"),
		major = benefit("Sugar-powered scholar", "flex", "book_eating"),
	},
	drum_kit = {
		minor = benefit("New music career", "dance", "podcast"),
		major = benefit("Sold-out drummer", "dance", "podcast"),
	},
	fake_homework = {
		minor = benefit("Studied the wrong page", "cheer", "book_eating"),
		major = benefit("Homework loophole", "cheer", "book_eating"),
	},
	toy_monkey = {
		minor = benefit("Monkey sidekick", "dance", "aliens"),
		major = benefit("Monkey business empire", "dance", "aliens"),
	},
}

for _, tiers in Reactions.BENEFIT_TIERS do
	tiers.major.color = Color3.fromRGB(255,205,74)
	tiers.major.pose = if tiers.minor.pose == "dance" then "cheer" else "dance"
end

-- Frozen callers use Reactions.BENEFITS[id] and Reactions.benefit(id).
-- Keep that table flat and compatible; raw IDs resolve to the old/default
-- minor presentation until a tier is supplied explicitly.
Reactions.BENEFITS = {}
for benefitId, tiers in Reactions.BENEFIT_TIERS do
	Reactions.BENEFITS[benefitId] = tiers.minor
end

Reactions.GENERIC_BENEFIT = benefit("Lucky break!", "cheer", nil)

function Reactions.isValidStatKey(statKey)
	return type(statKey) == "string" and Reactions.STAT_KEYS[statKey] == true
end

function Reactions.isValidBenefitId(benefitId)
	return type(benefitId) == "string" and Reactions.BENEFIT_TIERS[benefitId] ~= nil
end

function Reactions.disruption(effectId)
	if type(effectId) == "string" and Reactions.DISRUPTIONS[effectId] then
		return Reactions.DISRUPTIONS[effectId]
	end
	return Reactions.GENERIC
end

-- The second argument is additive and optional. Existing calls with one raw
-- sabotage ID keep their prior behaviour; explicit "minor" or "major" selects
-- the matching presentation without changing the frozen dot API.
function Reactions.benefit(benefitId, tier)
	local tiers = type(benefitId) == "string" and Reactions.BENEFIT_TIERS[benefitId] or nil
	if tiers then
		if tier == "major" then
			return tiers.major
		end
		if tier == "minor" then
			return tiers.minor
		end
		return tiers.minor
	end
	return Reactions.GENERIC_BENEFIT
end

function Reactions.hasDisruption(effectId)
	return type(effectId) == "string" and Reactions.DISRUPTIONS[effectId] ~= nil
end

return Reactions
