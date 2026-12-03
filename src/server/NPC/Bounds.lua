--!nonstrict
-- Bounds.lua
-- Reusable footprint helpers for NPC motion inside a rotated plot Bounds part.
--
-- The bounds part defines a local coordinate frame. X and Z are clamped
-- independently; Y is never clamped by this module. The caller owns vertical
-- recovery: after using clamp/sample, raycast downward from the resulting XZ
-- point (or use the ChildSpawn floor height) and set the NPC root height.

local Bounds = {}

local function normalizedPadding(padding)
    if type(padding) ~= "number" or padding ~= padding then
        return 0
    end
    return math.max(padding, 0)
end

local function halfExtents(bounds, padding)
    local size = bounds.Size
    local inset = normalizedPadding(padding)
    return math.max(size.X * 0.5 - inset, 0), math.max(size.Z * 0.5 - inset, 0)
end

local function localPoint(bounds, position)
    return bounds.CFrame:PointToObjectSpace(position)
end

local function worldPoint(bounds, point)
    return bounds.CFrame:PointToWorldSpace(point)
end

local function nextNumber(rng, minimum, maximum)
    if minimum == maximum then return minimum end
	if rng ~= nil and type(rng.NextNumber) == "function" then
        return rng:NextNumber(minimum, maximum)
    end

    -- Random.new is only a fallback. Production callers should pass the
    -- controller-owned Random so waypoint selection remains reproducible.
    return Random.new():NextNumber(minimum, maximum)
end

-- Clamp a position to the rotated Bounds footprint.
--
-- The input position's local Y is copied unchanged. This is deliberate: the
-- helper must not invent a floor height while correcting horizontal drift.
function Bounds.clamp(bounds, position, padding)
    if bounds == nil or position == nil then
        return position
    end

    local halfX, halfZ = halfExtents(bounds, padding)
    local point = localPoint(bounds, position)
    local clamped = Vector3.new(
        math.clamp(point.X, -halfX, halfX),
        point.Y,
        math.clamp(point.Z, -halfZ, halfZ)
    )
    return worldPoint(bounds, clamped)
end

-- Test whether a position is inside the rotated Bounds XZ footprint.
--
-- Y is intentionally ignored. NPC floor/altitude validation belongs to the
-- caller because plots can have ramps, props, or a non-flat recovery surface.
function Bounds.contains(bounds, position, padding)
    if bounds == nil or position == nil then
        return false
    end

    local halfX, halfZ = halfExtents(bounds, padding)
    local point = localPoint(bounds, position)
    return math.abs(point.X) <= halfX+1e-4 and math.abs(point.Z) <= halfZ+1e-4
end

-- Sample an independent X/Z waypoint inside the rotated Bounds footprint.
--
-- referencePosition supplies the local Y value. This keeps the NPC at its
-- current local altitude while its horizontal waypoint changes. A caller that
-- needs a safe world height should perform vertical recovery after sampling.
function Bounds.sample(bounds, referencePosition, padding, rng)
    if bounds == nil or referencePosition == nil then
        return referencePosition
    end

    local halfX, halfZ = halfExtents(bounds, padding)
    local reference = localPoint(bounds, referencePosition)
    local sampled = Vector3.new(
        nextNumber(rng, -halfX, halfX),
        reference.Y,
        nextNumber(rng, -halfZ, halfZ)
    )
    return worldPoint(bounds, sampled)
end

return Bounds
