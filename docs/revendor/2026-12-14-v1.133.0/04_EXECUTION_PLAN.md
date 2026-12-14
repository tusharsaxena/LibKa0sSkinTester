# 04 Execution plan

One commit, `RV133-ST: re-vendor LibKa0s v1.133.0`: both payloads (pruned), the provenance roll, `minimise` and
`expand` on the `LibKa0s icons:` line and in `tests/test_mediasetup.lua`'s `LIBRARY_DRAWN`, the new
`tests/prose_waivers.lua` (the gate's per-file, per-word waiver for the library's British-spelled icon key in
`CLAUDE.md` and `tests/test_mediasetup.lua`, with `tests/run.lua`'s comment rolled), the README icon credit, `docs/testing.md`'s kit line, smoke row DIAG-8 and this bundle.

Gate: `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua`
(0 failed), `ka0s-bounded luacheck .` (0/0).
