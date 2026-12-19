--!strict
-- Client-only visual helix. Template: one MeshPart, centered, long axis +Z.
local RunService = game:GetService("RunService")
local Chain = {}
export type Options = {duration: number?, radius: number?, height: number?, low: boolean?, color: Color3?, turns: number?}
type State = {root: BasePart, folder: Folder, links: {MeshPart}, age: number, duration: number, radius: number, height: number, turns: number, color: Color3, low: boolean}
local active: {State} = {}
local connection: RBXScriptConnection? = nil
local function remove(s: State)
 local i = table.find(active,s)
 if i then table.remove(active,i) end
 s.folder:Destroy()
 if #active == 0 and connection then connection:Disconnect(); connection = nil end
end
local function update(s: State)
 local camera = workspace.CurrentCamera
 if not s.root:IsDescendantOf(workspace) or not s.folder:IsDescendantOf(workspace) or s.age >= s.duration then remove(s); return end
 local visible = camera ~= nil and (camera.CFrame.Position-s.root.Position).Magnitude <= 120
 local reveal = math.clamp(s.age/0.35,0,1)
 local fade = math.clamp((s.duration-s.age)/0.3,0,1)
 local phase = s.age*2.4
 for i,link in ipairs(s.links) do
  local u = (i-1)/#s.links
  if not visible or u > reveal then link.Transparency = 1; continue end
  local a = u*math.pi*2*s.turns+phase
  local p = Vector3.new(s.radius*math.cos(a),s.height*(u-0.5),s.radius*math.sin(a))
  local tangent = Vector3.new(-s.radius*math.sin(a)*math.pi*2*s.turns,s.height,s.radius*math.cos(a)*math.pi*2*s.turns)
  local world = s.root.CFrame:PointToWorldSpace(p)
  local direction = s.root.CFrame:VectorToWorldSpace(tangent.Unit)
  link.CFrame = CFrame.lookAt(world,world+direction,s.root.CFrame.UpVector)*CFrame.Angles(0,0,(i%2)*math.pi/2)
  local pulse = math.exp(-((u-(s.age*0.9)%1)/0.10)^2)
  link.Color = s.color:Lerp(Color3.new(1,1,1),pulse*0.85)
  link.Transparency = 1-fade
 end
end
function Chain.Play(root: BasePart, template: MeshPart, options: Options?): (() -> ())?
 assert(RunService:IsClient(),"Client only")
 if #active >= 6 or not root:IsDescendantOf(workspace) or not template.Archivable then return nil end
 local o: Options = options or {}
 local low = o.low == true
 local radius = math.clamp(o.radius or 3,1,12)
 local height = math.clamp(o.height or 5,1,20)
 local turns = math.clamp(o.turns or 1.25,0.5,2)
 local count = if low then 12 else 24
 local spacing = math.sqrt((2*math.pi*radius*turns)^2+height^2)/count
 local folder = Instance.new("Folder"); folder.Name = "SpiralChainVFX"
 local links: {MeshPart} = {}
 for i=1,count do
  local link = template:Clone()
  link:ClearAllChildren()
  link.Anchored=true; link.CanCollide=false; link.CanTouch=false; link.CanQuery=false; link.CastShadow=false
  link.Size = template.Size * (spacing*1.15/template.Size.Z)
  link.Material=Enum.Material.Neon; link.Transparency=1; link.Parent=folder
  links[i]=link
 end
 local s: State = {root=root,folder=folder,links=links,age=0,duration=math.clamp(o.duration or 2,0.7,8),radius=radius,height=height,turns=turns,color=o.color or Color3.fromRGB(145,65,255),low=low}
 folder.Parent=workspace; table.insert(active,s); update(s)
 if not connection then
  local accumulator=0
  connection=RunService.Heartbeat:Connect(function(dt)
   accumulator+=dt
   for _,state in ipairs(active) do state.age+=dt end
   if accumulator < 1/30 then return end
   accumulator%=1/30
   for i=#active,1,-1 do update(active[i]) end
  end)
 end
 return function() if table.find(active,s) then remove(s) end end
end
return Chain
