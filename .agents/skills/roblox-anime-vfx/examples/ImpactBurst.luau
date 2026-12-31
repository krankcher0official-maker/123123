--!strict
-- Client-only impact prototype. Supply an approved flat ring MeshPart (XZ plane).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Budget = require(script.Parent.VFXBudget)
local Scheduler = require(script.Parent.VFXScheduler)
local Pool = require(script.Parent.VFXObjectPool)
local Contact = require(script.Parent.DebrisContact)
local Impact = {}
local debrisPool = Pool.new(96, function() return Instance.new("Part") end, function(item)
    local p = item :: Part
    p.Transparency = 1
end)
local active = 0
export type Options = {position: Vector3, normal: Vector3, ring: MeshPart,
    color: Color3, scale: number?, low: boolean?, seed: number?, sparkTexture: string?, collisionParams: RaycastParams?}
function Impact.Play(o: Options): (() -> ())?
    assert(RunService:IsClient(), "Client VFX only")
    local camera = workspace.CurrentCamera
    if not camera or active >= 8 or (camera.CFrame.Position-o.position).Magnitude > 180 then return nil end
    local s = math.clamp(o.scale or 1, 0.5, 6)
    local n = if o.normal.Magnitude > 0.001 then o.normal.Unit else Vector3.yAxis
    local axis = if math.abs(n:Dot(Vector3.xAxis)) < 0.95 then Vector3.xAxis else Vector3.zAxis
    local right = (axis-n*axis:Dot(n)).Unit
    local frame = CFrame.fromMatrix(o.position+n*0.08,right,n,right:Cross(n))
    if not o.ring.Archivable then return nil end
    local sparks = o.sparkTexture ~= nil and o.sparkTexture ~= ""
    local release = Budget.Reserve({parts=(if o.low then 6 else 14)+(if sparks then 1 else 0), beams=0, particles=if sparks then (if o.low then 8 else 20) else 0, lights=0})
    if not release then return nil end
    local leases: {Pool.Lease} = {}
    local folder = Instance.new("Folder")
    folder.Name = "LocalImpactVFX"
    folder.Parent = workspace
    active += 1
    local stopped = false
    local function stop()
        if stopped then return end
        stopped = true
        active -= 1
        for _, lease in leases do lease.release() end
        folder:Destroy()
        release()
    end
    local function part(p: BasePart)
        p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
        p.CastShadow = false; p.Parent = folder
    end
    local debris: { {p: Part, v: Vector3, size: Vector3, spin: Vector3, pos: Vector3, bounces: number, frozen: boolean} } = {}
    local ok, err = pcall(function()
    for i=1,(if o.low then 1 else 2) do
        local ring = o.ring:Clone()
        for _, child in ring:GetChildren() do child:Destroy() end
        ring.Material = Enum.Material.Neon; ring.Color = o.color
        ring.CFrame = frame * CFrame.new(0,i*0.035,0)
        ring.Size = Vector3.new(2*s,0.12*s,2*s)
        ring.Transparency = if i==1 then 0.15 else 0.45
        part(ring)
        local diameter = (if i==1 then 18 else 27)*s
        TweenService:Create(ring,TweenInfo.new(0.42+i*0.08,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
            Size=Vector3.new(diameter,0.12*s,diameter),Transparency=1}):Play()
    end
    local rng = Random.new(o.seed or 0)
    for i=1,(if o.low then 5 else 12) do
        local a = rng:NextNumber(0,math.pi*2)
        local direction = right*math.cos(a)+right:Cross(n)*math.sin(a)
        local lease = debrisPool.Acquire()
        assert(lease, "Debris pool exhausted")
        table.insert(leases, lease)
        local p = lease.object :: Part
        p.Transparency = 0
        local size = Vector3.new(0.5,0.35,0.65)*s*rng:NextNumber(0.5,1.3)
        local spawn = if o.collisionParams then o.position + n*(size.Magnitude*0.5+0.08) else frame.Position
        p.Size=size; p.Position=spawn; p.Color=Color3.fromRGB(100,96,92); p.Material=Enum.Material.Slate
        part(p)
        table.insert(debris,{p=p,v=(direction*rng:NextNumber(9,17)+n*rng:NextNumber(10,18))*math.sqrt(s),size=size,pos=spawn,bounces=0,frozen=false,spin=Vector3.new(rng:NextNumber(-5,5),rng:NextNumber(-5,5),rng:NextNumber(-5,5))})
    end
    if o.sparkTexture and o.sparkTexture ~= "" then
        local anchor=Instance.new("Part"); anchor.Size=Vector3.one*0.1; anchor.Transparency=1; anchor.CFrame=frame; part(anchor)
        local attachment=Instance.new("Attachment"); attachment.Parent=anchor
        local e=Instance.new("ParticleEmitter"); e.Enabled=false; e.Texture=o.sparkTexture
        e.Color=ColorSequence.new(o.color); e.LightEmission=1; e.Lifetime=NumberRange.new(0.18,0.45)
        e.Speed=NumberRange.new(12,24); e.SpreadAngle=Vector2.new(75,75); e.EmissionDirection=Enum.NormalId.Top
        e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5*s),NumberSequenceKeypoint.new(1,0)})
        e.Parent=attachment; e:Emit(if o.low then 8 else 20)
    end
    end)
    if not ok then stop(); warn("Impact setup failed", err); return nil end
    local cancel: (() -> ())? = nil
    local accumulator = 0
    local fixed = 1/(if o.low then 15 else 30)
    cancel = Scheduler.Add({duration=0.85, hz=if o.low then 15 else 30,
        update=function(elapsed, dt)
        if not folder:IsDescendantOf(workspace) then if cancel then cancel() end; return end
        local params = o.collisionParams
        accumulator = math.min(accumulator + dt, fixed*2)
        local steps = math.floor(accumulator/fixed + 1e-6)
        accumulator = math.max(0, accumulator - steps*fixed)
        for _,d in debris do
            local t=elapsed
            if params then
                for _=1,steps do
                    if d.frozen then break end
                    if not Scheduler.TryQuery() then d.frozen=true; break end
                    d.v -= Vector3.yAxis*70*fixed
                    local pos, vel, hit = Contact.Step(workspace,d.pos,d.v,fixed,d.size.Magnitude*0.5,params,0.35,0.3)
                    d.pos=pos; d.v=vel
                    if hit then
                        d.bounces += 1
                        if d.bounces >= (if o.low then 1 else 3) or vel.Magnitude < 2 then d.frozen=true end
                    end
                end
            end
            local pos = if params then d.pos else frame.Position+d.v*t-Vector3.yAxis*35*t*t
            d.p.CFrame=CFrame.new(pos)*CFrame.Angles(d.spin.X*t,d.spin.Y*t,d.spin.Z*t)
            d.p.Transparency=math.clamp((t-0.35)/0.45,0,1)
        end
        end, cleanup=function() stop() end})
    if not cancel then stop(); return nil end
    return cancel
end
return Impact
