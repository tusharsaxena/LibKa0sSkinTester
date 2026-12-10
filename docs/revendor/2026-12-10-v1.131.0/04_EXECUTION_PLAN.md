# 04 Execution plan

Nothing adopted at first, so no candidate commit. The run was two commits, and review added a third (below):

1. `RV-SKT: re-vendor LibKa0s v1.131.0`: both payloads, the provenance roll, `docs/testing.md`'s kit line, the
   parity case's `RefuseInCombat` ignore and `01_DELTA.md`. Gate: `lua tests/run.lua` and
   `KA0S_KIT_CLIENT=forever lua tests/run.lua` (0 failed), `ka0s-bounded luacheck .` (0/0), `tests/perf.lua`
   exit 0.
2. `RV-SKT: revendor bundle decisions`: `02_CANDIDATES.md` to `05_SUMMARY.md`. Same gate.
3. `RV-SKT: review fixes`: B2 adopted (`O.RefuseInCombat` on the reset-all press and `OnAccept`, the stub
   member, three `tests/test_panel.lua` cases, COMBAT-3 in `docs/smoke-tests.md`), the parity ignore removed,
   `03_DECISIONS.md` / `05_SUMMARY.md` re-grounded. Same gate.
