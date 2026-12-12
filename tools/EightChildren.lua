-- Run in Edit on a fresh disposable Rojo place. Player tables are simulated.
-- Do not run against an active server. Leaves the town built for camera review.
local S = game.ServerScriptService.GameServer
local W, N = require(S.WorldService), require(S.NPCService)
local activities = require(S.NPC.Activities)
local items = require(game.ReplicatedStorage.Shared.Catalog).items
local deps = {config = require(S.Integration.Config)}
W.init(deps)
N.init(deps)
local sessions = {}
local function join(i)
	local player = {UserId = -i, DisplayName = "QA "..i, Parent = game.Players}
	return {player = player, userId = -i, id = "qa"..i, active = true, ready = true}
end
local function leave(s)
	s.active = false
	N.remove(s)
	W.release(s)
end
local function test()
	for i = 1, 8 do
		local s = join(i)
		sessions[i] = s
		local plot = assert(W.claim(s))
		assert(plot.id == i and W.claim(s) == plot)
		assert(N.spawn(s, plot, {}))
		assert(N.getChild(s):GetAttribute("PlotId") == i)
	end
	assert(N.debugCount() == 8 and not W.claim(join(9)))
	assert(#items == 10)
	for i, item in items do
		local s = sessions[(i-1)%8+1]
		assert(N.equip(s,item.id))
		assert(N.getState(s).activityId == activities.forItem(item.id).id)
	end
	local times = {}
	for i = 1, 400 do
		local start = os.clock()
		N._step(.05)
		times[i] = (os.clock()-start)*1000
	end
	table.sort(times)
	assert(N.debugCount() == 8)
	local old = sessions[8]
	assert(W.restoreHouse(old, 2))
	leave(old)
	local fresh = join(9)
	sessions[8] = fresh
	local plot = assert(W.claim(fresh))
	assert(plot.id == 8 and plot.model:GetAttribute("HouseLevel") == 1)
	W.release(old)
	assert(plot.model:GetAttribute("OwnerUserId") == -9)
	assert(N.spawn(fresh, plot, {}))
	assert(W.restoreHouse(fresh, 2) and plot.model:GetAttribute("HouseLevel") == 2)
	return string.format("8 claims, overflow, 10 activities, reuse and restore PASS. Tick median %.3f p95 %.3f max %.3f ms",times[200],times[380],times[400])
end
local ok, result = pcall(test)
for _, s in sessions do leave(s) end
assert(N.debugCount() == 0)
N.destroy()
assert(ok, result)
return result
