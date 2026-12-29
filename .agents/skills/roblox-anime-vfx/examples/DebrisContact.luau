--!strict
-- Cosmetic-only, isolated prototype. Caller owns budget, gravity and lifetime.
local Contact = {}
function Contact.Step(world: WorldRoot, origin: Vector3, velocity: Vector3,
    dt: number, radius: number, params: RaycastParams,
    restitution: number, friction: number): (Vector3, Vector3, boolean)
    assert(dt >= 0 and dt <= 0.1 and radius > 0 and radius <= 256)
    local delta = velocity * dt
    local distance = delta.Magnitude
    assert(distance <= 1024)
    if distance < 1e-5 then return origin, velocity, false end
    local hit = world:Spherecast(origin, radius, delta, params)
    if not hit then return origin + delta, velocity, false end
    local n = hit.Normal
    local center = origin + delta.Unit * hit.Distance + n * 0.02
    local vn = velocity:Dot(n)
    if vn >= 0 then return center, velocity, true end
    local tangent = velocity - n * vn
    local reflected = tangent * (1 - math.clamp(friction, 0, 1))
        - n * vn * math.clamp(restitution, 0, 1)
    return center, reflected, true
end
return Contact
