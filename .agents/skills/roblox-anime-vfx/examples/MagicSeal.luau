--!strict
local RunService = game:GetService("RunService")
local Seal = {}
export type Config = { outer: string, inner: string, color: Color3?, diameter: number?, duration: number?, low: boolean? }
local active = 0
function Seal.Play(surface: CFrame, config: Config): (() -> ())?
    assert(RunService:IsClient(), "Client only")
    assert(config.outer:match("^rbxassetid://%d+$") and config.inner:match("^rbxassetid://%d+$"), "Supply uploaded image IDs")
    local diameter = math.clamp(config.diameter or 12, 1, 60)
    local duration = math.clamp(config.duration or 2, 0.6, 10)
    local camera = workspace.CurrentCamera
    if active >= 8 or not camera or (camera.CFrame.Position - surface.Position).Magnitude > 120 then return nil end
    local part = Instance.new("Part")
    part.Name = "LocalMagicSeal"
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.Transparency = 1
    part.Size = Vector3.new(diameter, 0.02, diameter)
    part.CFrame = surface * CFrame.new(0, 0.035, 0)
    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Top
    gui.AlwaysOnTop = false
    gui.LightInfluence = 0
    gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
    local resolution = if config.low then 256 else 512
    gui.CanvasSize = Vector2.new(resolution, resolution)
    gui.MaxDistance = 120
    gui.Parent = part
    local function layer(asset: string, scale: number, z: number, color: Color3): ImageLabel
        local image = Instance.new("ImageLabel")
        image.BackgroundTransparency = 1
        image.AnchorPoint = Vector2.new(0.5, 0.5)
        image.Position = UDim2.fromScale(0.5, 0.5)
        image.Size = UDim2.fromScale(scale, scale)
        image.Image = asset
        image.ImageColor3 = color
        image.ImageTransparency = 1
        image.ZIndex = z
        image.Parent = gui
        return image
    end
    local color = config.color or Color3.fromRGB(155, 75, 255)
    local outer = layer(config.outer, 0.96, 1, color)
    local inner = layer(config.inner, 0.65, 2, color:Lerp(Color3.new(1,1,1), 0.65))
    part.Parent = workspace
    active += 1
    local connection: RBXScriptConnection? = nil
    local dead = false
    local function stop()
        if dead then return end
        dead = true
        active -= 1
        if connection then connection:Disconnect() end
        part:Destroy()
    end
    local elapsed, accumulator = 0, 0
    connection = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        accumulator += dt
        if elapsed >= duration or not part.Parent then stop(); return end
        if accumulator < (if config.low then 1/15 else 1/30) then return end
        accumulator = 0
        local cam = workspace.CurrentCamera
        if not cam or (cam.CFrame.Position - part.Position).Magnitude > 120 then
            gui.Enabled = false
            return
        end
        gui.Enabled = true
        local alpha = math.min(math.clamp(elapsed / 0.25, 0, 1), math.clamp((duration-elapsed)/0.35, 0, 1))
        local pulse = 0.88 + 0.12 * math.cos(elapsed * 8)
        outer.Rotation = (elapsed * 45) % 360
        inner.Rotation = (-elapsed * 75) % 360
        outer.ImageTransparency = 1 - alpha * pulse
        inner.ImageTransparency = 1 - alpha
        local scale = 0.65 + 0.35 * math.clamp(elapsed / 0.25, 0, 1)
        part.Size = Vector3.new(diameter * scale, 0.02, diameter * scale)
    end)
    return stop
end
return Seal
