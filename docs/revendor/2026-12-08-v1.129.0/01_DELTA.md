Delta: LibKa0s v1.124.1 -> v1.129.0

# 01 Delta

Written 2026-12-08 by item RV-LibKa0sSkinTester of the Ka0sAddonsCommonTasks collection sweep
`docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6), before the copy. Tag `v1.129.0` is the annotated tag object
`a47890cf`, pointing at `1e8cca11` (pushed: `git -C ../LibKa0s ls-remote --tags origin v1.129.0` prints it). The
payload is `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-02-v1.124.1/` states base v1.124.0; the provenance line before the
commit that vendored v1.124.1 (`d0773a2`, RV1241-ST) named v1.124.0 (`git show d0773a2^:CLAUDE.md`). **ok**, no
base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # d0773a2 (RV1241-ST)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.124.1
diff -rq <archive v1.124.1>/testkit tests/_kit             # no output: kit matches
diff -rq <archive v1.124.1>/LibKa0s libs/LibKa0s           # only the undeclared icons and media/sounds/callout
```

Both walks agree: **base v1.124.1**. `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` is 69 commits across
v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0, none of which this addon vendored; the range covers them, so
they need no record of their own. `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0` is 317 files changed,
247085 insertions(+), 2118 deletions(-) (most of it the Recipes data table and the API docs); of that,
`-- testkit` is 8 files, 495 insertions(+), 40 deletions(-).

## 3b. Actual version

The vendored minors match the v1.124.1 archive file for file (the `diff -rq` above prints no `differ` line). Line
and bytes agree.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

The loop over `git -C ../LibKa0s show v1.129.0:LibKa0s/LibKa0s.xml`:

| File | old | new |
|---|---|---|
| Core.lua | MINOR 20 | MINOR 21 |
| CorePixel.lua | PIXEL_MINOR 2 | PIXEL_MINOR 3 |
| TooltipBlock.lua | MINOR 1 | MINOR 2 |
| Lifecycle.lua | MINOR 3 | MINOR 4 |
| Bus.lua | MINOR 2 | MINOR 3 |
| Schema.lua | MINOR 3 | MINOR 4 |
| ForeverDB.lua | MINOR 4 | MINOR 6 |
| Recipes.lua | (new) | MINOR 2 |
| RecipesForever.lua | (new) | DATA_MINOR 1 |
| GatherNodes.lua | (new) | GATHER_MINOR 1 |
| Verdict.lua | MINOR 3 | MINOR 4 |
| VerdictSettings.lua | SETTINGS_MINOR 2 | SETTINGS_MINOR 3 |
| Toast.lua | MINOR 4 | MINOR 5 |
| Feed.lua | MINOR 4 | MINOR 5 |
| FeedModel.lua | MODEL_MINOR 6 | MODEL_MINOR 8 |
| FeedRow.lua | ROW_MINOR 5 | ROW_MINOR 8 |
| FeedRowFit.lua | FIT_MINOR 2 | FIT_MINOR 3 |
| FeedPreview.lua | PREVIEW_MINOR 2 | PREVIEW_MINOR 3 |
| CalloutSettings.lua | SETTINGS_MINOR 6 | SETTINGS_MINOR 7 |
| Charts.lua | MINOR 3 | MINOR 4 |
| Skin.lua | MINOR 18 | MINOR 19 |
| SkinAce.lua | ACE_MINOR 9 | ACE_MINOR 10 |
| Widgets.lua | MINOR 31 | MINOR 32 |
| WidgetsDragHandle.lua | DRAG_MINOR 18 | DRAG_MINOR 19 |
| WidgetsCopyWindow.lua | COPY_MINOR 7 | COPY_MINOR 8 |
| WidgetsHeader.lua | HEADER_MINOR 3 | HEADER_MINOR 4 |
| WidgetsDragPlace.lua | PLACE_MINOR 2 | PLACE_MINOR 3 |
| Export.lua | (new) | MINOR 1 (new major `LibKa0s-Export-1.0`) |
| ExportWindow.lua | (new) | WINDOW_MINOR 1 |
| DebugLog.lua | MINOR 23 | MINOR 24 |
| DebugLogDiagnostics.lua | DIAG_MINOR 15 | DIAG_MINOR 17 |
| DebugLogGates.lua | GATES_MINOR 1 | GATES_MINOR 2 |
| Slash.lua | MINOR 23 | MINOR 24 |
| Launcher.lua | MINOR 11 | MINOR 12 |
| Options.lua | MINOR 39 | MINOR 40 |
| OptionsWidgets.lua | WIDGETS_MINOR 46 | WIDGETS_MINOR 47 |
| OptionsAppearance.lua | APPEARANCE_MINOR 7 | APPEARANCE_MINOR 8 |
| OptionsSkinPickerQueue.lua | QUEUE_MINOR 1 | QUEUE_MINOR 2 |
| OptionsMedia.lua | MEDIA_MINOR 4 | MEDIA_MINOR 5 |
| OptionsIconChooser.lua | CHOOSER_MINOR 1 | CHOOSER_MINOR 2 |
| IconBrowser.lua | BROWSER_MINOR 3 | BROWSER_MINOR 4 |
| IconBrowserLease.lua | (new) | LEASE_MINOR 1 |
| Perf.lua | MINOR 16 | MINOR 17 |
| Sim.lua | MINOR 6 | MINOR 7 |
| SimPanel.lua | SIM_PANEL_MINOR 11 | SIM_PANEL_MINOR 12 |
| SimPanelRender.lua | RENDER_MINOR 4 | RENDER_MINOR 5 |

