# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0` and the tag's `CHANGELOG.md` v1.135.0 block.

## A. Delivered on the re-vendor alone (recorded, not offered)

| # | What | Reaches this addon as |
|---|---|---|
| A1 | The composed Lock frame row's tooltip reads "Stop the frame being dragged or resized." | nothing: the addon omits the Lock row |

## B. Host change required (candidates)

| # | What | Evidence | Blast radius |
|---|---|---|---|
| B1 | `MakeResizable`'s `opts.isLocked` and `grip:Sync()` / `Core.SyncResizeGrips(owner)` | Core minor 22; standalone-windows *Locking* (v2.134.0) | none here: no window this addon builds has both a lock and a grip |
