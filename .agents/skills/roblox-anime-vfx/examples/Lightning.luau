--!strict
-- Client-only, bounded transient lightning. Prototype; no asset required.
local RunService = game:GetService("RunService")
local Budget = require(script.Parent.VFXBudget)
local Scheduler = require(script.Parent.VFXScheduler)
local Lightning = {}
local active = 0
local MAX_ACTIVE = 8
export type Handle = { Destroy: () -> () }
export type Config = { low: boolean?, duration: number?, seed: number?, color: Color3? }
function Lightning.Play(a: Attachment, b: Attachment, config: Config?): Handle?
 assert(RunService:IsClient(), "Client only")
 if active >= MAX_ACTIVE or not a:IsDescendantOf(workspace) or not b:IsDescendantOf(workspace) then return nil end
 local cfg: Config = config or {}
 local low = cfg.low == true
 local n = if low then 6 else 12
 local branchCount = if low then 0 else 2
 local duration = math.clamp(cfg.duration or 0.4, 0.1, 2)
 local rng = Random.new(cfg.seed or 12345)
 local release = Budget.Reserve({parts=1, beams=n*(if low then 1 else 2)+branchCount, particles=0, lights=0})
 if not release then return nil end
 local root = Instance.new("Part")
 root.Name = "LocalLightning"
 root.Anchored = true
 root.CanCollide = false
 root.CanTouch = false
 root.CanQuery = false
 root.Transparency = 1
 root.Size = Vector3.one
 root.Parent = workspace
 local function node(): Attachment
  local p = Instance.new("Attachment")
  p.Parent = root
  return p
 end
 local nodes: {Attachment} = {}
 local beams: {Beam} = {}
 local widths: {number} = {}
 local function beam(p: Attachment, q: Attachment, width: number, color: Color3, offset: number)
  local v = Instance.new("Beam")
  v.Attachment0 = p; v.Attachment1 = q
  v.FaceCamera = true; v.Segments = 1
  v.Color = ColorSequence.new(color)
  v.LightEmission = 1; v.LightInfluence = 0
  v.Width0 = width; v.Width1 = width
  v.ZOffset = offset
  v.Parent = root
  table.insert(beams, v); table.insert(widths, width)
 end
 local color = cfg.color or Color3.fromRGB(35, 130, 255)
 for i = 1, n + 1 do nodes[i] = node() end
 for i = 1, n do
  if not low then beam(nodes[i], nodes[i+1], 0.24, color, 0) end
  beam(nodes[i], nodes[i+1], 0.07, color:Lerp(Color3.new(1,1,1), 0.8), 0.01)
 end
 local branches: {Attachment} = {}
 for i = 1, branchCount do
  local p = node(); branches[i] = p
  beam(nodes[math.floor(n*i/3)+1], p, 0.045, color, 0)
 end
 local offsets: {Vector2} = {}
 local function regenerate()
  for i = 2, n do offsets[i] = Vector2.new(rng:NextNumber(-1,1), rng:NextNumber(-1,1)) end
 end
 regenerate()
 local elapsed, tickTime = 0, 0
 local dead = false
 local cancel: (() -> ())? = nil
 active += 1
 local function destroy()
  if dead then return end
  dead = true; active -= 1
  root:Destroy()
  release()
  if cancel then cancel() end
 end
 local function update(dt: number)
  elapsed += dt; tickTime += dt
  if elapsed >= duration or not root:IsDescendantOf(workspace) or not a:IsDescendantOf(workspace) or not b:IsDescendantOf(workspace) then destroy(); return end
  local start, finish = a.WorldPosition, b.WorldPosition
  local delta = finish - start
  local length = delta.Magnitude
  local camera = workspace.CurrentCamera
  if length < 0.01 or length > 100 or (camera and (camera.CFrame.Position - (start+finish)*0.5).Magnitude > 150) then destroy(); return end
  if tickTime >= 0.075 then tickTime %= 0.075; regenerate() end
  local axis = delta.Unit
  local helper = if math.abs(axis.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
  local u = axis:Cross(helper).Unit
  local v = axis:Cross(u).Unit
  local amplitude = math.min(length * 0.13, 2.5)
  nodes[1].WorldPosition = start; nodes[n+1].WorldPosition = finish
  for i = 2, n do
   local t = (i-1)/n
   local o = offsets[i]
   nodes[i].WorldPosition = start:Lerp(finish,t) + (u*o.X+v*o.Y)*amplitude*math.sin(math.pi*t)
  end
  for i,p in branches do
   local index = math.floor(n*i/3)+1
   p.WorldPosition = nodes[index].WorldPosition + u*amplitude*(if i==1 then 1 else -1) + axis*amplitude*0.5
  end
  local fade = math.clamp((elapsed/duration-0.55)/0.45,0,1)
  for i, item in beams do
   item.Width0 = widths[i]*(1-fade*0.8); item.Width1 = item.Width0
   item.Transparency = NumberSequence.new(fade)
  end
 end
 local ok = pcall(update, 0)
 if not ok or dead then destroy(); return nil end
 cancel = Scheduler.Add({duration=duration, hz=if low then 15 else 30,
  update=function(_, dt) update(dt) end, cleanup=function() destroy() end})
 if not cancel then destroy(); return nil end
 return {Destroy = destroy}
end
return Lightning
