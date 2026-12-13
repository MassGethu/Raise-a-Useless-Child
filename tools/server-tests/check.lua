local cfg=require('./ConfigGame')
local Runtime=require('./Runtime')
local E=require('./EconomyService')
local now,roll,dist=0,0.1,3
local pos=setmetatable({},{__sub=function() return {Magnitude=dist} end})
local model={Parent=true,PrimaryPart={Position=pos}}
local s,notices={},{}
local function session(i,id)
 return {userId=i,id=id,player={DisplayName='P'..i,Character=model},ready=true,active=true,plotId=i}
end
local function noop() end
local interrupted=false
local deps={config=cfg, catalog=require('./SharedCatalog'),autoStart=false,placeId=0,serverId='qa',
 isStudio=function() return true end,clock=function()return now end,randomUnit=function()return roll end,
 serverTime=function()return now end, economy=E, publish=noop,notify=function(p,n) notices[p]=n end,
 getReadySessions=function()return s end,
 npc={getChild=function()return model end,getState=function(p)return {activityId='idle',disruptedUntil=interrupted and 30 or nil,stats=E.getProgress(p).baseStats}end,
 applyDisruption=noop,applyBenefit=noop,clearDisruption=noop}}
assert(E.init(deps))
local r=Runtime.new(deps)
for i=1,8 do
 s[i]=session(i,'s'..i)
 assert(E.load(s[i]))
end
r:_syncReadySessions()
local a,b=s[8],s[7]
assert(E.buyItem(a,'textbook'))
E.tick()
assert(E.getPublic(a).cash==56)
interrupted=true
E.tick()
assert(E.getPublic(a).cash==61)
interrupted=false
assert(E.buyItem(a,'art_kit'))
assert(not E.equipItem(a,'computer'))
assert(E.equipItem(a,'textbook'))
assert(not E.equipItem(a,'art_kit'))
assert(not E.buyCharge(a,'suspicious_candy'))
assert(not r:attempt(a,b,'suspicious_candy','early'))
now=32
dist=13
assert(not r:attempt(a,b,'suspicious_candy','far'))
dist=3
assert(r:attempt(a,b,'suspicious_candy','first'))
assert(notices[b].menaceReward==5 and notices[a].disruptionSeconds==8)
assert(not r:attempt(a,b,'suspicious_candy','first'))
assert(not r:attempt(a,b,'suspicious_candy','cooldown'))
now=53
assert(E.grant(a,'qa',2000,100))
assert(E.buyCharge(a,'gaming_console'))
roll=.99
assert(r:attempt(a,b,'gaming_console','second'))
assert(notices[a].newBaseValue==16 and notices[b].statKey=='gaming')
assert((E.getPublic(a).sabotageCharges.gaming_console or 0)==0)
assert(r:practice(a,'maths_exam'))
assert(not r:practice(a,'maths_exam'))
r:_announceNextCompetition(now)
now+=10
local event=r._currentEvent
-- A lost acknowledgement must retry the same grant, even if scores change.
local grant=E.grant
local before=E.getPublic(a).cash
local firstGrantId=nil
E.grant=function(player,id,cash,menace)
 if not firstGrantId then
  firstGrantId=id
  assert(grant(player,id,cash,menace))
  return false,'UNAVAILABLE'
 end
 assert(id==firstGrantId)
 return grant(player,id,cash,menace)
end
assert(not r:_resolveCompetition(event))
assert(E.increaseBaseStat(b,'intelligence',20))
assert(r:_resolveCompetition(event))
assert(E.getPublic(a).cash==before+50)
E.grant=grant
assert(not r:_resolveCompetition(event))
assert(notices[b].winnerUserId==8 and notices[b].winningScore==13 and notices[b].cashReward==50)
assert(r:practice(b,'gaming_tournament'))
r:_announceNextCompetition(now)
now+=10
event=r._currentEvent
assert(r:_resolveCompetition(event))
assert(notices[a].winnerUserId==7 and notices[a].winningScore==19)

