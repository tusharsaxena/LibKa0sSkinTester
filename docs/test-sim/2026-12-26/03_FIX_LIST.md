# Test and sim re-look, 2026-12-26 — 03 Fix list

Phase 2a. Ranked P1 first. Matrix cells are in `02_COVERAGE.md`. Baseline green (`01_INVENTORY.md`
§1.7). Nothing here has been approved yet.

**Coverage now.** 11 focus rows: every change this release made to the showroom (the SearchBox clear
mark, the stepped open, the culled repaint, the 0.08 icon crop, bounded header titles) has a specimen,
a case and a smoke row. Two library looks that arrived by re-vendor have no specimen to judge per skin
(the fold's mode word in the title font, a tooltip block's role lines). No P1, no P2: **this addon's
release needs nothing**; the two rows below are optional depth for a skin showroom.

## P1: wrong or unsafe

None.

## P2: player-visible gaps

None. The addon has no test mode and no simulator by design, it shows no live data, and every
specimen this release changed is drawn.

## P3: depth (optional)

| ID | Gap (cells) | Kind | Files | Characterization test (red under) | Smoke owed | Effort | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | **No specimen of a folded window's mode word.** Since WidgetsHeader 6 (v1.134.0) a folded window's marker is `W.Fold`'s `spec.marker` word, and since WidgetsHeader 8 (v1.138.0) it wears the title's font role in `strip.test` / `strip.sim` color. The Overlays section shows the expanded `TestStrip` only. This supersedes the 2026-12-14 TS-7, which asked for the same specimen before the library drew it. (R6) | data (a showroom specimen) | `modules/ShowroomOverlays.lua`: a miniature title bar folded through `W.Fold` with `marker = { mode = function() return "test" end }` and a second with `"sim"`, beside the `TestStrip` specimen; a library without `Fold` leaves the cells empty | `tests/test_showroom.lua` (or `test_showroom_overlays`): "the folded-marker specimens show TEST and SIM in their title bars, in the title's font, under every skin". Red under: a specimen that builds its own FontString rather than the fold's (the font then misses the title role) | one SHOW row (SHOW-87): `/st show`, Overlays, under three skins: TEST in amber and SIM in cyan, each the size of the title | M | both |
| TS-2 | **No specimen of a tooltip block's line roles.** TooltipBlockRoles (v1.138.0, v1.139.0) draws a heading band (`list.header.bg`) and role lines (`gtip.subtle`, `gtip.footer`, `gtip.emphasis`, `sem.info`); the showroom shows them as separate swatches, never stacked as a tooltip draws them. (R7) | data (a showroom specimen) | `modules/ShowroomOverlays.lua`: a second hover button whose tooltip is built by `LibKa0s-TooltipBlock-1.0` with a heading and one line per role; a library without the roles file leaves it empty | `tests/test_showroom.lua`: "the role tooltip draws one line per role and the heading band, each line painted from its role token". Red under: lines set with a fixed color in place of the role | one SHOW row (SHOW-88): hover the role tooltip under Ka0s Default, Slate and WoW Default: heading band, subtle, emphasis and footer lines each distinct | M | both |

## Considered and not proposed

- **R9 the pooled reorder list, R10 the export window's rows.** Layouts of rows, headings, dropdowns
  and buttons the showroom already shows; a specimen adds no new token or paint.
- **R11 opacity rows (Callout 9, Toast 6, WaypointArrow 6, Feed 6).** Opacity is a host's setting, not a
  skin token, and the showroom has no feed container (02, *R8 and Feed 6's opacity*). Nothing owed,
  though v1.142.0's changelog named the showroom for the feed.

## Trade-offs weighed

- **One data set against many states.** No data set; each proposal is one specimen per look.
- **Overflow without noise.** n/a.
- **Determinism.** Specimens are fixed text.
- **A scenario against a suite case.** No scenarios (no simulator, no event).
- **Per-client.** Both specimens are client-neutral.
- **Test churn.** `tests/perf.lua`'s Overlays ceilings and `skinRepaint` counts move with any new
  specimen (re-baselined openly, as the PL-R rows did); `docs/test-cases.md` and the badge.

## Side findings (reported, left alone)

- None new. The 2026-12-14 SF-1 (the picker's preview over a folded showroom shows the title bar
  alone) and SF-2 (no perf scenario for a fold toggle) stand as they were.

## Upstream items

None.

## Deferred carry-overs

| ID | From | Gap | Status now |
|---|---|---|---|
| TS-7 | 2026-12-14 | A folded-title-bar marker specimen | **Superseded by TS-1** above (the library now draws the word). |
| TS-8 | 2026-12-14 | The "no test mode, no lock, no simulator" stance is prose in `docs/settings-panel.md`, not a `## Documented deviations` row (`documentation-§3`) | Still deferred: an owner's ruling on ratifying the stance. |

## Open decisions (for the owner)

1. Take TS-1 and TS-2 now, or record **Current** for this addon (recommended: Current; take TS-1 and
   TS-2 with the next showroom batch).

## Rulings (2026-12-26)

Lead's judgement under the owner's go-ahead (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md): TS-1 and TS-2 (optional specimens) not taken; Step 1b Current.
