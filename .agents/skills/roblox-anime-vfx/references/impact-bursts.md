# Impact choreography (v1.8)
Use a server-confirmed impact position and surface normal; client VFX must not determine damage. Server raycast can supply the normal; exclude the attacker and cosmetic objects. Do not use Roblox Explosion for cosmetic-only impacts.

## Timing and layers
0 ms: compact flash (optional approved spark sprite); 0–500 ms: expanding flat ring, second ring on high quality; 0–850 ms: ballistic cosmetic debris. For a production effect add dust with a distinct slower lifetime, irregular rock meshes, and a brief optional camera impulse through the existing camera controller. Never overwrite the gameplay camera or global Lighting from an isolated effect. Respect reduced motion; avoid repeated full-screen flashes. Camera shake is not implemented in the example.

## Integration
`ImpactBurst.Play({position=hit.Position, normal=hit.Normal, ring=approvedRing, color=Color3.fromRGB(90,180,255), scale=2, seed=42, low=false})` on client only. Ring must be a plain Archivable MeshPart with an open center in local XZ plane and no required children. Prototype removes cloned children; use baked mesh appearance. Optional sparkTexture must be an approved asset ID. Returns cancel callback or nil when culled. No ground collision for debris; it fades, and may intersect geometry. For production use raycasts or authored trajectories. No dust or camera shake in this module.

For punch power P use a bounded logarithmic mapping, e.g. clamp(1 + log10(max(P,100000)/100000)*1.25,1,6). Keep server gameplay scaling independent. Do not replace existing project settings without approval.

## Budget and validation
8 simultaneous effects, 180 studs initial distance culling, 1/2 rings, 5/12 debris, optional 8/20 particles (low/high). Shared VFXScheduler at target 15/30 Hz and 96-slot debris pool are already implemented (Alpha 5); ring tweens remain engine-owned. These are prototype budgets, not measured FPS. Test flat/sloped/vertical surfaces, zero normal, cancellation twice, ninth effect, camera absent, 30/60 FPS, 100 repeated bursts and instance counts after cleanup. Verify no damage, collision or server replication. Compare screenshots at 0, 100, 300, 600 ms. Luau and Studio runtime not tested.

## Official sources
- https://create.roblox.com/docs/reference/engine/classes/WorldRoot (Raycast)
- https://create.roblox.com/docs/reference/engine/classes/RunService (Heartbeat)
- https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter (Emit, Lifetime)

## Swept debris contact — 2026-12-28
For optional cosmetic collisions use a sphere proxy for larger debris and a ray for tiny fragments. Spherecast Position is the surface contact, not the sphere center: reconstruct the center from origin + direction.Unit * Distance, then add a small normal offset. Spherecast does not detect initial overlap; spawn clear of surfaces or omit the fragment. Bounding-box overlap queries are conservative, not exact geometry tests. Maximum documented radius 256 studs and sweep distance 1024 studs; use much smaller local bounds. The helper uses one query per step and discards residual travel after contact (intentional cosmetic approximation). Caller supplies finite trusted inputs, positive radius, nonzero bounded displacement, reusable filters excluding cosmetics and characters, and a shared per-frame query allowance. On denial fade or stop the fragment, never accumulate unlimited catch-up work. Use fixed substeps with a cap, gravity and bounce count limits; stop on low speed. Do not treat client streaming misses as gameplay facts. Existing ImpactBurst is unchanged and remains collision-free.
Acceptance pending: isolated floor/wall/slope, initial overlap, zero displacement, glancing hit, restitution 0/1, low FPS and budget exhaustion; compare center clearance and cleanup counts. No measured performance claims.
Sources reviewed: https://create.roblox.com/docs/reference/engine/classes/WorldRoot ; https://devforum.roblox.com/t/introducing-shapecasts/2320655/1 .
