# 04 Execution plan

- `R8B-RV1: re-vendor LibKa0s v1.135.0`: both payloads (pruned), the provenance roll, `docs/testing.md`'s kit
  line, the quirks blocks' v2.134.0 stamp (text identical to v2.134.0's `client-quirks.md` and
  `forever-quirks.md`) and this bundle.
- R8B-GRIP: no commit; no lockable resizable window.

Gate per commit: `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`
(0 failed), `ka0s-bounded luacheck .` (0/0).
