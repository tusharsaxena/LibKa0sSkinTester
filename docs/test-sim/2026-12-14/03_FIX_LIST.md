# Test and sim re-look, 2026-12-14 — 03 Fix list

Phase 2a of `/dev-copilot:wow-test-sim-mode-data`. Ranked P1 first. Matrix cells are in
`02_COVERAGE.md`. The gate baseline is green (`01_INVENTORY.md`, 1.7), so nothing blocks Phase 2b.

## Owner approval

The owner decided the open questions in the run's conversation on 2026-12-14: **"add test mode/sim mode
data for all the new features you added - e.g. in AbsorbTracker, add sim mode data for the new heal
absorbs"**. Under that instruction this list marks **APPROVED** every P1 row and every P2 or P3 row that
closes a gap on the focus feature, the showroom's fold to its title bar (MIN-ST, the 2026-12-13 issue
batch, merged 2026-12-14). Rows about older features are **DEFERRED** for the owner to choose later.

There are **no P1 rows**: no marker, refusal, send, SavedVariables write, fidelity or currency finding.

## Calls made in this run (no one to ask)

- **No new test mode, state word or scenario.** This addon has no test mode and no simulator by design
  (`docs/settings-panel.md:15-22`, `:96`), and every element of the showroom is already a sample. The
  fold is a state of that showroom, which the player reaches with one click. Adding a test mode or a
  `LibKa0s-Sim-1.0` scenario to show it would build a whole new surface (a Master-controls row, a verb,
  a launcher entry, the stand-down refusals) for a state that needs none. The owner's instruction is met
  here by closing the fold's gaps in the suites, the smoke sheet and the docs. No state word or scenario
  name is therefore spelled.
- **Smoke ids.** New rows take the next free number in their theme: SHOW-72 and SHOW-73, PICKER-28,
  FOREVER-14. The index row ranges move with them.
- **The picker over a folded showroom is pinned as it behaves today** (it opens folded), not changed.
  Whether the preview should expand it is a behavior question for the owner (SF-1).
- **Case homes.** The fold cases join `tests/test_showroom_fold.lua`; the picker case joins
  `tests/test_skin_picker_preview.lua`, beside the other window-mode cases.

## The rows

