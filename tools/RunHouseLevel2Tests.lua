-- Disposable fixture only. Place as ServerStorage.UnitTest.RunHouseLevel2Tests.
-- Copy tools/HouseLevel2_Test.lua into Cases.HouseLevel2_Test as a ModuleScript.
-- Run in Server Play; never include these fixtures in default.project.json.
return function()
 local r={run=0,passed=0,failed=0,cases={}}
 local t={expect={equal=function(a,b) assert(a==b,'expected '..tostring(b)..' got '..tostring(a)) end}}
 function t.test(name,fn)
  r.run+=1
  local ok,err=pcall(fn)
  if ok then r.passed+=1 else r.failed+=1 end
  table.insert(r.cases,{name=name,passed=ok,error=if ok then nil else tostring(err)})
  if ok then print('[PASS] '..name) else warn('[FAIL] '..name..': '..tostring(err)) end
 end
 require(script.Parent.Cases.HouseLevel2_Test)(t)
 print(string.format('[SUMMARY] %d run, %d passed, %d failed',r.run,r.passed,r.failed))
 return r
end
