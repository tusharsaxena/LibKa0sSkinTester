# 03 Decisions

Pre-decided by the cross-repo run (`Ka0sAddonsCommonTasks/docs/2026-12-19-PERF_LOADS_WINDOWS/04_EXECUTION_PLAN.md`
M4 and `M4_REVENDOR_STEP.md`); non-interactive, no interview, no GitHub issue filed.

| Candidate | Decision | Source |
|---|---|---|
| Stepper + LoadingState for the showroom sections | adopt: PL-R-LibKa0sSkinTester | 01_AUDIT.md §5 item 1 |
| First-run picker out of `OnEnable` (WhenIdle) | adopt: PL-R-LibKa0sSkinTester | §5 item 2, S-2 |
| `fontPreload` / `skinPickerWarm` idle | adopt: PL-R-LibKa0sSkinTester | X-7, X-8 |
| Open/transition timers, long-frame watch, timing section | adopt: PL-R-LibKa0sSkinTester | LibKa0s#149 |
| `stepReports` + `CancelReport` | adopt: PL-R-LibKa0sSkinTester | X-9 |
| Budget scenarios in `tests/perf.lua` | adopt: PL-R-LibKa0sSkinTester | §5 item 5 |
| Search box sample with text | adopt: PL-R-LibKa0sSkinTester | §5 item 4 |
| Kept tabs (`keep`, `ViewSwitch`, `ForgetTabs`) | adopt: PL-R-LibKa0sSkinTester | X-1 |
| `W.VirtualList` | deferred, out of scope for this run | no per-row list here |
| ForeverDB load scheduler | deferred, out of scope for this run | the specimen never loads ForeverDB |
