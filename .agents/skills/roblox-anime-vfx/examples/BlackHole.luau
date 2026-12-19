--!strict
-- Client-only stylized black hole; no physics or damage.
local RunService = game:GetService("RunService")
local BlackHole = {}
export type Config = { center: Vector3, radius: number?, duration: number?, low: boolean?, color: Color3?, seed: number? }
type Mote = { part: Part, phase: number, offset: number, height: number }
type Effect = { folder: Folder, core: Part, disk: Part, motes: {Mote}, beams: {Beam}, center: Vector3, radius: number, duration: number, age: number, tick: number, low: boolean }
local active: {Effect} = {}
local connection: RBXScriptConnection? = nil
local function part(parent: Instance, color: Color3, material: Enum.Material): Part
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Color = color
    p.Material = material
    p.Parent = parent
    return p
end
local function remove(e: Effect)
    local i = table.find(active, e)
    if i then table.remove(active, i) end
    e.folder:Destroy()
    if #active == 0 and connection then
        connection:Disconnect()
        connection = nil
    end
end
local function update(dt: number)
    for i = #active, 1, -1 do
        local e = active[i]
        e.age += dt
        local camera = workspace.CurrentCamera
        if e.age >= e.duration or not e.folder.Parent or (camera and (camera.CFrame.Position-e.center).Magnitude > 180) then
            remove(e)
            continue
        end
        e.tick += dt
        if e.tick < (if e.low then 1/15 else 1/30) then continue end
        e.tick = 0
        local t = e.age
        local envelope = math.min(1, t/0.25, (e.duration-t)/0.4)
        local r = e.radius
        local scale = math.max(0.01, envelope)
        e.core.Size = Vector3.one * r * 1.15 * scale
        e.core.Transparency = 1-envelope
        e.disk.CFrame = CFrame.new(e.center) * CFrame.Angles(0, t*0.8, 0) * CFrame.Angles(0,0,0.22) * CFrame.Angles(0,t*1.6,0)
        for _, b in e.beams do
            b.Width0 = r*0.22*scale
            b.Width1 = b.Width0
            b.Transparency = NumberSequence.new(1-envelope*0.85)
        end
        for _, m in e.motes do
            local u = (t*0.65+m.offset)%1
            local distance = r*(2.5-1.85*u)
            local angle = m.phase + t*2 + u*u*5
            local pos = Vector3.new(math.cos(angle)*distance, m.height*(1-u)*r, math.sin(angle)*distance)
            m.part.Position = e.disk.CFrame:PointToWorldSpace(pos)
            m.part.Transparency = 1-envelope*math.min(1,u*8,(1-u)*8)
        end
    end
end
function BlackHole.Play(config: Config): (() -> ())?
    assert(RunService:IsClient(), "BlackHole is client-only")
    if #active >= 4 then return nil end
    local r = math.clamp(config.radius or 5, 1, 18)
    local duration = math.clamp(config.duration or 3, 0.8, 12)
    local camera = workspace.CurrentCamera
    if not camera or (camera.CFrame.Position-config.center).Magnitude > 180 then return nil end
    local low = config.low == true
    local color = config.color or Color3.fromRGB(155,65,255)
    local folder = Instance.new("Folder")
    folder.Name = "LocalBlackHoleVFX"
    folder.Parent = workspace
    local core = part(folder, Color3.new(0,0,0), Enum.Material.SmoothPlastic)
    core.Shape = Enum.PartType.Ball
    core.Size = Vector3.one*0.01
    core.Position = config.center
    core.Transparency = 1
    local disk = part(folder, color, Enum.Material.SmoothPlastic)
    disk.Transparency = 1
    disk.Size = Vector3.one*0.01
    disk.CFrame = CFrame.new(config.center)
    local beams: {Beam} = {}
    local count = if low then 8 else 16
    local nodes: {Attachment} = {}
    for i = 1,count do
        local a = Instance.new("Attachment")
        local angle = (i-1)*2*math.pi/count
        a.Position = Vector3.new(math.cos(angle)*r*1.3,0,math.sin(angle)*r*1.3)
        a.Parent = disk
        nodes[i] = a
    end
    for i = 1,count do
        local b = Instance.new("Beam")
        b.Attachment0 = nodes[i]
        b.Attachment1 = nodes[i%count+1]
        b.FaceCamera = true
        b.Color = ColorSequence.new(color)
        b.LightEmission = 1
        b.LightInfluence = 0
        b.Width0 = 0.01
        b.Width1 = 0.01
        b.Transparency = NumberSequence.new(1)
        b.Parent = disk
        table.insert(beams,b)
    end
    local rng = Random.new(config.seed or 42)
    local motes: {Mote} = {}
    for i = 1,(if low then 8 else 20) do
        local p = part(folder,color,Enum.Material.Neon)
        p.Shape = Enum.PartType.Ball
        p.Size = Vector3.one*r*0.065
        p.Position = config.center
        p.Transparency = 1
        table.insert(motes,{part=p,phase=rng:NextNumber(0,2*math.pi),offset=rng:NextNumber(),height=rng:NextNumber(-0.7,0.7)})
    end
    local e: Effect = {folder=folder,core=core,disk=disk,motes=motes,beams=beams,center=config.center,radius=r,duration=duration,age=0,tick=1,low=low}
    table.insert(active,e)
    if not connection then connection = RunService.Heartbeat:Connect(update) end
    return function() if table.find(active,e) then remove(e) end end
end
return BlackHole
