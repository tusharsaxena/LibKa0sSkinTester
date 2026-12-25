# Summary: LibKa0s v1.141.0 -> v1.142.0

- **Tag:** v1.141.0 -> v1.142.0, base from the CLAUDE.md provenance line; kit revision 81 unchanged.
  Callout 8 -> 9, CalloutSettings 7 -> 8, WaypointArrow 5 -> 6, WaypointArrowSettings 3 -> 4,
  Toast 5 -> 6, Feed 5 -> 6, FeedModel 9 -> 10, FeedInput 3 -> 4. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:` and `LibKa0s forever: no.` kept. The prune removed what the copy
  brought back (undeclared icons, the callout sound pack, the 8 Forever files). No TOC change, no
  README credit change, no dead stub mirror.
- **Delivered free (class A):** nothing visible; every new setting defaults to today's draw.
- **Blockers:** none (3g).
- **Adopted / declined:** none. Deferred to the next settings coverage pass: Feed `layout.alpha`,
  Toast `alpha`/`channel`, Callout `alpha`/`tagScale`/`fade`, WaypointArrow `alpha`. No issue filed.
- **Gate:** `lua tests/run.lua` (Retail) 1057 passed, 0 failed, 1 skipped (1058);
  `KA0S_KIT_CLIENT=forever lua tests/run.lua` 1057 / 0 / 1 (1058); `ka0s-bounded luacheck .`
  0 warnings / 0 errors in 90 files; `tests/perf.lua` exit 0. No authored Lua changed, so the
  1500-line cap, `docs/test-cases.md` and the README test badge are unaffected.
