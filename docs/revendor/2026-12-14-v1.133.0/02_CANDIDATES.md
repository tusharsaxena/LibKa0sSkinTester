# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0` (4 commits, LK-139) and the tag's `CHANGELOG.md`
v1.133.0 block.

## A. Delivered on the re-vendor alone (recorded, not offered)

| # | What | Reaches this addon as |
|---|---|---|
| A1 | The debug console's minimize mark and fold (DebugLogWindow 6, LibKa0s#139, ruling D9) | `/st debug`: Copy, Clear, minimize, settings, close; the fold hides the log, scrollbar, footer and grip. Smoke DIAG-8 |

## B. Host change required (candidates)

None in the delta. The showroom's own adoption of the mark (`spec.minimize`, `W.Fold`, WidgetsHeader 5, which
arrived at v1.132.0) is item MIN-ST of the same rollout, not a candidate of this tag.
