--!strict
-- Optional, client-only screen accent; actual camera/hitstop are host adapters.
local RunService = game:GetService("RunService")
local VRService = game:GetService("VRService")
local Workspace = game:GetService("Workspace")
assert(RunService:IsClient(), "Client only")
local Scheduler = require(script.Parent.VFXScheduler)
local M = {}
type Cancel = () -> ()
export type MotionRequest = {hitstop: number, fovKick: number, shake: number, duration: number}
export type Config = {character: Model, reducedMotion: boolean?, allowFlash: boolean?}
export type Hooks = {beginMotion: ((MotionRequest) -> Cancel?)?}
local active = false
local nextAllowed = 0

function M.Play(config: Config, hooks: Hooks?): Cancel?
    local camera = Workspace.CurrentCamera
    local character = config.character
    if active or os.clock() < nextAllowed or config.reducedMotion or VRService.VREnabled or not camera then return nil end
    if not character:IsDescendantOf(Workspace) then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid and humanoid.Health <= 0 then return nil end
    local beginMotion = if hooks then hooks.beginMotion else nil
    if not config.allowFlash and not beginMotion then return nil end
    active = true
    nextAllowed = os.clock() + 0.75 -- conservative spacing; user must opt into flash
    local alive = true
    local flash: ColorCorrectionEffect? = nil
    local motionCancel: Cancel? = nil
    local jobCancel: Cancel? = nil
    local connections: {RBXScriptConnection} = {}
    local function cleanup()
        if not alive then return end
        alive = false
        for _, connection in connections do connection:Disconnect() end
        table.clear(connections)
        if flash then flash:Destroy(); flash = nil end
        if motionCancel then
            local ok, err = pcall(motionCancel)
            if not ok then warn("ImpactJuice motion cleanup failed", err) end
            motionCancel = nil
        end
        active = false
    end
    local function cancel()
        if jobCancel then jobCancel() end
        cleanup()
    end
    jobCancel = Scheduler.Add({duration=0.22, hz=120,
        update=function(age: number, _elapsed: number)
            if age >= 0.033 and flash then flash:Destroy(); flash = nil end
        end,
        cleanup=function(_reason: Scheduler.Reason) cleanup() end,
    })
    if not jobCancel then cleanup(); return nil end
    table.insert(connections, Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(cancel))
    table.insert(connections, character.Destroying:Connect(cancel))
    table.insert(connections, character.AncestryChanged:Connect(function()
        if not character:IsDescendantOf(Workspace) then cancel() end
    end))
    if humanoid then table.insert(connections, humanoid.Died:Connect(cancel)) end
    local ok, err = pcall(function()
        if config.allowFlash then
            local effect = Instance.new("ColorCorrectionEffect")
            flash = effect
            effect.Name = "LocalImpactJuice"
            effect.Saturation = -0.65
            effect.Contrast = 0.18
            effect.Brightness = 0
            effect.Parent = camera
        end
        if beginMotion then
            -- Adapter must be non-yielding, own its visual state, and roll back on throw.
            local stop = beginMotion({hitstop=0.06, fovKick=6, shake=0.35, duration=0.22})
            if alive then motionCancel = stop elseif stop then stop() end
        end
    end)
    if not ok then warn("ImpactJuice setup failed", err); cancel(); return nil end
    if not alive or Workspace.CurrentCamera ~= camera then cancel(); return nil end
    if not flash and not motionCancel then cancel(); return nil end
    return cancel
end
return M
