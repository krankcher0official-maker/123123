--!strict
-- Client-only authored gravity choreography; no gameplay physics.
local RunService = game:GetService("RunService")
local GravityField = {}
export type Config = { center: Vector3, radius: number?, duration: number?, low: boolean?, seed: number?, color: Color3? }
type Rock = { part: Part, angle: number, radius: number, height: number, spin: Vector3 }
type Effect = { folder: Folder, rocks: {Rock}, center: Vector3, duration: number, age: number, low: boolean, last: number }
local active: {Effect} = {}
local connection: RBXScriptConnection? = nil
local function smooth(x: number): number
    x = math.clamp(x, 0, 1)
    return x*x*(3-2*x)
end
local function finite(x: number): boolean
    return x == x and math.abs(x) < math.huge
end
local function stop(e: Effect)
    local i = table.find(active, e)
    if i == nil then return end
    table.remove(active, i)
    e.folder:Destroy()
    if #active == 0 then
        local c = connection
        connection = nil
        if c then c:Disconnect() end
    end
end
local function update(e: Effect)
    local u = e.age/e.duration
    local lift = smooth(u/0.25)
    local collapse = smooth((u-0.65)/0.35)
    local orbit = math.max(0, u-0.15)
    for _, rock in e.rocks do
        local a = rock.angle + 5*orbit + 7*collapse*collapse
        local r = rock.radius*(1-0.95*collapse)
        local y = rock.height*lift*(1-collapse) + 1.5*collapse
        local p = e.center + Vector3.new(math.cos(a)*r,y,math.sin(a)*r)
        rock.part.CFrame = CFrame.new(p)*CFrame.Angles(rock.spin.X*e.age,rock.spin.Y*e.age,rock.spin.Z*e.age)
        rock.part.Transparency = math.max(1-smooth(u/0.08),smooth((u-0.85)/0.15))
    end
end
local function tick(dt: number)
    for i = #active, 1, -1 do
        local e = active[i]
        e.age += dt
        local camera = workspace.CurrentCamera
        if e.age >= e.duration or e.folder.Parent == nil or (camera and (camera.CFrame.Position-e.center).Magnitude > 220) then
            stop(e)
        elseif e.age-e.last >= (if e.low then 1/15 else 1/30) then
            e.last = e.age
            update(e)
        end
    end
end
function GravityField.Play(config: Config): (() -> ())?
    assert(RunService:IsClient(), "GravityField is client-only")
    local center = config.center
    local radius = config.radius or 12
    local duration = config.duration or 2.8
    if not (finite(center.X) and finite(center.Y) and finite(center.Z) and finite(radius) and finite(duration)) then return nil end
    radius = math.clamp(radius, 3, 35)
    duration = math.clamp(duration, 0.5, 8)
    local camera = workspace.CurrentCamera
    if #active >= 4 or not camera or (camera.CFrame.Position-center).Magnitude > 180 then return nil end
    local low = config.low == true
    local rng = Random.new(config.seed or 42)
    local folder = Instance.new("Folder")
    folder.Name = "GravityFieldVFX"
    local rocks: {Rock} = {}
    for i = 1, (if low then 8 else 20) do
        local p = Instance.new("Part")
        p.Name = "VisualDebris"
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = false
        p.Material = Enum.Material.Slate
        p.Color = config.color or Color3.fromRGB(90,75,110)
        local s = rng:NextNumber(0.35,1.1)
        p.Size = Vector3.new(s,s*0.65,s*0.8)
        p.Parent = folder
        table.insert(rocks,{part=p,angle=i*2.399,radius=radius*rng:NextNumber(0.55,1),height=radius*rng:NextNumber(0.2,0.65),spin=Vector3.new(rng:NextNumber(-2,2),rng:NextNumber(-2,2),rng:NextNumber(-2,2))})
    end
    local e: Effect = {folder=folder,rocks=rocks,center=center,duration=duration,age=0,low=low,last=0}
    update(e)
    folder.Parent = workspace
    table.insert(active,e)
    if not connection then connection = RunService.Heartbeat:Connect(tick) end
    return function() stop(e) end
end
return GravityField
