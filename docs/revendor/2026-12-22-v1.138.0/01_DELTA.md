Delta: LibKa0s v1.137.0 -> v1.138.0

# 01 Delta

Written 2026-12-22 by item IR-RV-LibKa0sSkinTester of the Ka0sAddonsCommonTasks Item Search redesign and
LibKa0s #140+ run (`docs/2026-12-21-IS_REDESIGN_LK140/`). Non-interactive: no interview, no GitHub issue.
Payload taken from the local tag: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools | tar -x`.

## 3a. Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:42: Bundles [LibKa0s](...) v1.137.0 (MIT).`
- Last payload commit: `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `3173972`
  (PL-RV-LibKa0sSkinTester: re-vendor LibKa0s v1.137.0), whose CLAUDE.md names v1.137.0. They agree.
- Payload today equals the v1.137.0 archive (`diff -rq --strip-trailing-cr` clean apart from the
  undeclared icons and the sound packs the earlier prune removed).
- **Base: v1.137.0.** `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0`: 18 commits (IR-LK-ICON,
  IR-LK-140..143, IR-LK-153..162, IR-LK-REV, IR-LK-REL). `git diff --stat v1.137.0 v1.138.0 -- LibKa0s
  testkit`: 42 files changed, 4992 insertions, 1255 deletions.
- Step 0 for this addon: newest single-tag bundle `2026-12-20-v1.137.0` states base v1.135.0, and the
  provenance before `3173972` was v1.135.0: ok. No base correction.

## 3b. Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`: every file at its v1.137.0 minor. Line
and bytes agree.

## 3c. Per-file minor delta (only the files that moved; every other file unchanged)

Files from the tag's `LibKa0s.xml` and `LibKa0sForever.xml`:

| File | Old | New |
|---|---|---|
| `CoreIcon.lua` | (new) | local ICON_MINOR = 1 |
| `TooltipBlock.lua` | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 3 | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 4 |
| `TooltipBlockRoles.lua` | (new) | local ROLES_MINOR = 1 |
| `FeedModel.lua` | local MODEL_MINOR = 8 | local MODEL_MINOR = 9 |
| `FeedRow.lua` | local ROW_MINOR = 8 | local ROW_MINOR = 9 |
| `WaypointArrowProvider.lua` | (new) | local PROVIDER_MINOR = 1 |
| `SkinPaintExtras.lua` | local EXTRAS_MINOR = 19 | local EXTRAS_MINOR = 20 |
| `SkinPaintTitle.lua` | (new) | local TITLE_MINOR = 1 |
| `SkinPaintControls.lua` | local CONTROLS_MINOR = 21 | local CONTROLS_MINOR = 22 |
| `SkinEUI.lua` | local EUI_MINOR = 5 | local EUI_MINOR = 6 |
| `Widgets.lua` | local MAJOR, MINOR = "LibKa0s-Widgets-1.0", 34 | local MAJOR, MINOR = "LibKa0s-Widgets-1.0", 35 |
| `WidgetsReorder.lua` | local REORDER_MINOR = 7 | local REORDER_MINOR = 8 |
| `WidgetsAutocomplete.lua` | local AUTOCOMPLETE_MINOR = 8 | local AUTOCOMPLETE_MINOR = 9 |
| `WidgetsHeader.lua` | local HEADER_MINOR = 7 | local HEADER_MINOR = 8 |
| `WidgetsReorderPool.lua` | (new) | local POOL_MINOR = 1 |
| `WidgetsVirtualBand.lua` | (new) | local BAND_MINOR = 1 |
| `Export.lua` | local MAJOR, MINOR = "LibKa0s-Export-1.0", 1 | local MAJOR, MINOR = "LibKa0s-Export-1.0", 2 |
| `ExportWindow.lua` | local WINDOW_MINOR = 2 | local WINDOW_MINOR = 3 |
| `DebugLog.lua` | local MAJOR, MINOR = "LibKa0s-DebugLog-1.0", 26 | local MAJOR, MINOR = "LibKa0s-DebugLog-1.0", 27 |
| `DebugLogDiagnostics.lua` | local DIAG_MINOR = 18 | local DIAG_MINOR = 19 |
| `Options.lua` | local MAJOR, MINOR = "LibKa0s-Options-1.0", 42 | local MAJOR, MINOR = "LibKa0s-Options-1.0", 43 |
| `OptionsFlow.lua` | local FLOW_MINOR = 4 | local FLOW_MINOR = 5 |
| `OptionsIdSuggest.lua` | local SUGGEST_MINOR = 2 | local SUGGEST_MINOR = 3 |
| `OptionsIdList.lua` | local IDLIST_MINOR = 9 | local IDLIST_MINOR = 10 |
| `OptionsTabbed.lua` | local TABBED_MINOR = 4 | local TABBED_MINOR = 5 |
| `OptionsScroll.lua` | local SCROLL_MINOR = 14 | local SCROLL_MINOR = 15 |
| `OptionsNav.lua` | local NAV_MINOR = 7 | local NAV_MINOR = 8 |
| `OptionsIconChooser.lua` | local CHOOSER_MINOR = 2 | local CHOOSER_MINOR = 3 |
| `IconBrowserWindow.lua` | local WINDOW_MINOR = 3 | local WINDOW_MINOR = 4 |
| `ForeverDB.lua` | local MAJOR, MINOR = "LibKa0s-ForeverDB-1.0", 8 | local MAJOR, MINOR = "LibKa0s-ForeverDB-1.0", 10 |
| `ForeverDBCreatures.lua` | local CREATURES_MINOR = 2 | local CREATURES_MINOR = 3 |
| `ForeverDBLoad.lua` | local LOAD_MINOR = 1 | local LOAD_MINOR = 2 |
| `Recipes.lua` | local MAJOR, MINOR = "LibKa0s-Recipes-1.0", 2 | local MAJOR, MINOR = "LibKa0s-Recipes-1.0", 3 |
| `RecipesForever.lua` | local DATA_MINOR = 1 | local DATA_MINOR = 2 |

