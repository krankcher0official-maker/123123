# Flipbook textures — v1.1
Sources: https://create.roblox.com/docs/effects/particle-emitters and https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter

Reference observation (18242.mp4 contact sheet): blue aura has a cyan-white core, dark blue asymmetric flame tips and thin white lightning; the implementation method cannot be inferred from video alone.

## Asset brief
- Start with a 512x512 RGBA atlas, 4x4 grid, 128px cells. Use 8px transparent padding per cell as a starting point; inspect mip bleeding. Keep a consistent pivot and frame order. White/grayscale art allows tinting in Studio. Keep a separate single-frame fallback PNG.
- Author coherent flame silhouettes, not sixteen unrelated blobs. For looping flames ensure first-to-last continuity; for bursts grow, curl, dissipate. Use separate core and outer layers; keep avatar readable.
- Upload through Studio with appropriate permissions; wait for moderation. Supply actual texture IDs. No fabricated IDs.

## Playback
- OneShot spans the particle lifetime; Loop uses FlipbookFramerate (up to 30 FPS). For 16 frames over 0.8 seconds OneShot averages 20 FPS. Random start suits loops, not timed bursts.
- Grid4x4 requires matching atlas layout. Inspect FlipbookIncompatible in Studio after loading. Never disable flipbook on the atlas itself for a manual fallback; swap to a separate static image.
- Suggested aura starting budget: two layers, 8–12 particles/s each, lifetime 0.5–0.8s. These are tuning targets, not engine limits. Approximate live particles = rate × mean lifetime; transparent screen coverage also matters.
- On low quality use the static fallback and fewer/smaller particles; engine may disable flipbooks under memory pressure. Verify actual behavior on device.

## Acceptance
Test isolated LocalScript with valid assets. Inspect first/middle/last frames, front/side/gameplay camera, bright and dark scenes. Trigger 20 simultaneous bursts; compare frame time and instance count before/after. Verify no orphan attachments after expiry or explicit cancellation. Do not mark visual quality verified until Studio inspection.
