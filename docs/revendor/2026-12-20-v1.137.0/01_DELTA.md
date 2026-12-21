Delta: LibKa0s v1.135.0 -> v1.137.0

# 01 Delta

Written 2026-12-20 by item PL-RV-LibKa0sSkinTester of the Ka0sAddonsCommonTasks perf/loads/windows run
(`docs/2026-12-19-PERF_LOADS_WINDOWS/M4_REVENDOR_STEP.md`), non-interactive. Tag `v1.137.0` is local, not
yet pushed (`git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing), and points at commit
`3a37d229` (`git -C ../LibKa0s rev-parse --short v1.137.0^{commit}`). The payload is
`git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-16-v1.135.0/` states base v1.134.0; the provenance line before
the commit that vendored v1.135.0 (`46ecae8`) named v1.134.0 (`git show 46ecae8^:CLAUDE.md`). **ok**, no base
correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 46ecae8 R8B-RV1: re-vendor LibKa0s v1.135.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.135.0
```

Both walks agree: **base v1.135.0**. `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` is 41 commits
(v1.136.0's NPC Search round, then v1.137.0's PL-LK-* items and the M2b round PL-LK-X1..X13, PL-LK-R2);
`git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit tools` is 33 files changed,
5520 insertions(+), 417 deletions(-). v1.136.0 was never vendored here; the range covers it.

## 3b. Actual version

Before the copy, `diff -rq --strip-trailing-cr <archive v1.135.0>/LibKa0s libs/LibKa0s` printed only the
icons the declaration leaves out and the empty `media/sounds/callout/*` folders git does not track, and
`diff -rq <archive v1.135.0>/testkit tests/_kit` printed nothing: the vendored payload was exactly v1.135.0.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

| File | old | new |
|---|---|---|
| Stepper.lua | (new) | 1 |
| ForeverDB.lua | 6 | 8 |
| ForeverDBCreatures.lua | (new) | 2 |
| ForeverDBLoad.lua | (new) | 1 |
| VerdictScore.lua | 1 | 3 |
| VerdictGear.lua | 2 | 4 |
| FeedPreview.lua | 3 | 4 |
| Skin.lua | 19 | 20 |
| Widgets.lua | 33 | 34 |
| WidgetsSearchBox.lua | (new) | 1 |
| WidgetsLoading.lua | (new) | 1 |
| WidgetsVirtualList.lua | (new) | 1 |
| DebugLog.lua | 25 | 26 |
| DebugLogDiagnostics.lua | 17 | 18 |
| DebugLogTiming.lua | (new) | 1 |
| Options.lua | 41 | 42 |
| OptionsTabbed.lua | 3 | 4 |
| OptionsScroll.lua | 13 | 14 |
| OptionsSkinPicker.lua | 14 | 15 |
| OptionsSkinPickerQueue.lua | 3 | 4 |
| OptionsMedia.lua | 5 | 6 |
| IconBrowserSources.lua | 1 | 2 |
| IconBrowser.lua | 5 | 6 |

Command: the 3c loop over `git -C ../LibKa0s show v1.137.0:LibKa0s/LibKa0s.xml`. Seven files are new; no file
was removed; no cross-major skew (whole-folder copy).

## 3d. Both diffs (after the copy, before the prune)

```sh
diff -rq --strip-trailing-cr <archive v1.137.0>/LibKa0s libs/LibKa0s   # no output
diff -rq --strip-trailing-cr <archive v1.137.0>/testkit tests/_kit     # no output
```

No `Only in libs/LibKa0s` line: nothing to delete.

## 3e. Consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Unchanged from the v1.135.0 bundle in kind: Core, Skin, Widgets, Options, DebugLog, Media, Compat and the rest
of the showroom's specimens. Of the moved majors the addon reaches Skin (the showroom's paint), Widgets
(`modules/ShowroomControls.lua:41`, `W.SearchBox`), DebugLog (`core/DebugLogSetup.lua`), Options
(`settings/OptionsSetup.lua`) and ForeverDB (one specimen lookup). Stepper, WidgetsLoading, WidgetsVirtualList
and DebugLogTiming are new surfaces with no host call yet.

## 3f. Kit revision

76 -> 78 (`grep -n 'Kit.VERSION' tests/_kit/framework.lua`). The two payloads move together in one commit, as
the pairing rule requires; the kit gains `foreverdb_loads.lua`, `perf_budget.lua` and the suite
`test_foreverdb_loads.lua`.

## 3g. Contract delta

Read from the tag's CHANGELOG v1.136.0 and v1.137.0 blocks (*What a consumer owes*) and `docs/releasing.md`
step 8. What reaches this addon:

- **`W.SearchBox` debounces `onChange` (0.15 s; Enter, the clear mark, SetText and focus loss flush), and
  draws a clear mark.** The showroom's specimen (`modules/ShowroomControls.lua:41`) passes no `onChange` and
  draws no clear control of its own; no suite types into it. Nothing to fix.
- **`Skin:Repaint` paints only shown frames** (Skin minor 20; a hidden one paints on its next show through a
  child watcher, or at `Skin:PaintPending`). Three suites read a hidden frame's paint after a skin change
  (`tests/test_showroom.lua`: the hidden-showroom case, the scrollbar corridor, a5's sample tooltip). The
  kit fires no child's OnShow, so the suites fire the library's watcher themselves (or `PaintPending` for the
  bar, which stays hidden with no overflow). Behaviour on screen is the library's and needs no host change.
- **New ForeverDB load frame and Stepper idle frame.** `ForeverDBLoad.lua` makes a `PLAYER_ENTERING_WORLD`
  frame at file load (`lib.__loadFrame`); `tests/test_disabled.lua`'s registration survey counted it as the
  addon's. It now excludes it, and Stepper's `__idleFrame`, by identity, as it already did the Skin
  library's EllesmereUI frame.
- **Degraded stubs answer `Kit.assertSurfaceParity`.** DebugLog gains `CancelReport` and the timing seam
  (`OpenTimer`, `TimingNote`, `Timings`, `TimingSection`, `WatchLongFrames`); Options gains `ViewSwitch` and
  `ForgetTabs`.
- **Kit suite inventory.** `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` in `tests/run.lua`.
- **Harness loads by name.** `tests/loader.lua` adds the seven new files in XML order.

**Blockers:** all of the above are test-harness and stub-shape obligations, fixed in the re-vendor commit;
none needed a decision.

## 3h. Tags vendored and never recorded

None (the 3h listing prints nothing): v1.135.0 has its bundle.

## 3i. The icon declaration

No new library-drawn icon reaches this addon (the search box's clear mark is an ASCII glyph; its magnifier is
drawn only for `opts.icon`, which the specimen does not pass). The line at `CLAUDE.md:43` is kept.

## 3j. Tests that assume the whole icon folder

Same as v1.135.0 (`tests/test_mediasetup.lua`, which reads declared names only). No blocker.
