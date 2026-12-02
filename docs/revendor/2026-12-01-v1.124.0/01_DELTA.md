Delta: LibKa0s v1.113.0 -> v1.124.0

# 01 Delta

Written 2026-12-01 by item RV124-ST of the Ka0sAddonsCommonTasks run `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`,
before the copy. Tag `v1.124.0` is `d77d4858` (pushed). The payload is `git -C ../LibKa0s archive v1.124.0 LibKa0s
testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-11-20-v1.108.0/` states base v1.107.0; the provenance line before the
commit that vendored v1.108.0 (`62b5a7e`) named v1.107.0. **ok**, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 530ce49 (FB2-ST-02, the re-cut v1.113.0)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.113.0
diff -rq <archive v1.113.0>/testkit tests/_kit             # no output: kit matches
diff -rq <archive v1.113.0>/LibKa0s libs/LibKa0s           # only the undeclared icons and media/sounds/callout
```

Both walks agree: **base v1.113.0**. Range `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` is 93 commits;
`git -C ../LibKa0s diff --stat v1.113.0 v1.124.0` is 319 files changed, 477441 insertions(+), 657 deletions(-)
(ForeverDB's data tables are most of it).

## 3b. Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua` matches the v1.113.0 archive file for file (the
`diff -rq` above prints no `differ` line). Line and bytes agree.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

The loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml` (107 files at the tag, 86 at v1.113.0):

| File | old | new |
|---|---|---|
| CorePixel.lua | local PIXEL_MINOR = 1 | local PIXEL_MINOR = 2 |
| Tooltip.lua | local MAJOR, MINOR = "LibKa0s-Tooltip-1.0", 1 | local MAJOR, MINOR = "LibKa0s-Tooltip-1.0", 2 |
| TooltipBlock.lua | (new) | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 1 |
| ForeverDB.lua | (new) | local MAJOR, MINOR = "LibKa0s-ForeverDB-1.0", 4 |
| Verdict.lua | (new) | local MAJOR, MINOR = "LibKa0s-Verdict-1.0", 3 |
| VerdictConstants.lua | (new) | local CONSTANTS_MINOR = 1 |
| VerdictClassData.lua | (new) | local CLASSDATA_MINOR = 1 |
| VerdictTierTokens.lua | (new) | local TIERTOKENS_MINOR = 1 |
| VerdictEvaluate.lua | (new) | local EVALUATE_MINOR = 1 |
| VerdictReads.lua | (new) | local READS_MINOR = 1 |
| VerdictCollect.lua | (new) | local COLLECT_MINOR = 1 |
| VerdictFacts.lua | (new) | local FACTS_MINOR = 1 |
| VerdictScore.lua | (new) | local SCORE_MINOR = 1 |
| VerdictGear.lua | (new) | local GEAR_MINOR = 2 |
| VerdictSettings.lua | (new) | local SETTINGS_MINOR = 2 |
| Feed.lua | (new) | local MAJOR, MINOR = "LibKa0s-Feed-1.0", 3 |
| FeedModel.lua | (new) | local MODEL_MINOR = 5 |
| FeedRow.lua | (new) | local ROW_MINOR = 4 |
| FeedRowFit.lua | (new) | local FIT_MINOR = 1 |
| FeedInput.lua | (new) | local INPUT_MINOR = 2 |
| FeedPreview.lua | (new) | local PREVIEW_MINOR = 1 |
| Media.lua | local MAJOR, MINOR = "LibKa0s-Media-1.0", 13 | local MAJOR, MINOR = "LibKa0s-Media-1.0", 14 |
| Widgets.lua | local MAJOR, MINOR = "LibKa0s-Widgets-1.0", 30 | local MAJOR, MINOR = "LibKa0s-Widgets-1.0", 31 |
| WidgetsDragHandle.lua | local DRAG_MINOR = 17 | local DRAG_MINOR = 18 |
| WidgetsHeader.lua | local HEADER_MINOR = 2 | local HEADER_MINOR = 3 |
| WidgetsDragPlace.lua | (new) | local PLACE_MINOR = 1 |
| DebugLogDiagnostics.lua | local DIAG_MINOR = 11 | local DIAG_MINOR = 15 |
| Options.lua | local MAJOR, MINOR = "LibKa0s-Options-1.0", 38 | local MAJOR, MINOR = "LibKa0s-Options-1.0", 39 |
| OptionsTabs.lua | local TABS_MINOR = 17 | local TABS_MINOR = 18 |
| OptionsSwitch.lua | local SWITCH_MINOR = 1 | local SWITCH_MINOR = 2 |
| OptionsIconChooser.lua | (new) | local CHOOSER_MINOR = 1 |
| IconBrowser.lua | local BROWSER_MINOR = 2 | local BROWSER_MINOR = 3 |
| Sim.lua | local MAJOR, MINOR = "LibKa0s-Sim-1.0", 5 | local MAJOR, MINOR = "LibKa0s-Sim-1.0", 6 |

No consumer file is behind on a file it already had once the copy lands, so no cross-major skew.

## 3d. Diffs (before the copy)

```sh
diff -r --strip-trailing-cr <archive v1.124.0>/LibKa0s libs/LibKa0s   # the 21 new files, every moved file, new media
diff -r --strip-trailing-cr <archive v1.124.0>/testkit tests/_kit     # kit 60 -> 68
```

Expected: the addon is behind. No `Only in libs/LibKa0s` line outside `media/icons`: nothing removed upstream to
delete. The `Only in <archive>/LibKa0s/media/icons` and `media/sounds` lines are the declaration working (this addon
declares a dozen icons and no sound line, so the prune keeps no sound pack).

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Host lookups: Env, Launcher, Lifecycle, Perf, DebugLog, Skin, Core, Media (core/*Setup.lua); Skin, Widgets, Options,
Tooltip (modules/Showroom*.lua, Selector, Diagnostics); Schema, Options, Slash (settings/). The new majors
ForeverDB, Verdict, Feed and TooltipBlock have no lookup: unadopted modules (class C), decided at M2 by the run.

## 3f. Kit revision

```sh
grep -n 'Kit.VERSION' <archive>/testkit/framework.lua tests/_kit/framework.lua   # 68 / 60
```

Both payloads move together in one commit (the pairing rule: v1.9.0+ takes kit revision 11+; satisfied by copying
both whole). Kit 68 adds `tests/_kit/test_toc_paths.lua` (toc-file-§5), which the inventory requires declared.

## 3g. Contract delta, and the Blockers

Majors that moved and that this addon consumes: Core (CorePixel 2), Tooltip 2, Media 14, Widgets 31 (DragHandle 18,
Header 3, DragPlace new), Options 39 (Tabs 18, Switch 2, IconChooser new, IconBrowser 3), DebugLogDiagnostics 15.
The library's own re-vendor notes (`CHANGELOG.md` v1.123.0, *Re-vendor notes (REL-01)*) state every change is
additive and no `NEEDS_*` floor rises. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs
--exclude-dir=_kit` finds no host `__Attach` site, so no host-supplied member's call site can have moved.

