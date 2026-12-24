# Summary: LibKa0s v1.140.1 -> v1.141.0

- **Tag:** v1.140.1 -> v1.141.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged.
  ForeverDB 10 -> 11 and the new ForeverDBSpots 1, both Forever-only. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the copy
  brought back (the undeclared icons, the callout sound pack and the 8 files `LibKa0sForever.xml`
  lists, now including `ForeverDBSpots.lua`), leaving `libs/` and `tests/_kit/` byte-identical to
  v1.140.1's. No TOC change, no README credit change, no dead stub mirror.
- **Delivered free (class A):** nothing; no shipped file changed.
- **Blockers:** none (3g).
- **Adopted / declined:** none; deferred: none; no issue filed.
- **Gate:** `lua tests/run.lua` (Retail) 1057 passed, 0 failed, 1 skipped (1058);
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1057 / 0 / 1 (1058); both again with `--jobs auto`
  (16 shards) 1057 / 0 / 1; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 90 files;
  `tests/perf.lua` exit 0 (28 budget checks, 0 over). No authored Lua changed, so the 1500-line cap,
  `docs/test-cases.md` and the README test badge are unaffected.
