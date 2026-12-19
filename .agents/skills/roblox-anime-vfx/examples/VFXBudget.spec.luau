--!strict
-- Run explicitly from a LocalScript in an isolated Studio test place.
local B = require(script.Parent.VFXBudget)
return function()
    local a = assert(B.Reserve({parts=120,beams=0,particles=0,lights=0}))
    assert(B.Reserve({parts=1,beams=0,particles=0,lights=0}) == nil)
    assert(B.Reserve({parts=-1,beams=0,particles=0,lights=0}) == nil)
    assert(B.Reserve({parts=0,beams=81,particles=0,lights=0}) == nil)
    a(); a()
    assert(B.Stats().parts == 0)
    local cost = {parts=1,beams=2,particles=3,lights=1}
    local b = assert(B.Reserve(cost)); cost.parts = 99
    b(); assert(B.Stats().parts == 0 and B.Stats().particles == 0)
end
