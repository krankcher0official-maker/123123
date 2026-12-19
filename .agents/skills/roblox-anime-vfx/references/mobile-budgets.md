# Mobile VFX budgets and pooling (v1.12)

Official sources reviewed 2026-12-12:
- https://create.roblox.com/docs/performance-optimization/improve
- https://create.roblox.com/docs/performance-optimization/microprofiler
- https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter

Use measured frame time, not device type, to select quality. Reduce transparent screen coverage, overlapping layers, emission and dynamic lights before sacrificing the core silhouette. Continuous particle estimate: Rate * Lifetime.Max; add burst reservations until their maximum lifetime expires. This is a conservative estimate, not GPU cost. Pool only bounded, frequently reused objects; clear particles/trails, disconnect callbacks and reset mutable properties before reuse. Never schedule Debris destruction on pooled instances. Generation tokens prevent old cancellation handles from releasing a new lease.

## Prototype
`MobileBurstPool.luau` pools 12 invisible anchors with one emitter each; 32/12 particles per burst, 240/96 reserved particles, 65/150 stud distance thresholds. These are starting values, not Roblox limits. Low quality applies to new bursts only; existing reservations expire normally. Heartbeat monitors frame intervals while module is active until Destroy; it is not GPU timing. Hysteresis: >35.7 ms for 1 s lowers quality; <22.2 ms for 5 s restores it. No device detection or mesh/Beam accounting is implemented. Call Destroy on scene teardown; use approved texture IDs. Example:
```lua
local cancel = Pool.Play(position, approvedTexture, Color3.new(0.5,0.2,1), 32)
-- optional cancel(); Pool.Destroy() on teardown
```

## Migration plan (not implemented)
One shared admission controller for all effects, separate counters for mesh instances, Beam segments, particles, lights and screen coverage. Reserve before spawning; release on every exit. Prioritize local impact and gameplay telegraphs; drop decorative branches first. Preserve authoritative server events. Keep camera updates per render frame, throttle distant cosmetic transforms separately. Do not combine independent schedulers until lifecycle tests pass.

## Acceptance tests in isolated Studio place and real mobile client
1. Compare identical camera paths with VFX off/on, 1/4/12 simultaneous bursts and repeated activations for 10 minutes. Record p50/p95/p99 frame times, memory, instance count and quality transitions; repeat three times after warmup.
2. Open MicroProfiler (Ctrl+F6 desktop; mobile Settings > MicroProfiler). Inspect AnimeVFX/Budget and render/GPU bottlenecks. Aim for p95 <=33.3 ms on target low-end device, <=16.7 ms on 60 FPS target; project goals, not measured results.
3. Cancel A, reuse slot for B, cancel A again: B must remain. Exhaust pool, verify rejection, wait 0.65s and verify reservation returns to zero. Test Destroy twice, restart, missing camera and distant bursts. Check no stale particles or growing instance count.
4. Verify low/high visual readability, thermal throttling and transparency overdraw. Device emulator is not a substitute for real hardware.

Status: API documentation reviewed; Luau compilation and Studio/mobile tests pending.
