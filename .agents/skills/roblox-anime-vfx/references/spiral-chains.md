# Spiral energy chains (v1.6)

Technique: sample a helix in root-local space, transform position and tangent to world space, orient each link with CFrame.lookAt, alternate roll by 90 degrees. Constant-radius helix has constant arc length per parameter step. Approximate link length = sqrt((2*pi*r*turns)^2+h^2)/N * 1.15. This overlap is a prototype heuristic, not proof of interlocking.

Art: author a hollow oval mesh with centered pivot, long axis Z, neutral white material, no scripts or children. Use approved mesh assets only. For final art consider separate darker metal and emissive accents; prototype uses Neon and a traveling color pulse, not actual light. Do not substitute solid blocks as final art.

Timing: reveal from base to tip over 0.35 s, rotate at 2.4 rad/s, pulse along normalized chain coordinate, fade over final 0.3 s. Use root-local orientation; for a world-upright chain use a yaw-only frame instead. The mesh remains rigid and does not simulate physical constraints.

Usage from LocalScript: `local cancel = Chain.Play(root, linkMesh, {low=false, duration=2}); if cancel then cancel() end` (call cancel only when interrupted). Supply a clean MeshPart template; its children are intentionally removed. No asset ID included. Only server decides damage, restraint, cooldown and target. Send bounded visual events after validation.

Budget: 24 links high, 12 low, 6 concurrent chains, 30 Hz shared Heartbeat, 120 studs visibility. At most 144 cloned links; hidden chains still consume memory and scheduler iterations. Low quality reduces count, not update frequency; larger links may look less convincing. No per-frame instance creation; no cross-cast pool yet. Cancellation, expiry and root removal destroy all links. Use profiling before choosing production limits.

Studio acceptance: inspect front/side/top; verify link axis, gaps and intersections at minimum/maximum radius and turns; test moving/rotating root, six casts plus rejected seventh, camera distance, root removal, repeated cancel, and 100 sequential casts with instance counts returning to baseline. Compare high/low on actual mobile hardware. Verify no collision, touch or raycast interference. Test integration with seal v1.5 using same start timestamp; no gameplay changes.

Sources: https://create.roblox.com/docs/reference/engine/classes/RunService ; https://create.roblox.com/docs/reference/engine/classes/Model ; https://create.roblox.com/docs/reference/engine/datatypes/CFrame . API design reviewed; module not compiled or executed in Studio.
