Delta: LibKa0s v1.124.0 -> v1.124.1

# 01 Delta

Written 2026-12-02 by item RV1241-ST of the Ka0sAddonsCommonTasks hotfix run
`docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, before the copy. Tag `v1.124.1` is `2189d2e0` (pushed). The payload is
`git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-01-v1.124.0/` states base v1.113.0; the provenance line before the
commit that vendored v1.124.0 (`d45681a`) named v1.113.0. **ok**, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # d45681a (RV124-ST)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.124.0
diff -rq <archive v1.124.0>/testkit tests/_kit             # no output: kit matches
diff -rq <archive v1.124.0>/LibKa0s libs/LibKa0s           # only the undeclared icons and media/sounds/callout
```

Both walks agree: **base v1.124.0**. `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1` is 6 commits (the
v1.124.0 sync-docs merge, then `19b18d98`, `e9592d61`, `b295f4e9` and the merge `2189d2e0`);
`git -C ../LibKa0s diff --stat v1.124.0 v1.124.1` is 29 files changed, 4699 insertions(+), 101 deletions(-), of
which 8 are payload Lua files and none is under `testkit/`.

## 3b. Actual version

The vendored minors match the v1.124.0 archive file for file (the `diff -rq` above prints no `differ` line). Line
and bytes agree.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

The loop over `git -C ../LibKa0s show v1.124.1:LibKa0s/LibKa0s.xml`:

| File | old | new |
|---|---|---|
| Feed.lua | local MAJOR, MINOR = "LibKa0s-Feed-1.0", 3 | local MAJOR, MINOR = "LibKa0s-Feed-1.0", 4 |
| FeedModel.lua | local MODEL_MINOR = 5 | local MODEL_MINOR = 6 |
| FeedRow.lua | local ROW_MINOR = 4 | local ROW_MINOR = 5 |
| FeedRowFit.lua | local FIT_MINOR = 1 | local FIT_MINOR = 2 |
| FeedInput.lua | local INPUT_MINOR = 2 | local INPUT_MINOR = 3 |
| FeedPreview.lua | local PREVIEW_MINOR = 1 | local PREVIEW_MINOR = 2 |
| Callout.lua | local MAJOR, MINOR = "LibKa0s-Callout-1.0", 6 | local MAJOR, MINOR = "LibKa0s-Callout-1.0", 7 |
| WidgetsDragPlace.lua | local PLACE_MINOR = 1 | local PLACE_MINOR = 2 |

No file added or removed, no consumer file behind (no cross-major skew). Version keys: Widgets
31.4.7.18.3.8.8.7.3.2.1 -> 31.4.7.18.3.8.8.7.3.2.2, Feed 3.5.4.1.2.1 -> 4.6.5.2.3.2, Callout 6.1.1.6 -> 7.1.1.6.
No `NEEDS_*` floor rises.

## 3d. Both diffs (before the copy)

```sh
diff -r --strip-trailing-cr <archive v1.124.1>/LibKa0s libs/LibKa0s   # the 8 files above, plus the undeclared
                                                                       # icons and media/sounds/callout
diff -rq <archive v1.124.1>/testkit tests/_kit                         # no output
```

No `Only in libs/LibKa0s` line: nothing removed upstream survives here.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`:
Env, Skin, Media, Perf, Lifecycle, Launcher, Core, DebugLog (`core/`), Widgets, Options, Skin, Tooltip, Feed
(`modules/`), Options, Schema, Slash (`settings/`). Of the three majors that moved, Widgets
(`modules/ShowroomControls.lua:35`, `Selector.lua:31`, `Showroom.lua:150`, `ShowroomOverlays.lua:18`,
`ShowroomWidgets.lua:52`) and Feed (`modules/ShowroomWidgets.lua:55`) are looked up; Callout is not.

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: 68 in the archive and 68 in `tests/_kit/framework.lua`. The kit is unchanged; both payloads
are still copied whole, so the pairing rule holds by construction.

## 3g. Contract delta

Majors read: Widgets and Feed (moved and consumed). Diffing
`docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md` against `version-31.4.7.18.3.8.8.7.3.2.2-docs.md` and
`docs/api/Feed/version-3.5.4.1.2.1-docs.md` against `version-4.6.5.2.3.2-docs.md` at their tags shows only the
header rows and one new "What changed" section each: the private `finite` reader asks `issecretvalue` before it
compares. Both state "No member, field or default changes" and "What a consumer owes at its re-vendor: nothing"
(Widgets names the six place-spec hosts for an unlock smoke; this addon is not one of them). The Callout document
says the same. `grep -rn '__Attach[A-Za-z]*'` outside `libs/` and `_kit/` finds no site.

**Blockers: none.**

## 3h. Tags vendored and never recorded

The listing (vendored tags since the store's first bundle, minus the tags the bundles record) prints nothing. No
span bundle.

## 3i. The icon declaration

`CLAUDE.md:42`, the next non-blank line after the provenance line, kept as written: `LibKa0s icons: chevron-down,
chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` The release adds no icon and
no library-drawn name.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` finds the same
`tests/test_mediasetup.lua` reads that passed at v1.124.0 (declared names and the catalog list, not one file per
catalog name). The icon set did not move. No blocker.

## Re-pins

`CLAUDE.md:41` (provenance) and `docs/testing.md:30` (the kit's source tag) state the bundled version as current
and roll to v1.124.1. No test pins an exact minor or version key of Widgets, WidgetsDragPlace, Feed or Callout
(`tests/test_libka0s.lua` checks only that each MODULES entry is a positive integer). Dated lines (perf pins, smoke
checks of the v1.124.0 run, frozen bundles) stay as written.
