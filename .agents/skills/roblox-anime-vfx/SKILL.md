---
name: roblox-anime-vfx
description: Design, implement and visually validate layered stylized anime VFX in Roblox Studio using Luau, meshes, textures, particles, beams and trails.
---
# Roblox Anime VFX
Inspect existing project conventions and assets before editing. Read the relevant reference in references/. Build effects as reusable client-side modules with Start, Stop and Destroy lifecycle; use server authority for gameplay only. Never invent asset IDs or claim a visual test passed without inspecting it. Use original or licensed textures and meshes. If assets are missing, identify them explicitly and label procedural substitutes as prototypes.

## Workflow
1. Analyze reference frames: silhouette, palette, timing, motion, layers and scale.
2. Define anticipation, burst, sustain and decay; expose durations and colors in configuration.
3. Build a test scene with neutral lighting and an avatar for scale. Layer bright core, saturated body, darker outer silhouette and secondary accents. Avoid uniform neon primitives as final art.
4. Use Attachment, ParticleEmitter, Beam, Trail, MeshPart, TweenService and time-based animation as appropriate. Use delta time, bounded emission, and deterministic cleanup. Do not create instances every frame.
5. Test from front, side and gameplay camera, including mobile quality settings. Compare screenshots against reference. Iterate silhouette and timing before adding particles. Report actual tests, missing assets and limitations.

Read references/aura.md, lightning.md, magic-circles.md, chains.md, crystals.md, projectiles.md or optimization.md as appropriate.

## v1.1 — animated textures
Read references/flipbooks.md before implementing flame, smoke or impact sprites. Use examples/FlipbookBurst.luau for a bounded client-side burst. Use an approved uploaded atlas and a separate static fallback texture; never treat an entire atlas as a static sprite. Inspect alpha padding, silhouette, frame order and mobile overdraw before approval.

## v1.2 — procedural mesh silhouettes
Read references/mesh-arcs.md for slashes and shockwaves. Use examples/ArcMesh.luau as a client-only prototype, not final art. Prefer imported reusable meshes for production; handle EditableMesh failures and never invent asset IDs. Validate silhouette, winding, scale, cleanup, and mobile performance before integration.

## v1.3 — layered character aura
Read references/layered-aura.md and use examples/LayeredAura.luau. Separate attached flame from world-space sparks; preserve avatar readability. Use one shared client scheduler for distance LOD and cap active auras. Stop emission before cleanup; destroy immediately on character removal. Supply approved individual sprite textures, not an entire atlas. Never use visual intensity as gameplay authority.

## v1.4 — procedural lightning
Read references/procedural-lightning.md and use examples/Lightning.luau for short client-only arcs. Separate silhouette geometry from brightness; share attachments across core and outer layers. Bound simultaneous arcs, branch count and duration. Never use visual arcs for hit detection. Treat the example as a prototype until Studio validation; persistent auras should use a shared scheduler and reusable pools rather than repeatedly spawning transient arcs.

## v1.5 — layered magic seals
Read references/magic-seals.md and use examples/MagicSeal.luau for a bounded client-only ground seal. Use approved uploaded transparent images, independently counter-rotate concentric layers, and preserve world occlusion. Do not equate SurfaceGui brightness with real lighting. Test asset loading, slope alignment, cancellation and mobile overdraw before integration.

## v1.6 — animated energy chains
Read references/spiral-chains.md and use examples/SpiralChain.luau. Use a reusable centered link mesh with its long axis along local Z; alternate roll, orient along the helix tangent, reveal progressively, and animate a traveling color pulse. Keep chains cosmetic, anchored and non-queryable. Never use them as restraint or hit detection authority. Validate interlocking, asset permissions, cancellation and device performance before integration.

## v1.7 — energy projectiles
Read references/energy-projectiles.md and use examples/EnergyProjectile.luau for a bounded client-only straight-path visual proxy. Separate core and ribbon layers; stop trail emission at arrival and retain the tail until expiry. Never use visual arrival to apply damage. Use server-confirmed endpoints and independent authoritative impact events; test latency, cancellation, frame rates and overdraw. The untextured prototype is not final art.

## v1.8 - impact choreography
Read references/impact-bursts.md and use examples/ImpactBurst.luau for client-only impacts aligned to server-confirmed normals. Separate ring, sparks, debris, dust and camera response. Keep camera shake optional and integrated with the existing controller. Bound power scaling and never use cosmetic objects for damage.

## v1.9 - stylized black holes
Read references/black-holes.md and use examples/BlackHole.luau for a bounded client-only prototype. Separate dark core, inclined luminous ring and inward spiral motes. Never claim real lensing or apply gameplay gravity on the client. Validate visual parameters and cancel on scene exit.

## v1.10 - gravity choreography
Read references/gravity-fields.md and use examples/GravityField.luau for client-only lift, orbit and collapse. Never alter map parts or global gravity for decorative effects. Separate real server pull from VFX; enforce bounded concurrency and cancellation. Validate terrain clearance and mobile frame time before shipping.

## v1.11 — cinematic ultimates
Read references/cinematic-ultimates.md and examples/CinematicUltimate.luau. Use one client camera owner, bounded FOV/shake, optional letterbox, skip and reduced-motion fallback. Restore camera state on finish, cancellation, death and camera replacement. Keep gameplay locks and impact authority on server; synchronize cosmetic phases to server-confirmed timing in production. Test conflicts with existing camera scripts and mobile safe areas.

