# Layered magic seals
Use two concentric transparent white textures tinted independently, not dozens of physical rune parts. Outer ring defines silhouette; inner ring carries the focal symbol. Counter-rotate at 45 and -75 degrees/sec. Fade in over 0.25s, sustain, fade out over 0.35s. Optional separate burst via FlipbookBurst, not implemented in MagicSeal.

## Integration
Import assets/seal-outer.png and assets/seal-inner.png in Studio, wait for approval and supply actual image asset URIs. Preload in a separate loading stage and verify IsLoaded; do not block combat on loading. Call MagicSeal.Play(surfaceFrame, {outer=outerUri, inner=innerUri, low=false}); surfaceFrame.Position is the ground contact and its UpVector is the ground normal. Use a cosmetic raycast or server-provided contact. On uneven ground a flat seal can intersect terrain; choose a smaller diameter or a flat platform. Returned function cancels immediately; nil means culled or budget exhausted. Never use the seal as a damage hitbox.

## Budget and validation
8 concurrent seals per client, 120 studs cutoff, fixed 256/512 canvas, 15/30 Hz updates. These are prototype budgets, not measured FPS. SurfaceGui caching is invalidated by descendant changes, so measure animated UI cost and consider static decals for distant seals. AlwaysOnTop=false preserves occlusion. LightInfluence=0 does not illuminate nearby objects. Verify from overhead, low angle, behind a wall, on slopes, with missing assets and repeated cancellation; test 1/8 simultaneous effects and compare frame time on mobile. No Studio tests performed.

Sources: https://create.roblox.com/docs/reference/engine/classes/SurfaceGui ; https://create.roblox.com/docs/reference/engine/classes/ImageLabel ; https://create.roblox.com/docs/ui/in-experience-containers
