# Cinematic ultimates — v1.11

Use a single client camera owner. Never lock movement in a visual module; if gameplay requires a lock, the server owns it and releases it on timeout, death and cancellation. The sample refuses existing Scriptable cameras and VR/reduced-motion requests. Integrate with the existing camera coordinator before production; another script setting Scriptable cannot be detected reliably.

## Timeline
0–18%: blend into orbit and letterbox. 18–58%: anticipation. 58%: impact accent (small local translation, FOV pulse). 58–80%: aftermath. 80–100%: restore view. Use server-confirmed impact timestamp for gameplay/VFX synchronization in production, not this demo's normalized phase. For late events skip expired phases. Slow only cosmetic tracks, never Workspace gravity or server combat time. Animation markers may trigger cosmetic cues; do not authorize damage from a client marker.

## Example
```luau
local cancel = CinematicUltimate.Play({target = rootPart, duration = 2.4, reducedMotion = false})
-- call cancel() on skip or scene interruption if non-nil
```
The sample does not disable input, play character animations, emit impact VFX or implement network synchronization. Use existing modules separately. No camera collision avoidance; test near walls. Letterbox must not obscure essential HUD; test phone safe areas. Provide skip and reduced-motion preference in host UI. Do not start a second camera controller during the scene.

## Validation in Studio (pending)
Test normal finish, double cancel, death, respawn, target removal, camera replacement, concurrent request, VR/reduced motion, low FPS and narrow mobile screen. Verify no remaining GUI or render binding, and restored FOV/type. Test existing custom camera integration separately. Inspect camera clipping and motion comfort. No Studio or Luau compiler verification performed.

## Official sources
- https://create.roblox.com/docs/workspace/camera
- https://create.roblox.com/docs/reference/engine/classes/Camera
- https://create.roblox.com/docs/reference/engine/classes/RunService/BindToRenderStep
