# Professional training backlog — v2.2
Read this with sources/gemini-vfx-roadmap-ru.md and roblox-lessons.md. The roadmap is a curriculum, not evidence that videos, tools or exercises were completed. Existing v2.1 work remains intact.

## Study sources and adaptation
| Source | Study target | Expected output | Status |
|---|---|---|---|
| Gabriel Aguiar Prod. — https://www.gabrielaguiarprod.com/tutorials | Primary shape, contrast, timing, textures, game VFX breakdowns | Sketch + Roblox reconstruction of a slash/impact | Source identified, individual lessons pending |
| CGHOW — https://www.youtube.com/channel/UCN-XH6BI85RG2-Hj7C9oWOw | Niagara layering, smoke, sparks, portals | Layer map + equivalent Roblox primitives | Source identified, lessons pending; do not copy shaders directly |
| Alan Becker — https://www.youtube.com/watch?v=uDqjIdI4bF4 | 12 principles, especially anticipation, timing, arcs and follow-through | Pose sheet and timing chart | Video identified, full viewing pending |
| GnomeCode — https://gnomecode.com/learn | Luau architecture, animation flow | Typed client/server example with cleanup | Tutorial portal identified, lesson selection pending |
| Roblox DevForum — https://devforum.roblox.com/ | Mesh VFX, Flipbook textures, Impact Frames, Client VFX replication, VFX Resizer | Verified links, license and integration notes | Search backlog |
| HiddenDevs / RoDevs | Art feedback and production breakdowns | Reference critique with permissions | Mentioned by Gemini; communities/channels not inspected |

Never claim a fixed percentage of Unity/Unreal techniques transfers to Roblox. Translate concepts (silhouette, envelope, color, timing, layer order), then choose actual Roblox-supported primitives; custom shader graphs, depth distortions and post-process inversion may lack direct equivalents. Official documentation remains the API source of truth even when study focuses on advanced community lessons.

## Tools: optional, not preinstalled
- Blender for meshes, UVs, rigging, IK and graph editor; free core pipeline. Blender Animations bridge candidate: https://create.roblox.com/store/asset/16708835782/Blender-Animations-ultimate-edition-beta (listing found, plugin not audited).
- EmberGen for simulation-based flipbooks; Krita for a no-cost hand-authored texture workflow; After Effects/Photoshop optional. No installation or purchase performed.
- Moon Animator 2 candidate: https://create.roblox.com/store/asset/4725618216/Moon-Animator-2 (link surfaced in DevForum, verify listing/compatibility before use). Native editor + Luau is fallback.
- EZ Camera Shake and Spr: evaluate existing project modules first. Verify exact repo/author, current API, source/license and cleanup before adding. No third-party module bundled or installed.
- VFX Emit / Resize plugins: generic utility categories, not uniquely identified products. Prefer safe local Studio test commands or inspected plugins. Check resizing of Attachment offsets, Beam widths, particle sizes and motion speed separately. Never install ambiguous free models/scripts blindly.

## Four-stage practical curriculum (all runtime acceptance pending)
1. Mesh lab: author crescent, ring and cylinder in Blender; export/import; validate pivot, UV checker, alpha and simple TweenService animation. Deliver source files, approved IDs, captures and mobile metrics. Read pro-mesh-and-flipbook-pipeline.md.
2. Five-layer impact: author one 4x4 smoke atlas and fallback; compose core, wave, smoke, sparks and light. Compare reference against 5 timestamped captures; test low tier and shared budget denial. Deliver assets and reusable config.
3. Juice: use ImpactJuice and integrate actual existing camera controller; build hitstop only on local proxy, optional contrast, FOV/shake with restoration. Test preference and cancellation paths. Deliver adapter and test log; no new camera controller in live game.
4. Combo and cinematic: create a weighted strike with IK/FK, smear and recovery; export animation and markers; align with server-confirmed impact, add optional Moon Animator shot. Test miss/hit, latency, interruptions and mobile. Deliver marker sheet, published permitted IDs and runtime captures.

## Learning loop for Codex or scheduled study
Pick one uncompleted technique. Retrieve the exact lesson/page and note whether full video, transcript, frames or only title/description were accessible. Record URL, access date, relevant timestamp or section, what the source demonstrates, Roblox translation and gaps. Produce one reference patch, one minimal experiment or asset brief, and acceptance criteria. Separate observations, hypotheses and measured Studio results. Re-read related references and avoid duplicate additions. Run tests only in isolated VFX lab; never modify production gameplay or invent asset IDs. Update CHANGELOG and preserve original files. If source unavailable, log the blocker and switch to another verified resource; never mark it studied just from a title.

## Art critique rubric (0–2 each, targets not actual score)
Silhouette/readability; timing/weight; palette/contrast; coherent layering; animation/VFX sync; mobile frame time and cleanup; accessibility and multiplayer safety. Fail regardless of score on authority breach, leaked objects, missing rights or untested claims. First fix primary silhouette or timing before adding detail. Provide one concrete defect, its cause, smallest corrective change and before/after evidence for each weak score.
