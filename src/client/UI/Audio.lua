--!strict
-- Installed Roblox sounds, verified via ContentProvider with Sound instances.
local AudioRouter = require(script.Parent.Feedback.AudioRouter)
local SoundPlayer = require(script.Parent.Feedback.SoundPlayer)

local Audio = {}
Audio.__index = Audio

local chime = "rbxasset://sounds/volume_slider.ogg"
local bounce = "rbxasset://sounds/action_jump.mp3"
local thump = "rbxasset://sounds/action_jump_land.mp3"
local ids = table.freeze({
	purchase = chime, backfire = bounce, disruption = thump, blocked = thump,
	competition_announced = bounce, competition_resolved = chime,
	item_rejected = thump, shield_activate = bounce,
})
local speeds = table.freeze({
	purchase = 1.5, backfire = 1.7, disruption = 0.72, blocked = 1.25,
	competition_announced = 0.82, competition_resolved = 1.08,
	item_rejected = 1.65, shield_activate = 1.22,
})

function Audio.new(): any
	local self = setmetatable({}, Audio)
	self.volume = 50
	self.player = SoundPlayer.new({ ids = ids, speeds = speeds, volume = 0.24 })
	self.router = AudioRouter.new(function(cue: string)
		self.player.play(cue)
	end)
	self.muted = false
	return self
end

function Audio:trackRequest(payload: any)
	self.router.trackRequest(payload)
end

function Audio:onResult(result: any)
	self.router.onResult(result)
end

function Audio:onNotice(notice: any): boolean
	return self.router.onNotice(notice)
end

function Audio:cycleVolume(): number
	self.volume = self.volume % 100 + 25
	self.player.setVolume(self.volume * 0.0048)
	return self.volume
end

function Audio:setMuted(value: boolean)
	self.muted = value == true
	self.player.setMuted(self.muted)
end

function Audio:isMuted(): boolean
	return self.muted == true
end

function Audio:destroy()
	self.router.destroy()
	self.player.destroy()
end

return Audio
