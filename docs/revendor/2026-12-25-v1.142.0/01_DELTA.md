Delta: LibKa0s v1.141.0 -> v1.142.0

Item PRR2-LK of Ka0sAddonsCommonTasks's pre-release remediation round 2 (2026-12-25): a re-vendor
only. v1.142.0 is the library's first settings coverage pass: opacity, sound-channel, tag-size and
fade settings on the call-out, waypoint arrow, toast and feed. This addon looks up one of those
majors, Feed, and uses only `Feed.PreviewRow` (FeedPreview.lua, unchanged in this range). A
non-interactive run under the owner's standing approval: no interview, no issue filed, no adoption.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-24-v1.141.0/01_DELTA.md` line 1 states `v1.140.1 -> v1.141.0`, matching the
provenance line before the v1.141.0 re-vendor. Result: `ok`. No base correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.141.0 (MIT).

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git -C ../LibKa0s archive v1.141.0 LibKa0s testkit` showed only extract-side `Only in` lines for
what the declarations prune (undeclared icons, the callout sound pack, the 8 Forever files); the kit
was identical. Base: **v1.141.0**.

    git -C ../LibKa0s log --oneline v1.141.0..v1.142.0
    -> 19 commits, all PIL-COV-LK / PIL-BLD-LK (6713e5fb..5c3c73b7)
    diff -rq <v1.141.0 extract>/LibKa0s <v1.142.0 extract>/LibKa0s
    -> differ: Callout.lua, CalloutSettings.lua, Feed.lua, FeedInput.lua, FeedModel.lua, Toast.lua,
       WaypointArrow.lua, WaypointArrowSettings.lua; no file added or removed
    diff -rq <v1.141.0 extract>/testkit <v1.142.0 extract>/testkit
    -> (empty)

## 3b. Actual version

The vendored minors before the copy were v1.141.0's. Line and bytes agreed.

## 3c. Per-file minor delta

| File | old (vendored) | new |
|---|---|---|
| `Callout.lua` | `MINOR = 8` | `MINOR = 9` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 7` | `SETTINGS_MINOR = 8` |
| `WaypointArrow.lua` | `MINOR = 5` | `MINOR = 6` |
| `WaypointArrowSettings.lua` | `SETTINGS_MINOR = 3` | `SETTINGS_MINOR = 4` |
| `Toast.lua` | `MINOR = 5` | `MINOR = 6` |
| `Feed.lua` | `MINOR = 5` | `MINOR = 6` |
| `FeedModel.lua` | `MODEL_MINOR = 9` | `MODEL_MINOR = 10` |
| `FeedInput.lua` | `INPUT_MINOR = 3` | `INPUT_MINOR = 4` |

Every other file `LibKa0s.xml` loads is byte-identical at both tags. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -r --strip-trailing-cr` of both payloads against the
v1.142.0 extract: empty. After the prune, only `Only in <extract>/...` lines for the undeclared icons,
the undeclared callout sound pack and the 8 files `LibKa0sForever.xml` lists.

## 3e. Consumption

Of the moved majors, only `LibKa0s-Feed-1.0` is looked up (`modules/ShowroomWidgets.lua:59`), and
only for `Feed.PreviewRow` (the showroom's toast-row cell). Callout, WaypointArrow and Toast have no
lookup in authored code. No suite pins a Feed, Toast, Callout or WaypointArrow minor.

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical and the
payloads move together.

## 3g. Contract delta

Feed 6 / FeedModel 10 / FeedInput 4 add `layout.alpha` (default 1 = today's draw for anything that is
no finite number) and the edit-chrome `ignoreParentAlpha`; `docs/api/Feed/version-6.10.9.3.4.4-docs.md`
states no tightened contract. `FeedPreview.lua`, which carries `PreviewRow`, did not move. The addon
passes no `__Attach*` member. **Blockers: none.**

## 3h. Unrecorded tags

Every vendored tag since the store's horizon has a bundle. No span bundle.

## 3i. Icon declaration

Kept unchanged: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye,
info, minimise, move, reset, settings, volume-high.` No icon set added or removed, so the README
credits are unchanged.

## 3j. Whole-catalog tests

None (no icon moved; the suites passed against the pruned folder).

## 3k. Forever declaration

`forever: no` (one line, `CLAUDE.md:44`); no Forever-only member is read, so `no` stands. The TOC
carries `libs\LibKa0s\LibKa0s.xml` and no `LibKa0sForever.xml` line; nothing to change. The tag's
`tools/prune-icons.lua` removed: `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`,
`ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`, `RecipesForever.lua`;
and the undeclared `media/sounds/callout` pack (362 files).
