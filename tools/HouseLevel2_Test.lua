return function(t)
 local S=game.ServerScriptService.GameServer
 local Config=require(S.Integration.Config);local Schema=require(S.Economy.Schema);local Catalog=require(S.Economy.Catalog)
 local cfg=require(S.Economy.Config).resolve(Config,true,0);local view=Catalog.build(require(game.ReplicatedStorage.Shared.Catalog))
 local function eq(a,b) t.expect.equal(a,b) end
 local function wallet(cash)
  local root=Instance.new('Folder');root.Parent=game.ServerStorage;S.Economy:Clone().Parent=root;local mod=S.EconomyService:Clone();mod.Parent=root
  local E=require(mod);local p=Schema.newProfile(cfg,view);p.cash=cash;local memory=Schema.copy(p);local published=0;local writes=0
  E.init({config=Config,autoStart=false,isStudio=function()return true end,publish=function()published+=1 end,
   store={load=function()return Schema.copy(memory),'OK' end,release=function()return true,'OK' end,finish=function(_,_,_,snapshot)if snapshot then memory=Schema.copy(snapshot);writes+=1 end;return true,'OK' end}})
  local player={UserId=77};local session={player=player,userId=77,id='test',active=true,ready=false};assert(E.load(session));session.ready=true;published=0
  return {E=E,s=session,root=root,pub=function()return published end,saved=function()return memory,writes end}
 end
 local function tx(fault,reenter)
  local old={};local state={current=old,prepared=0,applied=0,finalized=0,rolled=0};local candidate={}
  local function prepare()
   state.prepared+=1;if fault=='build' then error('build fault') end
   return {apply=function()
    state.applied+=1;state.current=candidate;if reenter then reenter() end
    if fault=='applyThrow' then error('swap fault') elseif fault=='applyFalse' then return false elseif fault=='yield' then coroutine.yield() end
    return true,'OK'
   end,rollback=function()state.rolled+=1;state.current=old end,finalize=function()
    state.finalized+=1;if fault=='finalizeThrow' then error('finalize fault') elseif fault=='finalizeFalse' then return false end;return true
   end},'OK'
  end
  return prepare,state,old
 end
 t.test('600 to100 Cash; level2; one publication and no second debit',function()
  local w=wallet(600);local f,a=tx();eq(w.E.commitHouseUpgrade(w.s,500,f),true);eq(w.E.getPublic(w.s).cash,100);eq(w.E.getProgress(w.s).houseLevel,2);eq(a.prepared,1);eq(a.applied,1);eq(a.finalized,1);eq(w.pub(),1)
  eq(select(2,w.E.commitHouseUpgrade(w.s,500,f)),'ALREADY_OWNED');eq(w.E.getPublic(w.s).cash,100);w.root:Destroy()
 end)
 t.test('499 Cash insufficient; no candidate and no debit',function()
  local w=wallet(499);local f,a=tx();eq(select(2,w.E.commitHouseUpgrade(w.s,500,f)),'INSUFFICIENT_FUNDS');eq(a.prepared,0);eq(w.E.getPublic(w.s).cash,499);eq(w.E.getProgress(w.s).houseLevel,1);eq(w.pub(),0);w.root:Destroy()
 end)
 for _,fault in {'build','applyThrow','applyFalse','yield','finalizeThrow','finalizeFalse'} do
  t.test(fault..' failure preserves wallet and original geometry; retry works',function()
   local w=wallet(600);local f,a,old=tx(fault);eq(select(2,w.E.commitHouseUpgrade(w.s,500,f)),'UNAVAILABLE');eq(w.E.getPublic(w.s).cash,600);eq(w.E.getProgress(w.s).houseLevel,1);eq(a.current,old);eq(w.pub(),0);if fault~='build' then eq(a.rolled,1) end
   local retry=tx();eq(w.E.commitHouseUpgrade(w.s,500,retry),true);w.root:Destroy()
  end)
 end
 t.test('nested purchase and grant rejected',function()
  local w=wallet(600);local nested,grant;local f=tx(nil,function()local retry=tx();nested=w.E.commitHouseUpgrade(w.s,500,retry);grant=w.E.grant(w.s,'nested',100,0) end)
  eq(w.E.commitHouseUpgrade(w.s,500,f),true);eq(nested,false);eq(grant,false);eq(w.E.getPublic(w.s).cash,100);w.root:Destroy()
 end)
 t.test('stale session and not-ready denied',function()
  local w=wallet(600);local f,a=tx();eq(select(2,w.E.commitHouseUpgrade(table.clone(w.s),500,f)),'NOT_READY');w.s.ready=false;eq(select(2,w.E.commitHouseUpgrade(w.s,500,f)),'NOT_READY');eq(a.prepared,0);w.root:Destroy()
 end)
 t.test('invalid server prices rejected',function()
  local w=wallet(600);local f,a=tx();for _,p in {0,-1,.5,math.huge,0/0,2^53} do eq(w.E.commitHouseUpgrade(w.s,p,f),false) end;eq(a.prepared,0);eq(w.E.getPublic(w.s).cash,600);w.root:Destroy()
 end)
 t.test('legacy and malformed levels default1; exact2 survives all save paths',function()
  local raw=Schema.newProfile(cfg,view);raw.houseLevel=nil;raw.cash=123;raw.baseStats.gaming=1.25;eq(Schema.sanitize(raw,cfg,view).houseLevel,1)
  for _,v in {false,'2',3,1.9,2.1,math.huge,0/0} do raw.houseLevel=v;local p=Schema.sanitize(raw,cfg,view);eq(p.houseLevel,1);eq(p.cash,123);eq(p.baseStats.gaming,1.25) end
  raw.houseLevel=2;local p=Schema.sanitize(raw,cfg,view);eq(Schema.copy(p).houseLevel,2);eq(Schema.serialize(p).houseLevel,2);eq(Schema.withLease(p,'id',100).houseLevel,2)
 end)
 t.test('in-memory close/load retains house2 and Cash100',function()
  local w=wallet(600);local f=tx();assert(w.E.commitHouseUpgrade(w.s,500,f));w.s.active=false;w.s.ready=false;assert(w.E.close(w.s));local p,n=w.saved();eq(p.houseLevel,2);eq(p.cash,100);eq(n,1)
  local rejoin={player=w.s.player,userId=77,id='rejoin',active=true,ready=false};assert(w.E.load(rejoin));rejoin.ready=true;eq(w.E.getProgress(rejoin).houseLevel,2);eq(w.E.getPublic(rejoin).cash,100);w.root:Destroy()
 end)
 local Transport=require(S.Integration.Transport)
 local function transport(w)
  local replies={};w.s.plot={id=1};local f,a=tx()
  local tr=Transport.new({config=Config,services={economy=w.E,world={prepareHouseUpgrade=function(_,id)if id~=1 then return nil,'INVALID_TARGET' end;return f() end}},
   getSession=function(p)if p==w.s.player then return w.s end end,getReadySessions=function()return {w.s} end,
   remotes={ActionResult={FireClient=function(_,_,r)table.insert(replies,r) end},StateUpdate={FireClient=function()end}}})
  return tr,replies,a
 end
 t.test('remote replay DUPLICATE; new-ID ALREADY_OWNED; one debit',function()
  local w=wallet(600);local tr,r,a=transport(w)
  tr:handleRequest(w.s.player,{requestId='buy',action='UpgradeHouse',plotId=1});eq(r[#r].code,'OK')
  tr:handleRequest(w.s.player,{requestId='buy',action='UpgradeHouse',plotId=1});eq(r[#r].code,'DUPLICATE')
  tr:handleRequest(w.s.player,{requestId='new',action='UpgradeHouse',plotId=1});eq(r[#r].code,'ALREADY_OWNED');eq(a.prepared,1);eq(w.E.getPublic(w.s).cash,100);w.root:Destroy()
 end)
 t.test('non-owner cannot build or charge; valid retry is not poisoned',function()
  local w=wallet(600);local tr,r,a=transport(w)
  tr:handleRequest(w.s.player,{requestId='owner',action='UpgradeHouse',plotId=2});eq(r[#r].code,'INVALID_TARGET');eq(a.prepared,0);eq(w.E.getPublic(w.s).cash,600)
  tr:handleRequest(w.s.player,{requestId='owner',action='UpgradeHouse',plotId=1});eq(r[#r].code,'OK');w.root:Destroy()
 end)
 t.test('all client authority extras and malformed plot IDs rejected',function()
  local w=wallet(600);local tr,r,a=transport(w)
  for _,field in {'price','priceCash','cash','level','houseLevel','ownerUserId','model','itemId','targetUserId'} do local q={requestId=field,action='UpgradeHouse',plotId=1};q[field]=2;tr:handleRequest(w.s.player,q);eq(r[#r].code,'INVALID_REQUEST') end
  for i,id in {0,7,1.5,'1',math.huge} do tr:handleRequest(w.s.player,{requestId='bad'..i,action='UpgradeHouse',plotId=id});eq(r[#r].code,'INVALID_REQUEST') end
  eq(a.prepared,0);eq(w.E.getPublic(w.s).cash,600);w.root:Destroy()
 end)
 local Houses=require(S.World.Houses);local Geometry=require(S.World.HouseGeometry)
 for id=1,6 do t.test('native plot'..id..' swap/rollback/reset preserves all nonhouse objects',function()
  local folder=Instance.new('Folder');local model=Houses.buildPlot(folder,id,Vector3.new(id*50,0,100));local g=Geometry.new({model=model,id=id});local old=g.current;local outside={}
  for _,o in model:GetChildren() do if o~=old then outside[o]=o:IsA('BasePart') and {o.CFrame,o.Size} or true end end
  local staged=g.prepare(2,function()return true end);eq(staged.apply(),true);eq(g.level,2);eq(#g.current:GetDescendants()>398,true)
  for o,p in outside do eq(o.Parent,model);if type(p)=='table' then eq(o.CFrame,p[1]);eq(o.Size,p[2]) end end
  staged.rollback();eq(g.current,old);eq(old.Parent,model);eq(g.level,1)
  local success=g.prepare(2,function()return true end);assert(success.apply());assert(success.finalize());eq(g.level,2)
  local reset=g.prepare(1,function()return true end);assert(reset.apply());assert(reset.finalize());eq(g.level,1)
  for o in outside do eq(o.Parent,model) end;eq(g.prepare(3,function()return true end),nil);folder:Destroy()
 end) end
 t.test('changed native session fence keeps original house',function()
  local folder=Instance.new('Folder');local model=Houses.buildPlot(folder,1,Vector3.zero);local g=Geometry.new({model=model,id=1});local old=g.current;local active=true
  local staged=g.prepare(2,function()return active end);active=false;eq(staged.apply(),false);eq(g.current,old);eq(old.Parent,model);eq(g.level,1);folder:Destroy()
 end)
end