### Blockers (fixed in the re-vendor commit)

1. **Kit suite entry.** Kit 68's inventory (`tests/_kit/inventory.lua`, `test_toc_paths` -> toc-file-§5) fails
   until `tests/run.lua` declares `{ name = "test_toc_paths", dir = "tests/_kit/" }`.
2. **The loader's library list.** `tests/loader.lua` spells every `LibKa0s.xml` file in XML order and
   `tests/test_harness.lua` checks it; the 21 new files (TooltipBlock; ForeverDB; Verdict and its 11 secondaries;
   Feed and its 5 secondaries; WidgetsDragPlace; OptionsIconChooser) join in XML order.
3. **Options instance surface.** Options 39 (`Options.lua`, `lib.__AttachIconChooser(O, d)`) puts five public
   members on every instance: `IconChooser` (`OptionsIconChooser.lua`) and `IconChooserLease`,
   `IconChooserStandDown`, `IconChooserStandUp`, `IconChooserIsStoodDown`. `tests/test_surface_parity.lua`'s
   Options case compares the degraded `Settings.Helpers` stub (`settings/OptionsSetup.lua`) to the live instance.
   This addon has no icon chooser call site, so the five names join the parity exclusion list (no stub entries).

Not blockers (verified): the TOC's comment paths resolve on disk, so `test_toc_paths` passes once declared;
`tests/test_libka0s.lua` checks only that MODULES entries are positive integers (no exact-minor pin);
`lib.VOCAB` is unchanged, so `tests/test_showroom_coverage.lua` stays whole.

## 3h. Tags vendored and never recorded

The audit listing (horizon 2026-10-31) prints **v1.109.0 v1.111.0 v1.112.0 v1.113.0** unrecorded. One span bundle is
written beside this one: `docs/revendor/2026-12-01-v1.109.0-v1.113.0/`.

## 3i. Icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md
# 42:LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.
```

Next non-blank line after the provenance line; no provenance run-on. Kept as written (decided by the run; no new
catalog name is drawn by this re-vendor). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`,
WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop for a forgotten name.

## 3j. Tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

Hits in `tests/test_mediasetup.lua` (126, 139, 165-187, 259) read the catalog by name or the declared folder and
already passed against a pruned v1.113.0 folder: none assumes the whole catalog on disk. Not a blocker.
