--!strict
-- Client-only prototype. Call from a LocalScript; never use for hit detection.
local AssetService = game:GetService("AssetService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ArcMesh = {}
local active = 0
local MAX_ACTIVE = 8
function ArcMesh.play(parent: Instance, origin: CFrame, radius: number, color: Color3, fullRing: boolean, lowQuality: boolean, fallback: MeshPart?): boolean
 assert(RunService:IsClient(), "Visual effects must run on client")
 if active >= MAX_ACTIVE or radius ~= radius or radius <= 0 or radius > 100 then return false end
 active += 1
 local mesh: EditableMesh? = nil
 local part: MeshPart? = nil
 local ok = pcall(function()
  local m = AssetService:CreateEditableMesh()
  if not m then error("Editable mesh budget exhausted") end
  mesh = m
  local n = if lowQuality then 16 else 40
  local angle = if fullRing then math.pi * 2 else math.pi * 1.2
  local prevInner, prevOuter = 0, 0
  for i = 0, n do
   local t = i/n
   local a = (t-0.5)*angle
   local width = if fullRing then 0.18 else 0.02 + 0.3*math.sin(math.pi*t)
   local direction = Vector3.new(math.cos(a),0,math.sin(a))
   local inner = m:AddVertex(direction*(1-width))
   local outer = m:AddVertex(direction)
   if i > 0 then
    m:AddTriangle(prevInner,inner,outer)
    m:AddTriangle(prevInner,outer,prevOuter)
   end
   prevInner,prevOuter = inner,outer
  end
  part = AssetService:CreateMeshPartAsync(Content.fromObject(m))
 end)
 if not ok or not part then
  if mesh then mesh:Destroy(); mesh = nil end
  if not fallback then active -= 1; return false end
  part = fallback:Clone()
 end
 local p = part :: MeshPart
 local baseSize = p.Size
 p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
 p.CastShadow = false; p.DoubleSided = true; p.Material = Enum.Material.Neon
 p.Color = color; p.CFrame = origin; p.Transparency = 0.12
 p.Size = Vector3.new(baseSize.X*radius*0.35, math.max(0.05,baseSize.Y),baseSize.Z*radius*0.35)
 p.Parent = parent
 local tween = TweenService:Create(p,TweenInfo.new(0.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(baseSize.X*radius,math.max(0.05,baseSize.Y),baseSize.Z*radius),Transparency=1})
 local cleaned = false
 local function cleanup()
  if cleaned then return end
  cleaned = true
  tween:Cancel(); tween:Destroy(); p:Destroy()
  if mesh then mesh:Destroy() end
  active -= 1
 end
 tween.Completed:Once(cleanup)
 task.delay(0.7,cleanup)
 tween:Play()
 return true
end
return ArcMesh
