# Technical animation and cinematic choreography — v2.2
Adapted from Gemini §§2–3 and 5, with Roblox client/server and accessibility constraints.

## Blender → Roblox
Choose the actual R6 or R15 rig (do not assume interchangeability). Export a rig with a known rest pose, joint hierarchy and scale; keep an untouched copy. A third-party Blender Animations bridge is optional. Verify plugin author, permissions, source/license, Blender and Studio compatibility; never install unreviewed code. Use an isolated place to test a round trip before building a whole combo.
- Establish FK poses and center of mass. Use IK feet to maintain contact when the character is planted, tune pole targets, and bake supported animation channels before export. IK does not guarantee no foot slide; match root displacement and check the imported result.
- In Graph Editor, design spacing and acceleration: controlled slow anticipation, fast asymmetric release, clear contact, follow-through and recovery. Avoid equal spacing/easing across all joints. Watch feet, hips, shoulder and fist trajectories separately.
- Validate exported rig, motion, loop setting, priority, interpolation, ownership of published animation and marker retention. Add markers in Studio if the bridge loses them. Camera, light and VFX animation may require separate runtime code; do not assume the exporter handles arbitrary properties.

## Moon Animator 2
Use as an optional multi-rig/camera authoring tool for cinematics. First block a shot with no VFX; then align camera, contact poses and effect cues. Record named track/marker timing and export formats. Inspect resulting assets and generated scripts; integrate camera tracks through the project's single camera owner. If unavailable, use Studio Animation Editor + a typed Luau timeline; retain the same cue sheet.

## Example combo cue sheet (30 FPS authoring, illustrative)
| Frame | Time | Marker | Motion/VFX |
|---:|---:|---|---|
| 0 | 0.000 | Charge | weight shifts toward rear leg; energy starts |
| 6 | 0.200 | Windup | torso counter-rotates, fist pulls back |
| 10 | 0.333 | Swing | hips drive fist; short smear along actual trajectory |
| 12 | 0.400 | Impact | local choreographic cue; confirmed server hit separately supplies hit effect |
| 14 | 0.467 | FollowThrough | shoulder and torso overshoot; ring/particles expand |
| 22 | 0.733 | Recover | body settles, trailing layers decay |

Use anticipation, staging, timing/spacing, arcs, overlapping action, follow-through, exaggeration and secondary action from animation fundamentals. Smear is an authored brief stretch/ribbon on a directional action, not an arbitrary long neon cylinder. At 30 fps 1–2 authored frames span ~33–67 ms; choose time-based playback under variable frame rates. Avoid obscuring hit telegraphs.

## Runtime contract
- Connect AnimationTrack:GetMarkerReachedSignal before Play; examples/AnimationVFXMarkers.luau provides local binding. Track cancel functions for every spawned effect separately. Cleanup on Stopped, Destroying, death, character removal and scene cancellation. Deduplicate per cast/marker/loop iteration as appropriate.
- Markers may drive cosmetic swing, sound and anticipation. Server independently owns ability state, cooldown, hitbox, damage, RNG and actual gameplay stun. A local marker named Impact is not proof of a hit. For confirmed hits dispatch a compact server descriptor (castId, effectKey, position, normal, bounded intensity, seed, server timestamp) to relevant clients. FireClient for proximity/specific camera response, FireAllClients only if every client needs it. Never trust client-supplied damage or marker timings.
- Align predicted cosmetics with confirmation, dedupe by castId and phase, skip expired cues on late arrival. Use Workspace:GetServerTimeNow for shared time when appropriate; exact hit handling is project-specific. Don't send animation transforms every frame. Validate finite parameters and distance.
- Do not use blanket task.wait chains to align animation. A shared elapsed-time timeline is appropriate for non-animation cues; use server authority for gameplay deadlines even if a local animation is paused. Cosmetic hitstop affects only a dedicated local visual proxy or safely owned track; never pause a shared Animator or target movement from a VFX script.

## Review checklist
Check silhouette and impact timing at 0.25x and normal speed, foot contact, R6/R15, interruption, speed changes, repeated/looped markers, low FPS, 100–250 ms simulated latency, miss vs hit, death/respawn, camera replacement, multiplayer observers and mobile reduced motion. A visible hit at the wrong server outcome fails. Do not mark the combo complete without actual imported animation and runtime captures.

## Sources
- https://create.roblox.com/docs/animation/events
- https://create.roblox.com/docs/scripting/events/remote
- https://create.roblox.com/docs/projects/client-server
- https://www.youtube.com/watch?v=uDqjIdI4bF4 (Alan Becker, reference queued; not fully viewed)

## Authoritative phase windows (2026-12-31)
Use one immutable server-owned timing definition per move, in seconds, with half-open intervals [start,end). Example: anticipation 0–0.40, active 0.40–0.48, recovery 0.48–0.80; combo input allowed 0.55–0.70. These are illustrative tuning values, not measured results. Strong poses: rear-loaded anticipation, hip-led acceleration, clear contact silhouette, asymmetric follow-through. Author the Impact marker at 0.40 for local swing accents; confirmed hit effects remain separate. Roblox documents named marker signals and optional string parameters (https://create.roblox.com/docs/animation/events, reviewed 2026-12-31).
Use AttackPhase.luau with elapsed time derived from a server-owned start time. Never accept elapsed time, phase or hit claims from the client. A cancel window permits a transition only after the server checks move eligibility, cooldown, resources and character state. A visual hitstop must not extend gameplay windows. If a server tick skips the whole active interval, do not retroactively grant damage from a cosmetic marker; choose an explicit project-specific server collision sampling policy. Track hit targets per cast and invalidate the cast on death/interruption. No automatic hitbox or remote handler is supplied.
Isolated acceptance cases: at 0.399 anticipation; 0.40 active; 0.48 recovery; 0.80 finished; combo allowed at 0.55 but not 0.70. Reject negative, NaN and infinite elapsed time. Test interrupted casts, repeated markers, low FPS and delayed packets. Static review only; Studio execution pending.