Six files are new in the range (`Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`, `Export.lua`,
`ExportWindow.lua`, `IconBrowserLease.lua`); none was removed. No consumer file is ahead of the tag and none is
behind it after the copy (no cross-major skew). No `NEEDS_*` floor rises.

## 3d. Both diffs (before the copy)

```sh
diff -r --strip-trailing-cr <archive v1.129.0>/LibKa0s libs/LibKa0s   # the files above, the six new files, the
                                                                       # undeclared icons and media/sounds/callout
diff -rq <archive v1.129.0>/testkit tests/_kit                         # the kit files of revisions 69 to 72
```

No `Only in libs/LibKa0s` line: nothing removed upstream survives here.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' --exclude-dir=libs --exclude-dir=tests`
(the earlier bundles' `grep -v '/libs/'` filter does not match the `libs/...` paths `grep -r .` prints, so the
directories are excluded by flag):

| Major | Lookup sites |
|---|---|
| Core | `core/CoreSetup.lua`, `modules/ShowroomWidgets.lua` |
| DebugLog | `core/DebugLogSetup.lua` |
| Env | `core/EnvSetup.lua` |
| Feed | `modules/ShowroomWidgets.lua` |
| Launcher | `core/LauncherSetup.lua` |
| Lifecycle | `core/LifecycleSetup.lua` |
| Media | `core/MediaSetup.lua` |
| Options | `modules/ShowroomControls.lua`, `settings/OptionsSetup.lua` |
| Perf | `core/PerfSetup.lua` |
| Schema | `settings/SchemaSetup.lua` |
| Skin | `core/SkinSetup.lua`, `modules/Diagnostics.lua`, `modules/Showroom.lua`, `modules/Selector.lua`, `modules/ShowroomFonts.lua`, `modules/ShowroomWidgets.lua`, `modules/ShowroomValues.lua`, `modules/ShowroomHud.lua` |
| Slash | `settings/Slash.lua` |
| Tooltip | `modules/ShowroomOverlays.lua` |
| Widgets | `modules/Showroom.lua`, `modules/Selector.lua`, `modules/ShowroomControls.lua`, `modules/ShowroomOverlays.lua`, `modules/ShowroomWidgets.lua` |

