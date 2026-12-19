--!strict
-- Run explicitly from a LocalScript in a blank test place only.
local Budget = require(script.Parent.VFXBudget)
local Scheduler = require(script.Parent.VFXScheduler)
local Lightning = require(script.Parent.Lightning)
local Impact = require(script.Parent.ImpactBurst)
return function(ring: MeshPart)
    assert(Scheduler.Count() == 0, "Use isolated test place")
    local baseline = Budget.Stats()
    local camera = assert(workspace.CurrentCamera)
    local pos = camera.CFrame.Position + camera.CFrame.LookVector * 20
    local anchor = Instance.new("Part")
    anchor.Anchored = true; anchor.Transparency = 1
    anchor.CanCollide = false; anchor.CanTouch = false; anchor.CanQuery = false
    anchor.Position = pos; anchor.Parent = workspace
    local a = Instance.new("Attachment"); a.Parent = anchor
    local b = Instance.new("Attachment"); b.Position = Vector3.new(8, 3, 0); b.Parent = anchor
    local bolt = Lightning.Play(a,b,{duration=0.4})
    local cancel = Impact.Play({position=pos,normal=Vector3.yAxis,ring=ring,color=Color3.fromRGB(130,70,255)})
    local started = bolt ~= nil and cancel ~= nil
    if bolt then bolt.Destroy(); bolt.Destroy() end
    if cancel then cancel(); cancel() end
    anchor:Destroy()
    assert(started, "Effects failed admission")
    assert(Scheduler.Count() == 0)
    local after = Budget.Stats()
    assert(after.parts == baseline.parts and after.beams == baseline.beams and after.particles == baseline.particles and after.lights == baseline.lights and after.trails == baseline.trails, "Budget leak")
end
