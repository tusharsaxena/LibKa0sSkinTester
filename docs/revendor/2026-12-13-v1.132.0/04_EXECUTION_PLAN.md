# 04 Execution plan

Nothing adopted, so no candidate commit. One commit, `RV-ST: re-vendor LibKa0s v1.132.0`: both payloads (pruned),
the provenance roll, `tests/loader.lua`'s `WidgetsFramePick.lua` entry, the two LibKa0s#138 guard cases in
`tests/test_sample_names.lua`, `docs/testing.md`'s kit line, the regenerated `docs/test-cases.md` and README
test badge, smoke row DIAG-7, this bundle and the v1.131.1 span bundle.

Gate: `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`
(0 failed), `ka0s-bounded luacheck .` (0/0), `tests/perf.lua` exit 0.
