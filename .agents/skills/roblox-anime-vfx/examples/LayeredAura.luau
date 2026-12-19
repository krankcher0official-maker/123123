--!strict
local RunService = game:GetService("RunService")
local Aura = {}
export type Config = {flame: string, spark: string, color: Color3, duration: number?, lowQuality: boolean?}
export type Handle = {Stop: () -> (), Destroy: () -> ()}
type Entry = {root: BasePart, attachment: Attachment, core: ParticleEmitter, shell: ParticleEmitter, sparks: ParticleEmitter, start: number, duration: number, low: boolean, stopped: number?, burst: boolean}
local active: {Entry} = {}
local connection: RBXScriptConnection? = nil
local function remove(e: Entry)
 local i = table.find(active,e)
 if i then table.remove(active,i) end
 e.attachment:Destroy()
 if #active == 0 and connection then connection:Disconnect(); connection = nil end
end
local function stop(e: Entry)
 if e.stopped then return end
 e.stopped = os.clock()
 for _, p in {e.core,e.shell,e.sparks} do p.Enabled = false end
end
local function emitter(parent: Attachment, texture: string, color: Color3, size: number, locked: boolean): ParticleEmitter
 local p = Instance.new("ParticleEmitter")
 p.Enabled = false
 p.Texture = texture
 p.Color = ColorSequence.new(color)
 p.LightEmission = if locked then 0.65 else 1
 p.LightInfluence = 0
 p.LockedToPart = locked
 p.Lifetime = NumberRange.new(0.35,0.65)
 p.Speed = if locked then NumberRange.new(1,3) else NumberRange.new(5,9)
 p.EmissionDirection = Enum.NormalId.Top
 p.SpreadAngle = if locked then Vector2.new(12,12) else Vector2.new(55,55)
 p.Orientation = if locked then Enum.ParticleOrientation.FacingCameraWorldUp else Enum.ParticleOrientation.VelocityParallel
 p.Size = NumberSequence.new({NumberSequenceKeypoint.new(0,size*0.4),NumberSequenceKeypoint.new(0.25,size),NumberSequenceKeypoint.new(1,0)})
 p.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0.85),NumberSequenceKeypoint.new(0.2,0.25),NumberSequenceKeypoint.new(1,1)})
 p.Parent = parent
 return p
end
local function update()
 local now = os.clock()
 local camera = workspace.CurrentCamera
 for i = #active,1,-1 do
  local e = active[i]
  if not e.root:IsDescendantOf(workspace) or e.attachment.Parent ~= e.root then remove(e); continue end
  local age = now-e.start
  if age >= e.duration then stop(e) end
  local stopped = e.stopped
  if stopped then
   if now-stopped >= 0.7 then remove(e) end
   continue
  end
  local d = if camera then (camera.CFrame.Position-e.root.Position).Magnitude else math.huge
  local visible = d < 120
  local near = d < 55 and not e.low
  local charge = math.clamp(age/0.35,0,1)
  local decay = math.clamp((e.duration-age)/0.3,0,1)
  local pulse = (0.85+0.15*math.sin(age*10))*charge*decay
  e.core.Rate = (if near then 24 else 10)*pulse
  e.shell.Rate = 14*pulse
  e.sparks.Rate = (if near then 12 else 4)*pulse
  e.core.Enabled = visible
  e.shell.Enabled = visible and near
  e.sparks.Enabled = visible
  if age >= 0.35 and not e.burst then
   e.burst = true
   if visible then e.sparks:Emit(if near then 12 else 5) end
  end
 end
end
function Aura.Start(root: BasePart, config: Config): Handle?
 assert(RunService:IsClient(),"Visual-only client module")
 if not root:IsDescendantOf(workspace) or #active >= 12 then return nil end
 for _, e in active do if e.root == root then return nil end end
 assert(config.flame ~= "" and config.spark ~= "", "Approved texture IDs required")
 local a = Instance.new("Attachment")
 a.Name = "LayeredAuraVFX"
 a.Position = Vector3.new(0,-1.5,0)
 a.Parent = root
 local core = emitter(a,config.flame,config.color:Lerp(Color3.new(1,1,1),0.65),3.2,true)
 local shell = emitter(a,config.flame,config.color,5.2,true)
 shell.ZOffset = -0.5
 shell.LightEmission = 0.35
 local sparks = emitter(a,config.spark,config.color,0.45,false)
 sparks.Acceleration = Vector3.new(0,5,0)
 local e: Entry = {root=root,attachment=a,core=core,shell=shell,sparks=sparks,start=os.clock(),duration=math.clamp(config.duration or 5,0.8,30),low=config.lowQuality == true,burst=false}
 table.insert(active,e)
 if not connection then
  local elapsed = 0
  connection = RunService.Heartbeat:Connect(function(dt)
   elapsed += dt
   if elapsed >= 0.1 then elapsed = 0; update() end
  end)
 end
 return {Stop=function() if table.find(active,e) then stop(e) end end,Destroy=function() if table.find(active,e) then remove(e) end end}
end
return Aura
