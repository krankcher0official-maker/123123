# Layered aura: art direction and implementation

Reference target: blue anime energy surrounding an avatar, not a solid neon sphere. Use a narrow pale core, saturated larger flame tongues and detached directional sparks. Keep face and hands readable. Add ground rings and lightning separately only after the silhouette works.

## Technique
- Attached core and shell: LockedToPart=true, upright billboard orientation. Sparks: LockedToPart=false, velocity-aligned. This separates character-following energy from the wake.
- Use distinct size, opacity and speed envelopes; avoid identical layers. LightEmission controls blending, not actual scene illumination.
- Charge 0–0.35 s, one spark burst at 0.35 s, sustain with a subtle rate pulse, reduce emission in final 0.3 s, then allow up to 0.7 s for particles to expire. Stop disables emission; Destroy removes immediately.
- Example uses single-frame transparent sprites; for animated flame use approved atlas and flipbook settings from flipbooks.md. Do not assign atlas as a static sprite.
- Budget estimate at full near rate: (24+14+12)*0.5 = 25 steady particles per aura, plus burst. Low/far: (10+4)*0.5 = 7. These are estimates, not measured FPS. Large transparent sprites can still dominate fill rate.
- Example caps 12 concurrent auras per client and uses one Heartbeat connection with 10 Hz updates. Beyond 120 studs emission stops; existing particles expire. At 55 studs shell is disabled. Thresholds are prototype values; tune with hysteresis if boundary flicker is visible. Explicit lowQuality is caller-controlled, not automatic device detection.

## Integration
Require examples/LayeredAura.luau from a LocalScript; call Start(root,{flame=approvedFlameTexture,spark=approvedSparkTexture,color=Color3.fromRGB(30,130,255),duration=5,lowQuality=false}). Handle nil when budget exhausted or root already has aura. Call handle.Stop() on ability end and handle.Destroy() on character removal. Server validates ability and sends cosmetic event; client never decides damage. Do not install in live game before approval.

## Studio acceptance checklist (not yet run)
1. Front/side/back and gameplay camera: silhouette visible, no opaque rectangle, face readable.
2. Walk, sprint, jump, teleport: flame follows root; sparks shed naturally. Check R6/R15 and scale; adjust attachment height per rig.
3. Test at 54/56 and 119/121 studs; check transitions and camera changes.
4. Stop during charge and sustain; destroy character; repeat 50 times; ensure no orphan attachments or scheduler connection after last effect.
5. Spawn 1, 6, 12 and 13 auras; verify cap, compare frame time and GPU overdraw on low/high graphics and real mobile hardware. Compare against baseline; record p95 frame time.
6. Verify texture permissions in published private test place. No fabricated IDs.

Official API: https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter
Particle authoring: https://create.roblox.com/docs/effects/particle-emitters
