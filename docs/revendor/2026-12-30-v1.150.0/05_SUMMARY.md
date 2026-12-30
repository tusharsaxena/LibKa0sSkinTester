# Summary: LibKa0s v1.149.0 -> v1.150.0

- **Base:** v1.149.0, from the provenance line. No span bundle and no base correction.
- **Minors:** ForeverDBCreatures 5 -> 6, pruned here. Test kit 83 -> 84.
- **For free:** nothing a player sees. The shipped library files are byte-identical to v1.149.0's.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune (`tools/prune-icons.lua` of the tag) removed 5826 undeclared
  icon files, 362 callout sound files and ten Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`. None of them was tracked here before. The TOC is unchanged.
- **Credits and stub mirrors:** no change; only Open Iconic ships, and it is credited.
- **Docs:** `docs/testing.md` still said kit revision 82 from v1.145.0. It now says 84 from v1.150.0.
- **Adopted / declined:** nothing / nothing.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua`, plain and with `--jobs auto`, on the Retail and the Forever profile: 1062 passed,
  0 failed, 1 skipped each time. `luacheck` 0 warnings, 0 errors in 90 files.
