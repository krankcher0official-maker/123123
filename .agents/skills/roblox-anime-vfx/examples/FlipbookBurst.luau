--!strict
-- Client-only visual helper. No gameplay authority. Supply approved asset IDs.
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Burst = {}
export type Config = { atlas: string, fallback: string, lowQuality: boolean, color: Color3, size: number, count: number }
function Burst.play(parent: BasePart, offset: Vector3, config: Config): Attachment
    assert(RunService:IsClient(), "Client-only VFX")
    assert(parent:IsDescendantOf(workspace), "Parent must be in Workspace")
    assert(config.size > 0 and config.size <= 40, "Invalid size")
    local texture = if config.lowQuality then config.fallback else config.atlas
    assert(string.match(texture, "^rbxassetid://%d+$"), "Supply an uploaded texture ID")
    local attachment = Instance.new("Attachment")
    attachment.Name = "FlipbookBurst"
    attachment.Position = offset
    local emitter = Instance.new("ParticleEmitter")
    emitter.Enabled = false
    emitter.Rate = 0
    emitter.Texture = texture
    emitter.FlipbookLayout = if config.lowQuality then Enum.ParticleFlipbookLayout.None else Enum.ParticleFlipbookLayout.Grid4x4
    emitter.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
    emitter.FlipbookStartRandom = false
    emitter.Lifetime = NumberRange.new(0.65, 0.8)
    emitter.Speed = NumberRange.new(1, 3)
    emitter.SpreadAngle = Vector2.new(25, 25)
    emitter.Color = ColorSequence.new(Color3.new(1, 1, 1), config.color)
    emitter.LightEmission = 0.8
    emitter.LightInfluence = 0
    emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, config.size * 0.35), NumberSequenceKeypoint.new(0.25, config.size), NumberSequenceKeypoint.new(1, config.size * 0.6)})
    emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.65, 0.25), NumberSequenceKeypoint.new(1, 1)})
    emitter.Parent = attachment
    attachment.Parent = parent
    local count = math.clamp(math.floor(config.count), 1, if config.lowQuality then 6 else 24)
    emitter:Emit(count)
    Debris:AddItem(attachment, 1.1)
    return attachment -- Destroy() for immediate cancellation.
end
return Burst
