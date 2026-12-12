--!strict

local MAX_POOL_SIZE = 8
local DEFAULT_VOLUME = 0.35

local SUPPORTED_CUES = {
	purchase = true,
	disruption = true,
	blocked = true,
	backfire = true,
	competition_resolved = true,
	ui_click = true,
	shop_open = true,
	shop_close = true,
	item_rejected = true,
	shield_activate = true,
	competition_announced = true,
	competition_tick = true,
}

local instanceSerial = 0

local function boundedVolume(value: any): number
	if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
		return DEFAULT_VOLUME
	end

	if value < 0 then
		return 0
	end
	if value > 1 then
		return 1
	end
	return value
end

local function normaliseId(value: any): string?
	if type(value) == "number" then
		if value > 0 and value < math.huge and value == math.floor(value) then
			return "rbxassetid://" .. tostring(value)
		end
		return nil
	end

	if type(value) ~= "string" then
		return nil
	end

	if value == "rbxasset://sounds/volume_slider.ogg"
		or value == "rbxasset://sounds/action_jump.mp3"
		or value == "rbxasset://sounds/action_jump_land.mp3" then
		return value
	end

	local digits = string.match(value, "^rbxassetid://(%d+)$")
	if digits == nil then
		return nil
	end

	local numeric = tonumber(digits)
	if numeric == nil or numeric <= 0 or numeric == math.huge then
		return nil
	end

	return value
end

local SoundPlayer: any = {}

function SoundPlayer.new(options: any?)
	local config = if type(options) == "table" then options else {}
	local configuredIds = if type(config.ids) == "table" then config.ids else {}
	local volume = boundedVolume(config.volume)

	instanceSerial = instanceSerial + 1
	local soundService = game:GetService("SoundService")
	local soundGroup = Instance.new("SoundGroup")
	soundGroup.Name = "RaiseAUselessChildSFX_" .. tostring(instanceSerial)
	soundGroup.Volume = volume
	soundGroup.Parent = soundService

	local entries: {any} = {}
	for index = 1, MAX_POOL_SIZE do
		local sound = Instance.new("Sound")
		sound.Name = "TransientSFX_" .. tostring(index)
		sound.Volume = 1
		sound.Looped = false
		sound.SoundGroup = soundGroup
		sound.Parent = soundService
		entries[index] = {
			sound = sound,
			startedAt = 0,
		}
	end

	-- Warm one pooled instance per sound before the first purchase.
	local preload: {Sound} = {}
	local seen: {[string]: boolean} = {}
	for _, id in configuredIds do
		local path = normaliseId(id)
		if path and not seen[path] and #preload < MAX_POOL_SIZE then
			seen[path] = true
			local sound = entries[#preload + 1].sound
			sound.SoundId = path
			table.insert(preload, sound)
		end
	end
	task.spawn(function()
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(preload) end)
	end)

	local muted = false
	local destroyed = false
	local sequence = 0

	local function stopAll()
		for _, entry in ipairs(entries) do
			entry.sound:Stop()
			entry.startedAt = 0
		end
	end

	local function selectEntry()
		local oldestEntry: any = nil
		for _, entry in ipairs(entries) do
			if not entry.sound.IsPlaying then
				return entry
			end
			if oldestEntry == nil or entry.startedAt < oldestEntry.startedAt then
				oldestEntry = entry
			end
		end
		return oldestEntry
	end

	local player: any = {}

	function player.play(cue: any): boolean
		if destroyed or muted or type(cue) ~= "string" or not SUPPORTED_CUES[cue] then
			return false
		end

		local soundId = normaliseId(configuredIds[cue])
		if soundId == nil then
			return false
		end

		local entry: any = selectEntry()
		if entry == nil then
			return false
		end

		local sound = entry.sound
		sound:Stop()
		sound.SoundId = soundId
		sound.PlaybackSpeed = (config.speeds and config.speeds[cue]) or 1
		sound.TimePosition = 0
		sound.Volume = 1
		sound.SoundGroup = soundGroup

		sequence = sequence + 1
		entry.startedAt = sequence
		sound:Play()
		return true
	end

	function player.setVolume(value: number)
		if destroyed then return end
		volume = boundedVolume(value)
		if not muted then soundGroup.Volume = volume end
	end

	function player.setMuted(nextMuted: boolean)
		if destroyed then
			return
		end

		muted = nextMuted == true
		if muted then
			stopAll()
			soundGroup.Volume = 0
		else
			soundGroup.Volume = volume
		end
	end

	function player.isMuted(): boolean
		return muted
	end

	function player.destroy()
		if destroyed then
			return
		end

		destroyed = true
		muted = true
		stopAll()

		for _, entry in ipairs(entries) do
			entry.sound:Destroy()
		end
		entries = {}
		soundGroup:Destroy()
	end

	return player
end

return SoundPlayer