Moved and consumed: Core, DebugLog, Feed, Launcher, Lifecycle, Options, Perf, Schema, Skin, Slash, Widgets. Not
looked up: Bus, Callout, Charts, Compat, ForeverDB, IconBrowser, Item, Pool, Recipes, Role, Sim, Toast,
TooltipBlock, Verdict, WaypointArrow, and the new Export.

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: 72 in the archive and 68 in `tests/_kit/framework.lua`. Revisions 69 to 72 arrive
together (69 and 70 with v1.127.0, 71 with v1.128.0's per-suite hook, 72 with v1.129.0's `M.__hooks` /
`M.__fireHooks`, the cheaper `M.__fire` and `flush_notes.lua`). Both payloads are copied whole, so the pairing rule
holds by construction.

## 3g. Contract delta

Majors read: the eleven moved-and-consumed ones above. The CHANGELOG blocks v1.125.0 to v1.129.0 at the tag give
each change a *What a consumer owes* line, and every one that touches a consumed major reads "nothing" or "nothing
unless it opts in / adopts" (Core's `PixelStop`, Widgets' `place.width` and `Footer` `pixelStopAt`, Options'
`gapBelow`, function tooltips, `CreateMediaPicker` and `SkinNoticeArm`, Slash's `isPerfHeld`, DebugLog's
`unchangedSuffix`, Skin's `Escape`). The Feed documents' *Moving to 5.7.6.3.3.3* (`docs/api/Feed/version-4.7.6.3.3.3-docs.md`,
section of that name) says a host that passes no `d.strata` keeps `"HIGH"` as before; the showroom's
`Feed.PreviewRow` sample passes none. The one changed reading of an existing answer is ForeverDB's
`Available() -> false, "combat"` (LKA-21), and this addon does not look ForeverDB up.
`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no site.

**Blockers: none.** Owed in Step 4's commit as re-pins rather than blockers:

- `tests/loader.lua`'s hand-typed LibKa0s list must take the six new files in XML order (`tests/test_harness.lua`
  holds it to the XML).
- `docs/testing.md` (the kit's source tag) states the bundled version as current and rolls to v1.129.0.

Added after the copy, from the Step 4 gate (the read above missed them because they are new members, not changed
contracts): `tests/test_surface_parity.lua` went red twice, the degraded Slash stub lacking Slash 24's instance
member `PerfHeldLine` and the degraded Options helpers lacking Options 40's `SkinNoticeArm`. Settled in the same
commit: the Slash stub (`settings/Slash.lua`) answers `PerfHeldLine` with a byte copy of `PERF_HELD_LINE`, pinned
by a new `tests/test_libka0s.lua` case through `T.assertLibraryConstant`; `SkinNoticeArm` joins the Options
case's `ignore` list with its reason (no `NOTICE_RETRY`, no call site), as the icon chooser's five did. And
`tests/perf.lua` went red on both profiles: `skinRepaint` +5 calls and +1408 bytes, all of it the newer Feed
files under the Library widgets toast row (measured in a scratch copy), re-pinned with the reason beside it.

## 3h. Tags vendored and never recorded

The listing (vendored tags since the store's first bundle, minus the tags the bundles record) prints nothing. No
span bundle.

## 3i. The icon declaration

`CLAUDE.md:42`, the next non-blank line after the provenance line, kept as written: `LibKa0s icons: chevron-down,
chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` The tag's
`docs/releasing.md` table under *Library-drawn icons are the host's to declare* is unchanged across the range
(`diff` of that section between the two tags is empty), and `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 --
LibKa0s/media` touches only `media/fonts/FONTS.md`. Export's `spreadsheet` mark is drawn only for a host that
adopts Export.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` finds the same
`tests/test_mediasetup.lua` reads that passed at v1.124.1 (declared names and the catalog list, not one file per
catalog name). The icon set did not move. No blocker.

## Mandated adoptions (decided by the sweep, not interviewed)

From `01_SPEC.md` §6 of the run: LKST-17's addon side (LIB-LKST-17, `O.CreateMediaPicker`). The other mandates do
not reach this addon: no `NOTICE_RETRY` block (`grep -rn NOTICE_RETRY --exclude-dir=libs --exclude-dir=tests .` is
empty), and `inputs/issue-LK-127.md` lists LibKa0sSkinTester under *Clean, nothing to change*. LKST-21 (the
cross-addon Feed/ForeverDB minor split) is settled by this copy.
