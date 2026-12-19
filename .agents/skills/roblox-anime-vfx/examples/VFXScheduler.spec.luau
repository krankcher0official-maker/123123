--!strict
-- Run manually from a LocalScript in an isolated place.
local S = require(script.Parent.VFXScheduler)
return function()
    assert(S.Count() == 0)
    local cleaned = 0
    local cancel = assert(S.Add({duration=1,hz=30,update=function() error("unexpected update") end,cleanup=function(reason) assert(reason == "cancelled"); cleaned += 1 end}))
    cancel(); cancel(); assert(cleaned == 1 and S.Count() == 0)
    assert(S.Add({duration=0/0,hz=30,update=function() end,cleanup=function() end}) == nil)
    local done = false
    assert(S.Add({duration=0.05,hz=15,update=function(age) assert(age <= 0.05) end,cleanup=function(reason) done = reason == "finished" end}))
    task.wait(0.5); assert(done and S.Count() == 0)
    local failed = false
    assert(S.Add({duration=1,hz=60,update=function() error("intentional test") end,cleanup=function(reason) failed = reason == "error" end}))
    task.wait(0.5); assert(failed and S.Count() == 0)
end
