--!strict
local RunService = game:GetService("RunService")
local Projectile = {}
export type Config = {origin: Vector3, target: Vector3, duration: number?, color: Color3?, low: boolean?, texture: string?, onArrival: ((Vector3) -> ())?}
local Budget = require(script.Parent.VFXBudget)
local Scheduler = require(script.Parent.VFXScheduler)
local active = 0
local function makeTrail(root: Part, width: number, color: Color3, lifetime: number, texture: string?): Trail
 local a = Instance.new("Attachment"); a.Position = Vector3.new(-width/2,0,0); a.Parent = root
 local b = Instance.new("Attachment"); b.Position = Vector3.new(width/2,0,0); b.Parent = root
 local t = Instance.new("Trail")
 t.Attachment0 = a; t.Attachment1 = b; t.FaceCamera = true
 t.Color = ColorSequence.new(color); t.LightEmission = 1; t.LightInfluence = 0
 t.Lifetime = lifetime; t.MaxLength = 45; t.MinLength = 0.1
 t.WidthScale = NumberSequence.new(1,0)
 t.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,0.12), NumberSequenceKeypoint.new(0.65,0.4), NumberSequenceKeypoint.new(1,1)})
 if texture and texture ~= "" then t.Texture = texture; t.TextureMode = Enum.TextureMode.Stretch end
 t.Parent = root
 return t
end
function Projectile.Play(c: Config): (() -> ())?
 assert(RunService:IsClient(), "Client VFX only")
 c = table.clone(c)
 local distance = (c.target-c.origin).Magnitude
 if distance ~= distance or distance < 0.01 or distance > 2000 or active >= 16 then return nil end
 local duration = c.duration or 0.45
 if duration ~= duration or duration <= 0 or duration > 10 then return nil end
 local camera = workspace.CurrentCamera
 if camera and math.min((camera.CFrame.Position-c.origin).Magnitude,(camera.CFrame.Position-c.target).Magnitude) > 180 and distance < 100 then return nil end
 local color = c.color or Color3.fromRGB(35,150,255)
 local release = Budget.Reserve({parts=1, beams=0, particles=0, lights=0, trails=if c.low then 1 else 2})
 if not release then return nil end
 local root = Instance.new("Part")
 local tail = if c.low then 0.12 else 0.24
 local trails: {Trail} = {}
 local cancelled, arrived, cleaned = false, false, false
 active += 1
 local function cleanup()
  if cleaned then return end
  cleaned = true
  active -= 1
  root:Destroy()
  release()
 end
 local ok, err = pcall(function()
  root.Name = "LocalEnergyProjectile"; root.Shape = Enum.PartType.Ball; root.Size = Vector3.one * 0.65
  root.Material = Enum.Material.Neon; root.Color = Color3.new(0.85,0.97,1)
  root.Anchored = true; root.CanCollide = false; root.CanTouch = false; root.CanQuery = false; root.CastShadow = false
  root.CFrame = CFrame.lookAt(c.origin,c.target)
  table.insert(trails,makeTrail(root,0.45,Color3.new(0.85,0.97,1),tail,nil))
  if not c.low then table.insert(trails,makeTrail(root,1.3,color,tail,c.texture)) end
  root.Parent = workspace
 end)
 if not ok then cleanup(); warn(err); return nil end
 local cancel = Scheduler.Add({duration=duration+tail, hz=60,
  update=function(age, _dt)
   if not root.Parent then error("Projectile removed") end
   if arrived then return end
   local p = c.origin:Lerp(c.target, math.clamp(age/duration,0,1))
   root.CFrame = CFrame.lookAt(p,p+(c.target-c.origin).Unit)
   if age >= duration then
    arrived = true; root.Transparency = 1
    for _, trail in trails do trail.Enabled = false end
    local cb = c.onArrival
    local target = c.target
    if cb then task.defer(function() if not cancelled then cb(target) end end) end
   end
  end,
  cleanup=function(reason)
   if reason ~= "finished" then cancelled = true end
   cleanup()
  end,
 })
 if not cancel then cleanup(); return nil end
 return function() cancelled = true; cancel() end
end
return Projectile
