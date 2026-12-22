# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.` and `LibKa0s forever: no.` kept. The prune removed the 7 Forever paths the copy brought back (`kept 0, removed 7`); the icon folder was already at its declaration. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the search box's re-fire loop is gone (FU-LK-SBLOOP).
- **Blockers:** none (3g).
- **Adopted / declined:** none; no issue filed.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1057 passed, 0 failed, 1 skipped (1058) on the default client and on `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 90 files; `tests/perf.lua` exit 0 on both clients; the 1500-line cap holds.
