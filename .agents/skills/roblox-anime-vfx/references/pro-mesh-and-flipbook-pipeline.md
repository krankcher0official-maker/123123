# Production mesh and flipbook pipeline — v2.2
Source: Gemini roadmap §§1, 3, 5, preserved verbatim in sources/gemini-vfx-roadmap-ru.md. The workflow below adapts it to Roblox; parameters are starting points, not measured production budgets.

## Design first
- Establish gameplay silhouette, direction, radius, primary color and focal point. Sketch anticipation, release, hit and decay as four frames. Use one primary shape, one supporting shape, sparse accents. A stock particle can be useful; expensive software cannot compensate for weak composition.
- Build the primary shape in neutral lighting before glow, shake or post processing. Compare effect at real player camera distance and on a small phone screen.

## Blender mesh briefs
| Asset | Geometry and pivot | UV intent | Motion in Roblox |
|---|---|---|---|
| Slash | Tapered curved ribbon/crescent, origin at swing pivot; start with 16–32 sections | U along arc, V across thickness | sweep/scale, transparency fade, secondary narrower core |
| Shockwave | Flat annular ring, centered origin, local +Y normal | U around ring, V across width, check seam | grow outward along surface, thin then fade |
| Beam | Short centered cylinder or tapered ribbon, declared local +Z length axis | U along length, V across circumference/width | scale length, add Beam core and scrolling accents |
| Tornado | Tapered helical ribbon with open interior, origin at ground center | U along spiral, V across width | rotate and expand separate layers, fade from top |

1. In Blender, use low-poly editable geometry; avoid dense subdivision for thin silhouettes. Apply rotation/scale, check normals and nonzero thickness where backface loss matters. Place origin intentionally and document local axis.
2. Unwrap with a checker image. Inspect seams and stretching. Keep a consistent UV direction and padding. Use RGBA mask textures with clear center/edge falloff, not opaque square borders.
3. Export through supported mesh import workflow; verify orientation, pivot, dimensions and texture loading on an isolated Studio test asset. Save source .blend plus exported mesh and original textures outside runtime folders. Use imported MeshPart templates when ready, examples/ArcMesh.luau only for prototyping.
4. Disable collisions/touch/query and unnecessary shadows on decorative parts. Use pooled clones for frequently used effects, with reset of size, CFrame, transparency and texture state. Reserve shared budget before spawn.
5. Animate transform/opacity with TweenService or shared scheduler; avoid simultaneously tweening CFrame and independently writing it each frame. SurfaceAppearance UVs map textures but are not an arbitrary Unity/Unreal shader graph. Beam.TextureSpeed scrolls Beam textures; do not assume generic runtime UV offset for MeshPart. For apparent scrolling on imported meshes use authored moving mesh layers, swapped approved textures when justified, or Beam/Trail-based accents. Test seams and alpha behavior in Studio.

## Flipbook authoring
- EmberGen: choose when volumetric smoke/fire/simulated explosions justify it; render transparent sprite sequence from fixed camera and exposure. After Effects, Photoshop or free Krita can create stylized lightning, smears, smoke and radial masks without EmberGen. Tools are optional; no purchases assumed.
- First create a 4x4 RGBA atlas, consistent pivot and cell padding. Existing references/flipbooks.md covers upload, runtime compatibility, OneShot and static fallback. 2x2 is useful for tiny quick accents; 8x8 only after checking texture memory and sufficient per-cell resolution. For a burst, build expansion → peak → breakup → decay; for loops, inspect the wrap seam. Keep separate still fallback and original source frames.
- Use approved asset IDs only, and document atlas layout, frame order, texture owner/license, expected duration and fallback. Never assume external engine material nodes are available in Roblox.

## Five-layer impact lab (example timeline, seconds relative to confirmed impact)
| Layer | Start | End | Art direction |
|---|---:|---:|---|
| Core flash | 0.00 | 0.06 | small bright localized core, no full-screen flash by default |
| Mesh shockwave | 0.00 | 0.28 | strong expanding silhouette, ease-out then fade |
| Smoke flipbook | 0.04 | 0.75 | slower, desaturated, does not hide target |
| Sparks | 0.01 | 0.38 | directional motion, gravity and staggered sizes |
| Local light | 0.00 | 0.12 | short PointLight pulse if budget allows; Bloom is screen post, not world light |
Use ImpactBurst for existing geometry, FlipbookBurst for atlas playback, and ImpactJuice for optional local accents. These durations are illustrative; tune to reference. On low quality retain core/shockwave, reduce smoke and sparks, omit dynamic lights and screen flash. Do not force all five layers on every attack.

## Acceptance
Inspect at 0/50/150/300/750 ms, front, side and real camera; capture silhouette without post FX. Confirm no atlas seams, reversed UVs, unwanted opaque squares, negative scaling or remaining objects. Test 1/5/20 simultaneous impacts, missing assets and early cancellation; record frame-time P95 and budget baseline. Actual Blender assets and Studio visual tests are pending in v2.2.

## API references (checked 2026-12-17)
- https://create.roblox.com/docs/parts/meshes
- https://create.roblox.com/docs/art/modeling/texture-specifications
- https://create.roblox.com/docs/reference/engine/classes/Beam
- https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter
- https://create.roblox.com/docs/reference/engine/enums/ParticleFlipbookLayout
- https://create.roblox.com/docs/reference/engine/enums/ParticleFlipbookMode
