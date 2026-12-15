# 05 Summary

- **Tag:** LibKa0s v1.133.0 -> v1.134.0 (local tag, `a7d4b3a8`; base from the `CLAUDE.md` provenance line,
  confirmed by the last payload commit `424f38d`). Kit revision 75 -> 76. Eleven files moved and one is new
  (WidgetsFade 1); no file removed, no `NEEDS_*` floor raised, no cross-major skew. No span bundle; Step 0 ok.
- **Delivered for free (class A):** the library's windows fade (the debug console, the copy window, the perf
  panel; the skin picker fades in), at the defaults until FF-2 registers this addon's config.
- **Contract blockers, fixed in the re-vendor commit:** the degraded Options stub gains `FadeRows`
  (`tests/test_surface_parity.lua`), and `tests/loader.lua`'s explicit library list names `WidgetsFade.lua` in
  XML order (`tests/test_harness.lua`). The library windows' logical `IsShown` needs no host change here.
- **Icons:** the line is kept; the fade and the fold's marker draw no catalog icon. No sounds line.
- **Standard:** the three-place reference names no version and is unchanged; both vendored quirks blocks are
  re-stamped v2.133.0 (their text is identical to v2.133.0's `client-quirks.md` and `forever-quirks.md`).
- **Adopted:** the Window tab and the showroom's fade (FF-2). The fold's marker is not applicable (FF-3): the
  showroom has no mode word.
- **Gates (FF-1):** `ka0s-bounded lua tests/run.lua` 1015 passed, 0 failed, 1 skipped under both `retail` and
  `forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 88 files.
