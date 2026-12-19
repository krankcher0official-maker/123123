--!strict
local Budget = require(script.Parent.VFXBudget)
local Scheduler = require(script.Parent.VFXScheduler)
local M = {}
function M.Play(center: Vector3, color: Color3, low: boolean): (() -> ())?
    local release = Budget.Reserve({parts=1,beams=0,particles=0,lights=0})
    if not release then return nil end
    local part: Part? = nil
    local cancel: (() -> ())? = nil
    local function cleanup()
        if part then part:Destroy(); part = nil end
        release()
    end
    local ok, err = pcall(function()
        local p = Instance.new("Part"); part = p
        p.Name = "ScheduledPulse"; p.Shape = Enum.PartType.Ball
        p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = false
        p.Material = Enum.Material.Neon; p.Color = color; p.Size = Vector3.one; p.Position = center; p.Transparency = 0.35
        p.Parent = workspace
        cancel = Scheduler.Add({duration=0.4,hz=if low then 15 else 30,
            update=function(age)
                if not p.Parent then error("Pulse removed") end
                local u = age/0.4
                p.Size = Vector3.one * (1+8*(1-(1-u)^3)); p.Transparency = 0.35+0.65*u
            end,
            cleanup=function() cleanup() end})
    end)
    if not ok or not cancel then cleanup(); if not ok then warn(err) end; return nil end
    return cancel
end
return M
