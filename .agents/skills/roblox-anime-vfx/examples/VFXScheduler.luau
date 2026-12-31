--!strict
local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "Client only")
local M = {}
export type Reason = "finished" | "cancelled" | "error"
export type Job = {duration: number, hz: number, update: (number, number) -> (), cleanup: (Reason) -> ()}
type Entry = {job: Job, age: number, last: number, alive: boolean}
local active: {Entry} = {}
local connection: RBXScriptConnection? = nil
local stepping = false
local queriesLeft = 0
-- Shared cosmetic query cap per scheduler Heartbeat; not a measured device budget.
function M.TryQuery(): boolean
    if not stepping or queriesLeft <= 0 then return false end
    queriesLeft -= 1
    return true
end
local function idle()
    if #active == 0 and connection then connection:Disconnect(); connection = nil end
end
local function finish(e: Entry, reason: Reason)
    if not e.alive then return end
    e.alive = false
    local i = table.find(active, e)
    if i then table.remove(active, i) end
    idle()
    local ok, err = pcall(e.job.cleanup, reason)
    if not ok then warn("VFX cleanup failed", err) end
end
local function step(dt: number)
    if stepping then return end
    stepping = true
    queriesLeft = 48
    debug.profilebegin("VFXScheduler")
    -- Snapshot permits callbacks to cancel other jobs or enqueue new ones.
    for _, e in table.clone(active) do
        if not e.alive then continue end
        e.age = math.min(e.age + dt, e.job.duration)
        local elapsed = e.age - e.last
        if elapsed >= 1/e.job.hz or e.age >= e.job.duration then
            e.last = e.age
            local ok, err = pcall(e.job.update, e.age, elapsed)
            if not ok then warn("VFX update failed", err); finish(e, "error")
            elseif e.age >= e.job.duration then finish(e, "finished") end
        end
    end
    debug.profileend()
    stepping = false
end
function M.Add(job: Job): (() -> ())?
    if not (job.duration > 0 and job.duration <= 60 and job.hz >= 1 and job.hz <= 120) or #active >= 64 then return nil end
    local e: Entry = {job=table.clone(job), age=0, last=0, alive=true}
    table.insert(active,e)
    if not connection then connection = RunService.Heartbeat:Connect(step) end
    return function() finish(e, "cancelled") end
end
function M.Count(): number return #active end
return M