local cash,menace=E.getPublic(a).cash,E.getPublic(a).menace
assert(E.close(a))
a.active=false
r:onLeave(a)
a=session(8,'return')
s[8]=a
assert(E.load(a))
assert(E.getPublic(a).cash==cash and E.getPublic(a).menace==menace and E.getProgress(a).activeItemId=='textbook')
print('PASS: 8 volatile sessions, equip, bonus, interruption, range, starter, cooldown, candy, paid, major benefit, practice, two competitions, duplicate, reload')

-- Exercise remote validation with the rejoined session.
local Transport=require('./Transport')
local resp,snapshot,news
local tr=Transport.new({config=cfg,services={economy=E,npc=deps.npc,multiplayer={},world={prepareHouseUpgrade=function()
 return {apply=function() return true end, rollback=noop,finalize=function() return true end}
end}},getSession=function()return a end,getReadySessions=deps.getReadySessions,
 remotes={ActionResult={FireClient=function(_,_,data)resp=data end},StateUpdate={FireClient=function(_,_,data)snapshot=data end},Notice={FireClient=function(_,_,data)news=data end}},
 clock=deps.clock,warn=print})
local function request(payload,code)
 resp=nil
 tr:handleRequest(a.player,payload)
 assert(resp and resp.code==code,(resp and resp.code or 'nil')..' expected '..code)
end
local eq={requestId='e1',action='EquipItem',itemId='art_kit'}
request(eq,'OK')
assert(snapshot.plotId==8 and snapshot.activeItemId=='art_kit' and snapshot.incomeBonus==2)
request(eq,'DUPLICATE')
request({requestId='e2',action='EquipItem',itemId='computer'},'UNKNOWN_ITEM')
request({requestId='e3',action='EquipItem',itemId='textbook',cost=0},'INVALID_REQUEST')
request({requestId='u1',action='UpgradeHouse',plotId=9},'INVALID_REQUEST')
request({requestId='u2',action='UpgradeHouse',plotId=8},'OK')
assert(E.getProgress(a).houseLevel==2)
assert(E.grant(b,'qa',500,500))

-- Try attacks while each defence is active.
local cleared=false
deps.npc.clearDisruption=function() cleared=true end
for _,id in {'shield','door_lock','guard_dog'} do
 now+=61
 assert(r:activateDefence(b,id))
 assert(not r:activateDefence(b,id))
 local ok,code=r:attempt(a,b,'suspicious_candy',id)
 assert(not ok and code=='PROTECTED',tostring(code))
end
assert(cleared)
for i,id in {'toy_monkey','fake_homework','drum_kit'} do
 now+=61
 assert(E.buyCharge(a,id))
 roll=.85
 assert(r:attempt(a,b,id,'paid'..i))
 assert(notices[a].outcome=='minor_benefit')
 tr:sendNotice(a,notices[a])
 assert(news.newBaseValue and news.statKey)
end
now+=61
roll=.1
for i=1,2 do
 assert(r:attempt(a,b,'suspicious_candy','pair'..i))
 now+=21
end
local ok,code=r:attempt(a,b,'suspicious_candy','pair3')
assert(not ok and code=='TARGET_LIMIT')
assert(E.buyCharge(a,'fake_homework'))
assert(E.close(a))
a.active=false
r:onLeave(a)
a=session(8,'return2')
s[8]=a
assert(E.load(a))
assert(E.getProgress(a).houseLevel==2 and E.getPublic(a).sabotageCharges.fake_homework==1)
print('PASS: transport plot 8 validation and replay, L2 volatile reload, three defences, five pranks, minor benefit, pair limit, charge reload')

-- A request can outlive the selected neighbour or arrive after their plot is reused.
now+=121
local oldTarget=b
oldTarget.active=false
r:onLeave(oldTarget)
assert(E.close(oldTarget))
s[7]=session(7,'late-join')
assert(E.load(s[7]))
r:_syncReadySessions()
local before=E.getPublic(a)
local applied,reason=r:attempt(a,oldTarget,'fake_homework','stale-target')
assert(not applied and reason=='INVALID_TARGET')
local blocked,protection=r:attempt(a,s[7],'fake_homework','fresh-target')
assert(not blocked and protection=='PROTECTED',tostring(protection))
local after=E.getPublic(a)
assert(before.menace==after.menace and after.sabotageCharges.fake_homework==1)
print('PASS: departed target rejected, replacement protected, no charge or reward')
