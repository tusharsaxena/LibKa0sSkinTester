# 05 Summary

- **Tag:** LibKa0s v1.129.0 -> v1.131.0 (base from the `CLAUDE.md` provenance line, confirmed by the last payload
  commit `c7d3404`). Kit revision 72 -> 74. Fifteen files moved a minor (`01_DELTA.md` §3c): TooltipBlock 3,
  Callout 8, WaypointArrow 4, Options 41, OptionsWidgets 48, OptionsFlow 4, OptionsHeader 2, OptionsCompose 22,
  OptionsComposeMaster 2, OptionsSkinPicker 13, OptionsSkinPickerQueue 3, Perf 18, Sim 8, SimPanel 13,
  SimPanelRender 6. No file added or removed, no `NEEDS_*` floor raised, no cross-major skew.
- **Span bundle / base correction:** none (Step 0 ok, 3h empty).
- **Delivered for free (class A):** the skin picker's default-skin settle (inert here: the store always holds a
  skin), Perf's `(no bucket fired)` line, the OptionsFlow stray-row report (0 reports on every page and tab, both
  kit profiles, capture falsified), the composed Test mode default and skin tooltip wording (neither reaches this
  addon), kit 73 and 74.
- **Contract blockers:** none. The Step 4 gate found one new member, `O.RefuseInCombat`, missing from the
  library-absent Options stub; it joined the parity case's ignore list in the re-vendor commit, and left it again
  when review adopted B2 (the stub now carries the member).
- **Icons:** `LibKa0s icons:` line kept (12 names, 14 files kept). The prune removed the undeclared icons and all
  362 sound files the whole-folder copy brought (no `LibKa0s sounds:` line means none); nothing new is tracked.
  No provenance split, no README credit change, no dead stub mirror (`__releaseChrome`: no hit).
- **Adopted:** B2 `O.RefuseInCombat`, in review (`RV-SKT: review fixes`): options-ui-§2 makes it a MUST from
  the v1.130.0 re-vendor, so the reset-all popup refuses in combat on the page press and on `OnAccept`; the
  `/st resetall` path keeps its own rule (B2 row). **Declined (recorded here, no issues filed per the run's
  rule):** B1 `needs`, B3 `O.PageHeader{ layout }`, B4 `O.Section{ parent }`, B5 the kit's exposed secret
  simulator, C1 TooltipBlock, C2 Callout, C3 WaypointArrow, C4 Sim.
- **Unreached:** none.
- **Gates:** `ka0s-bounded lua tests/run.lua` 992 passed, 0 failed, 1 skipped (the diagnostics opt-out case, as
  before) under both `retail` and `forever`, 995 passed after the review fixes' three cases; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 86 files;
  `tests/perf.lua` exit 0 (`skinRepaint` 1629 calls, 266213 bytes, under its ceiling).
