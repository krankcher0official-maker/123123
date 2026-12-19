--!strict
-- Client-only bounded burst pool and shared scheduler. No yielding callbacks.
local RunService = game:GetService("RunService")
assert(RunService:IsClient(), "Client only")
local M = {}
type Slot = {part: Part, emitter: ParticleEmitter, untilTime: number, count: number, generation: number}
local slots: {Slot} = {}
local connection: RBXScriptConnection? = nil
local quality = 1
local average = 1/60
local slow, fast = 0, 0
local reserved = 0
local CAP = 12
local function release(s: Slot)
    if s.count == 0 then return end
    reserved -= s.count
    s.count = 0
    s.emitter:Clear()
    s.part.Parent = nil
end
local function tick(dt: number)
    debug.profilebegin("AnimeVFX/Budget")
    average += (dt-average)*math.min(dt*3,1)
    if average > 1/28 then
        slow += dt; fast = 0
    elseif average < 1/45 then
        fast += dt; slow = 0
    else
        slow = 0; fast = 0
    end
    if slow >= 1 then quality = 0; slow = 0 end
    if fast >= 5 then quality = 1; fast = 0 end
    local now = os.clock()
    for _, s in slots do
        if s.count > 0 and now >= s.untilTime then release(s) end
    end
    debug.profileend()
end
function M.Play(position: Vector3, texture: string, color: Color3, requested: number): (() -> ())?
    if requested ~= requested or requested <= 0 or requested == math.huge then return nil end
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local distance = (camera.CFrame.Position-position).Magnitude
    if distance > 150 then return nil end
    local low = quality == 0 or distance > 65
    local count = math.min(math.floor(requested), if low then 12 else 32, (if low then 96 else 240)-reserved)
    if count <= 0 then return nil end
    local slot: Slot? = nil
    for _, s in slots do if s.count == 0 then slot = s; break end end
    if not slot then
        if #slots >= CAP then return nil end
        local part = Instance.new("Part")
        part.Name = "PooledVFX"; part.Size = Vector3.one
        part.Anchored = true; part.CanCollide = false; part.CanTouch = false; part.CanQuery = false
        part.Transparency = 1; part.CastShadow = false
        local emitter = Instance.new("ParticleEmitter")
        emitter.Enabled = false; emitter.Rate = 0
        emitter.Lifetime = NumberRange.new(0.35,0.6)
        emitter.Speed = NumberRange.new(8,15)
        emitter.SpreadAngle = Vector2.new(180,180)
        emitter.Size = NumberSequence.new(0.6,0)
        emitter.Transparency = NumberSequence.new(0,1)
        emitter.LightEmission = 1; emitter.Parent = part
        slot = {part=part, emitter=emitter, untilTime=0, count=0, generation=0}
        table.insert(slots,slot)
    end
    local s: Slot = slot
    s.generation += 1
    local generation = s.generation
    s.part.Position = position
    s.emitter.Texture = texture; s.emitter.Color = ColorSequence.new(color)
    s.part.Parent = workspace
    s.count = count; reserved += count; s.untilTime = os.clock()+0.65
    s.emitter:Emit(count)
    if not connection then connection = RunService.Heartbeat:Connect(tick) end
    return function()
        if s.generation == generation then release(s) end
    end
end
function M.Stats(): (number, number, number)
    return reserved, #slots, quality
end
function M.Destroy()
    if connection then connection:Disconnect(); connection = nil end
    for _, s in slots do release(s); s.part:Destroy() end
    table.clear(slots); reserved = 0; quality = 1; average = 1/60; slow = 0; fast = 0
end
return M
