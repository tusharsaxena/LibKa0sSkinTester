# Test and sim re-look, 2026-12-14 — 04 Plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), run with `execute` and `commit`
on `feat/2026-12-14-test-sim`. Files `01_INVENTORY.md` to `03_FIX_LIST.md` are frozen from the
approval on; only the ledger below moves.

## The approved rows

The owner's instruction for this run, recorded in `03_FIX_LIST.md` under *Owner approval*: "add test
mode/sim mode data for all the new features you added". The rows that list marks **APPROVED** are
TS-1 to TS-6, all on the focus feature, the showroom's fold to its title bar (MIN-ST):

| ID | Pri | What lands |
|---|---|---|
| TS-1 | P2 | A case in `tests/test_skin_picker_preview.lua`: over a profile that stores the showroom folded, the first-run picker's preview opens it folded, the eye lit, and the close leaves it closed with `minimized` still true. Smoke row PICKER-28; a line in `docs/settings-panel.md`'s eye paragraph. |
| TS-2 | P2 | Smoke row FOREVER-14: SHOW-70's fold, expand, `/reload` and combat steps and SHOW-71's two specimen faces on a live WoW Forever client, under the WoW Forever skin and one other. |
| TS-3 | P3 | A case in `tests/test_showroom_fold.lua`: a skin change on a folded, shown showroom keeps the folded height, the body and footer hidden and the expand face, while the footer names the new skin. |
| TS-4 | P3 | A case in `tests/test_showroom_fold.lua` and smoke row SHOW-72: Reset position while folded keeps the window folded, pinned by the top-left of a centered 960 x 640 window, and saves nothing in `db.global.windows`. |
| TS-5 | P3 | Smoke row SHOW-73: `/st set minimized true` and `false` on an open showroom, `/st list`'s row, and Reset all settings opening it expanded. |
| TS-6 | P3 | Docs: the `minimized` path in `docs/slash-dispatch.md`; the smoke index ranges and a change note; `docs/test-cases.md` and the README badge regenerated; `docs/testing.md` where it gives counts; `docs/test-sim/` in `docs/ARCHITECTURE.md`'s Documentation map. |

## The owner's answers

None asked in this phase: the fix list's approval is the owner's recorded instruction above, and
Phase 2a's calls (no test mode, state word or scenario for an addon that has neither by design,
`docs/settings-panel.md:15-22`, `:96`) stand.

## Claude's calls

- **No addon code moves.** Every approved row is a suite case, a smoke row or a doc line. The cases
  pin behavior the code already has, so each is a characterization of today's fold rather than a fix;
  "red under" is shown by mutating the named code path in a scratch copy of the tree (never in the
  repo), where the new case goes red and the unmutated case is green.
- **The counts.** `03_FIX_LIST.md` gives the suite total as 1013 to 1016; that total counts the one
  skipped case. The README badge and `docs/test-cases.md` count the cases that run, 1012 before this
  run, so they move 1012 to 1015.
- **`docs/testing.md` gives no case count** (its inventory points at the generated
  `docs/test-cases.md`), so TS-6 leaves it as it is.
- **Smoke ids** take the next free number in their theme, as the fix list says: PICKER-28, FOREVER-14,
  SHOW-72, SHOW-73. Every new `Result:` line is empty.

## Left for later

- **TS-7** (a folded-title-bar marker specimen in Overlays) and **TS-8** (the no-test-mode stance as a
  Documented deviations row): DEFERRED in `03_FIX_LIST.md`, about older features, for the owner to
  choose.
- **SF-1** (whether the picker's preview should expand a folded showroom) and **SF-2** (no perf
  scenario for a fold toggle): side findings, left alone. TS-1 pins SF-1's behavior as it is today.

## Ledger

| ID | Status | Commit | Gate (Retail / Forever / luacheck) | Notes |
|---|---|---|---|---|
| TS-1 | Done | 4f00112 | 1013/0 · 1013/0 · 0/0 | Red under a preview enter that writes `minimized = false` (scratch copy). PICKER-28 added; badge and test-cases.md 1012 to 1013. |
| TS-2 | Done | 1bad3a0 | 1013/0 · 1013/0 · 0/0 | Smoke only; no case (the fold cases already run under the Forever kit profile). FOREVER-14 added and the index range moved here. |
| TS-3 | Done | 5987b66 | 1014/0 · 1014/0 · 0/0 | Red under a section redraw that re-shows the body and footer (scratch copy). No smoke row beyond SHOW-70; badge and test-cases.md to 1014. |
| TS-4 | Done | 69761e4 | 1015/0 · 1015/0 · 0/0 | Red under a reset that applies the fold without the full-height top-left pin (scratch copy: CENTER/CENTER). The case models the frame and title bar edges off the anchor, since the mock answers 0 for every edge. SHOW-72 added; badge and test-cases.md to 1015. |
| TS-5 | Done | 422a375 | 1015/0 · 1015/0 · 0/0 | Smoke only; both routes are already pinned by "MIN-ST: `/st set minimized` and Reset all settings reach the fold through the schema seam". SHOW-73 added. |
| TS-6 | Done | `TS-6:` (this commit) | 1015/0 · 1015/0 · 0/0 | The `minimized` path in `docs/slash-dispatch.md`; the change note in `docs/smoke-tests.md` (the index ranges moved with each row: SHOW-1..73, PICKER-1..28, FOREVER-1..14); `docs/test-sim/` in the Documentation map. `docs/test-cases.md` and the badge were regenerated in each case-adding commit and read 1015 (03 said 1013 to 1016, counting the skipped case). `docs/testing.md` names no count, so it is unchanged. The `docs/settings-panel.md` line landed with TS-1. |

## Result

All six approved rows are Done. The gate after TS-6: Retail 1015 passed, 0 failed, 1 skipped; WoW Forever (`KA0S_KIT_CLIENT=forever`) 1015 passed, 0 failed, 1 skipped; luacheck 0 warnings / 0 errors. No addon code moved. Smoke owed, Results blank: PICKER-28, FOREVER-14, SHOW-72, SHOW-73. The next `/dev-copilot:bump-version` asks its Step 1b question; this bundle and its TS-1 to TS-6 commits are the evidence for a *Refreshed* answer.
