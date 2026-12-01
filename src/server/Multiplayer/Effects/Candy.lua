--!strict

-- Multiplayer validates the attempt and delegates charge handling to
-- Economy.consumeCharge. Starter candy is free, so that call is a no-op.
local descriptor = {
    id = "suspicious_candy",
    effectId = "candy_hyperactivity",
    benefitId = "candy_sugar_rush",
    statKey = "fitness",
    minorDelta = 1,
    majorDelta = 3,
    duration = 6,
    free = true,
}

return table.freeze(descriptor)
