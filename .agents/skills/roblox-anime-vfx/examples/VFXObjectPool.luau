--!strict
-- Client-only bounded pool. Factory and reset must not yield or reenter.
local Pool = {}
export type Lease = {object: Instance, release: () -> (), valid: () -> boolean}
function Pool.new(capacity: number, factory: () -> Instance, reset: (Instance) -> ())
    assert(capacity >= 1 and capacity <= 256 and capacity % 1 == 0)
    local free: {Instance} = {}
    local active: {[Instance]: number} = {}
    local total, generation = 0, 0
    local closed = false
    local api = {}
    function api.Acquire(): Lease?
        if closed then return nil end
        local object = table.remove(free)
        if not object then
            if total >= capacity then return nil end
            object = factory()
            total += 1
        end
        local item = object :: Instance
        generation += 1
        local token = generation
        active[item] = token
        local function valid(): boolean
            return not closed and active[item] == token
        end
        local function release()
            if not valid() then return end
            active[item] = nil
            local ok, err = pcall(function()
                item.Parent = nil
                reset(item)
                assert(item.Parent == nil, "Reset must leave root detached")
            end)
            if ok then
                table.insert(free, item)
            else
                item:Destroy()
                total -= 1
                warn("VFX pool discarded object", err)
            end
        end
        return {object = item, release = release, valid = valid}
    end
    function api.Stats(): (number, number)
        return total, #free
    end
    function api.Destroy()
        if closed then return end
        closed = true
        for item in active do item:Destroy() end
        for _, item in free do item:Destroy() end
        table.clear(active); table.clear(free); total = 0
    end
    return api
end
return Pool