No consumer file is behind: no cross-major skew. Six files are new: `CoreIcon.lua`, `TooltipBlockRoles.lua`,
`WaypointArrowProvider.lua`, `SkinPaintTitle.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`.
`LibKa0sForever.xml` is new and lists the six Forever data files `LibKa0s.xml` stops listing.

## 3d. Diffs

Before the copy: content differs in the 34 files above, plus `LibKa0s.xml` and the new files (`Only in`
the tag). After the copy, before the prune: `diff -r --strip-trailing-cr` over both payloads empty;
`diff -rq` (bytes) empty. After the prune: only `Only in <tag>/media/icons` (undeclared icons),
`Only in <tag>/media/sounds` and `Only in <tag>` for the seven Forever paths.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`:
Core, Env, Media, Perf, Skin, Widgets, Lifecycle, Launcher, DebugLog, Stepper, Schema, Slash, Options, Tooltip,
Feed (`modules/ShowroomWidgets.lua`). Not looked up: ForeverDB, Recipes, Verdict, Export, Callout,
WaypointArrow, TooltipBlock, IconBrowser, Charts, Item, Role, Glow, Toast, Sim, Bus, Pool, Compat. No ForeverDB
or Recipes reader in addon code, so `LibKa0s forever: no.`

## 3f. Kit revision

`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua`: 78 -> 81 (79 mask textures in
`mock_paint.lua`; 80 the `LibKa0s forever:` declaration and `Loader.libKa0sFiles`; 81 the diagnostics
contract's drain). Both payloads move together in one commit (the pairing rule).

## 3g. Contract delta, and the blockers

Majors this addon consumes whose minor moved: Skin (SkinPaintExtras 20, SkinPaintControls 22, SkinEUI 6,
SkinPaintTitle 1), Widgets (35, WidgetsReorder 8, WidgetsAutocomplete 9, WidgetsHeader 8, two new files),
Options (43, Flow 5, IdSuggest 3, IdList 10, Tabbed 5, Scroll 15, Nav 8, IconChooser 3), DebugLog (27,
Diagnostics 19), Feed (FeedModel 9, FeedRow 9), Core (CoreIcon 1). Source: LibKa0s `CHANGELOG.md` v1.138.0
block (lines 13-170 at the tag), each section's *What a consumer owes*.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

### Blockers (fixed in the re-vendor commit)

1. **The hand-typed library loader** (`tests/loader.lua` `LIBKA0S`): drops the six Forever data files and
   adds the six new files in XML order. CHANGELOG v1.138.0 *LibKa0sForever.xml* "What a consumer owes"
   names this file. Verified: the list equals the tag's `LibKa0s.xml` file for file.
2. **The Options degradation stub** (`settings/OptionsSetup.lua`): `KeepProbe` (OptionsTabbed minor 5),
   caught by `tests/test_surface_parity.lua` via `Kit.assertSurfaceParity`.
3. **The confirm popup's centering assertion** (`tests/test_showroom.lua`, R5-WIN): SkinPaintTitle minor 1
   (LibKa0s#140) lays a CENTER title that fits as two points, LEFT and RIGHT at symmetric insets, justified
   CENTER (`libs/LibKa0s/SkinPaintTitle.lua` `span`/`centerPlan`), where it had one CENTER point. The
   rendered result is the same centered line; the assertion now reads the new shape (one CENTER point on a
   bar without a width, else LEFT+RIGHT symmetric and justified CENTER).
4. **The offline perf byte ceilings** (`tests/perf.lua`, `docs/performance.md`): skinRepaint and
   selectorPickInView +960 bytes (Retail) and +992 (Forever) per switch, calls unmoved. Bisected in a
   scratch copy: v1.137.0's `SkinPaintExtras.lua` put back alone restores 234078.0; leaving out
   `SkinPaintTitle.lua` changes nothing. Re-pinned at 235840 and 170530.

## 3h. Span bundle

`vendored.txt` minus `recorded.txt` (the audit's listing plus the CLAUDE.md roll walk, horizon 2026-10-31):
empty. No span bundle.

## 3i. Declarations

- `LibKa0s icons:` kept unchanged at the next line under the provenance line: chevron-down, chevron-up,
  clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.
- No `LibKa0s sounds:` line: sounds none (unchanged).
- **New: `LibKa0s forever: no.`** directly under the icons line. The TOC lists `libs\LibKa0s\LibKa0s.xml`
  only, never `LibKa0sForever.xml` (`grep -n LibKa0sForever LibKa0sSkinTester.toc`: none).
- Hand icon lists have drifted before (KickCD, WhatGroup `tests/test_mediasetup.lua`); the owner's in-client
  smoke is the backstop for a name the host forgot to declare.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`:
`tests/test_mediasetup.lua:128,141,167-189,261` read declared names or the shipped folder against the
catalog, as at v1.137.0; green after the prune. No change.
