# Shared scheduler and lifecycle (alpha 2)
Sources checked 2026-12-14 UTC:
- https://create.roblox.com/docs/reference/engine/classes/RunService — Heartbeat(deltaTime), PreRender, camera-specific render bindings.
- https://create.roblox.com/docs/performance-optimization/microprofiler — custom script profiling and frame spikes.

Use one Heartbeat for ordinary cosmetic world animation. Keep camera ownership separate. Use elapsed seconds, not frame counts; sample at 15/30 Hz without catch-up loops, and always sample the final state. This is a variable-step visual scheduler, not a physics integrator. Callbacks MUST NOT yield (including cleanup); no task.wait or remote invocation. Snapshot iteration allows cancellation and insertion during callbacks; new jobs begin next tick. Cleanup is invoked once, even on update failure. A failing cleanup is logged, not retried. No guarantee of recovery from yielding callbacks. Limit 64 jobs, 60 seconds each; these are prototype choices, not Roblox limits. Snapshot allocation per frame is a tradeoff to profile later.

## Integration
ScheduledPulse is a minimal cosmetic example using VFXBudget and VFXScheduler together. Reserve before allocation; release after destruction; rollback on allocation or scheduler denial. Existing modules are not migrated. Keep telegraphs independent of decorative admission. Never schedule damage or server gameplay here. For projectile arrival callbacks, use a cancellation token checked at execution time; migration pending.

## Acceptance
Run VFXScheduler.spec from a LocalScript in an empty test place, then spawn 64 jobs and verify denial of job 65, cancellation during update, callback error isolation, cleanup once, final sample after long frames, and zero active jobs after expiry. Check budget returns to baseline after repeated ScheduledPulse bursts. Compare MicroProfiler VFXScheduler label and p95 frame time against baseline on actual mobile hardware. No Studio or Luau execution performed for this release.
