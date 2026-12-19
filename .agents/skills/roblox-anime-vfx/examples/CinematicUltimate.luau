--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local HttpService = game:GetService("HttpService")
local M = {}
export type Config = {target: BasePart, duration: number?, reducedMotion: boolean?}
local active = false
local function smooth(x: number): number
 x = math.clamp(x, 0, 1)
 return x*x*(3-2*x)
end
function M.Play(config: Config): (() -> ())?
 if not RunService:IsClient() or active or config.reducedMotion or VRService.VREnabled then return nil end
 local player = Players.LocalPlayer
 local camera = workspace.CurrentCamera
 local character = player.Character
 local gui = player:FindFirstChildOfClass("PlayerGui")
 local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
 if not camera or not gui or not humanoid or humanoid.Health <= 0 or not config.target:IsDescendantOf(workspace) or camera.CameraType == Enum.CameraType.Scriptable then return nil end
 local duration = config.duration or 2.4
 if duration ~= duration or duration < 0.5 or duration > 8 then return nil end
 local oldType, oldFrame, oldFocus, oldFov = camera.CameraType, camera.CFrame, camera.Focus, camera.FieldOfView
 local name = "AnimeVFX_" .. HttpService:GenerateGUID(false)
 local screen = Instance.new("ScreenGui")
 screen.Name = name
 screen.IgnoreGuiInset = true
 screen.ResetOnSpawn = false
 screen.DisplayOrder = 20
 local function bar(bottom: boolean): Frame
  local f = Instance.new("Frame")
  f.BackgroundColor3 = Color3.new(0,0,0)
  f.BorderSizePixel = 0
  f.AnchorPoint = Vector2.new(0, if bottom then 1 else 0)
  f.Position = UDim2.fromScale(0, if bottom then 1 else 0)
  f.Size = UDim2.fromScale(1,0)
  f.Parent = screen
  return f
 end
 local top, bottom = bar(false), bar(true)
 local connections: {RBXScriptConnection} = {}
 local done = false
 local function stop()
  if done then return end
  done = true
  RunService:UnbindFromRenderStep(name)
  for _, connection in connections do connection:Disconnect() end
  screen:Destroy()
  if camera.Parent and camera.CameraType == Enum.CameraType.Scriptable then
   camera.CFrame = oldFrame
   camera.Focus = oldFocus
   camera.FieldOfView = oldFov
   camera.CameraType = oldType
  end
  active = false
 end
 active = true
 local ok, err = pcall(function()
  screen.Parent = gui
  camera.CameraType = Enum.CameraType.Scriptable
  table.insert(connections, humanoid.Died:Connect(stop))
  table.insert(connections, player.CharacterRemoving:Connect(stop))
  table.insert(connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(stop))
  local start = os.clock()
  RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
   local success, problem = pcall(function()
    if done then return end
    if workspace.CurrentCamera ~= camera or camera.CameraType ~= Enum.CameraType.Scriptable or not config.target:IsDescendantOf(workspace) then stop(); return end
    local u = (os.clock()-start)/duration
    if u >= 1 then stop(); return end
    local blend = math.min(smooth(u/0.18), 1-smooth((u-0.8)/0.2))
    local center = config.target.Position + Vector3.new(0,2,0)
    local angle = 0.6 + u*0.9
    local pos = center + Vector3.new(math.cos(angle)*12,5,math.sin(angle)*12)
    local impact = math.max(0, 1-math.abs(u-0.58)/0.08)
    local shake = Vector3.new(math.sin(u*180),math.cos(u*143),0)*0.12*impact
    camera.CFrame = oldFrame:Lerp(CFrame.lookAt(pos,center)*CFrame.new(shake),blend)
    camera.Focus = oldFocus:Lerp(CFrame.new(center),blend)
    camera.FieldOfView = math.clamp(oldFov + (52-oldFov)*blend + 5*impact, 35, 85)
    top.Size = UDim2.fromScale(1,0.09*blend)
    bottom.Size = top.Size
   end)
   if not success then stop(); warn(problem) end
  end)
 end)
 if not ok then stop(); warn(err); return nil end
 return stop
end
return M
