--!strict
local Budget = require(script.Parent.VFXBudget)
local Scheduler = require(script.Parent.VFXScheduler)
local Pool = require(script.Parent.VFXObjectPool)
-- A complete beam rig is leased as one unit; no external attachments.
local function factory(): Instance
    local p = Instance.new("Part")
    p.Name = "PooledBeam"; p.Anchored = true; p.Transparency = 1
    p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
    local a = Instance.new("Attachment", p); a.Name = "Start"
    local b = Instance.new("Attachment", p); b.Name = "End"
    local beam = Instance.new("Beam", p); beam.Name = "Ribbon"
    beam.Attachment0 = a; beam.Attachment1 = b; beam.Enabled = false
    return p
end
local function reset(root: Instance)
    local p = root :: Part
    local a = p.Start :: Attachment
    local b = p.End :: Attachment
    local beam = p.Ribbon :: Beam
    beam.Enabled = false; beam.Color = ColorSequence.new(Color3.new(1,1,1))
    beam.Width0 = 0.2; beam.Width1 = 0.2
    a.CFrame = CFrame.identity; b.CFrame = CFrame.identity; p.CFrame = CFrame.identity
end
local pool = Pool.new(12, function() local p = factory(); reset(p); return p end, reset)
local M = {}
local running: {[() -> ()]: boolean} = {}
function M.Play(origin: Vector3, target: Vector3, color: Color3): (() -> ())?
    local release = Budget.Reserve({parts=1,beams=1,particles=0,lights=0})
    if not release then return nil end
    local acquired, lease = pcall(pool.Acquire)
    if not acquired or not lease then release(); return nil end
    local ok, err = pcall(function()
        local p = lease.object :: Part
        p.Position = origin
        local endpoint = p.End :: Attachment
        endpoint.Position = target - origin
        local beam = p.Ribbon :: Beam
        beam.Color = ColorSequence.new(color); beam.Enabled = true
        p.Parent = workspace
    end)
    if not ok then lease.release(); release(); warn(err); return nil end
    local stop: (() -> ())? = nil
    local function cleanup()
        if stop then running[stop] = nil end
        lease.release(); release()
    end
    stop = Scheduler.Add({duration=0.25,hz=30,update=function() end,cleanup=cleanup})
    if not stop then cleanup(); return nil end
    running[stop] = true
    return stop
end
function M.Destroy()
    for stop in table.clone(running) do stop() end
    pool.Destroy()
end
return M
