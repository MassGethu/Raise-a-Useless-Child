--!strict
-- Presentation-only audio facade. Runtime IDs intentionally stay empty until
-- Roblox-approved provenance is supplied; missing IDs are silent by design.
local AudioRouter = require(script.Parent.Feedback.AudioRouter)
local SoundPlayer = require(script.Parent.Feedback.SoundPlayer)

local Audio = {}
Audio.__index = Audio

local APPROVED_IDS: { [string]: any } = table.freeze({
	-- Pending approved Roblox sound IDs. Do not invent or upload IDs here.
})

function Audio.new(): any
	local self = setmetatable({}, Audio)
	self.player = SoundPlayer.new({ ids = APPROVED_IDS, volume = 0.24 })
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
