# 05 Summary

- **Tag:** LibKa0s v1.131.1 -> v1.132.0 (base from the `CLAUDE.md` provenance line, confirmed by the last payload
  commit `5b117e5`). Kit revision 74 -> 75. Seven files moved (`01_DELTA.md` §3c): SkinEUI 5, WidgetsHeader 5,
  WidgetsFramePick 1 (new), OptionsTabs 19, OptionsComposeMaster 3, Perf 19, Sim 9. No file removed, no
  `NEEDS_*` floor raised, no cross-major skew.
- **Span bundle:** `docs/revendor/2026-12-13-v1.131.1-v1.131.1/` (one tag, v1.131.1, carried by `5b117e5`).
  No base correction (Step 0 ok).
- **Delivered for free (class A):** the perf report's `client:` line and Forever `who:` (smoke DIAG-7); the Lock
  frame sentence, the EllesmereUI checkbox keys and Sim's sample "you" reach nothing here; kit revision 75.
- **Contract blockers:** none. The *every addon* obligation that applied: `tests/loader.lua` lists
  `WidgetsFramePick.lua` after `WidgetsDragPlace.lua`. No suite pinned a moved minor or `KIT_VERSION`.
- **Icons:** `LibKa0s icons:` line kept (12 names, 14 files). The prune removed the undeclared icons and the 362
  sound files the whole-folder copy brought. No provenance split, no README credit change, no dead stub mirror.
- **LibKa0s#138:** nothing in this addon reads the player's name or realm; no swap to make. Two guard cases in
  `tests/test_sample_names.lua` (the opened showroom under `T.assertNoRealName`, and a falsifier).
- **LibKa0s#135:** no row names this addon; nothing to fix.
- **Adopted:** nothing. **Declined (recorded, no issues filed per the run's rule):** B1 muted tab, B2 minimize mark
  specimen (with the HUD rollout), B3 frame-picker specimen, C1 Sim.
- **Unreached:** none.
- **Gates:** `ka0s-bounded lua tests/run.lua` 997 passed, 0 failed, 1 skipped (the diagnostics opt-out case, as
  before) under both `retail` and `forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 86 files;
  `tests/perf.lua` exit 0.
