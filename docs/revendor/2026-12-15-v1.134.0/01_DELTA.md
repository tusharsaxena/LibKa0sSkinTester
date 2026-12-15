Delta: LibKa0s v1.133.0 -> v1.134.0

# 01 Delta

Written 2026-12-15 by item FF-1 of the Ka0sAddonsCommonTasks fade and folded-marker run
(`docs/2026-12-15-FADE_AND_FOLDED_MARKER/00_PLAN.md`, M2), before the copy. Tag `v1.134.0` is local, not yet
pushed (`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing), and points at commit `a7d4b3a8`
(`git -C ../LibKa0s rev-parse v1.134.0^{commit}`). The payload is
`git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-14-v1.133.0/` states base v1.132.0; the provenance line before
the commit that vendored v1.133.0 (`424f38d`) named v1.132.0. **ok**, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 424f38d RV133-ST: re-vendor LibKa0s v1.133.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.133.0
```

Both walks agree: **base v1.133.0**. `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` is 8 commits (LK-139's
docs line, LK-FOLD, LK-FADE, LK-REV, LK-REL x3 and the issue-batch merge); `git -C ../LibKa0s diff --stat v1.133.0
v1.134.0 -- LibKa0s testkit tools` is 15 files changed, 932 insertions(+), 44 deletions(-). No file under
`LibKa0s/media` moved.

## 3b. Actual version

Before the copy, `diff -rq --strip-trailing-cr` of the v1.133.0 archive against `libs/LibKa0s` and `tests/_kit`
printed nothing besides the undeclared media: the vendored payload was exactly v1.133.0.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

| File | old | new |
|---|---|---|
| WidgetsFade.lua | (new) | FADE_MINOR 1 |
| WidgetsHeader.lua | HEADER_MINOR 5 | HEADER_MINOR 6 |
| WidgetsCopyWindow.lua | COPY_MINOR 8 | COPY_MINOR 9 |
| OptionsAppearance.lua | APPEARANCE_MINOR 8 | APPEARANCE_MINOR 9 |
| OptionsSkinPicker.lua | PICKER_MINOR 13 | PICKER_MINOR 14 |
| DebugLog.lua | 24 | 25 |
| ExportWindow.lua | WINDOW_MINOR 1 | WINDOW_MINOR 2 |
| PerfPanel.lua | PANEL_MINOR 14 | PANEL_MINOR 15 |
| SimPanelRender.lua | RENDER_MINOR 7 | RENDER_MINOR 8 |
| IconBrowser.lua | BROWSER_MINOR 4 | BROWSER_MINOR 5 |
| WaypointArrow.lua | 4 | 5 |

`WidgetsFade.lua` is new in `LibKa0s.xml`, after `WidgetsFramePick.lua`. No file removed, no cross-major skew.

## 3d. Both diffs (after the copy, before the prune)

```sh
diff -rq --strip-trailing-cr <archive v1.134.0>/LibKa0s libs/LibKa0s   # no output
diff -rq --strip-trailing-cr <archive v1.134.0>/testkit tests/_kit     # no output
```

No `Only in libs/LibKa0s` line.

## 3e. Consumption map

Unchanged from the v1.133.0 bundle. Widgets (`modules/Showroom.lua`, `Selector.lua`, `ShowroomControls.lua`,
`ShowroomOverlays.lua`, `ShowroomWidgets.lua`), Options (`settings/OptionsSetup.lua`,
`modules/ShowroomControls.lua`), DebugLog (`core/DebugLogSetup.lua`), Perf (`core/PerfSetup.lua`) and Skin are
consumed; the moved files under them are reached.

## 3f. Kit revision

75 -> 76 (`grep -n 'Kit.VERSION' tests/_kit/framework.lua`). Revision 76's `mock_base` sets
`LIBKA0S_FADE_MODE = "instant"`; the payloads move together.

## 3g. Contract delta

The tag's CHANGELOG v1.134.0 block and the host brief
(`Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`) name these:

- The library's windows now fade, and their `IsShown` answers are **logical** (false from the start of a
  fade-out): `D:IsShown()`, `IsPanelShown`, `arrow:IsShown()`. Host sites reading them:
  `core/PerfSetup.lua:61` (`if not NS.DebugLog:IsShown() then NS.DebugLog:Show() end`) wants the logical answer,
  since a Show during a fade-out reverses it. The skin picker's `preview.isShown` reads `NS.Showroom.IsShown()`,
  which FF-2 makes logical too. No site reads a library window's shown state right after hiding it.
- `LibKa0s-Options-1.0` gains `FadeRows`, so the degraded Options stub (`settings/OptionsSetup.lua`) must carry
  it: `tests/test_surface_parity.lua` failed on the copy until it did. Fixed in this commit (`H.FadeRows`
  answers `{}`).
- `tests/loader.lua`'s explicit library list must name `WidgetsFade.lua` in XML order (anti-pattern #48):
  the harness case failed on the copy until it did. Fixed in this commit.

**Blockers:** the two above, both fixed in the re-vendor commit.

## 3h. Tags vendored and never recorded

None: v1.133.0 has its bundle.

## 3i. The icon declaration

No new library-drawn icon: the fade draws nothing, and the fold's marker is a FontString. The line at
`CLAUDE.md:42` is kept as it was.

## 3j. Tests that assume the whole icon folder

Same as v1.133.0 (`tests/test_mediasetup.lua`). No blocker.

## After the copy

- Content diff of the whole copy, before the prune: empty for both payloads.
- `lua <scratch>/tools/prune-icons.lua .`: the declared icons kept; sounds none, 362 sound files removed.
