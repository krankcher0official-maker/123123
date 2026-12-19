# Impact choreography (v1.8)
Use a server-confirmed impact position and surface normal; client VFX must not determine damage. Server raycast can supply the normal; exclude the attacker and cosmetic objects. Do not use Roblox Explosion for cosmetic-only impacts.

## Timing and layers
0 ms: compact flash (optional approved spark sprite); 0–500 ms: expanding flat ring, second ring on high quality; 0–850 ms: ballistic cosmetic debris. For a production effect add dust with a distinct slower lifetime, irregular rock meshes, and a brief optional camera impulse through the existing camera controller. Never overwrite the gameplay camera or global Lighting from an isolated effect. Respect reduced motion; avoid repeated full-screen flashes. Camera shake is not implemented in the example.

## Integration
`ImpactBurst.Play({position=hit.Position, normal=hit.Normal, ring=approvedRing, color=Color3.fromRGB(90,180,255), scale=2, seed=42, low=false})` on client only. Ring must be a plain Archivable MeshPart with an open center in local XZ plane and no required children. Prototype removes cloned children; use baked mesh appearance. Optional sparkTexture must be an approved asset ID. Returns cancel callback or nil when culled. No ground collision for debris; it fades, and may intersect geometry. For production use raycasts or authored trajectories. No dust or camera shake in this module.

For punch power P use a bounded logarithmic mapping, e.g. clamp(1 + log10(max(P,100000)/100000)*1.25,1,6). Keep server gameplay scaling independent. Do not replace existing project settings without approval.

## Budget and validation
8 simultaneous effects, 180 studs initial distance culling, 1/2 rings, 5/12 debris, optional 8/20 particles (low/high). One Heartbeat per active effect (max 8); migrate to shared scheduler and pool before large-scale production. These are prototype budgets, not measured FPS. Test flat/sloped/vertical surfaces, zero normal, cancellation twice, ninth effect, camera absent, 30/60 FPS, 100 repeated bursts and instance counts after cleanup. Verify no damage, collision or server replication. Compare screenshots at 0, 100, 300, 600 ms. Luau and Studio runtime not tested.

## Official sources
- https://create.roblox.com/docs/reference/engine/classes/WorldRoot (Raycast)
- https://create.roblox.com/docs/reference/engine/classes/RunService (Heartbeat)
- https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter (Emit, Lifetime)