| ID | Pri | Status | Gap (cells closed) | Fix kind | Files | Characterization test (red under) | Smoke owed | Clients |
|---|---|---|---|---|---|---|---|---|
| TS-1 | P2 | **APPROVED** | The skin picker's preview opening a showroom the profile stores folded: no case and no smoke row (F11 `K`, `M` Retail) | suite case, smoke, doc | `tests/test_skin_picker_preview.lua`; `docs/smoke-tests.md`; `docs/settings-panel.md` | "picker preview: over a folded profile the showroom opens folded, the eye lit, and the close leaves it closed and still folded": with `minimized = true`, the first-run picker shows; the showroom is shown, `IsFolded()` is true, its body and footer are hidden, `preview.isActive()` is true; closing the picker hides it and `minimized` is still true. Red under: a preview `enter` that expands the fold or writes `minimized`, or a `Show` that skips the stored fold | PICKER-28 (Retail) | both (case under both kit profiles) |
| TS-2 | P2 | **APPROVED** | No fold check on a live WoW Forever client (the Forever `M` column for F1-F4, F6-F9, F13, F14) | smoke | `docs/smoke-tests.md` (WoW Forever section, index) | none: a smoke-only gap; the K cases already run under the Forever kit profile | FOREVER-14: SHOW-70's fold, expand, `/reload` and combat steps and SHOW-71's two specimen faces, under the WoW Forever skin and one other | Forever |
| TS-3 | P3 | **APPROVED** | A skin change on a folded, shown showroom has only a smoke check (F6 `K`; F14 for F1-F3) | suite case | `tests/test_showroom_fold.lua` | "MIN-ST: a skin change while folded repaints the bar and leaves the window folded": fold, fire the looks change through `NS.Skin`; the frame keeps the folded height, body and footer stay hidden, the mark keeps its expand face, the footer's "Wearing" line names the new skin. Red under: a redraw that re-shows the body or footer, or re-lays the window expanded | none beyond SHOW-70 | both |
| TS-4 | P3 | **APPROVED** | Reset position while folded: no case and no smoke row (F10) | suite case, smoke | `tests/test_showroom_fold.lua`; `docs/smoke-tests.md` | "MIN-ST: Reset position while folded centers the expanded window's place and stays folded": fold, drag, then `ResetPosition`; still folded, the frame pinned by the top-left of a centered 960 x 640 window, and `db.global.windows` holds no entry for the showroom. Red under: a reset that drops the fold, centers the folded bar alone (the bar then sits mid-screen and jumps on expand), or saves the place | SHOW-72 (Retail) | both |
| TS-5 | P3 | **APPROVED** | `/st set minimized` and Reset all settings reach the fold only headless (F5 `M`) | smoke | `docs/smoke-tests.md` | none: `tests/test_showroom_fold.lua` already pins both routes | SHOW-73: with the showroom open, `/st set minimized true` folds it, `/st set minimized false` expands it, `/st list` shows the row under general; fold it, Reset all settings → it opens expanded (Retail) | Retail |
| TS-6 | P3 | **APPROVED** | Doc lines for the fold's test coverage: `docs/slash-dispatch.md` does not name the `minimized` path; `docs/settings-panel.md`'s eye paragraph says nothing of a folded showroom; the smoke index and its change note; `docs/test-cases.md` and the README badge for the new cases; `docs/test-sim/` not yet in the Documentation map | doc | `docs/slash-dispatch.md`, `docs/settings-panel.md`, `docs/smoke-tests.md` (index, change note), `docs/test-cases.md`, `README.md` (badge), `docs/testing.md` (suite rows, where they name counts), `docs/ARCHITECTURE.md` (`## Documentation map`) | `tests/test_doc_structure.lua` and `tests/test_docmap.lua` stay green; the badge and `test-cases.md` match the run | none | both |
| TS-7 | P3 | DEFERRED | The Overlays `TestStrip` specimen shows the strip on an expanded cell only. Since v2.132.0 every other addon's folded window carries the mode word or a badge in its title bar instead (`preview-mode`, *A minimized window keeps a marker*), and the showroom has no specimen of that folded form to judge per skin | data (a showroom specimen) | `modules/ShowroomOverlays.lua`; a SHOW row | a case that the specimen draws a folded title bar carrying the marker word under every skin | one SHOW row | both |
| TS-8 | P3 | DEFERRED | The "no test mode, no lock, no simulator" stance (`docs/settings-panel.md:15-22`, `:96`) is not a row in `docs/ARCHITECTURE.md` → `## Documented deviations` (`documentation-§3`), so `preview-mode`'s MUST for a window the player places is answered in prose, not ratified | standard (deviation row, owner's ruling) | `docs/ARCHITECTURE.md` | none | none | both |

## Trade-offs weighed

- **One data set against many states.** There is no test-mode data set; the fold's states are the live
  showroom's. No state word was added (see the calls above).
- **Overflow without noise.** Not applicable: the fold draws no list.
- **Determinism.** Nothing random is involved; the fold reads one stored boolean.
- **A scenario against a suite case.** The fold is player-driven, not event-driven, so cases (TS-1, TS-3,
  TS-4) and smoke rows (TS-1, TS-2, TS-4, TS-5) are spent rather than scenarios.
- **Per-client scenarios.** None. The fold is client-neutral; TS-2 adds the missing Forever smoke row.
- **Test churn.** Three new cases (TS-1, TS-3, TS-4): the suite total moves from 1013 to 1016, so
  `docs/test-cases.md` and the README badge are regenerated. No existing case's pins move.

## Side findings (reported, left alone)

- **SF-1. The picker's preview over a folded showroom shows the title bar alone.** `PICKER_SPEC.preview.enter`
  (`settings/Panel.lua:169`) calls `NS.Showroom.Show()`, which lays the stored fold
  (`modules/Showroom.lua:553`). On a profile that stored the showroom folded, picking a skin in the
  picker repaints only the bar and its marks, and the eye reads "the skin showroom is open" while no
  sample is visible. The player can click the plus to expand. Whether the preview's `enter` should
  expand the showroom for the picker's lifetime (without writing `minimized`) is a behavior call for the
  owner, outside a test and sim run. TS-1 pins today's behavior, so a later change turns that case red
  on purpose.
- **SF-2. No perf scenario covers a fold toggle.** `tests/perf.lua` re-pinned `skinRepaint` for the two
  new marks but has no fold or expand scenario. That belongs to the automated-tests battery, not this
  command.

## Upstream items

None. The minimize mark, `W.Fold` and the strip are the library's, and nothing found here is a library
defect.

## Deferred carry-overs

None: there is no earlier `docs/test-sim/` bundle, and the 2026-12-10 release answer (Refreshed) deferred
nothing.
