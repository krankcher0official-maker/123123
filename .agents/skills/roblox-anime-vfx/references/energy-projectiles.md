# Energy projectiles — v1.7
Use a client-only visual proxy moving from server-confirmed origin to server-confirmed endpoint. Never infer damage from visual arrival. For moving targets, authoritative updates or a separate interpolation contract are required; this example is a fixed straight path. Use server timestamps to compensate for network latency in production; this prototype starts on receipt.

## Layers
Bright compact core, narrow pale trail, wider colored textured trail, optional speed streaks and separate impact burst. Avoid making all layers equally opaque. The example implements the first three only. Use FlipbookBurst for an independently configured cosmetic impact; callback is optional and is not gameplay authority. A rejected or culled projectile does not invoke callback. Server-confirmed impact effects must be dispatched independently when needed.

## Trail mechanics
Two attachments define ribbon width; FaceCamera improves readability. Lifetime controls persistence, MaxLength caps length, WidthScale and Transparency shape the tail. Disable emission on arrival but retain attachments until tail expires. Clear before reuse if pooling is added. A single PreRender connection updates all active proxies and disconnects when empty. No instance allocation in the frame loop except callback closures on arrival. No physics or queries on visual parts.

Example: `local cancel = EnergyProjectile.Play({origin = Vector3.new(0,5,0), target = Vector3.new(0,5,-60), duration = 0.45, low = false})`. Call `cancel()` if non-nil to abort. Cancellation after arrival cannot revoke an already queued callback.

## Starting budgets (not measured)
16 active proxies, 1–2 trails each, 45 studs maximum ribbon length, 0.12–0.24 s persistence. Short paths far from both endpoints are culled; long paths are not culled by endpoints alone. Use approved uploaded texture IDs only. Default untextured trail is a prototype. No pool yet.

## Studio acceptance tests
- Compare 30/60/120 FPS, short/long and vertical paths; verify endpoint and duration.
- Inspect tail at arrival; no teleport streak, no premature deletion; test cancellation and externally destroyed root.
- Spawn 16 simultaneous shots and reject the 17th; ensure all roots disappear and scheduler disconnects.
- Check camera angles, mobile overdraw, texture permissions, and server authority under latency. Measure MicroProfiler before choosing budgets.

Sources: https://create.roblox.com/docs/reference/engine/classes/Trail ; https://create.roblox.com/docs/reference/engine/classes/RunService . API reviewed; code not compiled or run in Studio.
