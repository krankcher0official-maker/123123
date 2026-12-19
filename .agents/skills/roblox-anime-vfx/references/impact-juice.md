# Impact Juice — client-side choreography v2.2
Source: Gemini roadmap §1 and exercise 3. New implementation: examples/ImpactJuice.luau, a bounded optional local contrast accent and adapter for project-owned motion. It is not a standalone full camera/hitstop engine.

## Art direction and starting ranges
- Hitstop: 0.04–0.08 seconds (start 0.06) on a dedicated cosmetic track/visual proxy. Never freeze the actual target or authority state from client code. Let the server define any gameplay stun separately. Do not alter server time, global gravity or shared animation tracks.
- Impact frame: optional 1–2 authored frames (e.g. 0.033 s near 60 FPS); actual presentation depends on render FPS. Contrast + desaturation via a temporary ColorCorrectionEffect on the local Camera; no true pixel inversion is promised. Default off, no rapid repeated flashes, skip on reduced motion/flash preference. Use localized mesh/sprite accents as default readable alternative.
- FOV Kick: start +4–8 degrees relative to current camera, ease back over 0.12–0.22 s. A +12 degree kick from 70 to 82 may suit rare ultimates, not normal combos. Use camera-owner additive offsets; do not fight scripted camera or zoom. Avoid repeated FOV pulses and motion in VR/reduced-motion mode.
- Shake: short damped envelope, directional impulse, stronger at source, optional per-player intensity. Prefer existing camera system; EZ Camera Shake or Spr are optional reviewed dependencies, not mandatory. Do not overwrite base camera CFrame from a second controller.
- Lighting: short PointLight at impact location changes world illumination; Bloom changes rendered glow, not world light. Use shared light budget, no global Lighting edits for a single attack. Reduce or omit on mobile.

## Interface and ownership
`ImpactJuice.Play(config, hooks)` returns cancel or nil. Only local client use; no remotes inside. The optional `hooks.beginMotion(request)` is a project-specific non-yielding adapter that acquires the existing camera/visual-animation owner, returns an idempotent cleanup callback, and must roll back on failure. The request conveys target values and does not implement motion by itself. Existing camera owner is responsible for render ordering, VR/reduced motion, restoration, and not changing gameplay. Do not attach this directly to a client hitbox or unconfirmed damage marker. One active accent per client and minimum spacing protect against uncontrolled stacking. The world impact module can still play when the screen accent is denied.

```luau
-- After confirmed impact; pass the actual project camera adapter only if available.
local cancel = ImpactJuice.Play({
    reducedMotion = userReducedMotion,
    allowFlash = userAllowsFlash, -- default OFF
    character = character,
}, {beginMotion = cameraOwnerAdapter})
-- Call cancel() on cast cancellation; the module also handles expiry/camera replacement.
```
Without an adapter only explicitly enabled local contrast is implemented. No camera movement, FOV or animation speed change occurs. The sample never touches existing post effects, does not own actual camera CFrame, and uses the existing VFXScheduler. Frame durations are elapsed time, not guaranteed displayed frame counts. Adapter must be tested separately before use.

## Acceptance (pending Studio)
- Default settings: no flash, no motion without adapter. Reduced motion disables both. In VR no accent.
- With explicit flash opt-in, verify camera-only instance created and removed after short lifetime; existing effects unchanged.
- Stub adapter logs requests and returns cleanup; check exactly one cleanup on expiry, double cancel, camera replacement, character destruction, death and scheduler denial. Test adapter throws and returns nil. Ensure no additional hooks accepted inside cooldown; missed/denied requests never prevent world telegraph.
- With real adapter, test simultaneous abilities, camera zoom changes, respawn, scene skip and reduced motion changed during active effect. Host calls cancel on preference change. Verify no animation tracks stuck, no camera state drift, no strobing.
- This is uncompiled/unexecuted in Studio at packaging time. Do not call it production-ready.

## API references (checked 2026-12-17)
- https://create.roblox.com/docs/reference/engine/classes/ColorCorrectionEffect
- https://create.roblox.com/docs/reference/engine/classes/BloomEffect
- https://create.roblox.com/docs/environment/post-processing-effects
- https://create.roblox.com/docs/reference/engine/classes/PostEffect
