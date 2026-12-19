# Cross-disciplinary Roblox curriculum
Provenance: synthesis of previous documentation-based lesson reports, not a transcript or verified viewing of the 15 YouTube videos (0 fully viewed in those reports). Links below are official reference entry points; no new web verification in this packaging run.

## Luau and authority
Use --!strict, typed ModuleScripts, explicit configuration and narrow APIs. Server validates ability ownership, cooldown, distance, finite inputs, target and rate; server computes damage, RNG and rewards. Clients render server-confirmed cosmetic descriptors, never decide damage. Avoid sending per-frame transforms over RemoteEvents. Use deterministic seeds for visual variety, not gameplay authority.
Sources: https://create.roblox.com/docs/scripting/security/server-side-detection and https://create.roblox.com/docs/scripting/events/remote

## Animation, rigging and timing
Use Animator and AnimationTrack markers (Charge, Release, Impact, Recover) for local VFX/audio choreography. Connect before Play; disconnect on cancellation, track stop or character removal. Do not rely on client markers for authoritative damage. Account for animation speed changes, loops and interrupted tracks. Check R6/R15 attachments separately; use Motor6D/bones for authored motion, IKControl only where appropriate. Avoid fighting an existing Animator or camera controller.
Sources: https://create.roblox.com/docs/animation/events and https://create.roblox.com/docs/reference/engine/classes/Animator and https://create.roblox.com/docs/reference/engine/classes/IKControl

## Building and art pipeline
Use reusable MeshParts, consistent pivots, scale and orientation, attachments for sockets, WeldConstraint for rigid equipment. Cosmetic parts: anchored when world-space, CanCollide/CanTouch/CanQuery false, no unnecessary shadows. Use original/licensed assets; check mesh import and texture permissions. PBR SurfaceAppearance is useful for material contrast, not a substitute for emissive VFX. Preserve readable silhouettes under normal gameplay lighting; avoid global lighting changes for a single player's ability.
Sources: https://create.roblox.com/docs/art/modeling and https://create.roblox.com/docs/reference/engine/classes/SurfaceAppearance

## Physics, UI and audio
Use raycasts with explicit filters for surface alignment; real hitboxes and impulses are server-authoritative. Cosmetic debris should not affect physics. Prefer modern constraints for real movement. Local camera and UI must restore state on death, cancellation and respawn; support reduced motion and safe areas. Synchronize short spatial sounds with visual phases; bound simultaneous voices. Never change global gravity for a cosmetic ability.
Sources: https://create.roblox.com/docs/workspace/raycasting and https://create.roblox.com/docs/physics/mover-constraints and https://create.roblox.com/docs/sound

## Performance and acceptance
Pool expensive recurring structures only after measuring; cap active and idle objects, avoid transparent overdraw and excess lights. LOD by distance and device performance, preserving gameplay telegraphs. Streaming may remove targets: cancel or gracefully degrade. Measure frame-time P50/P95/P99, memory and instance counts on desktop and real mobile, before/after identical stress tests. Verify repeated cancellation, death, respawn, missing assets and simultaneous abilities. Never label unexecuted examples production-ready.
Sources: https://create.roblox.com/docs/performance-optimization/improve and https://create.roblox.com/docs/performance-optimization/microprofiler and https://create.roblox.com/docs/workspace/streaming
