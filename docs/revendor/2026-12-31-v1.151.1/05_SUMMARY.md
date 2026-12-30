# Summary: LibKa0s v1.150.0 -> v1.151.1

- **Base:** v1.150.0, from the provenance line. No span bundle and no base correction.
- **Minors:** Options 43 -> 45, OptionsWidgets 49 -> 51, OptionsSaveBox 2 and WidgetsSaveBox 2 (both new). Test kit 84,
  unchanged.
- **For free:** nothing a player sees. This addon has no text row for the save box to appear on.
- **Owed and done, in the re-vendor's commit `a0b1c63`:** unsaved text is dropped on a profile switch, copy or reset; the
  Options stand-in carries the three new members; the test loader lists the two new files. No suite pinned a moved minor.
- **Declarations:** icons and forever lines kept. The prune (`tools/prune-icons.lua` of the tag) removed 5826 undeclared
  icon files, 362 callout sound files and ten Forever files: `ForeverDB.lua`, `ForeverDBCreatures.lua`,
  `ForeverDBLoad.lua`, `ForeverDBSources.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `GatherNodes.lua`,
  `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`. None of them was tracked here before. The TOC is unchanged.
- **Credits and stub mirrors:** no change.
- **Adopted:** the save box sample in its four states, in the commit that adds this file.
- **Declined, skipped or unreached:** nothing.
- **Offline perf:** the re-vendor alone moved no figure. The four samples raise the byte, call and frame ceilings of six
  rows and add `saveBoxGreenAgain`; `tests/perf.lua` says why beside each. No time budget moved, and none was passed.
- **Owed in game:** SHOW-87.
- **Gate:** `lua tests/run.lua`, with `--jobs 1` and `--jobs 4`, on the Retail and the Forever profile: 1074 passed,
  0 failed, 1 skipped each time. `luacheck` 0 warnings, 0 errors in 91 files.
