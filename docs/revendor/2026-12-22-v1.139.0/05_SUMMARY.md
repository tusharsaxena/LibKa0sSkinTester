# 05 Summary

- **Tag:** LibKa0s v1.138.0 -> v1.139.0 (base from the CLAUDE.md provenance line, agreeing with the last
  payload commit `07b19c3`). Kit revision 81 -> 81. 8 files moved a minor, 1 of them new (`ExportChat.lua`)
  (`01_DELTA.md` 3c). No cross-major skew.
- **Span bundle:** none needed. **Base correction:** none (Step 0 ok).
- **Delivered free (class A):** the VirtualBand re-entry fix, tooltip role fonts that survive another addon's
  re-font, and opt-in pool, kept-body and export-window extensions that leave this addon's behaviour as it was.
- **Contract blockers, fixed in the re-vendor commit:**
  - `tests/loader.lua`: `ExportChat.lua` added after `ExportWindow.lua`, in the tag's XML order;
  - `settings/OptionsSetup.lua` Options stub: `KeepOwn` and `KeepDefer` (surface parity).
- **Declarations:** `LibKa0s icons:` kept unchanged (14 names); no sounds line (none); `LibKa0s forever: no.`
  kept. The TOC does not list `LibKa0sForever.xml`. The prune removed the 7 Forever paths
  (`LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `GatherNodes.lua`,
  `Recipes.lua`, `RecipesForever.lua`) and again cut the icon folder to 16 files and the sounds to none. No
  provenance split, no dead stub mirror. README credits unchanged (Open Iconic only ships).
- **Adopted:** none. **Deferred, out of scope:** pool extensions, kept-body hooks, export window chat. No GitHub
  issue filed (non-interactive run).
- **Gate:** `ka0s-bounded lua tests/run.lua` 1057 passed, 0 failed, 1 skipped (default and
  `KA0S_KIT_CLIENT=forever`, each also with `--jobs auto`, 16 shards); `ka0s-bounded luacheck .` 0 warnings /
  0 errors in 90 files; `lua tests/perf.lua` exit 0 on both profiles; the 1500-line cap held.
