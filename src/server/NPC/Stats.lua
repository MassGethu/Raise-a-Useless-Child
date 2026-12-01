--!nonstrict
local Config = require(script.Parent.Config)
local Stats = {}
Stats.__index = Stats

function Stats.new(source, cfg)
	return setmetatable({base=Config.sanitizeStats(source,cfg), drift={}, modifier=nil, cfg=cfg}, Stats)
end

function Stats:setBase(key, value)
	if self.base[key]==nil or not Config.isFiniteNumber(value) then return false end
	self.base[key] = math.clamp(value,self.cfg.statMin,self.cfg.statMax)
	self.drift[key] = nil -- Economy supplied the new absolute value
	return true
end

function Stats:addRuntime(key, delta)
	local base = self.base[key]
	if base==nil or not Config.isFiniteNumber(delta) then return end
	self.drift[key] = math.clamp(base+(self.drift[key] or 0)+delta,self.cfg.statMin,self.cfg.statMax)-base
end

function Stats:getSnapshot()
	local copy = {}
	local effect = self.modifier
	for key, base in self.base do
		local delta = effect and effect.stats and effect.stats[key] or 0
		if effect and key=="chaos" then delta += effect.chaos or 0 end
		copy[key] = math.clamp(base+(self.drift[key] or 0)+delta,self.cfg.statMin,self.cfg.statMax)
	end
	return copy
end
return Stats
