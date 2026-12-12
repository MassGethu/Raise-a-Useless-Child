local Store=require('./Store')
local Schema=require('./Schema')
local C=require('./ConfigEconomy').resolve(require('./ConfigGame'),false,1)
local catalog=require('./Catalog').build(require('./SharedCatalog'))
local t,reads,writes=0,0,0
local row={schemaVersion=1,cash=500,menace=13,ownedItems={textbook=true},activeItemId='textbook',baseStats={intelligence=14},sabotageCharges={drum_kit=3}}
local fail=false
local mock={}
function mock:GetAsync(k)
 reads+=1
 if fail then error('injected failure') end
 return row
end
function mock:UpdateAsync(k,transform)
 writes+=1
 local value=transform(row)
 if value then row=value end
 return value
end
local function new(id)
 return Store.new({mode='durable',dataStore=mock,now=function() return t end,serverId=id,leaseSeconds=15,retryDelay=0,
 defaultProfile=function()return Schema.newProfile(C,catalog) end,sanitize=function(p)return Schema.sanitize(p,C,catalog)end,serialize=Schema.serialize})
end
local A,B=new('A'),new('B')
fail=true
assert(not A:load(1,'old') and writes==0 and reads==4)
fail=false
row.schemaVersion=42
assert(not A:load(1,'old') and writes==0)
row.schemaVersion=1
local loaded=A:load(1,'old')
assert(loaded.houseLevel==1 and loaded.cash==500 and loaded.menace==13 and loaded.ownedItems.textbook and loaded.sabotageCharges.drum_kit==3 and loaded.activeItemId=='textbook' and loaded.baseStats.intelligence==14)
assert(not B:load(1,'new'))
t=20
local nextProfile=B:load(1,'new')
assert(nextProfile)
loaded.cash=0
local ok,code=A:save(1,'old',loaded)
assert(not ok and code=='STALE' and row.cash==500)
nextProfile.houseLevel=2
assert(B:finish(1,'new',nextProfile))
assert(row._lease==nil and row.houseLevel==2)
assert(A:load(1,'next').houseLevel==2)
print('PASS: mocked DataStore retries, failed read and incompatible no writes, legacy v1 fields, lease exclusion and stale writer, L2 finish/reload')