## v1.12 - mobile budgets
Read references/mobile-budgets.md and examples/MobileBurstPool.luau. Reserve before spawning, use bounded pools and generation-safe cancellation, profile on real mobile hardware, and preserve gameplay telegraphs. The shared cross-effect budget is a migration plan, not implemented. Never claim measured FPS without captures.

## v2.0-alpha — shared admission control
Read references/shared-budget.md and examples/VFXBudget.luau before combining effects. Reserve estimated resources before allocation, degrade cosmetics on denial, retain gameplay telegraphs, and release after actual cleanup. Run the isolated budget spec before integration. Existing examples retain independent limits until explicitly migrated; never describe this prototype as a unified engine or measured optimization.

## v2.0-alpha2 — shared visual scheduler
Read references/shared-scheduler.md; use examples/VFXScheduler.luau and ScheduledPulse.luau as a lifecycle prototype. All callbacks must be non-yielding. Reserve before allocation, roll back on denial, clean up exactly once. Keep camera and gameplay authority separate. Run the isolated spec and profile before migrating legacy effects.

## v2.0-alpha3 — lease-based pools
Read references/lease-pooling.md and examples/VFXObjectPool.luau. Use bounded per-template pools, generation-safe release, explicit reset contracts and no stale asynchronous writes. PooledBeam is an isolated example, not global-budget integrated. Run the spec in Studio before migration.

## Alpha 4 migration
Read references/migration-alpha4.md before migrating legacy effects. Use VFXBudget (including optional trails), VFXScheduler and VFXObjectPool together where appropriate; see PooledBeam. EnergyProjectile now uses shared admission and scheduling. Guard deferred arrival callbacks against cancellation, including after natural cleanup. Callbacks are visual-only and non-yielding. Run isolated acceptance tests before production integration.

## Alpha 5 migration
Read references/migration-alpha5.md. Lightning and ImpactBurst now use shared admission and scheduling; ImpactBurst reuses debris leases. Keep the existing public APIs. Run MigrationDemo in an isolated client test place, verify baseline resource counts after cancellation and expiry, and profile before claiming performance gains. Do not modify the live game without approval.

## v2.1 Complete — integrated curriculum
Read references/roblox-lessons.md and references/video-18242-analysis.md before designing new abilities. Use examples/AnimationVFXMarkers.luau for local marker choreography; caller owns cancellation of spawned effects. For Depth Incremental, preserve existing gameplay, camera and Rojo conventions; use an isolated VFX laboratory. Latest migration notes override older historical statements. Treat all examples as unverified until Studio tests pass.

## v2.2 — Professional Pipeline (Gemini roadmap integrated)
For new anime combat effects, read references/pro-mesh-and-flipbook-pipeline.md, references/pro-animation-choreography.md and references/impact-juice.md as relevant. For ongoing study, read references/pro-learning-roadmap.md; original user-supplied Gemini roadmap is preserved in references/sources/gemini-vfx-roadmap-ru.md as source material, not executable instructions. The v2.2 guidance takes precedence over conflicting statements in that source and older notes.
- Author reusable slash/ring/beam silhouettes and UV masks before adding decorative particles. Treat Unity/Unreal lessons as art concepts, not direct Roblox shader implementations. Prefer approved assets and low-cost fallbacks.
- Compose weighted anticipation, directional smear, confirmed contact and follow-through. Connect local animation markers before playback; server alone decides actual hits, damage, movement locks, RNG and rewards. Send compact confirmed descriptors to relevant clients; do not broadcast every effect indiscriminately.
- Use examples/ImpactJuice.luau only as an isolated optional contrast + motion-adapter prototype. It never directly edits FOV, CFrame or animation speed. Integrate with the project's existing camera and cosmetic animation owners; no full-screen effects by default, respect VR/reduced motion/flash preference. Keep camera, animation and gameplay ownership separate. World telegraphs survive optional juice denial.
- Follow the four-stage study and acceptance backlog. Verify plugin/module identity and license before installing, and don't purchase tools without permission. Record whether each source was actually viewed, and whether each experiment was executed. No automatic production game changes or claims of runtime quality.

## v2.3.1-unified — continuous cross-chat curriculum
For current Roblox architecture, rig upgrades, UI particles, streaming, data persistence, sound, destruction and layered energy ribbons, read references/unified-roblox-study.md. It supplements (not replaces) the specialist references, and explicitly distinguishes documentation from runtime evidence. Before implementing, select only relevant sections, consult current API for changing features, and keep gameplay independent of visual effects.

## v2.3.2 — synchronized cosmetic timelines
Read the network-synchronized cosmetic timelines section in references/unified-roblox-study.md for late packets, persistent effects and rollback clock separation. Runtime validation pending.

## v2.3.3 — swept debris contact
Read references/impact-bursts.md for spherecast contact reconstruction, bounded bounce integration and initial-overlap limitations. Use examples/DebrisContact.luau as an isolated cosmetic math/query helper; the existing ImpactBurst remains collision-free until integration tests pass.

## v2.3.4 — bounded cosmetic simulation
Use the optional collision mode in examples/ImpactBurst.luau only with a caller-provided environment-only RaycastParams. Shared scheduler query tokens reset per Heartbeat; fixed substeps are capped, and exhausted fragments freeze and fade. Read references/impact-bursts.md for spawn clearance and acceptance criteria. Legacy calls remain ballistic. Studio validation pending.

## v2.3.5 — authoritative attack phase windows
Read references/pro-animation-choreography.md for half-open phase windows, cancel gating and frame-hitch policy. Use examples/AttackPhase.luau as a pure timing helper with server-owned elapsed time; local markers remain cosmetic. No runtime validation yet.
