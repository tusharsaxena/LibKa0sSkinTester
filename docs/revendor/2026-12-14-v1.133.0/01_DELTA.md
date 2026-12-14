Delta: LibKa0s v1.132.0 -> v1.133.0

# 01 Delta

Written 2026-12-14 by item RV133-ST of the Ka0sAddonsCommonTasks 2026-12-13 issue batch, M6 minimize rollout
(`docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`), before the copy. Tag `v1.133.0` is local, not yet pushed,
and points at commit `07813e50` (`git -C ../LibKa0s rev-parse v1.133.0^{commit}`). The payload is
`git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-13-v1.132.0/` states base v1.131.1; the provenance line before
the commit that vendored v1.132.0 (`516a7fd`) named v1.131.1 (`git show 516a7fd^:CLAUDE.md | grep Bundles`).
**ok**, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.132.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 516a7fd RV-ST: re-vendor LibKa0s v1.132.0
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.132.0
```

Both walks agree: **base v1.132.0**. `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` is 4 commits, all
LK-139; `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit tools` is 1 file changed
(`LibKa0s/DebugLogWindow.lua`), 93 insertions(+), 10 deletions(-). No file under `LibKa0s/media` moved.

## 3b. Actual version

The vendored minors matched the v1.132.0 archive: before the copy, `diff -rq --strip-trailing-cr` against the
v1.133.0 archive printed one `differ` line (`DebugLogWindow.lua`) besides the undeclared media.

## 3c. Per-file minor delta (only the file that moved; every other XML file is unchanged)

| File | old | new |
|---|---|---|
| DebugLogWindow.lua | WINDOW_MINOR 5 | WINDOW_MINOR 6 |

`LibKa0s-DebugLog-1.0` key 24.17.2.6. No file added or removed, no cross-major skew, no `NEEDS_*` floor rises.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <archive v1.133.0>/LibKa0s libs/LibKa0s   # DebugLogWindow.lua; the undeclared
                                                                         # icons and media/sounds/callout
diff -rq --strip-trailing-cr <archive v1.133.0>/testkit tests/_kit     # no output
```

No `Only in libs/LibKa0s` line.

## 3e. Consumption map

Unchanged from the v1.132.0 bundle. The one moved file is consumed: `core/DebugLogSetup.lua:10` looks up
`LibKa0s-DebugLog-1.0`, and the `/st debug` console is its window.

## 3f. Kit revision

75 in both (`grep -n 'Kit.VERSION' tests/_kit/framework.lua`). The kit did not move; `docs/testing.md:30` keeps
revision 75 and names v1.133.0.

## 3g. Contract delta

Read against the tag's `CHANGELOG.md` v1.133.0 block (LK-139, LibKa0s#139): the debug console's title bar is now
Copy | Clear | minimize | settings | close, and one `W.Fold` folds it to the title bar (session state only, no
saved state). The consumer obligations it names are re-pins of `titleBarOffsets`, the console's title-bar order or
minimum width, and `MODULES.DebugLogWindow`:

```sh
grep -rn 'titleBarOffsets\|DebugLogWindow\|-54\|-78' tests/*.lua    # no pin
```

None here: this addon pins neither the offsets, the order nor the minor (both suites passed at the new minor
before any edit). **Blockers: none.**

## 3h. Tags vendored and never recorded

None: v1.132.0 has its bundle.

## 3i. The icon declaration

The console's new mark draws `minimise` (expanded) and `expand` (folded). The `LibKa0s icons:` line at
`CLAUDE.md:42` gains both names, and `tests/test_mediasetup.lua`'s `LIBRARY_DRAWN` (the hand list the line must
equal) gains them with their surface. Without them the prune strips the art and the mark draws only its glyph.
Both are Open Iconic marks (the tag's `media/icons/CREDITS.txt` names only `dash` as non-Open-Iconic), so the
README credit names the console's minimize mark and its license is unchanged.

## 3j. Tests that assume the whole icon folder

Same as v1.132.0 (`tests/test_mediasetup.lua`). No blocker.

## After the copy

- Content diff of the whole copy, before the prune: empty for both payloads.
- `lua <scratch>/tools/prune-icons.lua .`: 14 icons declared, 16 files kept in `media/icons` (with
  `CREDITS.txt` and the Open Iconic license); sounds none, 362 sound files removed.
