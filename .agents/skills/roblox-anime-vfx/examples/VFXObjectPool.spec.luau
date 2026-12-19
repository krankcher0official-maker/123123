--!strict
local Pool = require(script.Parent.VFXObjectPool)
return function()
    local pool = Pool.new(1, function() return Instance.new("Part") end, function(i)
        (i :: Part).Transparency = 0
    end)
    local a = assert(pool.Acquire()); assert(pool.Acquire() == nil)
    local p = a.object :: Part; p.Transparency = 1
    a.release(); a.release(); assert(not a.valid())
    local b = assert(pool.Acquire()); assert(b.object == p and p.Transparency == 0)
    a.release(); assert(b.valid()); assert(pool.Acquire() == nil)
    pool.Destroy(); b.release(); assert(not b.valid()); assert(pool.Acquire() == nil)
    local n, f = pool.Stats(); assert(n == 0 and f == 0)
    local broken = Pool.new(1, function() return Instance.new("Part") end, function() error("reset failure") end)
    assert(broken.Acquire()).release(); local count = broken.Stats(); assert(count == 0)
    broken.Destroy()
end
