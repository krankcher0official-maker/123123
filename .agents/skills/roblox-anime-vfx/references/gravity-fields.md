# Gravity fields — v1.10

## Art direction
Use three readable beats: lift (0–25%), orbit (25–65%), collapse (65–100%). Start with dark irregular debris, then add a separate luminous focal point using BlackHole only if budgets permit. Avoid uniform neon rocks. The prototype uses authored trajectories, not a Newtonian simulation. The center is a ground-plane reference, and the final convergence is 1.5 studs above it. For uneven terrain, sample ground once per spawn using a filtered Raycast and offset the starting positions; this is not implemented. Do not move actual map geometry or avatars.

## Integration
```luau
local cancel = GravityField.Play({center = Vector3.new(0, 5, 0), radius = 12, duration = 2.8, seed = 42, low = false})
-- cancel() if the ability is interrupted, if cancel is non-nil.
```
Call from a LocalScript after a validated server event. The server owns targeting, damage, cooldowns and any real pull; do not change Workspace.Gravity. For real pull, implement a separate server-authoritative mechanic with bounded acceleration and explicit eligible targets; never reuse these decorative parts as hitboxes.

## Budget
4 concurrent effects, 20/8 rocks per effect, 30/15 Hz target update rates, 180-stud admission and 220-stud cancellation. These are prototype choices, not Roblox limits. One shared Heartbeat, no per-frame Instance allocation, no collisions or queries. The frame update rate is approximate, not fixed; absolute elapsed time determines phase. No pooling yet. Fixed center; cancel on ability/character removal from caller. No uploaded assets needed for prototype.

## Acceptance tests (pending in Studio)
- Start four effects, reject fifth; cancel twice; start again after cleanup.
- Check zero remaining GravityFieldVFX folders after expiry/cancel and no lingering Heartbeat connection.
- Compare 15/30/60 FPS phase timing; test camera removal and distance cutoff.
- Confirm original terrain, character, gravity and server damage unchanged in two-client test.
- Inspect ground clipping, silhouette, collapse focal point and mobile frame time; replace block proxies with approved irregular meshes.
- Validate seed and color at the trusted caller; test malformed numeric inputs. No Luau compilation or Studio execution performed.

## Official sources
- https://create.roblox.com/docs/reference/engine/classes/RunService — Heartbeat and client context.
- https://create.roblox.com/docs/reference/engine/classes/BasePart — Anchored, CFrame, CanCollide, CanTouch, CanQuery.
- https://create.roblox.com/docs/reference/engine/classes/WorldRoot — Raycast and BulkMoveTo (optional profiling-driven optimization, not used here).
