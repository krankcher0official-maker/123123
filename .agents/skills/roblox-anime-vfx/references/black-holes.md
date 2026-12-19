# Black hole VFX — v1.9
## Technique
Use an opaque dark sphere as a stylized event horizon, an inclined emissive ring and inward-moving motes. Preserve negative space. The ring is a polygon of camera-facing Beams, not a physical accretion simulation. Use radial interpolation and accelerating angular phase to suggest absorption; fade motes before resetting their orbit to avoid visible teleportation. This is a fixed world-space effect; no gameplay forces or camera changes.
## API and example
Require examples/BlackHole.luau from a LocalScript. `local cancel = BlackHole.Play({center = Vector3.new(0,8,0), radius = 5, duration = 3, low = false, seed = 42})`. Call `if cancel then cancel() end` when the scene ends. Server validates ability and sends bounded visual parameters; never trust a client effect as evidence of damage. Do not send unvalidated remote input straight to this module.
## Budget
Four active effects, 180-stud distance cutoff, 30/15 Hz update, 16/8 beams and 20/8 motes per effect. One shared Heartbeat connection, disconnected when idle. No per-frame instance creation. These are prototype budgets, not measured performance. NumberSequence allocations still occur on updates. No pooling yet.
## Art pass
Replace polygon ring with approved textured annulus mesh and scrolling UV texture or curved ribbons; add thin hot inner rim and asymmetrical broad outer glow. Test from above and side. Do not claim actual gravitational lensing: standard Beam and Part do not implement screen-space refraction. Avoid global Lighting edits and rapid flashes. For a glove cinematic, use a small radius and keep avatar silhouette visible; moving attachment support is future work.
## Acceptance tests (not executed)
Run in a separate Studio place with a LocalScript. Test 1 and 4 simultaneous effects, rejection of fifth, cancellation twice, natural expiry, camera distance cutoff, and zero remaining LocalBlackHoleVFX folders. Check 15/30/60 FPS and mobile overdraw, ring silhouette, core visibility in bright lighting. Verify no server instances or damage. Profile before tuning budgets. Inputs must be finite trusted values; validate at integration boundary.
## Official references
- https://create.roblox.com/docs/reference/engine/classes/Beam — attachments, FaceCamera, widths, transparency, LightEmission.
- https://create.roblox.com/docs/reference/engine/classes/RunService — Heartbeat and client check.
