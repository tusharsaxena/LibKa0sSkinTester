Delta: LibKa0s v1.134.0 -> v1.135.0

# 01 Delta

Written 2026-12-16 by item R8B-RV1 of the Ka0sAddonsCommonTasks owner feedback round 8b
(`docs/2026-12-15-OWNER_FEEDBACK_ROUND8/R8B_PLAN.md`, brief `plan-data/grip-brief.md`), before the copy. Tag
`v1.135.0` is local, not yet pushed (`git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints nothing), and
points at commit `ec4c6d03` (`git -C ../LibKa0s rev-parse --short v1.135.0^{commit}`). The payload is
`git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-15-v1.134.0/` states base v1.133.0; the provenance line before
the commit that vendored v1.134.0 (`a5e22d5`) named v1.133.0 (`git show a5e22d5^:CLAUDE.md`). **ok**, no base
correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.134.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # a5e22d5 FF-1: re-vendor LibKa0s v1.134.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.134.0
```

Both walks agree: **base v1.134.0**. `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` is 3 commits (R8B-LK1,
R8B-LK2 x2); `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit tools` is 4 files changed,
103 insertions(+), 41 deletions(-). No file under `LibKa0s/media` and nothing under `testkit` moved.

## 3b. Actual version

Before the copy, `diff -rq --strip-trailing-cr <archive v1.135.0>/LibKa0s libs/LibKa0s` printed only the four
moved files below (plus the undeclared media), and the kit diff printed nothing: the vendored payload was
exactly v1.134.0.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

| File | old | new |
|---|---|---|
| Core.lua | 21 | 22 |
| Widgets.lua | 32 | 33 |
| WidgetsHeader.lua | HEADER_MINOR 6 | HEADER_MINOR 7 |
| OptionsComposeMaster.lua | MASTER_MINOR 3 | MASTER_MINOR 4 |

No file added or removed, no cross-major skew.

## 3d. Both diffs (after the copy, before the prune)

```sh
diff -rq --strip-trailing-cr <archive v1.135.0>/LibKa0s libs/LibKa0s   # no output
diff -rq --strip-trailing-cr <archive v1.135.0>/testkit tests/_kit     # no output
```

No `Only in libs/LibKa0s` line.

## 3e. Consumption map

Unchanged from the v1.134.0 bundle. Core (`core/CoreSetup.lua:16`, and `modules/ShowroomWidgets.lua`'s grip
specimen, `C.MakeResizable(box, { owner = addonName })`), Widgets (the showroom's `W.Fold` and `W.Footer`,
`modules/Showroom.lua:160`, `:273`) and Options (`settings/OptionsSetup.lua`, `modules/ShowroomControls.lua`)
are consumed; all four moved files are reached.

## 3f. Kit revision

76 -> 76 (`grep -n 'Kit.VERSION' tests/_kit/framework.lua`): the kit did not move.

## 3g. Contract delta

The tag's CHANGELOG v1.135.0 block (*What a consumer owes*) and `docs/releasing.md` step 8 name:

- Re-pin a suite pinning `Core` 21, `Widgets` 32, `WidgetsHeader` 6 or `OptionsComposeMaster` 3, or the old
  *Lock frame* sentence. None here: `grep -rnE "Stop the frame being dragged|MODULES\.(Core|Widgets|WidgetsHeader|OptionsComposeMaster)"`
  over the addon's own files finds only `tests/test_showroom_widgets.lua:689-692`, which sets
  `W.MODULES.WidgetsHeader = 2` temporarily to exercise the specimen's minor floor and restores it (not a pin),
  and `modules/ShowroomWidgets.lua:309`, a `>= 3` floor. The addon omits the composed Lock row
  (`settings/Panel.lua:61`, `locked = true`), so the tooltip sentence reaches nothing.
- A host stub of the Core library table answering `Kit.assertSurfaceParity` adds `SyncResizeGrips`. None here:
  `core/CoreSetup.lua` hangs its members on NS, and `tests/test_surface_parity.lua` compares the namespace
  (four-argument form), not the Core major.
- `W.Fold` with no `gripShown` now keeps a locked grip hidden; the showroom's fold has no grip.
  `W.Footer` re-lays its right inset by the grip's visibility; the showroom's footer is built without
  `opts.resize`.

**Blockers:** none.

## 3h. Tags vendored and never recorded

None: v1.134.0 has its bundle.

## 3i. The icon declaration

No new library-drawn icon (the change shows and hides an existing grip). The line at `CLAUDE.md:42` is kept.

## 3j. Tests that assume the whole icon folder

Same as v1.134.0 (`tests/test_mediasetup.lua`). No blocker.

## After the copy

- Content diff of the whole copy, before the prune: empty for both payloads.
- `lua <scratch>/tools/prune-icons.lua .`: the declared icons kept; sounds none, 362 sound files removed.
