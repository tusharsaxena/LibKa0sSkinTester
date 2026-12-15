# 04 Execution plan

- `FF-1: re-vendor LibKa0s v1.134.0`: both payloads (pruned), the provenance roll, `tests/loader.lua`'s
  `WidgetsFade.lua` line, the Options stub's `FadeRows`, `docs/testing.md`'s kit line, the quirks blocks'
  v2.133.0 stamp and this bundle.
- `FF-2: ...`: tests first (`tests/test_showroom_fade.lua`, each case with its `-- red under:` line, under
  `W.FadeMode("live")` where it watches the ramp), then the Window tab rows, the defaults, `RegisterFade`, the
  showroom's routing; smoke rows, docs, the test inventory and the README Tests badge.
- FF-3: no commit; the showroom has no hand-built folded mode word.

Gate per commit: `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`
(0 failed), `ka0s-bounded luacheck .` (0/0).
